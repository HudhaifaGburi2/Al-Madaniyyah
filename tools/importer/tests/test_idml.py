"""Reading the IDML: pages, geometry, frames, stories, tables, what is skipped."""
from __future__ import annotations

import xml.etree.ElementTree as ET

import pytest
from conftest import MAIN, R05

from importer.geometry import Matrix, Rect
from importer.idml import Paragraph, Table, _read_story, read_idml


@pytest.fixture(scope="module")
def doc():
    return read_idml(MAIN / "SYNTHETIC-qaida-test.idml")


def page_rect(doc, self_id):
    item = next(i for i in doc.items if i.self_id == self_id)
    return item.page, item.page_rect


def close(r: Rect, expected, tol=0.01):
    return all(abs(a - b) <= tol for a, b in zip((r.left, r.top, r.width, r.height), expected))


def test_pages_in_book_order_with_names_and_sizes(doc):
    assert [(p.position, p.name) for p in doc.pages] == [(1, "1"), (2, "2")]
    assert all(p.size == (420.0, 595.0) for p in doc.pages)
    assert doc.page_binding == "RightToLeft"


def test_frames_land_on_their_page_in_page_points(doc):
    page, r = page_rect(doc, "u102")
    assert page.position == 1 and close(r, (300, 70, 80, 80))
    # Page 2 sits left of the spine (negative spread x); its frames still measure from its own corner.
    page, r = page_rect(doc, "u124")
    assert page.position == 2 and close(r, (300, 260, 80, 80))


def test_group_transform_is_composed(doc):
    # u106 sits in a Group scaled by 0.5; the frame inside is drawn at twice the size.
    page, r = page_rect(doc, "u106")
    assert page.position == 1 and close(r, (170, 190, 80, 80))
    item = next(i for i in doc.items if i.self_id == "u106")
    assert item.in_group


def test_pasteboard_hidden_and_layer_hidden_items_are_known(doc):
    off = next(i for i in doc.items if i.self_id == "u113")
    assert off.page is None
    hidden = next(i for i in doc.items if i.self_id == "u111")
    assert not hidden.visible
    on_hidden_layer = next(i for i in doc.items if i.self_id == "u112")
    assert doc.layer_hidden(on_hidden_layer)
    assert [i.self_id for i in doc.master_items] == ["um10"]


def test_story_paragraphs_styles_and_fonts(doc):
    story = doc.stories["su122"]
    paras = [b for b in story.blocks if isinstance(b, Paragraph)]
    assert [p.text for p in paras] == ["مَ", "نَ"]
    assert doc.style_label(paras[0].runs[0].para_style) == "Qaida Column"
    assert paras[0].runs[0].font == "Noto Naskh Arabic"   # from the paragraph style
    note = doc.stories["su101"].blocks[0]
    assert note.runs[0].font == "Noto Sans"               # set on the run itself


def test_table_cells_are_column_row_and_right_to_left(doc):
    table = next(b for b in doc.stories["su121"].blocks if isinstance(b, Table))
    assert table.direction == "RightToLeftDirection"
    assert table.col_widths == [110, 110, 110] and table.row_heights == [70, 70]
    texts = {(c.col, c.row): c.blocks[0].text for c in table.cells}
    assert texts[(0, 0)] == "كَتَبَ" and texts[(2, 1)] == "رِ"
    assert not table.text_before


def test_page_number_marker_and_deleted_text_are_not_content():
    xml = """<Story Self="s1"><ParagraphStyleRange AppliedParagraphStyle="ParagraphStyle/A">
      <CharacterStyleRange><Content>ب<?ACE 18?>ت</Content>
      <Change ChangeType="DeletedText"><Content>X</Content></Change>
      <Change ChangeType="InsertedText"><Content>ث</Content></Change><Br/>
      <Footnote><ParagraphStyleRange><CharacterStyleRange><Content>note</Content></CharacterStyleRange></ParagraphStyleRange></Footnote>
      <Content>ج</Content></CharacterStyleRange></ParagraphStyleRange></Story>"""
    doc = read_idml(MAIN / "SYNTHETIC-qaida-test.idml")
    story = _read_story(ET.fromstring(xml), doc)
    assert [b.text for b in story.blocks] == ["بتث", "ج"]
    assert any("deleted" in s for s in story.skipped) and any("Footnote" in s for s in story.skipped)


def test_pictures_and_shapes_are_recorded():
    doc = read_idml(R05 / "SYNTHETIC-r05-test.idml")
    p2 = [i for i in doc.items if i.page is doc.pages[1]]
    assert any(i.graphics == ["Image synthetic-scan.png"] for i in p2)
    assert any(i.kind == "Polygon" and i.anchors == 40 for i in p2)


def test_matrix_compose_and_invert():
    inner = Matrix(1, 0, 0, 1, 10, 6)
    group = Matrix(0.5, 0, 0, 0.5, 100, 50)
    m = inner.then(group)
    assert m.apply(0, 0) == (105, 53)
    assert m.inverse().apply(*m.apply(7, 9)) == pytest.approx((7, 9))
    rot = Matrix(0, 1, -1, 0, 0, 0)   # 90 degrees
    assert Rect(0, 0, 10, 20).transformed(rot) == Rect(-20, 0, 0, 10)


def test_based_on_written_without_its_prefix_still_resolves():
    """Real InDesign files write <BasedOn type="string">$ID/[No paragraph style]</BasedOn>."""
    from importer.idml import IdmlDocument, _read_styles

    xml = """<Styles><RootParagraphStyleGroup>
      <ParagraphStyle Self="ParagraphStyle/$ID/[No paragraph style]" Name="$ID/[No paragraph style]">
        <Properties><AppliedFont type="string">Minion Pro</AppliedFont></Properties></ParagraphStyle>
      <ParagraphStyle Self="ParagraphStyle/$ID/NormalParagraphStyle" Name="$ID/NormalParagraphStyle" YOffsetDiacritic="-2">
        <Properties><BasedOn type="string">$ID/[No paragraph style]</BasedOn></Properties></ParagraphStyle>
    </RootParagraphStyleGroup></Styles>"""
    doc = IdmlDocument(MAIN, [], [], [], {}, _read_styles(ET.fromstring(xml)), {}, None)
    assert doc.style_font("ParagraphStyle/$ID/NormalParagraphStyle") == "Minion Pro"
    assert doc.style_attr("ParagraphStyle/$ID/NormalParagraphStyle", "YOffsetDiacritic") == "-2"


def test_moved_harakat_are_noted_for_r06(tmp_path):
    from conftest import make_fixtures, report_items, run_import

    frames = [make_fixtures.Frame("u102", 1, (300, 70, 80, 80), [make_fixtures.Para("بَ", csr_attrs='YOffsetDiacritic="-3"')]),
              make_fixtures.Frame("u103", 1, (170, 70, 80, 80), [make_fixtures.Para("تَ")])]
    pkg = tmp_path / "pkg"
    pkg.mkdir()
    (pkg / make_fixtures.MARKER).write_text(make_fixtures.MARKER_TEXT)
    make_fixtures.write_idml(pkg / "r06.idml", frames, [], [[1]])
    result, _, _ = run_import(tmp_path / "run", pkg, config=None, section_id="r06")
    notes = {i["text"]: i["notes"] for i in report_items(result.report)}
    assert any("YOffsetDiacritic=-3" in n and "R-06" in n for n in notes["بَ"])
    assert not any("R-06" in n for n in notes["تَ"])
