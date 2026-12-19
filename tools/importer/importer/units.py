"""Split the text placed on a page into candidate items ("units"), in reading order.

Split rules (config `split`, or per style):
- frame:     one item per text frame, and one per table cell (the default).
- paragraph: one item per paragraph of a frame or cell.
- token:     one item per run of text between spaces, tabs or line breaks.
A table's cells are always separate; inside a cell the same rules apply.
"""
from __future__ import annotations

from dataclasses import dataclass, field

from . import arabic
from .config import Config, StyleRule
from .geometry import Rect, reading_order
from .idml import IdmlDocument, Page, PageItem, Paragraph, Run, Table


@dataclass
class Unit:
    text: str
    page: Page
    container: str                 # frame id: the region searched in the PDF
    container_rect: Rect           # page points
    est_rect: Rect                 # the IDML's best box for this unit, page points
    box_source: str                # "idml-frame" or "idml-cell"
    split: str
    para_style: str | None
    char_style: str | None
    font: str | None
    rule: StyleRule | None
    cell: str | None = None
    shared_box: bool = False
    notes: list[str] = field(default_factory=list)
    estimate_notes: list[str] = field(default_factory=list)   # only true while the box is the IDML's
    kind: str | None = None        # set once classified
    kind_rule: str = ""


def frame_inner(frame: PageItem) -> Rect:
    r = frame.page_rect
    assert r is not None
    if not frame.transform.is_axis_aligned:
        return r
    t, l, b, rr = frame.insets
    sx = abs(frame.transform.a) or 1.0
    sy = abs(frame.transform.d) or 1.0
    inner = Rect(r.left + l * sx, r.top + t * sy, r.right - rr * sx, r.bottom - b * sy)
    return inner if inner.width > 0 and inner.height > 0 else r


def cell_rects(table: Table, inner: Rect) -> dict[tuple[int, int], Rect]:
    """Estimated cell boxes: the table placed at the top of the frame, from the right for a
    right-to-left table, from the left otherwise. Only widths and heights are in the IDML."""
    rtl = table.direction == "RightToLeftDirection"
    out = {}
    for c in table.cells:
        x0 = sum(table.col_widths[: c.col])
        w = sum(table.col_widths[c.col: c.col + c.col_span])
        y0 = sum(table.row_heights[: c.row])
        h = sum(table.row_heights[c.row: c.row + c.row_span])
        if rtl:
            right = inner.right - x0
            rect = Rect(right - w, inner.top + y0, right, inner.top + y0 + h)
        else:
            rect = Rect(inner.left + x0, inner.top + y0, inner.left + x0 + w, inner.top + y0 + h)
        out[(c.col, c.row)] = rect
    return out


def _first_run(p: Paragraph) -> Run | None:
    for r in p.runs:
        if r.text.strip():
            return r
    return p.runs[0] if p.runs else None


def _rule(doc: IdmlDocument, cfg: Config, run: Run | None) -> StyleRule | None:
    if run is None:
        return None
    return cfg.rule_for(doc.style_names(run.para_style), doc.style_names(run.char_style))


def _segments(paragraphs: list[Paragraph], mode: str) -> list[tuple[str, Run | None, list[Run]]]:
    """Text pieces for one split mode, each with the run it starts in and all its runs."""
    if mode == "frame":
        text = "\n".join(p.text for p in paragraphs)
        first = next((r for p in paragraphs for r in p.runs if r.text.strip()), None)
        return [(text, first, [r for p in paragraphs for r in p.runs])]
    if mode == "paragraph":
        return [(p.text, _first_run(p), list(p.runs)) for p in paragraphs]
    out: list[tuple[str, Run | None, list[Run]]] = []
    for p in paragraphs:
        # Map every character to its run, then cut at whitespace.
        chars: list[tuple[str, Run]] = [(ch, r) for r in p.runs for ch in r.text]
        token, runs = "", []
        for ch, r in chars + [(" ", None)]:  # type: ignore[list-item]
            if ch.isspace():
                if token:
                    out.append((token, runs[0], runs))
                token, runs = "", []
            else:
                token += ch
                if r not in runs:
                    runs.append(r)
    return out


def _units_from_blocks(doc: IdmlDocument, cfg: Config, page: Page, frame: PageItem, container_rect: Rect,
                       blocks: list, est: Rect, source: str, cell: str | None, notes: list[str],
                       est_notes: list[str] | None = None) -> list[Unit]:
    """Units of a list of paragraphs (tables are handled by the caller)."""
    paragraphs = [b for b in blocks if isinstance(b, Paragraph)]
    groups: list[tuple[str, list[Paragraph]]] = []
    for p in paragraphs:
        rule = _rule(doc, cfg, _first_run(p))
        mode = (rule.split if rule and rule.split else cfg.split)
        if groups and groups[-1][0] == mode == "frame":
            groups[-1][1].append(p)
        else:
            groups.append((mode, [p]))
    units = []
    for mode, ps in groups:
        for text, run, runs in _segments(ps, mode):
            text = arabic.trim(text)
            if not text:
                continue
            moved = sorted({r.diacritics for r in runs if r.diacritics})
            unit_notes = list(notes) + [f"harakat placed by InDesign settings ({'; '.join(moved)}); the app places "
                                        "them from the font: compare on the check page (R-06)"] * bool(moved)
            units.append(Unit(
                text=text, page=page, container=frame.self_id, container_rect=container_rect, est_rect=est,
                box_source=source, split=mode,
                para_style=doc.style_label(run.para_style) if run else None,
                char_style=doc.style_label(run.char_style) if run else None,
                font=run.font if run else None, rule=_rule(doc, cfg, run), cell=cell, notes=unit_notes,
                estimate_notes=list(est_notes or [])))
    if len(units) > 1:
        for u in units:
            u.shared_box = True
    return units


def units_for_frame(doc: IdmlDocument, cfg: Config, frame: PageItem, story_id: str,
                    container_rect: Rect, notes: list[str]) -> list[Unit]:
    """All units of one text frame (or of a story threaded over frames on one page), in reading order."""
    page = frame.page
    assert page is not None
    story = doc.stories.get(story_id)
    if story is None:
        return []
    inner = frame_inner(frame)
    units: list[Unit] = []
    pending: list = []

    def flush() -> None:
        if pending:
            units.extend(_units_from_blocks(doc, cfg, page, frame, container_rect, list(pending), container_rect,
                                            "idml-frame", None, notes))
            pending.clear()

    for block in story.blocks:
        if isinstance(block, Table):
            flush()
            rects = cell_rects(block, inner)
            cells = [c for c in block.cells]
            order = reading_order([rects[(c.col, c.row)] for c in cells])
            cell_notes = ["cell box estimated from the table's column widths and row heights"]
            if block.text_before:
                cell_notes.append("text above the table: the estimate may sit too high")
            for i in order:
                c = cells[i]
                est = rects[(c.col, c.row)]
                if est.bottom > container_rect.bottom + 0.5:
                    cell_notes_c = cell_notes + ["estimated cell runs past the frame's bottom"]
                else:
                    cell_notes_c = cell_notes
                if any(isinstance(b, Table) for b in c.blocks):
                    cell_notes_c = cell_notes_c + ["a table inside this cell was left out"]
                units.extend(_units_from_blocks(doc, cfg, page, frame, container_rect, c.blocks, est, "idml-cell",
                                                f"{c.col}:{c.row}", notes, cell_notes_c))
        else:
            pending.append(block)
    flush()
    return units
