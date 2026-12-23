"""Finding the sounds in a recording, separated by silences.

A long recording (one per page or section) is cut where the reciter pauses. The
cuts are then matched to the page's items in order, but only when the number of
sounds equals the number of items: a mismatch is refused, never forced (R-07).
"""

from __future__ import annotations

from dataclasses import dataclass, field, replace

import numpy as np

FRAME_SECONDS = 0.02
HOP_SECONDS = 0.01
ABSOLUTE_FLOOR_DB = -60.0
"""A frame quieter than this (dBFS) is always silence, however quiet the file is."""

FADE_SECONDS = 0.005
"""Short fade at each end of a clip, so a cut never clicks."""


@dataclass(frozen=True)
class CutSettings:
    silence_db: float = -35.0
    """A moment is silence when it is this many dB below the loudest moment of the file."""
    min_gap: float = 0.35
    """Seconds of silence that separate two items. Shorter pauses stay inside one sound."""
    min_sound: float = 0.12
    """Sounds shorter than this (clicks, breaths) are not items. They are listed, not hidden."""
    pad: float = 0.08
    """Seconds of the recording kept before and after each sound."""

    def with_overrides(self, **values: float | None) -> "CutSettings":
        return replace(self, **{k: v for k, v in values.items() if v is not None})


@dataclass(frozen=True)
class Sound:
    start: float
    end: float

    @property
    def duration(self) -> float:
        return self.end - self.start


@dataclass
class Analysis:
    sounds: list[Sound]
    """Sounds long enough to be items, in order."""
    ignored: list[Sound] = field(default_factory=list)
    """Sounds shorter than min_sound."""
    merged_gaps: list[float] = field(default_factory=list)
    """Pauses shorter than min_gap that were kept inside a sound, in seconds."""
    duration: float = 0.0

    def gaps(self) -> list[float]:
        """Silence between consecutive kept sounds, in seconds."""
        return [b.start - a.end for a, b in zip(self.sounds, self.sounds[1:])]


def frame_levels(samples: np.ndarray, rate: int) -> np.ndarray:
    """RMS level of each 20 ms frame (10 ms hop), in dBFS."""
    frame = max(1, int(round(FRAME_SECONDS * rate)))
    hop = max(1, int(round(HOP_SECONDS * rate)))
    x = samples.astype(np.float64)
    if x.size < frame:
        x = np.pad(x, (0, frame - x.size))
    n = 1 + (x.size - frame) // hop
    # Sum of squares per frame from a running total: O(length), whatever the file size.
    cs = np.concatenate([[0.0], np.cumsum(x * x)])
    starts = hop * np.arange(n)
    energy = np.maximum(cs[starts + frame] - cs[starts], 0.0) / frame
    return 20.0 * np.log10(np.maximum(np.sqrt(energy), 1e-10))


def analyse(samples: np.ndarray, rate: int, settings: CutSettings) -> Analysis:
    duration = samples.size / rate
    levels = frame_levels(samples, rate)
    loudest = float(levels.max()) if levels.size else ABSOLUTE_FLOOR_DB
    threshold = max(loudest + settings.silence_db, ABSOLUTE_FLOOR_DB)
    voiced = levels >= threshold
    if not voiced.any():
        return Analysis(sounds=[], duration=duration)

    # Runs of voiced frames as [first, last+1) frame indices.
    edges = np.diff(np.concatenate([[0], voiced.astype(np.int8), [0]]))
    starts = np.flatnonzero(edges == 1)
    ends = np.flatnonzero(edges == -1)
    raw = [
        Sound(start=s * HOP_SECONDS, end=min(duration, (e - 1) * HOP_SECONDS + FRAME_SECONDS))
        for s, e in zip(starts, ends)
    ]

    # Pauses shorter than min_gap are part of the sound around them.
    merged: list[Sound] = [raw[0]]
    merged_gaps: list[float] = []
    for snd in raw[1:]:
        gap = snd.start - merged[-1].end
        if gap < settings.min_gap:
            merged_gaps.append(max(0.0, gap))
            merged[-1] = Sound(merged[-1].start, snd.end)
        else:
            merged.append(snd)

    kept = [s for s in merged if s.duration >= settings.min_sound]
    ignored = [s for s in merged if s.duration < settings.min_sound]
    return Analysis(sounds=kept, ignored=ignored, merged_gaps=merged_gaps, duration=duration)


def clip_bounds(sounds: list[Sound], index: int, settings: CutSettings, duration: float) -> tuple[float, float]:
    """Start and end of the clip for sounds[index]: the sound plus padding, never past
    the middle of the silence that separates it from its neighbours."""
    snd = sounds[index]
    start = max(0.0, snd.start - settings.pad)
    end = min(duration, snd.end + settings.pad)
    if index > 0:
        start = max(start, (sounds[index - 1].end + snd.start) / 2)
    if index + 1 < len(sounds):
        end = min(end, (snd.end + sounds[index + 1].start) / 2)
    return start, end


def whole_bounds(analysis: Analysis, settings: CutSettings) -> tuple[float, float] | None:
    """For a one-item file: from the first kept sound to the last, plus padding.
    Clicks shorter than min_sound at either end are trimmed off with the silence."""
    if not analysis.sounds:
        return None
    start = max(0.0, analysis.sounds[0].start - settings.pad)
    end = min(analysis.duration, analysis.sounds[-1].end + settings.pad)
    return start, end


def extract(samples: np.ndarray, rate: int, start: float, end: float) -> np.ndarray:
    a = max(0, int(round(start * rate)))
    b = min(samples.size, int(round(end * rate)))
    clip = samples[a:b].astype(np.float32).copy()
    clip -= np.float32(clip.mean()) if clip.size else 0.0  # remove any DC offset
    fade = min(int(FADE_SECONDS * rate), clip.size // 2)
    if fade > 0:
        ramp = np.linspace(0.0, 1.0, fade, dtype=np.float32)
        clip[:fade] *= ramp
        clip[-fade:] *= ramp[::-1]
    return clip


def mismatch_hints(analysis: Analysis, expected: int, settings: CutSettings) -> list[str]:
    """Plain advice for a recording whose sound count differs from its item count."""
    found = len(analysis.sounds)
    hints: list[str] = []
    durations = [s.duration for s in analysis.sounds]
    typical = float(np.median(durations)) if durations else 0.0
    gaps = analysis.gaps()
    typical_gap = float(np.median(gaps)) if gaps else 0.0
    if found < expected:
        hints.append(
            f"Fewer sounds ({found}) than items ({expected}): two or more items probably ran together."
        )
        for n, s in enumerate(analysis.sounds, start=1):
            if found > 1 and s.duration > 1.6 * typical:
                hints.append(f"Sound {n} at {s.start:.2f}-{s.end:.2f}s is much longer than the others "
                             f"({s.duration:.2f}s, typical {typical:.2f}s): items may have run together there.")
        if analysis.merged_gaps:
            longest = max(analysis.merged_gaps)
            hints.append(
                f"{len(analysis.merged_gaps)} pause(s) shorter than --min-gap {settings.min_gap:g}s were kept "
                f"inside a sound; the longest was {longest:.2f}s. Try --min-gap {max(0.05, longest - 0.02):.2f}."
            )
        hints.append(
            f"Or move --silence-db closer to 0 (now {settings.silence_db:g}, try {settings.silence_db + 5:g}) "
            "if the pauses are not quite silent (room noise, breathing)."
        )
        if analysis.ignored:
            longest = max(s.duration for s in analysis.ignored)
            hints.append(
                f"{len(analysis.ignored)} sound(s) shorter than --min-sound {settings.min_sound:g}s were "
                f"ignored (the longest {longest:.2f}s). If they are items, try --min-sound {max(0.02, longest - 0.01):.2f}."
            )
    elif found > expected:
        hints.append(
            f"More sounds ({found}) than items ({expected}): a breath, click, repeat or spoken "
            "announcement was counted as an item."
        )
        # Only point at sounds and pauses that stand out: a hint that would also
        # remove real items (all sounds alike) is worse than no hint.
        short = [(n, s) for n, s in enumerate(analysis.sounds, start=1) if s.duration < 0.5 * typical]
        for n, s in short:
            hints.append(f"Sound {n} at {s.start:.2f}-{s.end:.2f}s is much shorter than the others "
                         f"({s.duration:.2f}s, typical {typical:.2f}s).")
        if short:
            hints.append(
                f"If those are breaths or clicks, try --min-sound {max(s.duration for _, s in short) + 0.02:.2f} "
                f"(now {settings.min_sound:g})."
            )
        split = [(n, g) for n, g in enumerate(gaps, start=1) if g < 0.6 * typical_gap]
        for n, g in split:
            hints.append(f"The pause after sound {n} ({g:.2f}s) is much shorter than the others "
                         f"(typical {typical_gap:.2f}s): one item may have been split there.")
        if split:
            hints.append(f"If so, try --min-gap {max(g for _, g in split) + 0.02:.2f} (now {settings.min_gap:g}).")
        if not short and not split:
            hints.append(
                "The sounds are alike in length and spacing, so no setting will fix this safely: an item may "
                "be read twice, or the file may cover more than these items. Listen to the cuts in review.html."
            )
        hints.append(
            "If the recording starts or ends with an announcement, set skip_start / skip_end for this "
            "file in the mapping CSV."
        )
    return hints
