"""A findable byte pattern placed inside SYNTHETIC test clips, so any copy of a clip's
bytes (raw, repr, hex or base64) in a log, file or response can be detected."""

from __future__ import annotations

import base64

from conftest import wav
from synth import variant

MARKER = b"\x13\x37CHILD-AUDIO-MARKER\x13\x37"
assert len(MARKER) % 2 == 0


def marked_clip() -> bytes:
    """A valid 16 kHz mono clip whose sample data contains MARKER."""
    body = bytearray(wav(variant("ba", 0)))
    middle = 44 + (len(body) - 44) // 2
    middle -= middle % 2
    body[middle:middle + len(MARKER)] = MARKER
    return bytes(body)


def needles() -> list[str]:
    found = ["CHILD-AUDIO-MARKER", MARKER.hex(), MARKER.hex().upper(), repr(MARKER)[2:-1]]
    for shift in range(3):  # base64 of the marker at each alignment, minus the edge characters
        found.append(base64.b64encode(b"\x00" * shift + MARKER).decode()[4:-4])
    return found


def assert_clean(text: str, where: str) -> None:
    for n in needles():
        assert n not in text, f"the clip's bytes appear in {where}"
