"""Scorers: how much a child's clip sounds like the reciters' clips of the same item.

`Scorer` is the interface GATE-0 will fill: any model that returns a score and a
confidence in [0, 1] for (clip, item) plugs in here. `MfccDtwScorer` is the baseline
that needs no training: it compares MFCC sequences with dynamic time warping, against
the item's reference clips and against the nearest other items of the same section.
See candidate-models.md for the pretrained models to try instead.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Protocol

import numpy as np

from .config import ScorerConfig
from .features import dtw_distance, mfcc, trim
from .refs import ItemKey, References
from .verdict import RawScore

MIN_FRAMES = 3


@dataclass(frozen=True)
class Scored:
    raw: RawScore
    detail: dict[str, float | str] = field(default_factory=dict)
    """Distances and the nearest other item, for the evaluation report. Never sent to the app."""


class Scorer(Protocol):
    name: str

    def knows(self, key: ItemKey) -> bool: ...

    def score(self, samples: np.ndarray, key: ItemKey, exclude_reciter: str | None = None) -> Scored:
        """Score a clip for an item. `exclude_reciter` leaves that reciter's clips out
        (used to check one reciter against the others)."""
        ...


class MfccDtwScorer:
    """score: distance to the item's nearest reference, scaled between good_distance
    (1) and bad_distance (0), times how much nearer the item is than the nearest other
    item. confidence: the relative margin between the two (full at full_margin), times
    how close the clip is to anything at all. A clip like nothing scores low confidence."""

    name = "mfcc_dtw"

    def __init__(self, refs: References, cfg: ScorerConfig, rate: int):
        if cfg.bad_distance <= cfg.good_distance:
            raise ValueError("scorer: bad_distance must be above good_distance")
        self.cfg = cfg
        self.rate = rate
        self._texts = dict(refs.texts)
        self._feats: dict[ItemKey, list[tuple[str, np.ndarray]]] = {}
        for key, clips in refs.clips.items():
            feats = [(c.reciter, mfcc(trim(c.samples, rate), rate, cfg.cmn_coeffs)) for c in clips]
            feats = [(r, f) for r, f in feats if f.shape[0] >= MIN_FRAMES]
            if feats:
                self._feats[key] = feats

    def knows(self, key: ItemKey) -> bool:
        return key in self._feats

    def _nearest(self, f: np.ndarray, key: ItemKey, exclude: str | None, coarse: bool = False) -> float:
        best = float("inf")
        for reciter, g in self._feats[key]:
            if reciter == exclude:
                continue
            best = min(best, dtw_distance(f[::4], g[::4]) if coarse else dtw_distance(f, g))
        return best

    def score(self, samples: np.ndarray, key: ItemKey, exclude_reciter: str | None = None) -> Scored:
        if key not in self._feats:
            raise KeyError(key)
        f = mfcc(trim(samples, self.rate), self.rate, self.cfg.cmn_coeffs)
        if f.shape[0] < MIN_FRAMES:
            return Scored(RawScore(0.0, 0.0), {"reason": "no sound after trimming"})
        d_item = self._nearest(f, key, exclude_reciter)
        if not np.isfinite(d_item):
            raise KeyError(key)  # no reference left after leaving a reciter out

        # Rivals: the other items of the section, except those with the same text (the
        # same letter on another page sounds the same, so it is not a different answer).
        text = self._texts.get(key)
        others = [k for k in self._feats
                  if k[0] == key[0] and k != key and (text is None or self._texts.get(k) != text)]
        if len(others) > self.cfg.cohort_size:  # pick the nearest few with a cheap coarse pass
            others.sort(key=lambda k: self._nearest(f, k, exclude_reciter, coarse=True))
            others = others[: self.cfg.cohort_size]
        d_other, other_item = float("inf"), ""
        for k in others:
            d = self._nearest(f, k, exclude_reciter)
            if d < d_other:
                d_other, other_item = d, k[1]

        span = self.cfg.bad_distance - self.cfg.good_distance

        def closeness(d: float) -> float:
            return float(np.clip((self.cfg.bad_distance - d) / span, 0.0, 1.0))

        if not np.isfinite(d_other):
            # No other item to compare against: nothing shows this is the item and not
            # another sound, so the ear is not sure (G-08: uncertainty is never right).
            return Scored(RawScore(closeness(d_item), 0.0),
                          {"d_item": d_item, "reason": "no other item of the section to compare against"})
        else:
            margin = (d_other - d_item) / (d_other + d_item)
            favour = float(np.clip(0.5 + margin / (2 * self.cfg.full_margin), 0.0, 1.0))
            score = closeness(d_item) * favour
            confidence = float(np.clip(abs(margin) / self.cfg.full_margin, 0.0, 1.0)) * closeness(min(d_item, d_other))
        return Scored(RawScore(score, confidence),
                      {"d_item": d_item, "d_other": d_other, "other_item": other_item, "margin": margin})


def build(cfg: ScorerConfig, refs: References, rate: int) -> Scorer:
    if cfg.kind == "mfcc_dtw":
        return MfccDtwScorer(refs, cfg, rate)
    raise ValueError(f"unknown scorer kind {cfg.kind!r}")
