"""Exact item boxes from the PDF that InDesign exported with the package.

The IDML says which frame an item is in; the PDF says where its glyphs were drawn.
For each frame, the glyphs drawn inside it are grouped into clusters (glyphs that touch
or nearly touch on one line), the clusters are put in reading order, and they are
handed out to the frame's items in order. An item takes clusters until their letters
(compared as a multiset of base letters, so visual order, presentation forms and
dropped harakat do not matter) equal the item's letters. If anything does not add up,
the whole frame keeps its IDML boxes and the report says why: nothing is guessed.

A PDF glyph box is the glyph's advance width by the font's line height (from the font's
Ascent down to its Descent), so a box is a little wider and taller than the ink; a harakah
stacked unusually high may still reach above it.

All PDF coordinates are taken relative to the TrimBox (the printed page), which is
the same rectangle as the IDML page and the rendered page picture.
"""
from __future__ import annotations

from collections import Counter
from dataclasses import dataclass
from pathlib import Path

from . import arabic
from .geometry import Rect, reading_order, union_all


@dataclass
class PdfChar:
    text: str
    rect: Rect          # points, from the trim box's top-left corner
    size: float


@dataclass
class PdfPage:
    number: int                          # 1-based
    size: tuple[float, float]            # trim box width, height
    trim_in_media: tuple[float, float, float, float]  # x, y, w, h from the media box's top-left
    media_size: tuple[float, float]
    rotation: int
    box_used: str                        # "TrimBox", "CropBox" or "MediaBox"
    chars: list[PdfChar]


def _font_metrics(resources, depth: int = 0) -> dict[str, tuple[float, float]]:
    """BaseFont name -> (Ascent, Descent) from the font descriptors, in 1/1000 em."""
    from pdfminer.pdftypes import resolve1
    from pdfminer.psparser import PSLiteral

    out: dict[str, tuple[float, float]] = {}
    res = resolve1(resources) or {}
    if not isinstance(res, dict) or depth > 4:
        return out
    for ref in (resolve1(res.get("Font")) or {}).values():
        font = resolve1(ref)
        if not isinstance(font, dict):
            continue
        name = font.get("BaseFont")
        name = name.name if isinstance(name, PSLiteral) else str(name)
        desc = resolve1(font.get("FontDescriptor"))
        if desc is None and font.get("DescendantFonts"):
            kids = resolve1(font["DescendantFonts"])
            desc = resolve1(resolve1(kids[0]).get("FontDescriptor")) if kids else None
        if isinstance(desc, dict) and "Ascent" in desc and "Descent" in desc:
            out[name] = (float(resolve1(desc["Ascent"])), float(resolve1(desc["Descent"])))
    for ref in (resolve1(res.get("XObject")) or {}).values():
        xo = resolve1(ref)
        attrs = getattr(xo, "attrs", None)
        if attrs and "Resources" in attrs:
            out.update(_font_metrics(attrs["Resources"], depth + 1))
    return out


def read_pdf(path: Path) -> list[PdfPage]:
    import pdfplumber  # imported here so IDML-only runs do not need it

    pages: list[PdfPage] = []
    with pdfplumber.open(path) as pdf:
        for i, page in enumerate(pdf.pages, start=1):
            media = page.mediabox
            box, used = getattr(page, "trimbox", None), "TrimBox"
            if box is None:
                box, used = (page.cropbox, "CropBox") if "CropBox" in page.page_obj.attrs else (media, "MediaBox")
            x0, top, x1, bottom = (float(v) for v in box)
            metrics = _font_metrics(page.page_obj.resources)
            chars = []
            for ch in page.chars:
                text = ch.get("text") or ""
                if not text or text.isspace():
                    continue
                size = float(ch.get("size") or 0) or float(ch["bottom"]) - float(ch["top"]) or 1.0
                ch_top, ch_bottom = float(ch["top"]), float(ch["bottom"])
                # pdfminer's box runs from the descent up one em; Arabic fonts reach higher
                # (Ascent - Descent is often 1.5 to 2 em), so take the top from the font's Ascent.
                asc_desc = metrics.get(ch.get("fontname", ""))
                if ch.get("upright", True) and asc_desc and asc_desc[0] - asc_desc[1] > 0:
                    ch_top = min(ch_top, ch_bottom - (asc_desc[0] - asc_desc[1]) / 1000.0 * size)
                r = Rect(float(ch["x0"]) - x0, ch_top - top, float(ch["x1"]) - x0, ch_bottom - top)
                chars.append(PdfChar(text, r, size))
            pages.append(PdfPage(
                number=i, size=(x1 - x0, bottom - top),
                trim_in_media=(x0 - float(media[0]), top - float(media[1]), x1 - x0, bottom - top),
                media_size=(float(media[2]) - float(media[0]), float(media[3]) - float(media[1])),
                rotation=int(page.rotation or 0), box_used=used, chars=chars))
            page.close()
    return pages


@dataclass
class Cluster:
    chars: list[PdfChar]

    @property
    def rect(self) -> Rect:
        return union_all([c.rect for c in self.chars])

    @property
    def text(self) -> str:
        return "".join(c.text for c in self.chars)

    @property
    def letters(self) -> Counter:
        return arabic.letter_counter(self.text)

    @property
    def unreadable(self) -> bool:
        # pdfminer writes "(cid:N)" for a glyph with no Unicode mapping.
        return any(c.text.startswith("(cid:") for c in self.chars)


def clusters(chars: list[PdfChar]) -> list[Cluster]:
    """Glyphs on one line whose boxes touch or nearly touch (gap under 0.15 of the font size)."""
    n = len(chars)
    parent = list(range(n))

    def find(i: int) -> int:
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i in range(n):
        a = chars[i]
        for j in range(i + 1, n):
            b = chars[j]
            size = max(a.size, b.size)
            same_line = abs(a.rect.center[1] - b.rect.center[1]) <= 0.6 * size
            gap = max(a.rect.left, b.rect.left) - min(a.rect.right, b.rect.right)
            if same_line and gap <= 0.15 * size:
                parent[find(i)] = find(j)
    groups: dict[int, list[PdfChar]] = {}
    for i in range(n):
        groups.setdefault(find(i), []).append(chars[i])
    return [Cluster(g) for g in groups.values()]


def chars_in(region: Rect, page: PdfPage, margin: float = 2.0) -> list[PdfChar]:
    r = region.expanded(margin)
    return [c for c in page.chars if r.contains(*c.rect.center)]


def _ordered(cls: list[Cluster], rtl: bool) -> list[Cluster]:
    order = reading_order([c.rect for c in cls])
    if rtl:
        return [cls[i] for i in order]
    # Rows as before, each row left to right: for a frame composed left to right.
    rows: list[list[Cluster]] = []
    last_top = None
    for i in order:
        c = cls[i]
        if rows and last_top is not None and abs(c.rect.top - last_top) < 0.5 * max(c.rect.height, 1):
            rows[-1].append(c)
        else:
            rows.append([c])
            last_top = c.rect.top
    return [c for row in rows for c in sorted(row, key=lambda c: c.rect.left)]


def _assign(texts: list[str], ordered: list[Cluster]) -> tuple[list[Rect] | None, str]:
    i, n = 0, len(ordered)
    boxes: list[Rect] = []
    for k, text in enumerate(texts):
        need = arabic.letter_counter(text)
        taken: list[Cluster] = []
        if not need:
            # No Arabic letters (a Latin note, old glyph codes): take clusters that have none either.
            while i < n and not ordered[i].letters:
                taken.append(ordered[i])
                i += 1
            if not taken:
                return None, f"item {k + 1} ({text!r}) has no Arabic letters to find in the PDF"
        else:
            remaining = Counter(need)
            while remaining and i < n:
                c = ordered[i]
                if c.unreadable:
                    return None, "the PDF's glyphs in this frame have no Unicode mapping"
                have = c.letters
                if not have or have - remaining:
                    return None, f"PDF text {c.text!r} does not fit item {k + 1} ({text!r})"
                remaining -= have
                taken.append(c)
                i += 1
            if remaining:
                return None, f"item {k + 1} ({text!r}) is missing letters {''.join(remaining.elements())!r} in the PDF"
        boxes.append(union_all([c.rect for c in taken]))
    if i < n:
        extra = " ".join(c.text for c in ordered[i:])
        return None, f"the PDF shows more text in this frame than the IDML: {extra!r}"
    return boxes, ""


def match_frame(region: Rect, texts: list[str], page: PdfPage) -> tuple[list[Rect] | None, str]:
    """PDF boxes for the items of one frame, in the frame's reading order, or None and why not."""
    found = chars_in(region, page)
    if not found:
        return None, "no PDF text inside this frame (outlines or a picture?)"
    cls = clusters(found)
    boxes, why = _assign(texts, _ordered(cls, rtl=True))
    if boxes is None:
        ltr, _ = _assign(texts, _ordered(cls, rtl=False))
        if ltr is not None:
            return ltr, "matched with the frame's lines read left to right"
    return boxes, why
