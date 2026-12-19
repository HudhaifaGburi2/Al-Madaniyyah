"""Reading WAV bytes in memory, and refusing everything that is not 16 kHz mono PCM16."""

from __future__ import annotations

import struct

import numpy as np
import pytest

from ear.wav import WavError, parse_pcm16_mono, to_wav_bytes

MARKER = b"\x13\x37CHILD-AUDIO-MARKER\x13\x37"


def make(fmt: int = 1, channels: int = 1, rate: int = 16000, bits: int = 16, data: bytes = b"\x00\x10" * 800,
         extra: bytes = b"", data_size: int | None = None, fmt_size: int = 16) -> bytes:
    fmt_body = struct.pack("<HHIIHH", fmt, channels, rate, rate * channels * bits // 8, channels * bits // 8, bits)
    fmt_body += b"\x00" * (fmt_size - 16)
    body = b"WAVE" + b"fmt " + struct.pack("<I", fmt_size) + fmt_body + extra
    body += b"data" + struct.pack("<I", len(data) if data_size is None else data_size) + data
    return b"RIFF" + struct.pack("<I", len(body)) + body


def test_round_trip():
    x = np.linspace(-0.5, 0.5, 1600, dtype=np.float32)
    y = parse_pcm16_mono(to_wav_bytes(x, 16000), 16000)
    assert y.dtype == np.float32 and np.allclose(x, y, atol=1e-4)


def test_reads_from_bytes_bytearray_and_memoryview():
    b = to_wav_bytes(np.zeros(160, np.float32), 16000)
    for data in (b, bytearray(b), memoryview(bytearray(b))):
        assert parse_pcm16_mono(data, 16000).size == 160


def test_skips_other_chunks_including_odd_sized_ones():
    listing = b"LIST" + struct.pack("<I", 5) + b"INFOx" + b"\x00"  # 5 bytes + pad byte
    assert parse_pcm16_mono(make(extra=listing), 16000).size == 800


def test_extensible_pcm_is_accepted():
    # cbSize 22, valid bits 16, channel mask, then the sub-format GUID starting with 1 (PCM)
    ext = struct.pack("<HHI", 22, 16, 4) + struct.pack("<H", 1) + b"\x00" * 14
    fmt_body = struct.pack("<HHIIHH", 0xFFFE, 1, 16000, 32000, 2, 16) + ext
    body = b"WAVE" + b"fmt " + struct.pack("<I", 40) + fmt_body + b"data" + struct.pack("<I", 4) + b"\x01\x00\x02\x00"
    wav = b"RIFF" + struct.pack("<I", len(body)) + body
    assert parse_pcm16_mono(wav, 16000).size == 2


@pytest.mark.parametrize("size", [0, 0xFFFFFFFF, 10_000_000])
def test_streaming_or_oversized_data_length_reads_to_the_end(size):
    assert parse_pcm16_mono(make(data_size=size), 16000).size == 800


@pytest.mark.parametrize("data,code", [
    (b"", "not_wav"),
    (b"RIFX" + b"\x00" * 40, "not_wav"),
    (b"RIFF\x00\x00\x00\x00WAVX", "not_wav"),
    (b"RIFF\x04\x00\x00\x00WAVE", "not_wav"),
    (make()[:30], "not_wav"),
])
def test_not_a_wav(data, code):
    with pytest.raises(WavError) as e:
        parse_pcm16_mono(data, 16000)
    assert e.value.code == code


def test_data_before_fmt_is_refused():
    body = b"WAVE" + b"data" + struct.pack("<I", 2) + b"\x00\x00"
    with pytest.raises(WavError):
        parse_pcm16_mono(b"RIFF" + struct.pack("<I", len(body)) + body, 16000)


@pytest.mark.parametrize("kw", [{"channels": 2}, {"bits": 8}, {"bits": 24}, {"rate": 44100}, {"rate": 8000}, {"fmt": 3, "bits": 32}])
def test_other_formats_are_unsupported(kw):
    with pytest.raises(WavError) as e:
        parse_pcm16_mono(make(**kw), 16000)
    assert e.value.code == "unsupported_format"


def test_error_messages_never_carry_the_clip():
    for data in (make(rate=44100, data=MARKER * 50), b"NOTRIFF" + MARKER * 50, make(data=MARKER)[:20] + MARKER):
        with pytest.raises(WavError) as e:
            parse_pcm16_mono(data, 16000)
        text = str(e.value) + repr(e.value)
        assert "CHILD-AUDIO-MARKER" not in text and MARKER.hex() not in text
