"""Is there a clear enough voice in the clip to judge at all?

A clip that fails any check is never scored: the ear answers couldn't hear (G-08),
because a poor recording says nothing about whether the child read correctly.
"""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from .config import ClipConfig, QualityConfig
from .features import HOP_SECONDS, levels_db

TOO_SHORT = "too_short"
TOO_LONG = "too_long"
TOO_QUIET = "too_quiet"
CLIPPED = "clipped"
MOSTLY_SILENCE = "mostly_silence"
NOISY = "noisy"


@dataclass(frozen=True)
class Quality:
    problems: tuple[str, ...]
    seconds: float
    loudest_dbfs: float
    sound_seconds: float

    @property
    def ok(self) -> bool:
        return not self.problems


def assess(samples: np.ndarray, rate: int, clip: ClipConfig, cfg: QualityConfig) -> Quality:
    seconds = samples.size / rate if rate > 0 else 0.0
    problems: list[str] = []
    if seconds < clip.min_seconds:
        problems.append(TOO_SHORT)
    if seconds > clip.max_seconds:
        problems.append(TOO_LONG)
    if samples.size == 0 or not np.all(np.isfinite(samples)):
        return Quality(tuple(problems) or (TOO_SHORT,), seconds, float("-inf"), 0.0)

    centred = samples - samples.mean()
    lv = levels_db(centred, rate)
    loudest = float(lv.max())
    if loudest < cfg.quiet_dbfs:
        problems.append(TOO_QUIET)
    if np.mean(np.abs(samples) >= 32766 / 32768) > cfg.clipped_fraction:
        problems.append(CLIPPED)
    sound = lv >= max(loudest - 30.0, cfg.quiet_dbfs)
    sound_seconds = float(sound.sum()) * HOP_SECONDS
    if sound_seconds < cfg.min_sound_seconds:
        problems.append(MOSTLY_SILENCE)
    floor = float(np.percentile(lv, 10))
    if loudest - floor < cfg.min_snr_db:
        problems.append(NOISY)
    return Quality(tuple(problems), seconds, loudest, sound_seconds)
