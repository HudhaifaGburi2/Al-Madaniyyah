"""Poor audio is caught before scoring. SYNTHETIC signals (see synth.py)."""

from __future__ import annotations

import numpy as np

from ear.config import ClipConfig, QualityConfig
from ear.quality import assess
from synth import ITEMS, RATE, buzz, pad, tone

CLIP, Q = ClipConfig(), QualityConfig()


def problems(x: np.ndarray) -> tuple[str, ...]:
    return assess(x.astype(np.float32), RATE, CLIP, Q).problems


def test_a_clear_clip_passes():
    assert problems(pad(buzz(ITEMS["ba"]))) == ()


def test_too_short_and_too_long():
    assert "too_short" in problems(buzz(ITEMS["ba"], seconds=0.15))
    assert "too_long" in problems(pad(buzz(ITEMS["ba"]), before=1.5, after=1.5))


def test_too_quiet():
    assert "too_quiet" in problems(pad(buzz(ITEMS["ba"], amp=0.003), noise_db=-90))


def test_clipped():
    loud = np.clip(pad(buzz(ITEMS["ba"], amp=1.0)) * 4, -1, 1)
    assert "clipped" in problems(loud)


def test_mostly_silence():
    blip = np.concatenate([np.zeros(RATE), tone(0.05, amp=0.3), np.zeros(RATE)])
    assert "mostly_silence" in problems(blip)


def test_noise_with_no_quiet_part_is_noisy():
    rng = np.random.default_rng(0)
    assert "noisy" in problems(rng.normal(0, 0.1, RATE).astype(np.float32))


def test_voice_over_loud_background_is_noisy():
    rng = np.random.default_rng(1)
    x = pad(buzz(ITEMS["ba"], amp=0.1))
    assert "noisy" in problems(x + rng.normal(0, 0.05, x.size).astype(np.float32))


def test_empty_or_non_finite_input():
    assert problems(np.zeros(0)) == ("too_short",)
    x = pad(buzz(ITEMS["ba"]))
    x[100] = np.nan
    assert problems(x) != ()
