"""Reading a 16-bit mono PCM WAV straight from memory.

The child's clip is never handed to a file API, a temporary file or another
program: it is parsed here from the request buffer. The sample data is read through
a view of that buffer, and the only copy made is the float array returned, which the
caller wipes after the check.
"""

from __future__ import annotations

import struct

import numpy as np

_PCM = 1
_EXTENSIBLE = 0xFFFE


class WavError(ValueError):
    """The bytes are not a WAV the ear accepts. `code` is safe to return to the caller;
    the message never contains any of the clip's bytes."""

    def __init__(self, code: str, message: str):
        super().__init__(message)
        self.code = code


def parse_pcm16_mono(data: bytes | bytearray | memoryview, sample_rate: int) -> np.ndarray:
    """Samples as float32 in [-1, 1). Accepts only PCM, 16-bit, 1 channel, `sample_rate` Hz."""
    mv = memoryview(data).cast("B")
    try:
        return _parse(mv, sample_rate)
    finally:
        mv.release()


def _parse(mv: memoryview, sample_rate: int) -> np.ndarray:
    total = len(mv)
    if total < 12 or mv[0:4] != b"RIFF" or mv[8:12] != b"WAVE":
        raise WavError("not_wav", "not a RIFF/WAVE file")
    pos = 12
    fmt: tuple[int, int, int, int] | None = None
    pcm: memoryview | None = None
    while pos + 8 <= total:
        chunk_id = mv[pos:pos + 4].tobytes()
        (size,) = struct.unpack_from("<I", mv, pos + 4)
        body = pos + 8
        if chunk_id == b"fmt ":
            if size < 16 or body + size > total:
                raise WavError("not_wav", "broken fmt chunk")
            audio_format, channels, rate, _, _, bits = struct.unpack_from("<HHIIHH", mv, body)
            if audio_format == _EXTENSIBLE and size >= 40:
                (audio_format,) = struct.unpack_from("<H", mv, body + 24)  # first field of the sub-format GUID
            fmt = (audio_format, channels, rate, bits)
        elif chunk_id == b"data":
            if fmt is None:
                raise WavError("not_wav", "data chunk before fmt chunk")
            # Streaming recorders may leave the size as 0 or 0xFFFFFFFF: read to the end.
            end = total if size in (0, 0xFFFFFFFF) or body + size > total else body + size
            pcm = mv[body:end]
            break
        pos = body + size + (size & 1)
    if fmt is None or pcm is None:
        raise WavError("not_wav", "no fmt or data chunk")
    audio_format, channels, rate, bits = fmt
    if audio_format != _PCM or bits != 16 or channels != 1 or rate != sample_rate:
        raise WavError(
            "unsupported_format",
            f"need PCM 16-bit mono {sample_rate} Hz, got format {audio_format}, {bits}-bit, "
            f"{channels} channel(s), {rate} Hz",
        )
    usable = len(pcm) - (len(pcm) % 2)
    ints = np.frombuffer(pcm[:usable], dtype="<i2")  # a view of the request buffer, no copy
    try:
        out = ints.astype(np.float32)  # the one copy; scaled in place so no other is left behind
        out /= np.float32(32768.0)
        return out
    finally:
        del ints
        pcm.release()


def to_wav_bytes(samples: np.ndarray, sample_rate: int) -> bytes:
    """16-bit mono PCM WAV. Used by the tests and the evaluation harness, never by the service."""
    pcm = (np.clip(samples, -1.0, 32767 / 32768) * 32768.0).astype("<i2").tobytes()
    header = b"RIFF" + struct.pack("<I", 36 + len(pcm)) + b"WAVE"
    header += b"fmt " + struct.pack("<IHHIIHH", 16, _PCM, 1, sample_rate, sample_rate * 2, 2, 16)
    header += b"data" + struct.pack("<I", len(pcm))
    return header + pcm
