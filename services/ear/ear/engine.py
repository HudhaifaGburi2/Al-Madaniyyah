"""One check, the same for the service and the GATE-0 harness: quality, score, verdict."""

from __future__ import annotations

from dataclasses import dataclass

import numpy as np

from . import quality as q
from . import scorer as sc
from .config import Config
from .refs import ItemKey, References
from .verdict import Verdict, decide


@dataclass(frozen=True)
class Outcome:
    verdict: Verdict
    quality: q.Quality
    scored: sc.Scored | None


class Engine:
    def __init__(self, config: Config, refs: References):
        self.config = config
        self.scorer = sc.build(config.scorer, refs, config.clip.sample_rate)
        self.reference_count = len(refs)

    def knows(self, key: ItemKey) -> bool:
        return self.scorer.knows(key)

    def check(self, samples: np.ndarray, key: ItemKey, exclude_reciter: str | None = None) -> Outcome:
        cfg = self.config
        quality = q.assess(samples, cfg.clip.sample_rate, cfg.clip, cfg.quality)
        scored = self.scorer.score(samples, key, exclude_reciter) if quality.ok else None
        return Outcome(decide(scored.raw if scored else None, quality, cfg.verdict), quality, scored)
