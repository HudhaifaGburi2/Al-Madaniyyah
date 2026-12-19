"""Boxes: from the PDF when it matches, from the IDML otherwise, always fractions inside the page."""
from __future__ import annotations

from conftest import MAIN, copy_package, items, make_fixtures, report_items, run_import

from importer.geometry import Rect
from importer.pdfboxes import PdfChar, PdfPage, match_frame


def inside_page(box):
    l, t, w, h = box
    return l >= 0 and t >= 0 and w > 0 and h > 0 and l + w <= 1.0001 and t + h <= 1.0001


def test_every_box_is_a_fraction_inside_the_page(main_import):
    result, _, _ = main_import
    assert all(inside_page(i["box"]) for i in items(result.section))


def test_pdf_boxes_are_used_when_the_pdf_matches(main_import):
    result, _, _ = main_import
    assert {i["box_source"] for i in report_items(result.report)} == {"pdf"}


def test_pdf_and_idml_boxes_agree(main_import, tmp_path):
    """Both coordinate pipelines (IDML transforms, PDF trim box with 9 pt bleed) put each
    item in the same place: the PDF glyph box's centre lies in the IDML frame or cell box."""
    with_pdf, _, _ = main_import
    pkg = copy_package(MAIN, tmp_path / "nopdf", without_pdf=True)
    idml_only, _, _ = run_import(tmp_path / "run", pkg)
    a = {i["id"]: i for i in report_items(with_pdf.report)}
    b = {i["id"]: i for i in report_items(idml_only.report)}
    assert a.keys() == b.keys()
    for iid, it in a.items():
        l, t, w, h = it["box_points"]
        cx, cy = l + w / 2, t + h / 2
        L, T, W, H = b[iid]["box_points"]
        assert L <= cx <= L + W and T <= cy <= T + H, iid
        # A PDF box is tighter than its frame, never wider than its cell or frame by more than a few points.
        assert w <= W + 2 and l >= L - 2 and l + w <= L + W + 2, iid


def test_without_a_pdf_boxes_come_from_the_idml(tmp_path):
    pkg = copy_package(MAIN, tmp_path / "nopdf", without_pdf=True)
    result, written, _ = run_import(tmp_path / "run", pkg)
    sources = {i["text"]: i["box_source"] for i in report_items(result.report)}
    assert sources["ا"] == "idml-frame" and sources["كَتَبَ"] == "idml-cell"
    alif = next(i for i in items(result.section) if i["text"] == "ا")
    assert alif["box"] == [round(300 / 420, 4), round(70 / 595, 4), round(80 / 420, 4), round(80 / 595, 4)]
    assert all("image" not in p for p in result.section["pages"])   # no PDF, no pictures
    assert written["section"] is not None
    cell = next(i for i in report_items(result.report) if i["text"] == "كَتَبَ")
    assert any("estimated" in n for n in cell["notes"])
    # Several items sharing one frame are flagged.
    sin = next(i for i in report_items(result.report) if i["text"] == "سَ")
    assert any("share" in n for n in sin["notes"])


def test_a_frame_whose_pdf_text_differs_keeps_its_idml_box(tmp_path):
    pkg = tmp_path / "mismatch"
    make_fixtures.build_main(pkg, pdf_overrides={"u103": "ث"})
    result, _, _ = run_import(tmp_path / "run", pkg)
    by_id = {i["id"]: i for i in report_items(result.report)}
    assert by_id["p1-ba"]["box_source"] == "idml-frame"
    assert any("does not fit" in n or "missing" in n for n in by_id["p1-ba"]["notes"])
    assert by_id["p1-ta"]["box_source"] == "pdf" and by_id["p2-ba"]["box_source"] == "pdf"
    assert any("PDF boxes not used" in n for n in result.report["pages"][0]["notes"])


def _chars(spec):
    """(text, left, size) glyphs on one baseline."""
    out = []
    for text, left, width in spec:
        out.append(PdfChar(text, Rect(left, 100, left + width, 140), 24))
    return out


def _page(chars):
    return PdfPage(1, (420, 595), (0, 0, 420, 595), (420, 595), 0, "TrimBox", chars)


def test_matching_ignores_visual_order_and_presentation_forms():
    # IDML: "كتب" then "قلم" (logical order). PDF: each word as presentation forms in visual order,
    # the first word on the right.
    chars = _chars([("\ufee2", 10, 10), ("\ufee0", 20, 10), ("\ufed7", 30, 10),     # قلم, drawn left
                    ("\ufe90", 60, 10), ("\ufe98", 70, 10), ("\ufedb", 80, 10)])    # كتب, drawn right
    boxes, why = match_frame(Rect(0, 90, 120, 150), ["كَتَبَ", "قَلَمٌ"], _page(chars))
    assert why == ""
    assert boxes[0].left == 60 and boxes[1].left == 10


def test_matching_refuses_to_guess():
    chars = _chars([("\ufe8f", 10, 10)])
    boxes, why = match_frame(Rect(0, 90, 120, 150), ["ت"], _page(chars))
    assert boxes is None and "does not fit" in why
    boxes, why = match_frame(Rect(0, 90, 120, 150), ["ب", "ت"], _page(chars))
    assert boxes is None and "missing" in why
    boxes, why = match_frame(Rect(0, 90, 120, 150), ["ب"], _page(_chars([("(cid:12)", 10, 10)])))
    assert boxes is None and "no Unicode" in why
    boxes, why = match_frame(Rect(200, 90, 300, 150), ["ب"], _page(chars))
    assert boxes is None and "no PDF text" in why


def test_left_to_right_lines_are_tried_second():
    chars = _chars([("ب", 10, 10), ("ت", 60, 10)])
    boxes, why = match_frame(Rect(0, 90, 120, 150), ["ب", "ت"], _page(chars))
    assert boxes is not None and boxes[0].left == 10 and "left to right" in why


def test_page_pictures_are_the_trim_box_at_phone_size(main_import):
    from PIL import Image

    result, written, opts = main_import
    assert len(written["images"]) == 2
    for page in result.section["pages"]:
        assert page["image"] == f"assets/pages/synthetic-test/{page['id']}.webp"
        with Image.open(opts.app_root / page["image"]) as im:
            assert im.format == "WEBP"
            assert im.size == (1600, round(1600 * 595 / 420))


def _package(tmp_path, name, frames, pdf_frames=None, master_text=None):
    pkg = tmp_path / name
    pkg.mkdir()
    (pkg / make_fixtures.MARKER).write_text(make_fixtures.MARKER_TEXT)
    make_fixtures.write_idml(pkg / f"{name}.idml", frames, [], [[1, 2]], master_text=master_text)
    make_fixtures.write_pdf(pkg / f"{name}.pdf", pdf_frames or frames, master_text=master_text)
    return pkg


def test_arabic_on_the_master_page_is_not_an_r05_finding(tmp_path):
    frames = make_fixtures.main_layout()
    pkg = _package(tmp_path, "master", frames, master_text="الدرس")
    result, _, _ = run_import(tmp_path / "run", pkg)
    assert all(p["r05"] == [] for p in result.report["pages"])
    assert result.report["skipped"]["master_page_text_frames"] == 1


def test_arabic_outside_every_frame_is_an_r05_finding(tmp_path):
    frames = make_fixtures.main_layout()
    pdf_frames = make_fixtures.main_layout() + [make_fixtures.Frame("u199", 1, (40, 520, 80, 50), [make_fixtures.Para("ق")])]
    pkg = _package(tmp_path, "stray", frames, pdf_frames)
    result, _, _ = run_import(tmp_path / "run", pkg)
    assert any("outside every IDML text frame" in f for f in result.report["pages"][0]["r05"])


def test_pdf_pages_in_another_order_are_noticed(tmp_path):
    frames = make_fixtures.main_layout()
    swapped = make_fixtures.main_layout()
    for f in swapped:
        f.page = {1: 2, 2: 1}.get(f.page, f.page)
    pkg = _package(tmp_path, "swapped", frames, swapped)
    result, _, _ = run_import(tmp_path / "run", pkg)
    for p in result.report["pages"]:
        assert any("IDML's order" in n for n in p["notes"])
    assert {i["box_source"] for i in report_items(result.report)} <= {"idml-frame", "idml-cell"}


def test_strict_refuses_an_import_with_no_pdf(tmp_path):
    pkg = copy_package(MAIN, tmp_path / "pkg", without_pdf=True)
    _, written, opts = run_import(tmp_path / "run", pkg, strict=True)
    assert written["refused"] and "PDF" in written["refused"]
    assert not (opts.out / "synthetic-test.json").exists()


def test_strict_refuses_an_import_whose_pdf_has_the_wrong_page_count(tmp_path):
    from reportlab.pdfgen import canvas

    pkg = _package(tmp_path, "short", make_fixtures.main_layout())
    pdf = canvas.Canvas(str(pkg / "short.pdf"), pagesize=(400, 600), invariant=1)
    pdf.showPage()  # one page for a two-page document: the importer cannot use it
    pdf.save()
    result, written, _ = run_import(tmp_path / "run", pkg, strict=True)
    assert any("the PDF was not used" in n for n in result.report["pdf_notes"])
    assert written["refused"] and "PDF" in written["refused"]
