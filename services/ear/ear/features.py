"""Frame levels, MFCC features and dynamic time warping, in plain numpy.

Written out here rather than taken from librosa, which would bring numba, llvmlite
and scipy into a small Cloud Run image for a few dozen lines of arithmetic.
"""

from __future__ import annotations

from functools import lru_cache

import numpy as np

FRAME_SECONDS = 0.025
HOP_SECONDS = 0.010
N_FFT = 512
N_MELS = 26
N_CEPS = 13
TRIM_DB = 35.0
TRIM_FLOOR_DBFS = -55.0


def frames(x: np.ndarray, rate: int, frame_s: float = FRAME_SECONDS, hop_s: float = HOP_SECONDS) -> np.ndarray:
    """Overlapping frames as a (n, frame) array. Short input is zero-padded to one frame."""
    frame = int(round(frame_s * rate))
    hop = int(round(hop_s * rate))
    if x.size < frame:
        x = np.pad(x, (0, frame - x.size))
    n = 1 + (x.size - frame) // hop
    return np.lib.stride_tricks.sliding_window_view(x, frame)[::hop][:n]


def levels_db(x: np.ndarray, rate: int, frame_s: float = 0.03, hop_s: float = HOP_SECONDS) -> np.ndarray:
    """RMS level per frame in dBFS."""
    f = frames(x.astype(np.float64), rate, frame_s, hop_s)
    rms = np.sqrt(np.mean(f * f, axis=1))
    return 20.0 * np.log10(np.maximum(rms, 1e-10))


def trim(x: np.ndarray, rate: int, rel_db: float = TRIM_DB, floor_dbfs: float = TRIM_FLOOR_DBFS) -> np.ndarray:
    """The part of `x` from the first to the last frame that stands out as sound: within
    `rel_db` of the loudest frame and, when the clip has clearly quiet parts, a third of
    the way from the noise floor (the quietest tenth of frames) to the loudest, so a
    phone's background hiss is cut off. A clip with no quiet part (an already trimmed
    reference) is only trimmed by the first rule."""
    lv = levels_db(x, rate)
    if lv.size == 0:
        return x[:0]
    loudest = float(lv.max())
    floor = float(np.percentile(lv, 10))
    threshold = max(loudest - rel_db, floor_dbfs)
    if loudest - floor >= 20.0:
        threshold = max(threshold, floor + (loudest - floor) / 3.0)
    voiced = lv >= threshold
    if not voiced.any():
        return x[:0]
    hop = int(round(HOP_SECONDS * rate))
    first = int(np.argmax(voiced))
    last = int(voiced.size - 1 - np.argmax(voiced[::-1]))
    start = max(0, (first - 2) * hop)
    end = min(x.size, (last + 2) * hop + int(0.03 * rate))
    return x[start:end]


@lru_cache(maxsize=4)
def _mel_bank(rate: int, n_fft: int, n_mels: int) -> np.ndarray:
    def hz_to_mel(f: np.ndarray | float) -> np.ndarray | float:
        return 2595.0 * np.log10(1.0 + np.asarray(f) / 700.0)

    def mel_to_hz(m: np.ndarray) -> np.ndarray:
        return 700.0 * (10.0 ** (m / 2595.0) - 1.0)

    low, high = 20.0, min(7600.0, rate / 2)
    mels = np.linspace(hz_to_mel(low), hz_to_mel(high), n_mels + 2)
    bins = np.floor((n_fft + 1) * mel_to_hz(mels) / rate).astype(int)
    bank = np.zeros((n_mels, n_fft // 2 + 1))
    for m in range(1, n_mels + 1):
        a, b, c = bins[m - 1], bins[m], bins[m + 1]
        if b > a:
            bank[m - 1, a:b] = (np.arange(a, b) - a) / (b - a)
        if c > b:
            bank[m - 1, b:c] = (c - np.arange(b, c)) / (c - b)
    return bank


@lru_cache(maxsize=4)
def _dct_matrix(n_in: int, n_out: int) -> np.ndarray:
    """Orthonormal DCT-II, first n_out rows."""
    k = np.arange(n_out)[:, None]
    n = np.arange(n_in)[None, :]
    m = np.cos(np.pi * k * (2 * n + 1) / (2 * n_in)) * np.sqrt(2.0 / n_in)
    m[0] /= np.sqrt(2.0)
    return m


LIFTER = 22


def mfcc(x: np.ndarray, rate: int, cmn_coeffs: int = 2) -> np.ndarray:
    """MFCCs 1-12, sinusoidally liftered (L=22): (frames, 12). c0 (overall level) is left out.

    The clip's mean is subtracted from the lowest `cmn_coeffs` coefficients only. Those
    carry the smooth spectral tilt a microphone adds; the higher ones carry the vowel.
    Subtracting the mean of all of them (classic CMN) also erases what tells two steady
    vowels apart, and fatha, kasra and damma differ only in their vowel. 12 gives classic
    CMN, 0 none: a setting to compare at GATE-0.
    """
    if x.size == 0:
        return np.zeros((0, N_CEPS - 1))
    emph = np.append(x[0], x[1:] - 0.97 * x[:-1]).astype(np.float64)
    f = frames(emph, rate) * np.hamming(int(round(FRAME_SECONDS * rate)))
    power = np.abs(np.fft.rfft(f, N_FFT)) ** 2 / N_FFT
    mel = np.log(np.maximum(power @ _mel_bank(rate, N_FFT, N_MELS).T, 1e-10))
    ceps = (mel @ _dct_matrix(N_MELS, N_CEPS).T)[:, 1:]
    n = np.arange(1, N_CEPS)
    ceps *= 1.0 + (LIFTER / 2.0) * np.sin(np.pi * n / LIFTER)
    k = max(0, min(cmn_coeffs, ceps.shape[1]))
    ceps[:, :k] -= ceps[:, :k].mean(axis=0)
    return ceps


def dtw_distance(a: np.ndarray, b: np.ndarray) -> float:
    """Dynamic time warping cost between two feature sequences, divided by (len a + len b).

    Steps (1,0), (0,1), (1,1), Euclidean frame distance. Each row is computed in one
    pass with numpy: with a_j = c_j + min(D[i-1, j], D[i-1, j-1]) and S the running sum
    of row i's costs c, D[i, j] = min over k <= j of (a_k - S_k) + S_j.
    """
    if a.shape[0] == 0 or b.shape[0] == 0:
        return float("inf")
    sq = (a * a).sum(1)[:, None] + (b * b).sum(1)[None, :] - 2.0 * (a @ b.T)
    cost = np.sqrt(np.maximum(sq, 0.0))
    prev = np.cumsum(cost[0])
    inf = np.array([np.inf])
    for i in range(1, cost.shape[0]):
        c = cost[i]
        step = c + np.minimum(prev, np.concatenate([inf, prev[:-1]]))
        run = np.cumsum(c)
        prev = np.minimum.accumulate(step - run) + run
    return float(prev[-1] / (a.shape[0] + b.shape[0]))
