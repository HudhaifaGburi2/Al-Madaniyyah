"""Matching, cutting and writing, for one section and its reciters."""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path, PurePosixPath

import numpy as np

from . import cutting, media
from .cutting import Analysis, CutSettings
from .discover import Discovery, Source
from .media import RATE, EncodeSettings, MediaError
from .section import Section


@dataclass(frozen=True)
class Settings:
    cut: CutSettings = CutSettings()
    encode: EncodeSettings = EncodeSettings()
    name_template: str = "{item}-{reciter}.m4a"


@dataclass(frozen=True)
class Places:
    app_dir: Path
    """The Flutter app folder; asset paths in the JSON are relative to it."""
    asset_dir: str
    """Where clips go, relative to app_dir, written with '/' (for example assets/audio/letters)."""
    ear_refs: Path | None = None
    """If set, 16 kHz WAV copies for the ear service go here as <section>/<item>/<reciter>.wav."""

    def clip_file(self, name: str) -> Path:
        return self.app_dir.joinpath(*PurePosixPath(self.asset_dir).parts, name)

    def asset_path(self, name: str) -> str:
        return str(PurePosixPath(self.asset_dir) / name)


@dataclass
class Cut:
    """One row of the review sheet: a sound found in a recording, and what became of it."""
    reciter: str
    file: str
    status: str
    """clip: written for `item`. ignored: shorter than min_sound. skipped: skip_start/skip_end.
    refused: the file's count did not match, nothing written. conflict: another file claims the item."""
    number: int
    """Position of the sound in its file, from 1 (0 for a one-item file)."""
    start: float
    end: float
    item: str = ""
    page: str = ""
    text: str = ""
    clip: Path | None = None
    asset: str = ""
    note: str = ""


@dataclass
class Refusal:
    reciter: str
    file: str
    items: tuple[str, ...]
    found: int
    hints: list[str]


@dataclass
class Missing:
    page: str
    item: str
    text: str
    reciter: str
    reason: str


@dataclass
class Result:
    section: Section
    voices: list[str]
    discovery: Discovery
    cuts: list[Cut] = field(default_factory=list)
    refusals: list[Refusal] = field(default_factory=list)
    failures: list[str] = field(default_factory=list)
    new_audio: dict[str, dict[str, str]] = field(default_factory=dict)
    missing: list[Missing] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)
    to_listen: list[str] = field(default_factory=list)
    """One-item files with more than one sound: the clip is cut, but may hold a repeat."""
    dry_run: bool = False

    @property
    def complete(self) -> bool:
        d = self.discovery
        return not (self.refusals or self.failures or self.missing or self.to_listen or d.unmatched or d.conflicts or d.errors)


def run(section: Section, voices: list[str], discovery: Discovery, places: Places,
        settings: Settings = Settings(), dry_run: bool = False) -> Result:
    result = Result(section=section, voices=voices, discovery=discovery, dry_run=dry_run)
    conflicted = discovery.conflicted()
    order = {v: i for i, v in enumerate(voices)}
    for src in sorted(discovery.sources, key=lambda s: (order.get(s.reciter, len(order)), s.rel)):
        try:
            _process(src, section, places, settings, conflicted, result, dry_run)
        except MediaError as e:
            result.failures.append(f"{src.reciter}/{src.rel}: {e}")
    if not dry_run:
        section.set_audio(result.new_audio, voices)
    result.missing = _missing(section, voices, places, result.new_audio, dry_run)
    pubspec = places.app_dir / "pubspec.yaml"
    folder = places.asset_dir.rstrip("/") + "/"
    if pubspec.is_file() and folder not in pubspec.read_text(encoding="utf-8"):
        result.warnings.append(
            f"{folder} is not listed under flutter: assets: in {pubspec}. Flutter does not include "
            "sub-folders by itself, so the app cannot play these clips until it is added."
        )
    elif not pubspec.is_file():
        result.warnings.append(f"Remember to list {folder} under flutter: assets: in app/pubspec.yaml.")
    return result


def _process(src: Source, section: Section, places: Places, settings: Settings,
             conflicted: set[tuple[str, str]], result: Result, dry_run: bool) -> None:
    samples = media.decode(src.path, RATE)
    cut_settings = settings.cut.with_overrides(**dict(src.overrides))
    analysis = cutting.analyse(samples, RATE, cut_settings)

    def row(status: str, number: int, snd: cutting.Sound, **kw: object) -> Cut:
        c = Cut(src.reciter, src.rel, status, number, round(snd.start, 3), round(snd.end, 3), **kw)  # type: ignore[arg-type]
        result.cuts.append(c)
        return c

    if src.kind == "item":
        bounds = cutting.whole_bounds(analysis, cut_settings)
        if bounds is None:
            result.refusals.append(Refusal(src.reciter, src.rel, src.items, 0, [
                "No sound was found: the file may be silent, or much quieter than its loudest click.",
                f"Try --silence-db {cut_settings.silence_db - 10:g} (now {cut_settings.silence_db:g}).",
            ]))
            return
        note = ""
        if len(analysis.sounds) > 1:
            note = f"{len(analysis.sounds)} sounds with pauses between them: listen for a repeat"
            result.to_listen.append(f"{src.reciter}/{src.rel} ({src.items[0]}): {note}")
        _clip(src, src.items[0], 0, bounds, samples, section, places, settings, conflicted, result, dry_run, row, note)
        return

    # A long file: one sound per item, in order, or nothing at all.
    sounds = analysis.sounds
    expected = len(src.items)
    if src.skip_start + src.skip_end > len(sounds) or len(sounds) - src.skip_start - src.skip_end != expected:
        found = len(sounds) - src.skip_start - src.skip_end
        hints = cutting.mismatch_hints(analysis, expected + src.skip_start + src.skip_end, cut_settings)
        if src.skip_start or src.skip_end:
            hints.insert(0, f"(skip_start={src.skip_start}, skip_end={src.skip_end} are counted in.)")
        result.refusals.append(Refusal(src.reciter, src.rel, src.items, max(found, 0), hints))
        for n, snd in enumerate(sounds, start=1):
            row("refused", n, snd, note="not cut: the number of sounds does not match the items")
        for snd in analysis.ignored:
            row("ignored", 0, snd, note=f"shorter than --min-sound {cut_settings.min_sound:g}s")
        return

    for n, snd in enumerate(sounds, start=1):
        if n <= src.skip_start:
            row("skipped", n, snd, note="skip_start in the mapping CSV")
            continue
        if n > len(sounds) - src.skip_end:
            row("skipped", n, snd, note="skip_end in the mapping CSV")
            continue
        item = src.items[n - 1 - src.skip_start]
        bounds = cutting.clip_bounds(sounds, n - 1, cut_settings, analysis.duration)
        _clip(src, item, n, bounds, samples, section, places, settings, conflicted, result, dry_run, row, "")
    for snd in analysis.ignored:
        row("ignored", 0, snd, note=f"shorter than --min-sound {cut_settings.min_sound:g}s")


def _clip(src: Source, item_id: str, number: int, bounds: tuple[float, float], samples: np.ndarray,
          section: Section, places: Places, settings: Settings, conflicted: set[tuple[str, str]],
          result: Result, dry_run: bool, row, note: str) -> None:  # type: ignore[no-untyped-def]
    item = section.item(item_id)
    assert item is not None
    snd = cutting.Sound(*bounds)
    if (src.reciter, item_id) in conflicted:
        row("conflict", number, snd, item=item_id, page=item.page_id, text=item.text,
            note="more than one file is matched to this item for this reciter: none was used")
        return
    name = settings.name_template.format(item=item_id, reciter=src.reciter, section=section.id)
    asset = places.asset_path(name)
    clip_file = places.clip_file(name)
    if not dry_run:
        clip = cutting.extract(samples, RATE, *bounds)
        clip, before, gain_db, norm_note = media.normalise(clip, settings.encode, RATE)
        media.encode_m4a(clip, clip_file, settings.encode, RATE)
        if places.ear_refs is not None:
            ref_dir = places.ear_refs / section.id / item_id
            media.encode_ear_wav(clip, ref_dir / f"{src.reciter}.wav", RATE)
            (ref_dir / "text.txt").write_text(item.text, encoding="utf-8")
        extra = f"gain {gain_db:+.1f} dB" + (f"; {norm_note}" if norm_note else "")
        note = "; ".join(x for x in (note, extra) if x)
    row("clip", number, snd, item=item_id, page=item.page_id, text=item.text,
        clip=None if dry_run else clip_file, asset=asset, note=note)
    result.new_audio.setdefault(item_id, {})[src.reciter] = asset


def _missing(section: Section, voices: list[str], places: Places,
             new_audio: dict[str, dict[str, str]], dry_run: bool) -> list[Missing]:
    out: list[Missing] = []
    for page in section.pages:
        for item in page.items:
            current = section.audio(item.id)
            planned = new_audio.get(item.id, {})
            for v in voices:
                if v in planned:
                    continue
                path = current.get(v)
                if not path:
                    out.append(Missing(page.id, item.id, item.text, v, "no clip"))
                elif not places.app_dir.joinpath(*PurePosixPath(path).parts).is_file():
                    out.append(Missing(page.id, item.id, item.text, v, f"file not found: {path}"))
    return out
