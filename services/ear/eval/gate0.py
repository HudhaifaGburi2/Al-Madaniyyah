"""GATE-0: does the ear agree with a qualified teacher on children's voices? (G-09, P0-19)

  python -m eval.gate0 children --labels labels.csv --refs REFS_DIR
  python -m eval.gate0 reciters --refs REFS_DIR

`children` runs every labelled clip through exactly the service's check (quality,
scorer, verdict) and compares the ear with the teacher. The labels CSV has the
columns clip, section, item, child, teacher:
  clip     path to a 16 kHz mono 16-bit PCM WAV, relative to the CSV's folder
  child    a pseudonymous code (c01, c02, ...), never a name
  teacher  right | close | wrong | couldnt_hear

The teacher has four labels and the ear three: the ear never says 'wrong'. The
answer the ear should give for each teacher label is:
  right -> right   close -> close   wrong -> close   couldnt_hear -> couldnt_hear
'Agreement' is the share of clips where the ear gave exactly that answer. A clip the
ear could not hear counts against agreement unless the teacher could not hear it
either, so a scorer cannot pass by abstaining.

`reciters` checks each reciter's clip of each item against the other reciters only:
it should be right for its own item and never right for any other item. This is the
score on the reciters' recordings that P0-17 asks to write down.
"""

from __future__ import annotations

import argparse
import csv
import json
import random
import sys
from collections import Counter, defaultdict
from dataclasses import asdict, dataclass, field
from pathlib import Path

import numpy as np

from ear import config as config_mod
from ear import refs as refs_mod
from ear.engine import Engine
from ear.verdict import CLOSE, COULDNT_HEAR, RESULTS, RIGHT
from ear.wav import WavError, parse_pcm16_mono

TEACHER_LABELS = ("right", "close", "wrong", "couldnt_hear")
EXPECTED = {"right": RIGHT, "close": CLOSE, "wrong": CLOSE, "couldnt_hear": COULDNT_HEAR}
_SPELLINGS = {"couldn't hear": "couldnt_hear", "couldnt hear": "couldnt_hear", "couldn't_hear": "couldnt_hear"}


class InputError(ValueError):
    pass


# -- children -------------------------------------------------------------------

@dataclass
class Row:
    clip: str
    section: str
    item: str
    child: str
    teacher: str
    ear: str = ""
    confidence: float = 0.0
    problems: str = ""


@dataclass
class Limits:
    min_agreement: float = 0.90
    max_wrong_called_right: float = 0.01
    max_close_called_right: float = 0.01
    """Clips the teacher marked close or could not hear, called right: accepting what
    the teacher did not accept is G-08's case (Q-12, C-42). Its own limit, so many
    well-handled close clips cannot hide a wrong reading called right."""
    max_repeated_rejections: int = 0
    min_clips: int = 500
    min_wrong: int = 20
    flag_child_rejections: int = 3


def read_labels(path: Path, children: set[str] | None) -> list[Row]:
    rows: list[Row] = []
    with path.open(newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        need = {"clip", "section", "item", "child", "teacher"}
        if not need <= set(reader.fieldnames or []):
            raise InputError(f"{path.name}: columns must include {', '.join(sorted(need))}")
        for n, r in enumerate(reader, start=2):
            label = (r["teacher"] or "").strip().lower()
            label = _SPELLINGS.get(label, label)
            if label not in TEACHER_LABELS:
                raise InputError(f"{path.name} line {n}: teacher label must be one of {', '.join(TEACHER_LABELS)}")
            child = (r["child"] or "").strip()
            if not child:
                raise InputError(f"{path.name} line {n}: child code is empty")
            if children is None or child in children:
                rows.append(Row(clip=r["clip"].strip(), section=r["section"].strip(), item=r["item"].strip(),
                                child=child, teacher=label))
    return rows


def run_children(rows: list[Row], base: Path, engine: Engine) -> tuple[list[Row], list[str]]:
    done: list[Row] = []
    skipped: list[str] = []
    rate = engine.config.clip.sample_rate
    for r in rows:
        key = (r.section, r.item)
        if not engine.knows(key):
            skipped.append(f"{r.clip}: no reference clips for {r.section}/{r.item}")
            continue
        path = Path(r.clip) if Path(r.clip).is_absolute() else base / r.clip
        try:
            samples = parse_pcm16_mono(path.read_bytes(), rate)
        except (OSError, WavError) as e:
            skipped.append(f"{r.clip}: {getattr(e, 'strerror', None) or e}")
            continue
        out = engine.check(samples, key)
        r.ear, r.confidence, r.problems = out.verdict.result, out.verdict.confidence, " ".join(out.quality.problems)
        done.append(r)
    return done, skipped


def _rate(num: int, den: int) -> float | None:
    return num / den if den else None


def summarise(rows: list[Row], skipped: list[str], limits: Limits) -> dict:
    n = len(rows)
    by_teacher = Counter(r.teacher for r in rows)
    confusion = {t: {e: 0 for e in RESULTS} for t in TEACHER_LABELS}
    for r in rows:
        confusion[r.teacher][r.ear] += 1
    agree = sum(r.ear == EXPECTED[r.teacher] for r in rows)
    heard = [r for r in rows if r.teacher != "couldnt_hear"]
    judged = [r for r in heard if r.ear != COULDNT_HEAR]
    accept_agree = sum((r.ear == RIGHT) == (r.teacher == "right") for r in judged)
    abstained = len(heard) - len(judged)

    wrong_right = confusion["wrong"][RIGHT]
    right_rows = [r for r in rows if r.teacher == "right"]
    not_accepted = [r for r in right_rows if r.ear != RIGHT]

    pairs: dict[tuple[str, str, str], list[Row]] = defaultdict(list)
    for r in right_rows:
        pairs[(r.child, r.section, r.item)].append(r)
    measurable = {k: v for k, v in pairs.items() if len(v) >= 2}
    repeated = sorted(f"{c} {s}/{i}" for (c, s, i), v in measurable.items() if sum(x.ear != RIGHT for x in v) >= 2)

    per_child = Counter(r.child for r in not_accepted)
    flagged = {c: k for c, k in sorted(per_child.items()) if k >= limits.flag_child_rejections}

    items: dict[str, dict] = {}
    for key in sorted({f"{r.section}/{r.item}" for r in rows}):
        its = [r for r in rows if f"{r.section}/{r.item}" == key]
        rr = [r for r in its if r.teacher == "right"]
        items[key] = {
            "clips": len(its),
            "agreement": _rate(sum(r.ear == EXPECTED[r.teacher] for r in its), len(its)),
            "wrong_called_right": sum(r.teacher == "wrong" and r.ear == RIGHT for r in its),
            "right_not_accepted": sum(r.ear != RIGHT for r in rr),
            "right_clips": len(rr),
        }

    agreement = _rate(agree, n)
    wcr_rate = _rate(wrong_right, by_teacher["wrong"])
    unsure_right = confusion["close"][RIGHT] + confusion["couldnt_hear"][RIGHT]
    ccr_rate = _rate(unsure_right, by_teacher["close"] + by_teacher["couldnt_hear"])
    reasons: list[str] = []
    if n < limits.min_clips:
        reasons.append(f"only {n} clips (need {limits.min_clips})")
    if agreement is None or agreement < limits.min_agreement:
        reasons.append(f"agreement {_pct(agreement)} < {_pct(limits.min_agreement)}")
    if by_teacher["wrong"] < limits.min_wrong:
        reasons.append(f"only {by_teacher['wrong']} clips the teacher marked wrong (need {limits.min_wrong} "
                       "to measure wrong-called-right)")
    elif wcr_rate is not None and wcr_rate > limits.max_wrong_called_right:
        reasons.append(f"wrong called right {_pct(wcr_rate)} > {_pct(limits.max_wrong_called_right)}")
    if ccr_rate is not None and ccr_rate > limits.max_close_called_right:
        reasons.append(f"close or unheard called right {_pct(ccr_rate)} > {_pct(limits.max_close_called_right)}")
    if measurable and len(repeated) > limits.max_repeated_rejections:
        reasons.append(f"{len(repeated)} child-item pair(s) with a correct reading rejected twice or more "
                       f"(limit {limits.max_repeated_rejections})")
    if skipped:
        reasons.append(f"{len(skipped)} labelled clip(s) could not be checked: fix them, or take their rows "
                       "out of the labels file on purpose")

    return {
        "clips": n, "children": len({r.child for r in rows}), "items": len(items), "skipped": skipped,
        "teacher_labels": dict(by_teacher),
        "agreement": agreement, "agreeing_clips": agree,
        "accept_reject_agreement": _rate(accept_agree, len(judged)), "judged_clips": len(judged),
        "abstained": abstained, "abstention_rate": _rate(abstained, len(heard)),
        "confusion": confusion,
        "dangers": {
            "wrong_called_right": wrong_right, "wrong_called_right_rate": wcr_rate,
            "close_called_right": confusion["close"][RIGHT],
            "couldnt_hear_called_right": confusion["couldnt_hear"][RIGHT],
            "close_or_unheard_called_right_rate": ccr_rate,
            "right_called_close": confusion["right"][CLOSE],
            "right_called_couldnt_hear": confusion["right"][COULDNT_HEAR],
            "right_not_accepted_rate": _rate(len(not_accepted), len(right_rows)),
            "repeat_pairs_measurable": len(measurable),
            "right_repeatedly_rejected": repeated,
            "children_often_rejected": flagged,
        },
        "items_detail": items,
        "limits": asdict(limits),
        "passed": not reasons,
        "fail_reasons": reasons,
    }


def _pct(x: float | None) -> str:
    return "n/a" if x is None else f"{100 * x:.1f}%"


def print_children(s: dict, out=print) -> None:  # type: ignore[no-untyped-def]
    d = s["dangers"]
    out(f"GATE-0 evaluation: {s['clips']} clips, {s['children']} children, {s['items']} items")
    if s["skipped"]:
        out(f"Skipped {len(s['skipped'])} clip(s) (not counted):")
        for line in s["skipped"]:
            out(f"  {line}")
    out("Teacher label -> the ear's expected answer: right->right, close->close, wrong->close, "
        "couldnt_hear->couldnt_hear (the ear never says 'wrong').")
    out("")
    out(f"Agreement:               {s['agreeing_clips']}/{s['clips']} = {_pct(s['agreement'])}")
    out(f"Right vs not right:      {_pct(s['accept_reject_agreement'])} of the {s['judged_clips']} clips both judged")
    out(f"Ear could not hear:      {s['abstained']} clips the teacher could hear ({_pct(s['abstention_rate'])})")
    out("")
    out("Confusion (rows: teacher, columns: ear)")
    out(f"  {'':14s}{'right':>8s}{'close':>8s}{'couldnt_hear':>14s}")
    for t in TEACHER_LABELS:
        row = s["confusion"][t]
        out(f"  {t:14s}{row[RIGHT]:>8d}{row[CLOSE]:>8d}{row[COULDNT_HEAR]:>14d}")
    out("")
    out("F-1 dangers")
    wrong_n = s["teacher_labels"].get("wrong", 0)
    out(f"  wrong called right:        {d['wrong_called_right']} of {wrong_n} wrong clips "
        f"({_pct(d['wrong_called_right_rate'])}); limit {_pct(s['limits']['max_wrong_called_right'])}")
    unsure_n = s["teacher_labels"].get("close", 0) + s["teacher_labels"].get("couldnt_hear", 0)
    out(f"  close called right:        {d['close_called_right']}")
    out(f"  couldnt_hear called right: {d['couldnt_hear_called_right']}  (together "
        f"{_pct(d['close_or_unheard_called_right_rate'])} of {unsure_n} close or unheard clips; "
        f"limit {_pct(s['limits']['max_close_called_right'])})")
    out(f"  right not accepted:        {d['right_called_close']} called close, {d['right_called_couldnt_hear']} "
        f"couldn't hear ({_pct(d['right_not_accepted_rate'])} of right clips)")
    if d["repeat_pairs_measurable"]:
        out(f"  right repeatedly rejected: {len(d['right_repeatedly_rejected'])} of {d['repeat_pairs_measurable']} "
            "child-item pairs with 2+ correct readings")
        for p in d["right_repeatedly_rejected"]:
            out(f"    {p}")
    else:
        out("  right repeatedly rejected: NOT MEASURED - no child has two correct readings of one item. "
            "Record each item twice per child.")
    if d["children_often_rejected"]:
        out(f"  children with {s['limits']['flag_child_rejections']}+ correct readings not accepted: "
            + ", ".join(f"{c} ({k})" for c, k in d["children_often_rejected"].items()))
    out("")
    out("Per item")
    out(f"  {'item':24s}{'clips':>6s}{'agree':>8s}{'wrong->right':>14s}{'right not accepted':>20s}")
    for key, it in s["items_detail"].items():
        out(f"  {key:24s}{it['clips']:>6d}{_pct(it['agreement']):>8s}{it['wrong_called_right']:>14d}"
            f"{it['right_not_accepted']:>13d} of {it['right_clips']}")
    out("")
    lim = s["limits"]
    summary = (f"agreement {_pct(s['agreement'])} (need {_pct(lim['min_agreement'])}); "
               f"wrong called right {d['wrong_called_right']}/{wrong_n} = {_pct(d['wrong_called_right_rate'])} "
               f"(max {_pct(lim['max_wrong_called_right'])}); "
               f"close or unheard called right {_pct(d['close_or_unheard_called_right_rate'])} "
               f"(max {_pct(lim['max_close_called_right'])}); "
               + (f"right repeatedly rejected {len(d['right_repeatedly_rejected'])} (max {lim['max_repeated_rejections']}); "
                  if d["repeat_pairs_measurable"] else "right repeatedly rejected NOT MEASURED; ")
               + f"{s['clips']} clips" + (f", {len(s['skipped'])} skipped" if s["skipped"] else ""))
    if s["passed"]:
        out(f"GATE-0: PASS  {summary}")
    else:
        out(f"GATE-0: FAIL  {summary}")
        out("  because: " + "; ".join(s["fail_reasons"]))


# -- reciters -------------------------------------------------------------------

def run_reciters(refs: refs_mod.References, engine: Engine, impostors: int | None, seed: int = 0) -> dict:
    rate = engine.config.clip.sample_rate
    pad = np.zeros(int(0.3 * rate), dtype=np.float32)
    rng = random.Random(seed)
    own: list[dict] = []
    other: list[dict] = []
    single: list[str] = []
    for key in refs.keys():
        clips = refs.clips[key]
        if len({c.reciter for c in clips}) < 2:
            single.append(f"{key[0]}/{key[1]}")
            continue
        others = [k for k in refs.section_items(key[0]) if k != key]
        if impostors is not None and len(others) > impostors:
            others = rng.sample(others, impostors)
        for c in clips:
            x = np.concatenate([pad, c.samples, pad])
            o = engine.check(x, key, exclude_reciter=c.reciter)
            own.append({"item": f"{key[0]}/{key[1]}", "reciter": c.reciter, "ear": o.verdict.result,
                        "d_item": (o.scored.detail.get("d_item") if o.scored else None)})
            for k in others:
                if not any(r.reciter != c.reciter for r in refs.clips[k]):
                    continue
                o = engine.check(x, k, exclude_reciter=c.reciter)
                other.append({"said": f"{key[0]}/{key[1]}", "asked": f"{k[0]}/{k[1]}", "reciter": c.reciter,
                              "ear": o.verdict.result,
                              "d_item": (o.scored.detail.get("d_item") if o.scored else None)})

    def dist(rows: list[dict]) -> list[float] | None:
        vals = [r["d_item"] for r in rows if isinstance(r["d_item"], float) and np.isfinite(r["d_item"])]
        return [round(float(v), 2) for v in np.percentile(vals, [10, 50, 90])] if vals else None

    per_reciter = {}
    for rec in sorted({r["reciter"] for r in own}):
        mine = [r for r in own if r["reciter"] == rec]
        per_reciter[rec] = dict(Counter(r["ear"] for r in mine)) | {"clips": len(mine)}
    return {
        "own_item": dict(Counter(r["ear"] for r in own)), "own_clips": len(own),
        "own_right_rate": _rate(sum(r["ear"] == RIGHT for r in own), len(own)),
        "per_reciter": per_reciter,
        "other_item": dict(Counter(r["ear"] for r in other)), "other_checks": len(other),
        "other_called_right": sorted(f"{r['reciter']} said {r['said']}, asked {r['asked']}"
                                     for r in other if r["ear"] == RIGHT),
        "own_distance_p10_p50_p90": dist(own), "other_distance_p10_p50_p90": dist(other),
        "single_reciter_items": single,
    }


def print_reciters(s: dict, out=print) -> None:  # type: ignore[no-untyped-def]
    out(f"Reciters check: each reciter's clip against the other reciters only ({s['own_clips']} clips)")
    if s["single_reciter_items"]:
        out(f"  Not checkable (one reciter only): {', '.join(s['single_reciter_items'])}")
    out(f"  Own item:   right {_pct(s['own_right_rate'])}  {s['own_item']}")
    for rec, c in s["per_reciter"].items():
        out(f"    {rec}: {c}")
    out(f"  Other item ({s['other_checks']} checks): {s['other_item']}")
    out(f"  Other item called right: {len(s['other_called_right'])}")
    for line in s["other_called_right"][:50]:
        out(f"    {line}")
    out(f"  DTW distance to the asked item, p10/p50/p90: own {s['own_distance_p10_p50_p90']}, "
        f"other {s['other_distance_p10_p50_p90']}")
    out("  (For mfcc_dtw: good_distance belongs near the own-item median, bad_distance near the other-item "
        "p10. Children's voices will sit further out than another adult reciter: set the final values on "
        "children's clips, on a different half of the children from the one GATE-0 is reported on.)")


# -- command line -----------------------------------------------------------------

def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="python -m eval.gate0", description=__doc__.split("\n\n")[0])
    sub = p.add_subparsers(dest="mode", required=True)
    c = sub.add_parser("children", help="compare the ear with the teacher on labelled children's clips")
    c.add_argument("--labels", type=Path, required=True)
    c.add_argument("--children", help="only these child codes, comma-separated (for a tuning/test split)")
    lim = Limits()
    c.add_argument("--min-agreement", type=float, default=lim.min_agreement)
    c.add_argument("--max-wrong-called-right", type=float, default=lim.max_wrong_called_right,
                   help="highest share of teacher-wrong clips the ear may call right")
    c.add_argument("--max-close-called-right", type=float, default=lim.max_close_called_right,
                   help="share of clips the teacher marked close or could not hear that may be called right")
    c.add_argument("--max-repeated-rejections", type=int, default=lim.max_repeated_rejections)
    c.add_argument("--min-clips", type=int, default=lim.min_clips)
    c.add_argument("--min-wrong", type=int, default=lim.min_wrong,
                   help="fewest teacher-wrong clips needed to measure wrong-called-right")
    r = sub.add_parser("reciters", help="check each reciter against the others")
    r.add_argument("--impostors", type=int, help="other items per clip (default: every item of the section)")
    for sp in (c, r):
        sp.add_argument("--refs", type=Path, required=True, help="reference clips from tools/audio --ear-refs")
        sp.add_argument("--config", type=Path, help="ear config TOML (default: the service's)")
        sp.add_argument("--json", type=Path, help="also write the numbers here")
    args = p.parse_args(argv)

    try:
        if args.json:  # before the run, so a bad path fails at once, not after it
            args.json.parent.mkdir(parents=True, exist_ok=True)
        config = config_mod.load(args.config)
        refs = refs_mod.load(args.refs, config.clip.sample_rate)
        if len(refs) == 0:
            raise InputError(f"no reference clips under {args.refs}")
        engine = Engine(config, refs)
        if args.mode == "children":
            only = {x.strip() for x in args.children.split(",")} if args.children else None
            rows = read_labels(args.labels, only)
            done, skipped = run_children(rows, args.labels.parent, engine)
            limits = Limits(min_agreement=args.min_agreement, max_wrong_called_right=args.max_wrong_called_right,
                            max_close_called_right=args.max_close_called_right,
                            max_repeated_rejections=args.max_repeated_rejections, min_clips=args.min_clips,
                            min_wrong=args.min_wrong)
            summary = summarise(done, skipped, limits)
            print_children(summary)
            code = 0 if summary["passed"] else 1
        else:
            summary = run_reciters(refs, engine, args.impostors)
            print_reciters(summary)
            code = 0
    except (InputError, OSError, ValueError) as e:
        print(f"error: {e}", file=sys.stderr)
        return 2
    if args.json:
        try:
            args.json.write_text(json.dumps(summary, indent=1), encoding="utf-8")
        except OSError as e:
            print(f"error: could not write {args.json}: {e.strerror}", file=sys.stderr)
            return 2
    return code


if __name__ == "__main__":
    sys.exit(main())
