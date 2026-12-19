"""Read an IDML file (a zip of XML) into pages, page items, stories, tables and styles.

What the IDML stores, and what it does not (checked against real InDesign exports):
- designmap.xml lists the spreads in book order, the stories, master spreads and layers.
- A Page has GeometricBounds "top left bottom right" in its own coordinates and an
  ItemTransform "a b c d tx ty" that maps them into its spread's coordinates.
- A page item (TextFrame, Rectangle, Polygon, Group...) has path anchors in its own
  coordinates and an ItemTransform into its parent (a Group, or the spread).
- A story holds the text. Paragraphs end with <Br/>. Tables sit inside the text; a Cell is
  named "column:row" and only column widths and row heights are stored, never cell
  positions on the page, so cell boxes from the IDML alone are estimates.
- Which part of a threaded story lands in which frame is decided by text composition and
  is not stored, so a story threaded over several frames cannot be placed from the IDML.
"""
from __future__ import annotations

import posixpath
import xml.etree.ElementTree as ET
import zipfile
from dataclasses import dataclass, field
from pathlib import Path
from urllib.parse import unquote

from .geometry import Matrix, Rect, union_all

PAGE_ITEM_TAGS = {"TextFrame", "Rectangle", "Polygon", "Oval", "GraphicLine", "Group", "Button",
                  "MultiStateObject", "EPSText", "FormField", "SignatureField", "TextBox", "CheckBox",
                  "ComboBox", "ListBox", "RadioButton"}
GRAPHIC_TAGS = {"Image", "PDF", "EPS", "ImportedPage", "WMF", "PICT", "SVG"}
NO_STYLE = {"$ID/[No character style]", "$ID/[No paragraph style]"}
# InDesign's own harakah placement (World-Ready composer). Anything but these defaults moves
# harakat away from where the font puts them, which the app cannot copy (risk R-06).
DIACRITIC_DEFAULTS = {"DiacriticPosition": "OpentypePosition", "XOffsetDiacritic": "0", "YOffsetDiacritic": "0"}


def local(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


@dataclass
class Style:
    ref: str            # e.g. "ParagraphStyle/Qaida%3aLetter"
    name: str           # the Name attribute, e.g. "Letter"
    based_on: str | None
    font: str | None
    attrs: dict = field(default_factory=dict)   # diacritic settings set on this style

    @property
    def path(self) -> str:
        """Group path and name, e.g. "Qaida:Letter"."""
        return unquote(self.ref.split("/", 1)[1]) if "/" in self.ref else self.ref


@dataclass
class Run:
    text: str
    para_style: str | None
    char_style: str | None
    font: str | None
    diacritics: str | None = None   # non-default harakah placement, e.g. "YOffsetDiacritic=-2"


@dataclass
class Paragraph:
    runs: list[Run] = field(default_factory=list)

    @property
    def text(self) -> str:
        return "".join(r.text for r in self.runs)


@dataclass
class Cell:
    self_id: str
    col: int
    row: int
    col_span: int
    row_span: int
    blocks: list  # Paragraph (and, rarely, nested Table)


@dataclass
class Table:
    self_id: str
    direction: str                 # "RightToLeftDirection" or "LeftToRightDirection"
    row_heights: list[float]
    col_widths: list[float]
    cells: list[Cell]
    text_before: bool = False      # text in the story before the table: its offset is unknown


@dataclass
class Story:
    self_id: str
    direction: str | None
    blocks: list                   # Paragraph | Table, in story order
    skipped: list[str] = field(default_factory=list)
    anchored_stories: list[str] = field(default_factory=list)


@dataclass
class Page:
    self_id: str
    name: str
    position: int                  # 1-based place in the document
    spread: str
    transform: Matrix              # page coordinates -> spread coordinates
    bounds: Rect                   # GeometricBounds, page coordinates
    applied_master: str | None = None
    spread_rect: Rect = field(init=False)

    def __post_init__(self) -> None:
        self.spread_rect = self.bounds.transformed(self.transform)

    @property
    def size(self) -> tuple[float, float]:
        return (self.bounds.width, self.bounds.height)

    def to_page(self, r: Rect) -> Rect:
        """A rectangle in spread coordinates, as points from the page's top-left corner."""
        inner = r.transformed(self.transform.inverse())
        return Rect(inner.left - self.bounds.left, inner.top - self.bounds.top,
                    inner.right - self.bounds.left, inner.bottom - self.bounds.top)


@dataclass
class PageItem:
    self_id: str
    kind: str
    spread: str
    transform: Matrix              # inner -> spread
    spread_rect: Rect
    inner_rect: Rect | None
    story: str | None = None
    prev_frame: str | None = None
    next_frame: str | None = None
    layer: str | None = None
    visible: bool = True
    nonprinting: bool = False
    insets: tuple[float, float, float, float] = (0.0, 0.0, 0.0, 0.0)  # top left bottom right
    anchors: int = 0
    subpaths: int = 0
    graphics: list[str] = field(default_factory=list)
    in_group: bool = False
    page: Page | None = None
    page_rect: Rect | None = None  # points, relative to the page's top-left


@dataclass
class Layer:
    self_id: str
    name: str
    visible: bool
    printable: bool


@dataclass
class IdmlDocument:
    path: Path
    pages: list[Page]
    items: list[PageItem]            # items on spreads, each placed on a page or the pasteboard
    master_items: list[PageItem]     # placed on their master page, page_rect in its coordinates
    stories: dict[str, Story]
    styles: dict[str, Style]
    layers: dict[str, Layer]
    page_binding: str | None

    # ---- styles ------------------------------------------------------------------------------
    def style_names(self, ref: str | None) -> list[str]:
        """Names a config rule may use for a style: its Name and its group path."""
        if not ref:
            return []
        st = self.styles.get(ref)
        if st is None:
            leaf = unquote(ref.split("/", 1)[1]) if "/" in ref else ref
            return [] if leaf in NO_STYLE else [leaf]
        if st.name in NO_STYLE:
            return []
        return list(dict.fromkeys([st.name, st.path]))

    def style_label(self, ref: str | None) -> str | None:
        names = self.style_names(ref)
        return names[-1] if names else None

    def _chain(self, ref: str | None):
        seen = set()
        while ref and ref not in seen:
            seen.add(ref)
            st = self.styles.get(ref)
            if st is None:
                return
            yield st
            ref = st.based_on

    def style_font(self, ref: str | None) -> str | None:
        return next((st.font for st in self._chain(ref) if st.font), None)

    def style_attr(self, ref: str | None, name: str) -> str | None:
        return next((st.attrs[name] for st in self._chain(ref) if name in st.attrs), None)

    def frames_of_story(self, story_id: str) -> list[PageItem]:
        return [i for i in self.items if i.kind == "TextFrame" and i.story == story_id]

    def layer_hidden(self, item: PageItem) -> bool:
        layer = self.layers.get(item.layer or "")
        return layer is not None and (not layer.visible or not layer.printable)


# ---- reading ---------------------------------------------------------------------------------

def read_idml(path: Path) -> IdmlDocument:
    with zipfile.ZipFile(path) as z:
        names = set(z.namelist())

        def load(name: str) -> ET.Element:
            return ET.fromstring(z.read(name))

        if "designmap.xml" not in names:
            raise ValueError(f"{path.name}: not an IDML file (no designmap.xml)")
        design = load("designmap.xml")
        spreads, stories_src, masters, styles_src, prefs_src = [], [], [], None, None
        layers: dict[str, Layer] = {}
        for el in design:
            tag = local(el.tag)
            src = el.get("src")
            if tag == "Spread":
                spreads.append(src)
            elif tag == "Story":
                stories_src.append(src)
            elif tag == "MasterSpread":
                masters.append(src)
            elif tag == "Styles":
                styles_src = src
            elif tag == "Preferences":
                prefs_src = src
            elif tag == "Layer":
                layers[el.get("Self", "")] = Layer(el.get("Self", ""), el.get("Name", ""),
                                                   el.get("Visible", "true") == "true",
                                                   el.get("Printable", "true") == "true")

        styles = _read_styles(load(styles_src)) if styles_src in names else {}
        page_binding = None
        if prefs_src in names:
            for el in load(prefs_src).iter():
                if local(el.tag) == "DocumentPreference":
                    page_binding = el.get("PageBinding")
                    break

        doc = IdmlDocument(path=path, pages=[], items=[], master_items=[], stories={}, styles=styles,
                           layers=layers, page_binding=page_binding)

        for src in spreads:
            spread = _child(load(src), "Spread")
            sid = spread.get("Self", src)
            for el in spread:
                if local(el.tag) == "Page":
                    doc.pages.append(Page(
                        self_id=el.get("Self", ""), name=el.get("Name", ""), position=len(doc.pages) + 1,
                        spread=sid, transform=Matrix.parse(el.get("ItemTransform")),
                        bounds=_bounds(el.get("GeometricBounds")), applied_master=_ref(el.get("AppliedMaster"))))
            spread_pages = [p for p in doc.pages if p.spread == sid]
            for item in _page_items(spread, sid, Matrix(), in_group=False):
                cx, cy = item.spread_rect.center
                for p in spread_pages:
                    if p.spread_rect.contains(cx, cy):
                        item.page = p
                        item.page_rect = p.to_page(item.spread_rect)
                        break
                doc.items.append(item)

        for src in masters:
            if src in names:
                master = _child(load(src), "MasterSpread")
                mid = master.get("Self", src)
                mpages = [Page(el.get("Self", ""), el.get("Name", ""), 0, mid, Matrix.parse(el.get("ItemTransform")),
                               _bounds(el.get("GeometricBounds"))) for el in master if local(el.tag) == "Page"]
                for item in _page_items(master, mid, Matrix(), in_group=False):
                    cx, cy = item.spread_rect.center
                    for p in mpages:
                        if p.spread_rect.contains(cx, cy):
                            item.page, item.page_rect = p, p.to_page(item.spread_rect)
                            break
                    doc.master_items.append(item)

        for src in stories_src:
            if src not in names:
                continue
            story_el = _child(load(src), "Story")
            story = _read_story(story_el, doc)
            doc.stories[story.self_id] = story
    return doc


def _child(root: ET.Element, tag: str) -> ET.Element:
    """The <Spread>/<Story>/... element: a child of the packaging root <idPkg:Spread>, whose
    local name is the same, or the root itself in a file written without the wrapper."""
    for el in root:
        if el.tag == tag:
            return el
    if root.tag == tag:
        return root
    raise ValueError(f"no <{tag}> element")


def _bounds(value: str | None) -> Rect:
    top, left, bottom, right = (float(v) for v in (value or "0 0 0 0").split())
    return Rect(left, top, right, bottom)


def _read_styles(root: ET.Element) -> dict[str, Style]:
    out: dict[str, Style] = {}
    for el in root.iter():
        tag = local(el.tag)
        if tag not in ("ParagraphStyle", "CharacterStyle"):
            continue
        based_on = font = None
        font = el.get("AppliedFont")
        props = el.find("Properties")
        if props is not None:
            b = props.find("BasedOn")
            if b is not None and b.text:
                based_on = b.text.strip()
            f = props.find("AppliedFont")
            if f is not None and f.text:
                font = f.text.strip()
        if based_on and not based_on.startswith(tag + "/"):
            based_on = f"{tag}/{based_on}"   # real files write BasedOn as "$ID/[No paragraph style]"
        ref = el.get("Self", "")
        attrs = {k: el.get(k) for k in DIACRITIC_DEFAULTS if el.get(k) is not None}
        out[ref] = Style(ref=ref, name=el.get("Name", ref), based_on=based_on, font=font, attrs=attrs)
    return out


def _path_info(el: ET.Element) -> tuple[list[tuple[float, float]], int]:
    pts: list[tuple[float, float]] = []
    subpaths = 0
    props = el.find("Properties")
    if props is None:
        return pts, 0
    geom = props.find("PathGeometry")
    if geom is None:
        return pts, 0
    for gpt in geom.findall("GeometryPathType"):
        subpaths += 1
        for ppt in gpt.iter("PathPointType"):
            x, y = (float(v) for v in ppt.get("Anchor", "0 0").split())
            pts.append((x, y))
    return pts, subpaths


def _insets(el: ET.Element) -> tuple[float, float, float, float]:
    pref = el.find("TextFramePreference")
    if pref is None:
        return (0.0, 0.0, 0.0, 0.0)
    attr = pref.get("InsetSpacing")
    vals: list[float] = []
    if attr:
        vals = [float(v) for v in attr.split()]
    else:
        props = pref.find("Properties")
        lst = props.find("InsetSpacing") if props is not None else None
        if lst is not None:
            items = lst.findall("ListItem")
            vals = [float(i.text or 0) for i in items] if items else [float(lst.text or 0)]
    if len(vals) == 1:
        vals = vals * 4
    return tuple(vals) if len(vals) == 4 else (0.0, 0.0, 0.0, 0.0)  # type: ignore[return-value]


def _page_items(parent: ET.Element, spread: str, outer: Matrix, in_group: bool) -> list[PageItem]:
    out: list[PageItem] = []
    for el in parent:
        tag = local(el.tag)
        if tag not in PAGE_ITEM_TAGS:
            continue
        m = Matrix.parse(el.get("ItemTransform")).then(outer)
        children = _page_items(el, spread, m, in_group=True)
        pts, subpaths = _path_info(el)
        if pts:
            inner = Rect.around(pts)
            rect = inner.transformed(m)
        elif children:
            inner = None
            rect = union_all([c.spread_rect for c in children])
        else:
            continue
        graphics = []
        for g in el:
            if local(g.tag) in GRAPHIC_TAGS:
                link = g.find("Link")
                uri = link.get("LinkResourceURI", "") if link is not None else ""
                graphics.append(f"{local(g.tag)} {posixpath.basename(unquote(uri)) or '(embedded)'}")
        item = PageItem(
            self_id=el.get("Self", ""), kind=tag, spread=spread, transform=m, spread_rect=rect, inner_rect=inner,
            story=el.get("ParentStory"), prev_frame=_ref(el.get("PreviousTextFrame")),
            next_frame=_ref(el.get("NextTextFrame")), layer=el.get("ItemLayer"),
            visible=el.get("Visible", "true") != "false", nonprinting=el.get("Nonprinting", "false") == "true",
            insets=_insets(el) if tag == "TextFrame" else (0.0, 0.0, 0.0, 0.0),
            anchors=len(pts), subpaths=subpaths, graphics=graphics, in_group=in_group)
        if tag == "Group":
            # A group is only a container: its members are listed, the group is not.
            for c in children:
                c.visible = c.visible and item.visible
                c.nonprinting = c.nonprinting or item.nonprinting
                c.layer = c.layer or item.layer
            out.extend(children)
            continue
        out.append(item)
        out.extend(children)
    return out


def _ref(v: str | None) -> str | None:
    return None if v in (None, "", "n") else v


# ---- stories ---------------------------------------------------------------------------------

@dataclass
class _Ctx:
    para_style: str | None = None
    char_style: str | None = None
    para_font: str | None = None
    char_font: str | None = None
    para_attrs: dict = field(default_factory=dict)
    char_attrs: dict = field(default_factory=dict)


class _Collector:
    def __init__(self) -> None:
        self.blocks: list = []
        self.current: Paragraph | None = None

    def text(self, s: str, ctx: _Ctx, doc: IdmlDocument) -> None:
        if not s:
            return
        if self.current is None:
            self.current = Paragraph()
            self.blocks.append(self.current)
        font = ctx.char_font or doc.style_font(ctx.char_style) or ctx.para_font or doc.style_font(ctx.para_style)
        moved = []
        for name, default in DIACRITIC_DEFAULTS.items():
            value = (ctx.char_attrs.get(name) or doc.style_attr(ctx.char_style, name) or ctx.para_attrs.get(name)
                     or doc.style_attr(ctx.para_style, name) or default)
            if value != default and not (default == "0" and _is_zero(value)):
                moved.append(f"{name}={value}")
        self.current.runs.append(Run(s, ctx.para_style, ctx.char_style, font, ", ".join(moved) or None))

    def br(self) -> None:
        self.current = None

    def table(self, t: Table) -> None:
        t.text_before = any(isinstance(b, Paragraph) and b.text.strip() for b in self.blocks)
        self.blocks.append(t)
        self.current = None


def _is_zero(v: str) -> bool:
    try:
        return float(v) == 0
    except ValueError:
        return False


def _diacritic_attrs(el: ET.Element) -> dict:
    return {k: el.get(k) for k in DIACRITIC_DEFAULTS if el.get(k) is not None}


def _font_of(el: ET.Element) -> str | None:
    if el.get("AppliedFont"):
        return el.get("AppliedFont")
    props = el.find("Properties")
    if props is not None:
        f = props.find("AppliedFont")
        if f is not None and f.text:
            return f.text.strip()
    return None


def _read_story(el: ET.Element, doc: IdmlDocument) -> Story:
    pref = el.find("StoryPreference")
    story = Story(self_id=el.get("Self", ""), direction=pref.get("StoryDirection") if pref is not None else None, blocks=[])
    col = _Collector()
    _walk(el, _Ctx(), col, story, doc)
    story.blocks = col.blocks
    return story


def _walk(el: ET.Element, ctx: _Ctx, col: _Collector, story: Story, doc: IdmlDocument) -> None:
    for child in el:
        tag = local(child.tag)
        if tag == "ParagraphStyleRange":
            _walk(child, _Ctx(child.get("AppliedParagraphStyle"), ctx.char_style, _font_of(child), None,
                              _diacritic_attrs(child), {}), col, story, doc)
        elif tag == "CharacterStyleRange":
            _walk(child, _Ctx(ctx.para_style, child.get("AppliedCharacterStyle"), ctx.para_font, _font_of(child),
                              ctx.para_attrs, _diacritic_attrs(child)), col, story, doc)
        elif tag == "Content":
            col.text(child.text or "", ctx, doc)
        elif tag == "Br":
            col.br()
        elif tag == "Table":
            col.table(_read_table(child, ctx, story, doc))
        elif tag in ("Properties", "StoryPreference", "InCopyExportOption"):
            continue
        elif tag == "Change":
            if child.get("ChangeType") == "DeletedText":
                story.skipped.append("tracked deleted text left out (accept or reject changes before packaging)")
            else:
                _walk(child, ctx, col, story, doc)
        elif tag in ("Footnote", "Note", "HiddenText"):
            story.skipped.append(f"{tag} left out")
        elif tag in PAGE_ITEM_TAGS:
            for sub in child.iter():
                if local(sub.tag) == "TextFrame" and sub.get("ParentStory"):
                    story.anchored_stories.append(sub.get("ParentStory"))
            story.skipped.append(f"anchored {tag} {child.get('Self', '')} left out: its place on the page is not stored")
        else:
            _walk(child, ctx, col, story, doc)  # XMLElement, HyperlinkTextSource, ...


def _read_table(el: ET.Element, ctx: _Ctx, story: Story, doc: IdmlDocument) -> Table:
    rows = sorted(el.findall("Row"), key=lambda r: int(r.get("Name", "0")))
    cols = sorted(el.findall("Column"), key=lambda c: int(c.get("Name", "0")))
    heights = [float(r.get("SingleRowHeight") or r.get("MinimumHeight") or 0) for r in rows]
    widths = [float(c.get("SingleColumnWidth") or 0) for c in cols]
    cells = []
    for c in el.findall("Cell"):
        ci, ri = (int(v) for v in c.get("Name", "0:0").split(":"))
        sub = _Collector()
        _walk(c, ctx, sub, story, doc)
        cells.append(Cell(c.get("Self", ""), ci, ri, max(1, int(c.get("ColumnSpan", "1"))),
                          max(1, int(c.get("RowSpan", "1"))), sub.blocks))
    return Table(el.get("Self", ""), el.get("TableDirection", "LeftToRightDirection"), heights, widths, cells)
