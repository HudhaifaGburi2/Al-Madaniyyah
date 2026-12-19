"""Risk R-05: Arabic that is not real Unicode text is listed, never imported."""
from __future__ import annotations

import pytest
from conftest import R05, items, make_fixtures, run_import

from importer import arabic


@pytest.fixture(scope="module")
def r05(tmp_path_factory):
    return run_import(tmp_path_factory.mktemp("r05"), R05, config=None, section_id="r05-test")


def test_legacy_text_is_left_out_and_listed(r05):
    result, _, _ = r05
    texts = [i["text"] for i in items(result.section)]
    assert texts == ["ج"]
    left = {n["text"]: n for p in result.report["pages"] for n in p["not_imported"]}
    assert left["\ufe8f"]["category"] == "r05" and "presentation forms" in left["\ufe8f"]["reason"]
    assert left["\uf0e7\uf0e8"]["category"] == "r05" and "private-use" in left["\uf0e7\uf0e8"]["reason"]
    assert left["ÇáÈ"]["category"] == "r05" and "OldNaskh Legacy" in left["ÇáÈ"]["reason"]
    assert left["Lesson 1"]["category"] == "not-arabic"   # a Latin note in a Latin font is not R-05


def test_a_page_with_only_pictures_and_outlines_is_flagged(r05):
    result, _, _ = r05
    p2 = result.report["pages"][1]
    assert p2["items"] == []
    assert any("outlines or a picture" in f for f in p2["r05"])
    assert result.report["skipped"]["pages_left_out"] == [{"position": 2, "number": 2, "reason": "no importable items"}]
    assert result.report["summary"]["r05_page_findings"] == 1


def test_the_report_lists_r05_findings(r05):
    _, written, _ = r05
    md = next(p for p in written["report"] if p.endswith(".md"))
    text = open(md, encoding="utf-8").read()
    assert "## R-05" in text and "U+FE8F" in text and "U+F0E7" in text and "outlines or a picture" in text


def test_strict_mode_refuses_to_write(tmp_path):
    result, written, opts = run_import(tmp_path, R05, config=None, section_id="r05-test", strict=True)
    assert written["refused"] and "--strict" in written["refused"]
    assert not (opts.out / "r05-test.json").exists()


@pytest.mark.parametrize("text,font,flagged", [
    ("بَ", "KFGQPC HAFS Uthmanic Script", False),
    ("\ufe91\ufe8e", None, True),
    ("\ufdf2", None, True),                 # a ligature from Presentation Forms-A
    ("ب\ue000", None, True),
    ("Ç", "Traditional Arabic", True),
    ("Lesson", "Minion Pro", False),
    ("بa", None, True),
    ("ب\ufffd", None, True),
])
def test_legacy_findings(text, font, flagged):
    assert bool(arabic.legacy_findings(text, font)) is flagged


def test_pictures_beside_live_text_are_a_note_not_a_finding(tmp_path):
    frames, shapes = make_fixtures.r05_layout()
    frames = [f for f in frames if f.id == "u104"]                     # one good letter on page 1
    shapes = [make_fixtures.Shape("u201", 1, (40, 300, 340, 200), "image")]
    pkg = tmp_path / "pkg"
    pkg.mkdir()
    (pkg / make_fixtures.MARKER).write_text(make_fixtures.MARKER_TEXT)
    make_fixtures.write_idml(pkg / "deco.idml", frames, shapes, [[1]])
    result, _, _ = run_import(tmp_path / "run", pkg, config=None, section_id="deco")
    p1 = result.report["pages"][0]
    assert p1["r05"] == [] and any("synthetic-scan.png" in n for n in p1["notes"])
