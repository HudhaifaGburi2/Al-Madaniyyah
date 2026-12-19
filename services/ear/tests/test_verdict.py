"""Every branch of the mapping from a scorer's output to right / close / couldn't hear (G-08)."""

from __future__ import annotations

import math
import random

import pytest

from ear.config import VerdictConfig
from ear.quality import Quality
from ear.verdict import CLOSE, COULDNT_HEAR, RESULTS, RIGHT, RawScore, decide

CFG = VerdictConfig(right_score=0.6, floor_score=0.1, min_confidence=0.4, min_confidence_right=0.7)
GOOD = Quality(problems=(), seconds=1.0, loudest_dbfs=-12.0, sound_seconds=0.6)


def d(score: object, confidence: object, quality: Quality | None = GOOD, cfg: VerdictConfig = CFG):
    return decide(RawScore(score, confidence), quality, cfg)  # type: ignore[arg-type]


def test_confident_high_score_is_right():
    v = d(0.9, 0.95)
    assert (v.result, v.confidence) == (RIGHT, 0.95)


def test_right_needs_both_thresholds_exactly_met():
    assert d(0.6, 0.7).result == RIGHT


def test_right_looking_but_not_confident_enough_is_couldnt_hear_never_right():
    v = d(0.95, 0.65)  # above min_confidence, below min_confidence_right
    assert v.result == COULDNT_HEAR and v.confidence == 0.65


def test_right_looking_with_low_confidence_is_couldnt_hear():
    assert d(0.95, 0.2).result == COULDNT_HEAR


def test_confident_middle_score_is_close():
    v = d(0.4, 0.8)
    assert (v.result, v.confidence) == (CLOSE, 0.8)


def test_just_below_right_score_is_close():
    assert d(0.5999, 0.99).result == CLOSE


def test_close_at_exactly_the_floor_and_min_confidence():
    assert d(0.1, 0.4).result == CLOSE


def test_low_confidence_middle_score_is_couldnt_hear():
    assert d(0.4, 0.39).result == COULDNT_HEAR


def test_below_floor_is_couldnt_hear_even_when_confident():
    assert d(0.05, 0.99).result == COULDNT_HEAR


def test_zero_floor_lets_a_confidently_different_sound_be_close():
    cfg = VerdictConfig(right_score=0.6, floor_score=0.0, min_confidence=0.4, min_confidence_right=0.7)
    assert d(0.0, 0.9, cfg=cfg).result == CLOSE


@pytest.mark.parametrize("problem", ["too_short", "too_long", "too_quiet", "clipped", "mostly_silence", "noisy"])
def test_poor_audio_is_couldnt_hear_even_with_a_perfect_score(problem):
    bad = Quality(problems=(problem,), seconds=1.0, loudest_dbfs=-12.0, sound_seconds=0.6)
    v = d(1.0, 1.0, quality=bad)
    assert (v.result, v.confidence) == (COULDNT_HEAR, 0.0)


def test_no_quality_or_no_score_is_couldnt_hear():
    assert d(1.0, 1.0, quality=None).result == COULDNT_HEAR
    assert decide(None, GOOD, CFG).result == COULDNT_HEAR


@pytest.mark.parametrize("score,confidence", [
    (math.nan, 0.9), (0.9, math.nan), (math.inf, 0.9), (0.9, math.inf), (-0.1, 0.9), (1.1, 0.9),
    (0.9, -0.01), (0.9, 1.01), (True, 0.9), (0.9, True), ("0.9", 0.9), (None, 0.9), (0.9, None),
])
def test_invalid_numbers_are_couldnt_hear_with_zero_confidence(score, confidence):
    v = d(score, confidence)
    assert (v.result, v.confidence) == (COULDNT_HEAR, 0.0)


def test_only_three_results_exist_and_none_is_wrong():
    assert RESULTS == (RIGHT, CLOSE, COULDNT_HEAR)
    assert "wrong" not in RESULTS


def test_sweep_never_right_when_unsure_or_audio_is_poor():
    rng = random.Random(7)
    bad = Quality(problems=("noisy",), seconds=1.0, loudest_dbfs=-12.0, sound_seconds=0.6)
    for _ in range(20000):
        s, c = rng.uniform(-0.2, 1.2), rng.uniform(-0.2, 1.2)
        v = d(s, c)
        assert v.result in RESULTS
        if v.result == RIGHT:
            assert s >= CFG.right_score and c >= CFG.min_confidence_right and 0 <= s <= 1 and 0 <= c <= 1
        assert d(s, c, quality=bad).result == COULDNT_HEAR


@pytest.mark.parametrize("kw", [
    {"right_score": 0.3, "floor_score": 0.5},
    {"right_score": 1.5},
    {"floor_score": -0.1},
    {"min_confidence": 0.8, "min_confidence_right": 0.6},
    {"min_confidence_right": 1.2},
])
def test_inconsistent_thresholds_are_refused(kw):
    with pytest.raises(ValueError):
        VerdictConfig(**kw)
