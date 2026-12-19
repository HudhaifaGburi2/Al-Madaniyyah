"""Reading order, split rules, kind rules and ids."""
from __future__ import annotations

import pytest
from conftest import MAIN, items, make_fixtures, report_items, run_import

from importer import arabic
from importer.classify import classify
from importer.config import ConfigError, load_config
from importer.geometry import Rect, reading_order


# ---- reading order ---------------------------------------------------------------------------

def test_same_row_frames_a_point_apart_read_right_to_left():
    left, right = Rect(40, 71, 120, 151), Rect(300, 70, 380, 150)
    assert reading_order([left, right]) == [1, 0]


def test_rows_top_to_bottom_each_right_to_left():
    boxes = [Rect(0, 100, 50, 150), Rect(100, 100, 150, 150), Rect(0, 0, 50, 50), Rect(100, 2, 150, 52)]
    assert reading_order(boxes) == [3, 2, 1, 0]


def test_items_follow_reading_order_on_the_fixture(main_import):
    result, _, _ = main_import
    p1 = [i["text"] for i in result.section["pages"][0]["items"]]
    assert p1 == ["ا", "ب", "ت", "بَ", "تِ", "ثُ", "سَ", "شَ", "صَ", "بَا", "بـ"]
    p2 = [i["text"] for i in result.section["pages"][1]["items"]]
    # Table row by row, right to left; then the row of frames right to left; the column frame in story order.
    assert p2 == ["كَتَبَ", "قَلَمٌ", "بَابٌ", "جَ", "دُ", "رِ", "ب", "ب", "مَ", "نَ"]


# ---- split rules -----------------------------------------------------------------------------

def test_default_frame_rule_keeps_a_frame_whole_and_reports_several_words(tmp_path):
    result, _, _ = run_import(tmp_path, config=None, images=False)
    left = {n["text"]: n for p in result.report["pages"] for n in p["not_imported"]}
    assert left["سَ شَ صَ"]["category"] == "unclassified"
    assert "several words" in left["سَ شَ صَ"]["reason"]
    assert "مَ\nنَ" in left                                    # two paragraphs, one frame
    assert "several words" in left["مَ\nنَ"]["reason"]
    assert left["بَا"]["category"] == "unclassified"           # madd: ask by default
    assert left["SYNTHETIC TEST PAGE - not book content"]["category"] == "not-arabic"


def test_token_rule_splits_on_spaces(tmp_path):
    result, _, _ = run_import(tmp_path, config=None, split="token", images=False)
    texts = [i["text"] for i in items(result.section)]
    assert ["سَ", "شَ", "صَ"] == [t for t in texts if t in ("سَ", "شَ", "صَ")]
    assert "مَ" in texts and "نَ" in texts


def test_style_rules_choose_split_per_paragraph_style(main_import):
    result, _, _ = main_import
    by_text = {i["text"]: i for i in report_items(result.report)}
    assert by_text["سَ"]["split"] == "token"
    assert by_text["مَ"]["split"] == "paragraph"
    assert by_text["ا"]["split"] == "frame"
    ignored = [n for p in result.report["pages"] for n in p["not_imported"] if n["category"] == "ignored"]
    assert len(ignored) == 2


def test_the_example_config_is_valid():
    cfg = load_config(MAIN.parents[2] / "examples" / "importer.toml")
    assert cfg.split == "frame" and cfg.madd == "ask"


def test_config_typos_are_refused(tmp_path):
    bad = tmp_path / "bad.toml"
    bad.write_text('splitt = "token"\n')
    with pytest.raises(ConfigError):
        load_config(bad)
    bad.write_text('[[style]]\nparagraph = "X"\nkind = "letters"\n')
    with pytest.raises(ConfigError):
        load_config(bad)


# ---- kinds -----------------------------------------------------------------------------------

@pytest.mark.parametrize("text,kind", [
    ("ب", "letter"), ("بـ", "letter"), ("ـبـ", "letter"), ("أ", "letter"),
    ("بَ", "syllable"), ("بٌ", "syllable"), ("بَّ", "syllable"), ("بْ", "syllable"), ("بٰ", "syllable"),
    ("كَتَبَ", "word"), ("بَابٌ", "word"), ("قلم", "word"),
])
def test_kind_rules(text, kind):
    assert classify(text).kind == kind


@pytest.mark.parametrize("text,why", [
    ("Lesson", "no Arabic letter"), ("١٢", "no Arabic letter"),
    ("ب ت", "several words"), ("بِسْمِ ١", "ayah number"), ("ب\u06dd", "ayah number"),
    ("ب!", "not Arabic letters"),
])
def test_unclassifiable_items_are_left_out_with_a_reason(text, why):
    v = classify(text)
    assert v.kind is None and why in v.rule


def test_madd_policy():
    assert classify("بَا").kind is None
    assert classify("بَا", madd="syllable").kind == "syllable"
    assert classify("بُو", madd="word").kind == "word"
    assert classify("با").kind == "word"   # no harakah before the alif: not a madd syllable


def test_forced_kinds_are_checked_against_the_text():
    assert classify("بِسْمِ ٱللَّهِ ١", forced_kind="ayah").kind == "ayah"
    assert classify("كتب", forced_kind="letter").kind is None
    assert classify("ب ت", forced_kind="word").kind is None
    assert classify("بَا", forced_kind="syllable").kind == "syllable"


# ---- ids -------------------------------------------------------------------------------------

def test_slugs_are_readable_and_bounded():
    assert arabic.slug("ب") == "ba"
    assert arabic.slug("بَ") == "ba-fatha"
    assert arabic.slug("بـ") == "ba-tatweel"
    long = arabic.slug("قُلْ هُوَ ٱللَّهُ أَحَدٌ")
    assert len(long) <= arabic.MAX_SLUG and long == arabic.slug("قُلْ هُوَ ٱللَّهُ أَحَدٌ")
    assert arabic.slug("قُلْ هُوَ ٱللَّهُ أَحَدٌ") != arabic.slug("قُلْ هُوَ ٱللَّهُ أَحَدٍ")


def test_repeats_on_a_page_get_numbered_in_reading_order(main_import):
    result, _, _ = main_import
    ids = [i["id"] for i in result.section["pages"][1]["items"]]
    assert "p2-ba" in ids and "p2-ba-2" in ids
    assert ids.index("p2-ba") < ids.index("p2-ba-2")


def test_ids_are_the_same_on_a_second_run(tmp_path, main_import):
    first, _, _ = main_import
    second, _, _ = run_import(tmp_path)
    assert [i["id"] for i in items(first.section)] == [i["id"] for i in items(second.section)]
    assert first.section == second.section


def test_ids_survive_nudged_frames_and_new_object_ids(tmp_path, main_import):
    """Re-exporting after small layout fixes must not reset the children's stars."""
    first, _, _ = main_import
    frames = make_fixtures.main_layout()
    for f in frames:
        x, y, w, h = f.rect
        f.rect = (x + 3, y - 2, w, h)
        f.id = "v" + f.id[1:]
    pkg = tmp_path / "nudged"
    pkg.mkdir()
    (pkg / make_fixtures.MARKER).write_text(make_fixtures.MARKER_TEXT)
    make_fixtures.write_idml(pkg / "nudged.idml", frames, [], [[1, 2]])
    make_fixtures.write_pdf(pkg / "nudged.pdf", frames)
    second, _, _ = run_import(tmp_path / "run", pkg)
    assert [i["id"] for i in items(second.section)] == [i["id"] for i in items(first.section)]
    assert [i["box"] for i in items(second.section)] != [i["box"] for i in items(first.section)]


def test_changed_text_changes_the_id():
    assert arabic.slug("بَ") != arabic.slug("بِ")
    assert arabic.id_key("ب\u0651\u064e") == arabic.id_key("ب\u064e\u0651")  # same text, marks in either order
