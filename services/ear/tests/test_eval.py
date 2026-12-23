"""The GATE-0 harness. Exact arithmetic on hand-made rows, then whole runs on a SYNTHETIC
labels CSV and SYNTHETIC clips (see synth.py): no child's voice is used anywhere."""

from __future__ import annotations

import csv
import json
from pathlib import Path

import numpy as np
import pytest

from conftest import wav
from eval.gate0 import Limits, Row, main, summarise
from synth import ITEMS, RATE, variant

SMALL = Limits(min_clips=1, min_wrong=1)


def row(teacher: str, ear: str, child: str = "c01", item: str = "ba") -> Row:
    return Row(clip="x.wav", section="letters", item=item, child=child, teacher=teacher, ear=ear)


# -- arithmetic -------------------------------------------------------------------

def test_wrong_maps_to_close_and_abstaining_counts_against_agreement():
    rows = [row("right", "right"), row("close", "close"), row("wrong", "close"), row("couldnt_hear", "couldnt_hear"),
            row("right", "couldnt_hear"), row("wrong", "couldnt_hear")]
    s = summarise(rows, [], SMALL)
    assert s["agreeing_clips"] == 4 and s["agreement"] == pytest.approx(4 / 6)
    assert s["abstained"] == 2 and s["abstention_rate"] == pytest.approx(2 / 5)
    assert s["judged_clips"] == 3 and s["accept_reject_agreement"] == 1.0


def test_confusion_matrix_and_danger_counts():
    rows = ([row("wrong", "right")] + [row("wrong", "close")] * 9 + [row("close", "right"), row("couldnt_hear", "right")]
            + [row("right", "close"), row("right", "couldnt_hear")] + [row("right", "right")] * 6)
    s = summarise(rows, [], SMALL)
    c, d = s["confusion"], s["dangers"]
    assert c["wrong"] == {"right": 1, "close": 9, "couldnt_hear": 0}
    assert sum(sum(v.values()) for v in c.values()) == len(rows)
    assert d["wrong_called_right"] == 1 and d["wrong_called_right_rate"] == pytest.approx(0.1)
    assert (d["close_called_right"], d["couldnt_hear_called_right"]) == (1, 1)
    assert (d["right_called_close"], d["right_called_couldnt_hear"]) == (1, 1)
    assert d["right_not_accepted_rate"] == pytest.approx(2 / 8)
    assert not s["passed"] and any("wrong called right 10.0%" in r for r in s["fail_reasons"])


def test_repeated_rejection_is_per_child_and_item():
    rows = [row("right", "close", "c01", "ba"), row("right", "couldnt_hear", "c01", "ba"),  # rejected twice
            row("right", "close", "c02", "ba"), row("right", "right", "c02", "ba"),          # once only
            row("right", "close", "c03", "ta"),                                             # one attempt
            row("wrong", "close")]
    s = summarise(rows, [], SMALL)
    d = s["dangers"]
    assert d["repeat_pairs_measurable"] == 2
    assert d["right_repeatedly_rejected"] == ["c01 letters/ba"]
    assert any("rejected twice or more" in r for r in s["fail_reasons"])


def test_repeated_rejection_not_measured_is_said_not_hidden(capsys):
    from eval.gate0 import print_children
    s = summarise([row("right", "right", f"c{i}") for i in range(5)] + [row("wrong", "close")], [], SMALL)
    print_children(s)
    assert "NOT MEASURED" in capsys.readouterr().out


def test_pass_needs_agreement_enough_clips_and_enough_wrong_clips():
    good = [row("right", "right")] * 18 + [row("wrong", "close")] * 2
    assert summarise(good, [], SMALL)["passed"]
    s = summarise(good, [], Limits(min_clips=100, min_wrong=1))
    assert not s["passed"] and "only 20 clips" in s["fail_reasons"][0]
    s = summarise(good, [], Limits(min_clips=1, min_wrong=5))
    assert not s["passed"] and "only 2 clips the teacher marked wrong" in s["fail_reasons"][0]
    worse = [row("right", "right")] * 17 + [row("right", "close")] * 3 + [row("wrong", "close")] * 2
    s = summarise(worse, [], SMALL)
    assert s["agreement"] == pytest.approx(19 / 22) and not s["passed"]


def test_a_reading_the_teacher_marked_close_and_the_ear_called_right_fails_the_gate():
    # Q-12 as recommended (C-42): accepting what the teacher did not accept is G-08's case.
    good = [row("right", "right")] * 18 + [row("wrong", "close")] * 2 + [row("close", "close")] * 9
    assert summarise(good, [], SMALL)["passed"]
    s = summarise(good + [row("close", "right")], [], SMALL)
    assert s["agreement"] == pytest.approx(29 / 30)
    assert s["dangers"]["close_or_unheard_called_right_rate"] == pytest.approx(0.1)
    assert not s["passed"] and any("close or unheard called right 10.0%" in r for r in s["fail_reasons"])


def test_a_reading_the_teacher_could_not_hear_and_the_ear_called_right_counts_too():
    rows = [row("right", "right")] * 18 + [row("wrong", "close")] * 2 + [row("couldnt_hear", "couldnt_hear")] * 9
    s = summarise(rows + [row("couldnt_hear", "right")], [], SMALL)
    assert not s["passed"] and any("close or unheard called right" in r for r in s["fail_reasons"])


def test_many_well_handled_close_clips_do_not_hide_a_wrong_reading_called_right():
    rows = ([row("wrong", "right")] + [row("wrong", "close")] * 19 + [row("right", "right")] * 200
            + [row("close", "close")] * 200)
    s = summarise(rows, [], SMALL)
    assert not s["passed"] and any("wrong called right 5.0%" in r for r in s["fail_reasons"])


def test_every_limit_on_the_command_line_reaches_the_check(refs_dir, tmp_path, capsys):
    labels = make_dataset(tmp_path / "data", items=("ba", "ta"))
    out_json = tmp_path / "report.json"
    main(["children", "--labels", str(labels), "--refs", str(refs_dir), "--min-agreement", "0.5",
          "--max-wrong-called-right", "0.2", "--max-close-called-right", "0.3", "--max-repeated-rejections", "4",
          "--min-clips", "7", "--min-wrong", "3", "--json", str(out_json)])
    assert json.loads(out_json.read_text())["limits"] == {
        "min_agreement": 0.5, "max_wrong_called_right": 0.2, "max_close_called_right": 0.3,
        "max_repeated_rejections": 4, "min_clips": 7, "min_wrong": 3, "flag_child_rejections": 3}


def test_an_ear_that_always_abstains_fails():
    rows = [row("right", "couldnt_hear")] * 10 + [row("wrong", "couldnt_hear")] * 10
    s = summarise(rows, [], SMALL)
    assert s["dangers"]["wrong_called_right"] == 0 and s["agreement"] == 0 and not s["passed"]


# -- whole runs on synthetic data ---------------------------------------------------

def make_dataset(folder: Path, flip: bool = False, items: tuple[str, ...] = ITEMS) -> Path:
    """Three synthetic 'children'. Each reads every test item correctly twice and the
    next item instead once (teacher: wrong); plus a silent clip (teacher: couldnt_hear)."""
    folder.mkdir(parents=True, exist_ok=True)
    items = list(items)
    rows = []
    for c in range(3):
        child = f"c{c + 1:02d}"
        for i, item in enumerate(items):
            for k in range(2):
                name = f"{child}-{item}-{k}.wav"
                (folder / name).write_bytes(wav(variant(item, seed=100 * c + 10 * i + k)))
                rows.append([name, "letters", item, child, "right"])
            other = items[(i + 1) % len(items)]
            name = f"{child}-{item}-wrong.wav"
            (folder / name).write_bytes(wav(variant(other, seed=100 * c + 10 * i + 7)))
            rows.append([name, "letters", item, child, "right" if flip else "wrong"])
        name = f"{child}-silent.wav"
        (folder / name).write_bytes(wav(np.zeros(RATE, np.float32)))
        rows.append([name, "letters", "ba", child, "couldnt_hear"])
    labels = folder / "labels.csv"
    with labels.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["clip", "section", "item", "child", "teacher"])
        w.writerows(rows)
    return labels


def test_whole_run_prints_a_clear_result_line_with_the_numbers(refs_dir, tmp_path, capsys):
    labels = make_dataset(tmp_path / "data")
    out_json = tmp_path / "report.json"
    code = main(["children", "--labels", str(labels), "--refs", str(refs_dir), "--min-clips", "10",
                 "--min-wrong", "5", "--json", str(out_json)])
    out = capsys.readouterr().out
    s = json.loads(out_json.read_text())
    assert s["clips"] == 3 * (7 * 3 + 1) and s["children"] == 3
    assert s["dangers"]["wrong_called_right"] == 0
    assert s["dangers"]["repeat_pairs_measurable"] == 21
    assert sum(sum(v.values()) for v in s["confusion"].values()) == s["clips"]
    line = [x for x in out.splitlines() if x.startswith("GATE-0: ")]
    assert len(line) == 1
    assert line[0].startswith("GATE-0: PASS" if s["passed"] else "GATE-0: FAIL")
    assert f"agreement {100 * s['agreement']:.1f}%" in line[0] and "wrong called right 0/21" in line[0]
    assert code == (0 if s["passed"] else 1)
    assert "Per item" in out and "letters/ba" in out


def test_whole_run_can_pass(refs_dir, tmp_path, capsys):
    # The gliding synthetic items only: the steady ones (alif, jim) are what the baseline
    # cannot separate, which the previous test's FAIL shows.
    labels = make_dataset(tmp_path / "data", items=("ba", "ta", "hha", "kha"))
    out_json = tmp_path / "report.json"
    code = main(["children", "--labels", str(labels), "--refs", str(refs_dir), "--min-clips", "10",
                 "--min-wrong", "5", "--json", str(out_json)])
    out = capsys.readouterr().out
    s = json.loads(out_json.read_text())
    assert code == 0 and s["passed"] and s["fail_reasons"] == []
    assert s["clips"] == 3 * (4 * 3 + 1) and s["agreement"] >= 0.9
    assert s["dangers"]["wrong_called_right"] == 0 and s["dangers"]["right_repeatedly_rejected"] == []
    assert [x for x in out.splitlines() if x.startswith("GATE-0: ")][0].startswith("GATE-0: PASS  agreement ")


def test_teacher_disagreeing_everywhere_fails(refs_dir, tmp_path, capsys):
    labels = make_dataset(tmp_path / "data", flip=True)  # the teacher calls the other item 'right'
    code = main(["children", "--labels", str(labels), "--refs", str(refs_dir), "--min-clips", "10", "--min-wrong", "0"])
    out = capsys.readouterr().out
    assert code == 1 and "GATE-0: FAIL" in out and "because: agreement" in out


def test_children_filter_and_skipped_clips(refs_dir, tmp_path, capsys):
    labels = make_dataset(tmp_path / "data")
    with labels.open("a", newline="", encoding="utf-8") as f:
        csv.writer(f).writerows([["missing.wav", "letters", "ba", "c01", "right"],
                                 ["c01-ba-0.wav", "letters", "nosuch", "c01", "right"]])
    out_json = tmp_path / "r.json"
    code = main(["children", "--labels", str(labels), "--refs", str(refs_dir), "--children", "c01",
                 "--min-clips", "1", "--json", str(out_json)])
    s = json.loads(out_json.read_text())
    assert s["children"] == 1 and s["clips"] == 22 and len(s["skipped"]) == 2
    # A clip that could not be checked is never quietly left out of a pass.
    assert code == 1 and any("2 labelled clip(s) could not be checked" in r for r in s["fail_reasons"])
    line = [x for x in capsys.readouterr().out.splitlines() if x.startswith("GATE-0: ")][0]
    assert line.endswith("22 clips, 2 skipped")


def test_json_report_folder_is_created(refs_dir, tmp_path, capsys):
    out_json = tmp_path / "reports" / "nested" / "rec.json"
    assert main(["reciters", "--refs", str(refs_dir), "--impostors", "1", "--json", str(out_json)]) == 0
    assert json.loads(out_json.read_text())["own_clips"] == 21


def test_bad_labels_are_an_input_error(refs_dir, tmp_path, capsys):
    bad = tmp_path / "labels.csv"
    bad.write_text("clip,section,item,child,teacher\nx.wav,letters,ba,c01,maybe\n", encoding="utf-8")
    assert main(["children", "--labels", str(bad), "--refs", str(refs_dir)]) == 2
    bad.write_text("clip,item\nx.wav,ba\n", encoding="utf-8")
    assert main(["children", "--labels", str(bad), "--refs", str(refs_dir)]) == 2
    assert main(["children", "--labels", str(bad), "--refs", str(tmp_path / "none")]) == 2


def test_reciters_check(refs_dir, tmp_path, capsys):
    out_json = tmp_path / "rec.json"
    assert main(["reciters", "--refs", str(refs_dir), "--json", str(out_json)]) == 0
    s = json.loads(out_json.read_text())
    assert s["own_clips"] == 21 and s["other_checks"] == 21 * 6
    assert s["other_called_right"] == []
    assert s["own_right_rate"] >= 0.6
    out = capsys.readouterr().out
    assert "Other item called right: 0" in out and "reciter-2" in out
