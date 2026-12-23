"""The baseline scorer and the full check on SYNTHETIC signals (see synth.py).

These prove the plumbing: the item's own references beat the others, a confidently
different sound is never called right, nothing-like-anything is not judged. They do
not show how the baseline does on children: that is GATE-0, with real clips."""

from __future__ import annotations

from collections import Counter

import numpy as np
import pytest

from ear import refs as refs_mod
from ear.config import ScorerConfig
from ear.engine import Engine
from ear.scorer import MfccDtwScorer, build
from ear.verdict import CLOSE, COULDNT_HEAR, RIGHT
from synth import ITEMS, RATE, pad, reciter, variant

S = "letters"


def test_knows_only_items_with_references(engine):
    assert engine.knows((S, "ba"))
    assert not engine.knows((S, "nosuch")) and not engine.knows(("other-section", "ba"))
    with pytest.raises(KeyError):
        engine.scorer.score(np.zeros(RATE, np.float32), (S, "nosuch"))


def test_a_reference_itself_is_right_or_at_worst_unsure(engine):
    results = {item: engine.check(pad(reciter(item, 0)), (S, item)).verdict.result for item in ITEMS}
    # alif and jim are the two steady glides: with classic CMN (cmn_coeffs = 12) a steady
    # sound loses most of what sets it apart, so the ear may be unsure between them.
    # Unsure must come out as couldn't hear, never as close.
    assert all(r == RIGHT for i, r in results.items() if i not in ("alif", "jim"))
    assert all(r in (RIGHT, COULDNT_HEAR) for r in results.values())


def test_each_reciter_against_the_other_two(engine):
    results = Counter(
        engine.check(pad(reciter(item, r)), (S, item), exclude_reciter=f"reciter-{r + 1}").verdict.result
        for item in ITEMS for r in range(3)
    )
    assert results[RIGHT] >= 14 and results[CLOSE] == 0


def test_another_item_is_never_called_right(engine):
    results = Counter()
    for asked in ITEMS:
        for said in ITEMS:
            if said != asked:
                for seed in range(2):
                    results[engine.check(variant(said, seed), (S, asked)).verdict.result] += 1
    assert results[RIGHT] == 0
    assert results[CLOSE] >= 0.9 * sum(results.values())


def test_child_like_clips_of_the_right_item_are_mostly_right_and_never_close_to_zero(engine):
    results = Counter(engine.check(variant(item, seed), (S, item)).verdict.result
                      for item in ITEMS for seed in range(3))
    assert results[RIGHT] >= 0.5 * sum(results.values())


def test_silence_and_noise_are_not_judged(engine):
    rng = np.random.default_rng(0)
    assert engine.check(np.zeros(RATE, np.float32), (S, "ba")).verdict.result == COULDNT_HEAR
    noise = rng.normal(0, 0.1, RATE).astype(np.float32)
    assert engine.check(noise, (S, "ba")).verdict.result == COULDNT_HEAR


def test_scorer_returns_numbers_in_range(engine):
    for item in ITEMS:
        raw = engine.scorer.score(variant(item, 5), (S, "ta")).raw
        assert 0.0 <= raw.score <= 1.0 and 0.0 <= raw.confidence <= 1.0


def test_leaving_out_every_reciter_is_an_unknown_item(tmp_path):
    from synth import write_refs

    one = refs_mod.load(write_refs(tmp_path, items=["ba", "ta"], reciters=1), RATE)
    sc = MfccDtwScorer(one, ScorerConfig(), RATE)
    with pytest.raises(KeyError):
        sc.score(pad(reciter("ba", 0)), (S, "ba"), exclude_reciter="reciter-1")


def test_a_small_cohort_still_separates(refs_dir):
    refs = refs_mod.load(refs_dir, RATE)
    small = Engine.__new__(Engine)
    from ear.config import Config
    cfg = Config(scorer=ScorerConfig(cohort_size=2))
    small.config, small.scorer, small.reference_count = cfg, build(cfg.scorer, refs, RATE), len(refs)
    assert small.check(pad(reciter("kha", 1)), (S, "kha")).verdict.result == RIGHT
    assert small.check(variant("jim", 1), (S, "kha")).verdict.result != RIGHT


def test_inconsistent_distances_and_unknown_kind_are_refused(refs_dir):
    refs = refs_mod.load(refs_dir, RATE)
    with pytest.raises(ValueError):
        MfccDtwScorer(refs, ScorerConfig(good_distance=5, bad_distance=5), RATE)
    with pytest.raises(ValueError):
        build(ScorerConfig(kind="whisper"), refs, RATE)


def test_reference_loader_skips_bad_files(tmp_path):
    (tmp_path / "letters" / "ba").mkdir(parents=True)
    (tmp_path / "letters" / "ba" / "reciter-1.wav").write_bytes(b"not a wav")
    (tmp_path / "letters" / "bad id").mkdir()
    (tmp_path / "letters" / "bad id" / "r.wav").write_bytes(b"")
    refs = refs_mod.load(tmp_path, RATE)
    assert len(refs) == 0 and len(refs.skipped) == 2
    assert len(refs_mod.load(tmp_path / "missing", RATE)) == 0


def _engine_for(root) -> Engine:
    from ear import config as config_mod

    return Engine(config_mod.load(), refs_mod.load(root, RATE))


def test_an_item_with_nothing_to_compare_against_is_never_called_right(tmp_path):
    # References for only part of a section: with no neighbour, nothing tells this
    # item's sound from any other, so the ear must not say right (G-08).
    from synth import write_refs

    engine = _engine_for(write_refs(tmp_path, items=["ba"]))
    results = Counter(engine.check(variant(said, seed), (S, "ba")).verdict.result
                      for said in ITEMS for seed in range(3))
    assert results[RIGHT] == 0


def test_an_item_whose_text_repeats_in_the_section_can_still_be_right(tmp_path):
    # The same letter on two pages is two items with the same sound; each must not
    # count as the other's rival. tools/audio writes each item's text beside its clips.
    import shutil

    from synth import write_refs

    root = write_refs(tmp_path)
    shutil.copytree(root / S / "ba", root / S / "ba-again")
    for item in ITEMS:
        (root / S / item / "text.txt").write_text(f"text-of-{item}", encoding="utf-8")
    (root / S / "ba-again" / "text.txt").write_text("text-of-ba", encoding="utf-8")
    engine = _engine_for(root)
    for asked in ("ba", "ba-again"):
        results = Counter(engine.check(variant("ba", seed), (S, asked)).verdict.result for seed in range(6))
        assert results[RIGHT] >= 5, (asked, results)
    # ...and the other letters are still told apart from it.
    others = Counter(engine.check(variant(said, 0), (S, "ba-again")).verdict.result for said in ITEMS if said != "ba")
    assert others[RIGHT] == 0
