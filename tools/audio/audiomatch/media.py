"""Decoding, loudness measurement and encoding, through the ffmpeg command line.

ffmpeg is called as a separate program (subprocess), so no codec library is linked
into this tool. Samples move between Python and ffmpeg as raw 32-bit float mono
over pipes; nothing is written to disk except the finished clips.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

import numpy as np

RATE = 44100
"""Working sample rate. Clips are cut, normalised and encoded at this rate."""

EAR_RATE = 16000
"""Sample rate of the WAV copies written for the ear service."""

# Pad used only while measuring loudness. EBU R128 measures in 400 ms blocks, so a
# clip shorter than one block has no measurable loudness. Digital silence around it
# is excluded by the -70 LUFS absolute gate, so padding does not dilute the result.
_MEASURE_PAD_SECONDS = 0.4


class MediaError(RuntimeError):
    """ffmpeg is missing or failed on a file."""


@dataclass(frozen=True)
class Loudness:
    integrated_lufs: float
    true_peak_dbtp: float

    @property
    def measurable(self) -> bool:
        return self.integrated_lufs > -69.0


@dataclass(frozen=True)
class EncodeSettings:
    target_lufs: float = -16.0
    max_true_peak_dbtp: float = -1.5
    bitrate: str = "64k"


def require_ffmpeg() -> None:
    if shutil.which("ffmpeg") is None:
        raise MediaError("ffmpeg was not found on PATH. Install it (for example `apt install ffmpeg`).")


def _run(args: list[str], stdin: bytes | None = None) -> subprocess.CompletedProcess[bytes]:
    try:
        return subprocess.run(args, input=stdin, capture_output=True, check=True)
    except FileNotFoundError as e:
        raise MediaError("ffmpeg was not found on PATH.") from e
    except subprocess.CalledProcessError as e:
        tail = e.stderr.decode("utf-8", "replace").strip().splitlines()[-3:]
        raise MediaError("ffmpeg failed: " + " | ".join(tail)) from e


def decode(path: Path, rate: int = RATE) -> np.ndarray:
    """Any audio file ffmpeg can read, as mono float32 samples at `rate`."""
    proc = _run(
        ["ffmpeg", "-nostdin", "-hide_banner", "-v", "error", "-i", str(path),
         "-vn", "-ac", "1", "-ar", str(rate), "-f", "f32le", "-"]
    )
    samples = np.frombuffer(proc.stdout, dtype="<f4").astype(np.float32)
    if samples.size == 0:
        raise MediaError(f"{path.name}: no audio could be decoded")
    return samples


def _pcm_input(rate: int) -> list[str]:
    return ["-f", "f32le", "-ar", str(rate), "-ac", "1", "-i", "-"]


_I_RE = re.compile(r"^\s*I:\s+(-?[\d.]+|-inf)\s+LUFS", re.M)
_PEAK_RE = re.compile(r"^\s*Peak:\s+(-?[\d.]+|-inf)\s+dBFS", re.M)


def measure(samples: np.ndarray, rate: int = RATE) -> Loudness:
    """EBU R128 integrated loudness and true peak, via ffmpeg's ebur128 filter."""
    pad = np.zeros(int(_MEASURE_PAD_SECONDS * rate), dtype=np.float32)
    padded = np.concatenate([pad, samples.astype(np.float32), pad])
    proc = _run(
        ["ffmpeg", "-nostdin", "-hide_banner", "-nostats", "-v", "info",
         *_pcm_input(rate), "-af", "ebur128=peak=true", "-f", "null", "-"],
        stdin=padded.astype("<f4").tobytes(),
    )
    err = proc.stderr.decode("utf-8", "replace")
    # The summary comes last; take the last match of each.
    i_vals = _I_RE.findall(err)
    p_vals = _PEAK_RE.findall(err)
    if not i_vals or not p_vals:
        raise MediaError("could not read the loudness summary from ffmpeg")

    def num(s: str) -> float:
        return float("-inf") if s == "-inf" else float(s)

    return Loudness(integrated_lufs=num(i_vals[-1]), true_peak_dbtp=num(p_vals[-1]))


def normalise(samples: np.ndarray, settings: EncodeSettings, rate: int = RATE) -> tuple[np.ndarray, Loudness, float, str]:
    """Apply one linear gain so the clip reaches the target loudness.

    The gain is lowered if it would push the true peak above the ceiling (no limiter,
    no compression: the reciter's dynamics are untouched). Returns the new samples,
    the loudness before, the gain in dB and a note for the review sheet ('' if none).
    """
    before = measure(samples, rate)
    note = ""
    if not before.measurable:
        # Too quiet or too short to measure: bring the peak to the ceiling instead.
        peak = float(np.max(np.abs(samples))) if samples.size else 0.0
        if peak <= 0.0:
            return samples, before, 0.0, "silent: not normalised"
        gain_db = settings.max_true_peak_dbtp - 20.0 * np.log10(peak)
        note = "loudness not measurable: peak-normalised"
    else:
        gain_db = settings.target_lufs - before.integrated_lufs
        if before.true_peak_dbtp + gain_db > settings.max_true_peak_dbtp:
            gain_db = settings.max_true_peak_dbtp - before.true_peak_dbtp
            note = f"peak-limited: about {before.integrated_lufs + gain_db:.1f} LUFS"
    out = (samples * np.float32(10.0 ** (gain_db / 20.0))).astype(np.float32)
    return out, before, float(gain_db), note


def _atomic_output(out_path: Path) -> Path:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix=".tmp-", suffix=out_path.suffix, dir=out_path.parent)
    os.close(fd)
    return Path(tmp)


def encode_m4a(samples: np.ndarray, out_path: Path, settings: EncodeSettings, rate: int = RATE) -> None:
    """Mono AAC-LC in an MPEG-4 audio file (.m4a), metadata stripped, moov atom first."""
    tmp = _atomic_output(out_path)
    try:
        _run(
            ["ffmpeg", "-nostdin", "-hide_banner", "-v", "error", "-y", *_pcm_input(rate),
             "-c:a", "aac", "-b:a", settings.bitrate, "-ac", "1", "-ar", str(rate),
             "-map_metadata", "-1", "-movflags", "+faststart", "-f", "mp4", str(tmp)],
            stdin=samples.astype("<f4").tobytes(),
        )
        os.replace(tmp, out_path)
    finally:
        tmp.unlink(missing_ok=True)


def encode_ear_wav(samples: np.ndarray, out_path: Path, rate: int = RATE) -> None:
    """16 kHz mono 16-bit PCM WAV: the lossless reference copy the ear service loads."""
    tmp = _atomic_output(out_path)
    try:
        _run(
            ["ffmpeg", "-nostdin", "-hide_banner", "-v", "error", "-y", *_pcm_input(rate),
             "-ar", str(EAR_RATE), "-ac", "1", "-c:a", "pcm_s16le", "-map_metadata", "-1",
             "-fflags", "+bitexact", "-f", "wav", str(tmp)],
            stdin=samples.astype("<f4").tobytes(),
        )
        os.replace(tmp, out_path)
    finally:
        tmp.unlink(missing_ok=True)
