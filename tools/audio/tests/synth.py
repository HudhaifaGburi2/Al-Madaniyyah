"""SYNTHETIC TEST AUDIO ONLY.

Sine tones and noise bursts separated by digital silence, generated with numpy at
test time. None of it is speech and none of it imitates a reciter: it exists to
prove the matching, cutting, normalising and encoding plumbing. Nothing here says
anything about how real recitations will cut; only the reciters' files (IN-02) and
the teacher's check of every cut (R-07) can show that.
"""

from __future__ import annotations

import wave
from pathlib import Path

import numpy as np

RATE = 48000


def silence(seconds: float, rate: int = RATE) -> np.ndarray:
    return np.zeros(int(round(seconds * rate)), dtype=np.float32)


def _fade(x: np.ndarray, rate: int) -> np.ndarray:
    n = min(int(0.01 * rate), x.size // 2)
    if n:
        ramp = np.linspace(0.0, 1.0, n, dtype=np.float32)
        x[:n] *= ramp
        x[-n:] *= ramp[::-1]
    return x


def tone(freq: float, seconds: float, amp: float = 0.3, rate: int = RATE) -> np.ndarray:
    t = np.arange(int(round(seconds * rate))) / rate
    return _fade((amp * np.sin(2 * np.pi * freq * t)).astype(np.float32), rate)


def noise(seconds: float, amp: float = 0.2, seed: int = 0, rate: int = RATE) -> np.ndarray:
    rng = np.random.default_rng(seed)
    return _fade((amp * rng.uniform(-1, 1, int(round(seconds * rate)))).astype(np.float32), rate)


def concat(*parts: np.ndarray) -> np.ndarray:
    return np.concatenate(parts).astype(np.float32)


def run_of_sounds(count: int, sound: float = 0.5, gap: float = 0.6, lead: float = 0.5,
                  amp: float = 0.3, rate: int = RATE) -> tuple[np.ndarray, list[tuple[float, float]]]:
    """`count` tones (alternating with noise bursts) separated by silence, like a page
    read item by item. Returns the samples and each sound's true (start, end)."""
    parts = [silence(lead, rate)]
    truth = []
    t = lead
    for i in range(count):
        snd = tone(220 + 70 * i, sound, amp, rate) if i % 2 == 0 else noise(sound, amp * 0.8, seed=i, rate=rate)
        parts.append(snd)
        truth.append((t, t + sound))
        t += sound
        parts.append(silence(gap, rate))
        t += gap
    return concat(*parts), truth


def write_wav(path: Path, samples: np.ndarray, rate: int = RATE) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    pcm = (np.clip(samples, -1, 1) * 32767).astype("<i2")
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())
    return path
