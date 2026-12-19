"""Smaller importer faults found by the branch review (tracker P1-21)."""
from __future__ import annotations

import json

import pytest
from conftest import MAIN, TITLE, copy_package, items, make_fixtures, run_import

from importer import validate
from importer.__main__ import main
from importer.contentindex import IndexError_
from importer.pipeline import ImportError_


def _section(names) -> dict:
    return {"format": validate.FORMAT_VERSION, "id": "x", "order": 1, "title": {"ar": "س"},
            "source": {"kind": "indesign", "note": "n"},
            "pages": [{"id": "p1", "number": 1, "items": [{"id": "p1-a", "text": "ا", "kind": "letter", "names": names}]}]}


def test_an_empty_name_is_refused_as_the_app_refuses_it():
    assert any("names" in e for e in validate.check_section(_section({"en": ""}), imported=False))
    assert not any("names" in e for e in validate.check_section(_section({"en": "Alif"}), imported=False))


def test_two_texts_with_the_same_slug_on_one_page_get_their_own_ids(tmp_path):
    from test_pdf import _package

    frames = [make_fixtures.Frame("u301", 1, (280, 100, 80, 50), [make_fixtures.Para("جأ")]),
              make_fixtures.Frame("u302", 1, (100, 100, 80, 50), [make_fixtures.Para("جاء")])]
    pkg = _package(tmp_path, "slugs", frames)
    result, written, _ = run_import(tmp_path / "run", pkg, config=None, section_id="slugs", images=False)
    ids = [i["id"] for i in items(result.section)]
    assert len(ids) == 2 and len(set(ids)) == 2, ids
    assert written["refused"] is None, written["refused"]


def test_a_damaged_idml_is_a_message_not_a_traceback(tmp_path, capsys):
    pkg = copy_package(MAIN, tmp_path / "pkg")
    for idml in pkg.glob("*.idml"):
        idml.write_bytes(b"not a zip file")
    code = main([str(pkg), "--section-id", "damaged", "--order", "1", "--title-ar", TITLE, "--out", str(tmp_path / "out"),
                 "--app-root", str(tmp_path / "app"), "--report-dir", str(tmp_path / "rep")])
    assert code == 1
    assert "import stopped" in capsys.readouterr().err


def test_a_broken_index_stops_the_import_before_anything_is_written(tmp_path):
    _, _, opts = run_import(tmp_path, images=False)
    (opts.out / "index.json").write_text(json.dumps({"format": 1, "sections": "not a list"}), encoding="utf-8")
    with pytest.raises(IndexError_):
        run_import(tmp_path, section_id="another", images=False)
    assert not (opts.out / "another.json").exists()


@pytest.mark.parametrize("bad", ["../x", "a/b", "", ".hidden", "حرف"])
def test_the_section_id_must_be_a_safe_name(tmp_path, bad):
    with pytest.raises(ImportError_, match="--section-id"):
        run_import(tmp_path, section_id=bad, images=False)
