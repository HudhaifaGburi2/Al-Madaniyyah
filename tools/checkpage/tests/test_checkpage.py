"""The check page is written for the synthetic import and shows every item."""
from __future__ import annotations

import json
import re
from html.parser import HTMLParser
from pathlib import Path

import pytest

from checkpage.__main__ import main
from checkpage.render import Inputs, write_check_page

from conftest import R05, items, run_import  # the importer's test helpers

REPO = Path(__file__).resolve().parents[3]
FONT = REPO / "app" / "assets" / "fonts" / "AmiriQuran-Regular.ttf"
LICENCE = REPO / "app" / "assets" / "fonts" / "licenses" / "OFL-amiriquran.txt"


@pytest.fixture(scope="module")
def imported(tmp_path_factory):
    tmp = tmp_path_factory.mktemp("imp")
    result, written, opts = run_import(tmp)
    return opts.out / "synthetic-test.json", tmp / "reports" / "synthetic-test.report.json", opts.app_root, result


@pytest.fixture(scope="module")
def page(imported, tmp_path_factory):
    section, report, app, _ = imported
    out = tmp_path_factory.mktemp("check")
    path = write_check_page(Inputs(section, out, app, report, FONT, LICENCE))
    return out, path.read_text(encoding="utf-8")


class _Refs(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs: list[str] = []

    def handle_starttag(self, tag, attrs):
        for k, v in attrs:
            if k in ("src", "href") and v:
                self.refs.append(v)


def test_every_item_is_on_the_page_with_its_id_kind_and_box_source(page, imported):
    out, html = page
    _, _, _, result = imported
    for it in items(result.section):
        assert f'id="{it["id"]}"' in html
        assert f'<code>{it["id"]}</code>' in html
        assert f'dir="rtl" lang="ar">{it["text"]}</div>' in html
    assert html.count('class="box"') == len(items(result.section))
    assert "PDF (exact)" in html
    assert html.count('class="signoff"') == len(result.section["pages"])


def test_the_folder_is_self_contained(page):
    out, html = page
    parser = _Refs()
    parser.feed(html)
    urls = parser.refs + re.findall(r"url\('([^']+)'\)", html)
    assert urls, "expected pictures and the font"
    for ref in urls:
        assert not ref.startswith(("/", "file:", "http")), ref
        assert (out / ref).exists(), ref
    assert (out / "fonts" / "AmiriQuran-Regular.ttf").exists()
    assert (out / "fonts" / "OFL-amiriquran.txt").exists()
    assert "@font-face" in html and "font-family:'Qaida'" in html
    assert str(REPO) not in html


def test_synthetic_input_is_labelled(page):
    _, html = page
    assert "SYNTHETIC TEST FIXTURE: not book content" in html


def test_text_is_escaped(tmp_path):
    section = {"format": 1, "id": "esc", "order": 1, "title": {"ar": "<b>ع</b>"}, "sample": False,
               "source": {"kind": "indesign", "note": "a & b"},
               "pages": [{"id": "p1", "number": 1, "items": [{"id": "p1-x", "text": "<script>", "kind": "letter"}]}]}
    path = tmp_path / "esc.json"
    path.write_text(json.dumps(section))
    html = write_check_page(Inputs(path, tmp_path / "out")).read_text()
    assert "<script>" not in html and "&lt;script&gt;" in html and "&lt;b&gt;" in html
    assert "No page picture" in html


def test_left_out_items_and_r05_are_shown(tmp_path):
    result, _, opts = run_import(tmp_path, R05, config=None, section_id="r05-test")
    out = tmp_path / "check"
    html = write_check_page(Inputs(opts.out / "r05-test.json", out, opts.app_root,
                                   tmp_path / "reports" / "r05-test.report.json", FONT, LICENCE)).read_text()
    assert "Not imported" in html and "R-05" in html and "\ufe8f" in html


def test_command_line(imported, tmp_path, capsys):
    section, report, app, _ = imported
    code = main([str(section), "--report", str(report), "--out", str(tmp_path / "cli")])
    assert code == 0 and (tmp_path / "cli" / "index.html").exists()
    # The app folder is found from the section's place (<app>/assets/content), so pictures are copied.
    assert (tmp_path / "cli" / "pages" / "p1.webp").exists()
    assert main([str(tmp_path / "missing.json")]) == 1


def test_page_numbers_and_sizes_cannot_carry_markup(tmp_path):
    # A hand-made section file: imported ones always have numbers here.
    section = {"format": 1, "id": "esc2", "order": 1, "title": {"ar": "ع"}, "sample": False,
               "source": {"kind": "indesign", "note": "n"},
               "pages": [{"id": "p1", "number": "<i>1</i>", "size": ["1;background:url(x)", 2],
                          "items": [{"id": "p1-x", "text": "ب", "kind": "letter", "box": [0.1, 0.1, 0.2, 0.2]}]}]}
    path = tmp_path / "esc2.json"
    path.write_text(json.dumps(section))
    html = write_check_page(Inputs(path, tmp_path / "out")).read_text()
    assert "<i>1</i>" not in html and "&lt;i&gt;" in html
    assert "url(x)" not in html


@pytest.mark.parametrize("image", ["/etc/hostname", "../outside.webp"])
def test_only_page_pictures_inside_the_app_are_copied(tmp_path, image):
    app = tmp_path / "app"
    app.mkdir()
    (tmp_path / "outside.webp").write_bytes(b"secret")
    section = {"format": 1, "id": "img", "order": 1, "title": {"ar": "ع"}, "sample": False,
               "source": {"kind": "indesign", "note": "n"},
               "pages": [{"id": "p1", "number": 1, "image": image, "items": [{"id": "p1-x", "text": "ب", "kind": "letter"}]}]}
    path = tmp_path / "img.json"
    path.write_text(json.dumps(section))
    out = tmp_path / "out"
    html = write_check_page(Inputs(path, out, app_root=app)).read_text()
    assert not (out / "pages").exists(), "a picture from outside the app was copied into the folder sent to the teacher"
    assert "No page picture" in html
