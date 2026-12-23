"""Settings for the ear, read from a TOML file.

Every threshold here is a placeholder until GATE-0: the defaults were set only so
the synthetic tests behave, and say nothing about children's voices. Tune them with
`python -m eval.gate0 reciters` (reference recordings) and `... children` (labelled
children's clips), on a different half of the children from the one the GATE-0
figure is reported on.
"""

from __future__ import annotations

import os
import tomllib
from dataclasses import dataclass, field, fields
from pathlib import Path
from typing import Any

DEFAULT_FILE = Path(__file__).with_name("default.toml")


@dataclass(frozen=True)
class ClipConfig:
    sample_rate: int = 16000
    max_bytes: int = 131072
    """Larger request bodies are refused (413) before any parsing."""
    min_seconds: float = 0.25
    max_seconds: float = 3.1
    read_seconds: float = 30.0
    """The whole body must arrive within this; a slower upload gets 408, so it cannot
    hold a connection and a buffer open (a 3 s clip is under 100 KB)."""


@dataclass(frozen=True)
class QualityConfig:
    quiet_dbfs: float = -45.0
    """If the loudest 30 ms is below this, the clip is too quiet."""
    clipped_fraction: float = 0.01
    """Share of samples at full scale above which the clip counts as clipped."""
    min_sound_seconds: float = 0.15
    """Less sound than this (the rest silence) means there is nothing to judge."""
    min_snr_db: float = 12.0
    """Loudest and quietest parts closer than this means noise, not a voice over quiet."""


@dataclass(frozen=True)
class ScorerConfig:
    kind: str = "mfcc_dtw"
    good_distance: float = 8.0
    """DTW distance at or below which a clip sounds fully like a reference (score 1)."""
    bad_distance: float = 24.0
    """DTW distance at or above which it sounds nothing like it (score 0)."""
    full_margin: float = 0.08
    """Relative margin between the item and its nearest other item that gives full confidence."""
    cohort_size: int = 8
    """How many other items of the section the clip is compared with."""
    cmn_coeffs: int = 12
    """Cepstral coefficients whose clip mean is removed (12: classic CMN; see features.mfcc)."""


@dataclass(frozen=True)
class VerdictConfig:
    right_score: float = 0.55
    """Score at or above which the clip may be called right."""
    floor_score: float = 0.0
    """Below this the clip resembles nothing: couldn't hear, not close. 0 for mfcc_dtw, whose
    confidence already falls when a clip is like nothing; a confidently different item is close."""
    min_confidence: float = 0.35
    """Below this confidence the ear says couldn't hear."""
    min_confidence_right: float = 0.55
    """Calling a clip right needs at least this confidence (G-08); between the two it is couldn't hear."""

    def __post_init__(self) -> None:
        if not (0.0 <= self.floor_score < self.right_score <= 1.0):
            raise ValueError("verdict: need 0 <= floor_score < right_score <= 1")
        if not (0.0 <= self.min_confidence <= self.min_confidence_right <= 1.0):
            raise ValueError("verdict: need 0 <= min_confidence <= min_confidence_right <= 1")


@dataclass(frozen=True)
class Config:
    clip: ClipConfig = field(default_factory=ClipConfig)
    quality: QualityConfig = field(default_factory=QualityConfig)
    scorer: ScorerConfig = field(default_factory=ScorerConfig)
    verdict: VerdictConfig = field(default_factory=VerdictConfig)


def _build(cls: type, values: dict[str, Any], where: str) -> Any:
    known = {f.name: f for f in fields(cls)}
    unknown = set(values) - set(known)
    if unknown:
        raise ValueError(f"{where}: unknown setting(s) {', '.join(sorted(unknown))}")
    return cls(**{k: type(getattr(cls(), k))(v) for k, v in values.items()})


def load(path: Path | None = None) -> Config:
    """The config at `path`, else $EAR_CONFIG, else default.toml. Missing keys keep defaults."""
    target = path or (Path(os.environ["EAR_CONFIG"]) if os.environ.get("EAR_CONFIG") else DEFAULT_FILE)
    with target.open("rb") as f:
        raw = tomllib.load(f)
    unknown = set(raw) - {"clip", "quality", "scorer", "verdict"}
    if unknown:
        raise ValueError(f"{target.name}: unknown section(s) {', '.join(sorted(unknown))}")
    return Config(
        clip=_build(ClipConfig, raw.get("clip", {}), "clip"),
        quality=_build(QualityConfig, raw.get("quality", {}), "quality"),
        scorer=_build(ScorerConfig, raw.get("scorer", {}), "scorer"),
        verdict=_build(VerdictConfig, raw.get("verdict", {}), "verdict"),
    )
