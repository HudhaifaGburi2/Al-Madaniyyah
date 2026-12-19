"""Matching file names and mapping rows to items. Files are empty placeholders:
discovery only reads names, never audio."""

from __future__ import annotations

from pathlib import Path

import pytest

from audiomatch.discover import discover, read_mapping
from audiomatch.section import Section


def touch(folder: Path, *names: str) -> Path:
    folder.mkdir(parents=True, exist_ok=True)
    for n in names:
        (folder / n).parent.mkdir(parents=True, exist_ok=True)
        (folder / n).write_bytes(b"")
    return folder


def write_csv(path: Path, text: str) -> Path:
    path.write_text(text, encoding="utf-8")
    return path


def test_exact_item_id_matches_and_near_names_never_do(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "ha.wav", "Hha.wav", "01-ba.mp3", "ta .wav", "notes.txt")
    d = discover(sec, {"reciter-1": r1}, [])
    assert [(s.rel, s.items, s.kind) for s in d.sources] == [("ha.wav", ("ha",), "item")]
    assert sorted(u.rel for u in d.unmatched) == ["01-ba.mp3", "Hha.wav", "ta .wav"]  # txt is not audio


def test_arabic_text_or_arabic_name_matches_when_unique(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "ب.wav", "تاء.m4a")
    d = discover(sec, {"r": r1}, [])
    assert {s.rel: s.items for s in d.sources} == {"ب.wav": ("ba",), "تاء.m4a": ("ta",)}


def test_page_and_section_files_are_long_files_over_their_items(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "m2.wav")
    r2 = touch(tmp_path / "r2", "mini.flac")
    d = discover(sec, {"r1": r1, "r2": r2}, [])
    by = {(s.reciter, s.rel): s for s in d.sources}
    assert by[("r1", "m2.wav")].kind == "run"
    assert by[("r1", "m2.wav")].items == ("ha", "hha", "tta")
    assert by[("r2", "mini.flac")].items == ("alif", "ba", "ta", "ha", "hha", "tta")


def test_mapping_rows_for_items_pages_by_number_and_item_runs(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "Track 01.mp3", "Track 02.mp3", "sub/Track 03.mp3")
    m = write_csv(tmp_path / "map.csv",
                  "reciter,file,item,page,items,skip_start,skip_end,silence_db,min_gap,min_sound\n"
                  "r1,Track 01.mp3,ba,,,,,,,\n"
                  ",Track 02.mp3,,2,,1,0,-30,0.5,\n"
                  "r1,sub/Track 03.mp3,,,alif ta,,,,,0.2\n")
    rows, errors = read_mapping(m)
    assert errors == []
    d = discover(sec, {"r1": r1}, rows)
    assert d.errors == [] and d.unmatched == []
    by = {s.rel: s for s in d.sources}
    assert by["Track 01.mp3"].kind == "item" and by["Track 01.mp3"].items == ("ba",)
    assert by["Track 02.mp3"].items == ("ha", "hha", "tta")
    assert by["Track 02.mp3"].skip_start == 1
    assert dict(by["Track 02.mp3"].overrides) == {"silence_db": -30.0, "min_gap": 0.5}
    assert by["sub/Track 03.mp3"].items == ("alif", "ta")
    assert dict(by["sub/Track 03.mp3"].overrides) == {"min_sound": 0.2}


def test_mapping_mistakes_are_reported_not_guessed(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "a.wav", "b.wav", "c.wav")
    m = write_csv(tmp_path / "map.csv",
                  "reciter,file,item,page,items\n"
                  "r1,a.wav,nosuch,,\n"
                  "r1,b.wav,ba,m1,\n"
                  "r1,c.wav,,m9,\n"
                  "r1,gone.wav,ba,,\n"
                  "r7,a.wav,ba,,\n")
    rows, errors = read_mapping(m)
    d = discover(sec, {"r1": r1}, rows)
    text = "\n".join(d.errors)
    assert "no item 'nosuch'" in text
    assert "exactly one of item, page or items" in text
    assert "no page 'm9'" in text
    assert "r1 has no file 'gone.wav'" in text
    assert "unknown reciter 'r7'" in text
    assert d.sources == []


def test_unknown_mapping_columns_are_refused(tmp_path):
    m = write_csv(tmp_path / "map.csv", "file,item,colour\nx.wav,ba,red\n")
    rows, errors = read_mapping(m)
    assert rows == [] and "colour" in errors[0]


def test_two_files_for_one_item_is_a_conflict_not_a_choice(small_section, tmp_path):
    sec = Section.load(small_section)
    r1 = touch(tmp_path / "r1", "ba.wav", "m1.wav")
    d = discover(sec, {"r1": r1}, [])
    assert [(c.reciter, c.item, c.files) for c in d.conflicts] == [("r1", "ba", ("ba.wav", "m1.wav"))]


@pytest.mark.parametrize("bad", ["../x", "a b", ".hidden", "ب"])
def test_ids_that_cannot_be_file_names_are_refused(tmp_path, bad):
    import json

    from audiomatch.section import SectionError
    p = tmp_path / "s.json"
    p.write_text(json.dumps({"format": 1, "id": "s", "pages": [
        {"id": "p", "number": 1, "items": [{"id": bad, "text": "x", "kind": "letter"}]}]}), encoding="utf-8")
    with pytest.raises(SectionError):
        Section.load(p)
