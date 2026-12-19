"""MFCC, trimming and DTW. SYNTHETIC signals (see synth.py)."""

from __future__ import annotations

import numpy as np
import pytest

from ear import features as F
from synth import ITEMS, RATE, buzz, pad


def naive_dtw(a: np.ndarray, b: np.ndarray) -> float:
    n, m = len(a), len(b)
    D = np.full((n + 1, m + 1), np.inf)
    D[0, 0] = 0.0
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            c = np.linalg.norm(a[i - 1] - b[j - 1])
            D[i, j] = c + min(D[i - 1, j], D[i, j - 1], D[i - 1, j - 1])
    return D[n, m] / (n + m)


@pytest.mark.parametrize("n,m,seed", [(1, 1, 0), (1, 7, 1), (7, 1, 2), (12, 9, 3), (30, 45, 4)])
def test_fast_dtw_equals_the_textbook_one(n, m, seed):
    rng = np.random.default_rng(seed)
    a, b = rng.normal(size=(n, 5)), rng.normal(size=(m, 5))
    assert F.dtw_distance(a, b) == pytest.approx(naive_dtw(a, b), rel=1e-9)


def test_dtw_of_a_sequence_with_itself_is_zero_and_empty_is_infinite():
    a = np.random.default_rng(0).normal(size=(20, 4))
    assert F.dtw_distance(a, a) == pytest.approx(0.0, abs=1e-6)
    assert F.dtw_distance(a, a[:0]) == float("inf")


def test_dtw_absorbs_a_slower_version():
    a = np.random.default_rng(1).normal(size=(20, 4))
    slow = np.repeat(a, 2, axis=0)
    other = np.random.default_rng(2).normal(size=(40, 4))
    assert F.dtw_distance(a, slow) < 0.2 * F.dtw_distance(a, other)


def test_trim_cuts_silence_and_background_hiss():
    x = buzz(ITEMS["ba"], seconds=0.6)
    y = pad(x, before=0.5, after=0.7, noise_db=-45)
    t = F.trim(y, RATE)
    assert t.size / RATE == pytest.approx(0.6 + 0.07, abs=0.04)  # the sound plus the small margins trim keeps


def test_trim_of_silence_is_empty():
    assert F.trim(np.zeros(RATE, np.float32), RATE).size == 0


def test_mfcc_shape_and_mean_removed():
    f = F.mfcc(buzz(ITEMS["ta"], seconds=0.5), RATE)
    assert f.shape[1] == F.N_CEPS - 1 and 40 < f.shape[0] < 60
    assert np.allclose(f[:, :2].mean(axis=0), 0.0, atol=1e-9)
    assert F.mfcc(np.zeros(0, np.float32), RATE).shape == (0, F.N_CEPS - 1)


def test_mfcc_ignores_overall_level():
    x = buzz(ITEMS["jim"], seconds=0.5)
    assert np.allclose(F.mfcc(x, RATE), F.mfcc(x * 0.1, RATE), atol=1e-4)
