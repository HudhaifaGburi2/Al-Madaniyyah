"""From a scorer's raw output to what the child hears: right, close or couldn't hear.

G-08: never say 'wrong'; never call a sound right when the ear is unsure; unsure
means couldn't hear. The function is pure and every branch has a unit test.

'right' is the only answer that needs positive evidence on every count. 'close' needs
a confident judgement that the clip is an attempt but not right. Everything else,
including missing, out-of-range or NaN input, falls through to couldn't hear.

The ear has no 'wrong' (not_in_version_1). A confident 'this is a different sound'
is therefore 'close', which the app should present as 'almost: listen and try again'.
"""

from __future__ import annotations

import math
from dataclasses import dataclass

from .config import VerdictConfig
from .quality import Quality

RIGHT = "right"
CLOSE = "close"
COULDNT_HEAR = "couldnt_hear"
RESULTS = (RIGHT, CLOSE, COULDNT_HEAR)


@dataclass(frozen=True)
class RawScore:
    score: float
    """0 to 1: how much the clip sounds like the reciters' item rather than another."""
    confidence: float
    """0 to 1: how much the scorer trusts its own score."""


@dataclass(frozen=True)
class Verdict:
    result: str
    confidence: float


def _unit(x: object) -> float | None:
    """x as a float in [0, 1], or None if it is not one."""
    if isinstance(x, bool) or not isinstance(x, (int, float)):
        return None
    v = float(x)
    return v if math.isfinite(v) and 0.0 <= v <= 1.0 else None


def decide(raw: RawScore | None, quality: Quality | None, cfg: VerdictConfig) -> Verdict:
    if quality is None or not quality.ok or raw is None:
        return Verdict(COULDNT_HEAR, 0.0)
    score = _unit(raw.score)
    confidence = _unit(raw.confidence)
    if score is None or confidence is None:
        return Verdict(COULDNT_HEAR, 0.0)
    if score >= cfg.right_score and confidence >= cfg.min_confidence_right:
        return Verdict(RIGHT, confidence)
    if cfg.floor_score <= score < cfg.right_score and confidence >= cfg.min_confidence:
        return Verdict(CLOSE, confidence)
    # Unsure (low confidence, or right-looking but not confident enough to say so),
    # or the clip resembles nothing the ear knows.
    return Verdict(COULDNT_HEAR, confidence)
