"""What gets written: validation refusals, index.json merging, carry-over, the expected file, the CLI."""
from __future__ import annotations

import copy
import json
from pathlib import Path

import pytest
from conftest import FIXTURES, MAIN, R05, TITLE, items, make_options, run_import

from importer import contentindex, validate
from importer.__main__ import main
from importer.pipeline import ImportError_, build, fraction_box, write
from importer.geometry import Rect

REPO = Path(__file__).resolve().parents[3]
EXPECTED = FIXTURES / "expected" / "section.json"


# ---- validation ------------------------------------------------------------------------------

@pytest.fixture
def good(main_import):
    return copy.deepcopy(main_import[0].section)


def test_the_import_passes_the_apps_rules(good):
    assert validate.check_section(good) == []


@pytest.mark.parametrize("break_it,message", [
    (lambda s: s.update(format=2), "format 2 is not supported"),
    (lambda s: s.update(format=True), "is not supported"),
    (lambda s: s["pages"][0]["items"][1].update(id=s["pages"][0]["items"][0]["id"]), "is used twice"),
    (lambda s: s["pages"][0]["items"][0].update(box=[0.9, 0.1, 0.2, 0.1]), "outside the page"),
    (lambda s: s["pages"][0]["items"][0].update(box=[0.1, 0.1, 0, 0.1]), "outside the page"),
    (lambda s: s["pages"][0]["items"][0].update(box=[True, 0.1, 0.1, 0.1]), "box must be"),
    (lambda s: s["pages"][0]["items"][0].update(kind="letters"), "unknown kind"),
    (lambda s: s["pages"][0]["items"][0].pop("text"), '"text" is missing'),
    (lambda s: s.update(title={}), '"ar" is missing'),
    (lambda s: s["pages"][0].update(number=True), "whole number"),
    (lambda s: s["pages"][0].update(number="1"), "whole number"),
    (lambda s: s["pages"][0].update(size=[420]), "size must be"),
    (lambda s: s["pages"][1].update(id="p1"), 'page id "p1" is used twice'),
    (lambda s: s.update(id="sample-letters"), "hand-typed sample"),
    (lambda s: s.update(sample=True), "sample: false"),
    (lambda s: s["source"].update(kind="sample"), 'source kind "indesign"'),
    (lambda s: [p.update(items=[]) for p in s["pages"]], "no items"),
    (lambda s: s["pages"][0]["items"][0].update(names={"en": 1}), "names must map"),
])
def test_validation_refusals(good, break_it, message):
    break_it(good)
    errors = validate.check_section(good)
    assert any(message in e for e in errors), errors


def test_an_invalid_section_is_not_written_but_the_report_is(tmp_path):
    opts = make_options(tmp_path)
    result = build(opts)
    result.section["pages"][0]["items"][0]["box"] = [0.95, 0, 0.2, 0.1]
    result.errors = validate.check_section(result.section)
    written = write(result, opts)
    assert written["refused"] and written["section"] is None
    assert not (opts.out / "synthetic-test.json").exists() and not (opts.out / "index.json").exists()
    assert not (opts.app_root / "assets" / "pages").exists()
    md = (tmp_path / "reports" / "synthetic-test.report.md").read_text(encoding="utf-8")
    assert "Nothing was written" in md and "outside the page" in md


def test_the_synthetic_package_is_never_written_into_an_app(tmp_path):
    app = tmp_path / "app"
    (app / "assets" / "content").mkdir(parents=True)
    (app / "pubspec.yaml").write_text("name: madaniyyah\n")
    result, written, opts = run_import(tmp_path, app=app)
    assert written["refused"] and "synthetic" in written["refused"]
    assert list((app / "assets" / "content").iterdir()) == []


def test_sample_id_and_missing_title_are_refused_early(tmp_path):
    with pytest.raises(ImportError_):
        build(make_options(tmp_path, section_id="sample-letters"))
    with pytest.raises(ImportError_):
        build(make_options(tmp_path, title_ar=" "))


def test_fraction_box_clamps_and_drops():
    box, note = fraction_box(Rect(-10, 10, 100, 110), (420, 595))
    assert box[0] == 0 and note and "cut" in note
    box, note = fraction_box(Rect(500, 10, 600, 110), (420, 595))
    assert box is None
    box, _ = fraction_box(Rect(0, 0, 420, 595), (420, 595))
    assert box == [0, 0, 1, 1]


# ---- index.json ------------------------------------------------------------------------------

def _section_file(folder: Path, name: str, order: int) -> None:
    (folder / name).write_text(json.dumps({"format": 1, "id": name[:-5], "order": order}), encoding="utf-8")


def test_index_merge_keeps_other_sections_in_book_order(tmp_path):
    content = tmp_path / "content"
    content.mkdir()
    _section_file(content, "sample-letters.json", 1)
    _section_file(content, "words.json", 3)
    (content / "index.json").write_text(json.dumps({"format": 1, "sections": ["sample-letters.json", "words.json"]}))
    data, change = contentindex.merged_index(content, "letters2.json", 2)
    assert data["sections"] == ["sample-letters.json", "letters2.json", "words.json"]
    (content / "index.json").write_text(contentindex.dumps(data))
    data2, change2 = contentindex.merged_index(content, "letters2.json", 2)
    assert data2["sections"] == data["sections"] and "already listed" in change2


def test_index_merge_with_a_missing_section_file_keeps_its_place(tmp_path):
    content = tmp_path / "content"
    content.mkdir()
    _section_file(content, "a.json", 1)
    (content / "index.json").write_text(json.dumps({"format": 1, "sections": ["a.json", "gone.json"]}))
    data, _ = contentindex.merged_index(content, "b.json", 5)
    assert data["sections"] == ["a.json", "b.json", "gone.json"]


def test_a_broken_index_is_not_overwritten(tmp_path):
    content = tmp_path / "content"
    content.mkdir()
    (content / "index.json").write_text(json.dumps({"format": 2, "sections": []}))
    with pytest.raises(contentindex.IndexError_):
        contentindex.merged_index(content, "x.json", 1)


def test_import_adds_itself_to_an_existing_index(tmp_path):
    content = tmp_path / "app" / "assets" / "content"
    content.mkdir(parents=True)
    sample = REPO / "app" / "assets" / "content" / "sample-letters.json"
    (content / "sample-letters.json").write_bytes(sample.read_bytes())
    (content / "index.json").write_text('{\n "format": 1,\n "sections": [\n  "sample-letters.json"\n ]\n}')
    run_import(tmp_path, order=2)
    raw = (content / "index.json").read_text()
    assert json.loads(raw)["sections"] == ["sample-letters.json", "synthetic-test.json"]
    assert not raw.endswith("\n")     # keeps the file's own ending
    assert (content / "sample-letters.json").read_bytes() == sample.read_bytes()


# ---- re-imports ------------------------------------------------------------------------------

def test_reimport_keeps_names_and_recordings_of_unchanged_items(tmp_path):
    result, _, opts = run_import(tmp_path)
    path = opts.out / "synthetic-test.json"
    data = json.loads(path.read_text())
    first = data["pages"][0]["items"][0]
    first["names"] = {"en": "Alif"}
    first["audio"] = {"reciter-1": "assets/audio/x/alif-1.m4a"}
    path.write_text(json.dumps(data, ensure_ascii=False))
    again, _, _ = run_import(tmp_path)
    kept = items(json.loads(path.read_text()))[0]
    assert kept["names"] == {"en": "Alif"} and kept["audio"]["reciter-1"].endswith("alif-1.m4a")
    assert list(kept) == ["id", "text", "kind", "names", "box", "audio"]
    assert again.report["carried_over"]["names_and_audio_kept"] == 1


def test_names_from_another_section(tmp_path):
    sample = REPO / "app" / "assets" / "content" / "sample-letters.json"
    result, _, _ = run_import(tmp_path, names_from=sample, images=False)
    ba = next(i for i in items(result.section) if i["text"] == "ب")
    assert ba["names"]["en"] == "Ba"


# ---- the expected file for the app's own test ------------------------------------------------

def test_output_matches_the_expected_file(main_import):
    result, _, _ = main_import
    expected = json.loads(EXPECTED.read_text(encoding="utf-8"))
    assert result.section == expected, "regenerate with tests/fixtures/make_fixtures.py --expected if the change is intended"


def test_the_expected_file_passes_the_apps_rules():
    data = json.loads(EXPECTED.read_text(encoding="utf-8"))
    assert validate.check_section(data) == []
    assert data["source"]["note"].startswith("SYNTHETIC TEST FIXTURE")


def test_no_synthetic_content_in_the_app():
    for path in (REPO / "app" / "assets" / "content").glob("*.json"):
        assert "SYNTHETIC" not in path.read_text(encoding="utf-8"), path
    assert not (REPO / "app" / "assets" / "pages" / "synthetic-test").exists()


# ---- command line ----------------------------------------------------------------------------

def test_cli_imports_and_reports(tmp_path, capsys):
    out = tmp_path / "app" / "assets" / "content"
    code = main([str(MAIN), "--section-id", "synthetic-test", "--order", "1", "--title-ar", TITLE,
                 "--out", str(out), "--report-dir", str(tmp_path / "r"), "--config", str(FIXTURES / "synthetic.toml"),
                 "--date", "2026-12-19", "--no-images"])
    assert code == 0
    assert json.loads((out / "synthetic-test.json").read_text())["id"] == "synthetic-test"
    assert "21 item(s)" in capsys.readouterr().out


def test_cli_inspect_and_errors(tmp_path, capsys):
    assert main([str(MAIN), "--inspect"]) == 0
    assert "table" in capsys.readouterr().out
    with pytest.raises(SystemExit):
        main([str(MAIN), "--section-id", "x", "--order", "1", "--out", str(tmp_path)])   # no --title-ar
    assert main([str(tmp_path / "nowhere"), "--section-id", "x", "--order", "1", "--title-ar", "ع",
                 "--out", str(tmp_path / "a" / "assets" / "content")]) == 1
    code = main([str(R05), "--section-id", "r", "--order", "1", "--title-ar", "ع", "--strict",
                 "--out", str(tmp_path / "b" / "assets" / "content"), "--report-dir", str(tmp_path / "r")])
    assert code == 3


def test_the_guard_looks_at_the_content_folder_too(tmp_path):
    app = tmp_path / "app"
    (app / "assets" / "content").mkdir(parents=True)
    (app / "pubspec.yaml").write_text("name: madaniyyah\n")
    # Content into the app, pictures into a scratch folder.
    _, written, _ = run_import(tmp_path, app=tmp_path / "scratch", out=app / "assets" / "content")
    assert written["refused"] and "synthetic" in written["refused"]
    # No pictures and no app folder at all, content somewhere inside the app.
    _, written, _ = run_import(tmp_path, app=None, out=app / "assets" / "content" / "x", images=False)
    assert written["refused"] and "synthetic" in written["refused"]
    assert list((app / "assets" / "content").iterdir()) == []


def test_reimport_over_an_earlier_file_that_cannot_be_read_is_refused(tmp_path):
    # A hand-edit typo must not make the next import silently drop every name and recording.
    _, _, opts = run_import(tmp_path)
    path = opts.out / "synthetic-test.json"
    path.write_text(path.read_text(encoding="utf-8").replace('"pages"', ',,"pages"', 1), encoding="utf-8")
    before = path.read_bytes()
    with pytest.raises(ImportError_, match="could not read the earlier synthetic-test.json"):
        run_import(tmp_path)
    assert path.read_bytes() == before
