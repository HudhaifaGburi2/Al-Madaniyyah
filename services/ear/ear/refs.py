"""The reciters' reference clips, loaded once at start-up.

`tools/audio --ear-refs DIR` writes them as DIR/<section>/<item>/<reciter>.wav,
16 kHz mono 16-bit PCM, with the item's text in DIR/<section>/<item>/text.txt. These are the reciters' recordings, not children's: they
are read from disk like any other asset.
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from pathlib import Path

import numpy as np

from .wav import WavError, parse_pcm16_mono

SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")

ItemKey = tuple[str, str]
"""(section id, item id). Item ids are unique only within a section."""


@dataclass(frozen=True)
class RefClip:
    reciter: str
    samples: np.ndarray


@dataclass
class References:
    clips: dict[ItemKey, list[RefClip]] = field(default_factory=dict)
    skipped: list[str] = field(default_factory=list)
    texts: dict[ItemKey, str] = field(default_factory=dict)
    """Each item's text, where text.txt gives it: items with the same text sound the same."""

    def __len__(self) -> int:
        return sum(len(v) for v in self.clips.values())

    def keys(self) -> list[ItemKey]:
        return sorted(self.clips)

    def section_items(self, section: str) -> list[ItemKey]:
        return [k for k in self.keys() if k[0] == section]

    def reciters(self) -> list[str]:
        return sorted({c.reciter for clips in self.clips.values() for c in clips})


def load(root: Path | None, sample_rate: int) -> References:
    refs = References()
    if root is None or not root.is_dir():
        return refs
    for wav_path in sorted(root.glob("*/*/*.wav")):
        item_dir = wav_path.parent
        section, item, reciter = item_dir.parent.name, item_dir.name, wav_path.stem
        rel = wav_path.relative_to(root).as_posix()
        if not all(SAFE_ID.match(x) for x in (section, item, reciter)):
            refs.skipped.append(f"{rel}: not a <section>/<item>/<reciter>.wav name")
            continue
        try:
            samples = parse_pcm16_mono(wav_path.read_bytes(), sample_rate)
        except WavError as e:
            refs.skipped.append(f"{rel}: {e}")
            continue
        refs.clips.setdefault((section, item), []).append(RefClip(reciter, samples))
    for key in refs.clips:
        text_file = root / key[0] / key[1] / "text.txt"
        if text_file.is_file():
            text = text_file.read_text(encoding="utf-8").strip()
            if text:
                refs.texts[key] = text
    return refs
