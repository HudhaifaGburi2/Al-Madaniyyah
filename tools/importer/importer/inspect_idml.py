"""--inspect: print what the IDML holds, before any rules are applied.

Run this first on a new package: it shows the pages, every frame with its story and
styles, fonts, tables and what would be skipped, so the split and style rules can be
chosen from what is really there.
"""
from __future__ import annotations

from collections import Counter

from .idml import IdmlDocument, Paragraph, Table


def describe(doc: IdmlDocument, max_text: int = 60) -> str:
    out: list[str] = []
    w = out.append
    w(f"IDML: {doc.path.name}")
    w(f"page binding: {doc.page_binding}; pages: {len(doc.pages)}; stories: {len(doc.stories)}")
    w(f"layers: {', '.join(f'{l.name} (visible={l.visible}, printable={l.printable})' for l in doc.layers.values()) or 'none'}")
    fonts: Counter = Counter()
    pstyles: Counter = Counter()
    cstyles: Counter = Counter()
    for st in doc.stories.values():
        for p in _paragraphs(st.blocks):
            for r in p.runs:
                fonts[r.font or "(unknown)"] += len(r.text)
                pstyles[doc.style_label(r.para_style) or "(none)"] += len(r.text)
                cstyles[doc.style_label(r.char_style) or "(none)"] += len(r.text)
    w("fonts (characters): " + ", ".join(f"{k} {v}" for k, v in fonts.most_common()))
    w("paragraph styles (characters): " + ", ".join(f"{k} {v}" for k, v in pstyles.most_common()))
    w("character styles (characters): " + ", ".join(f"{k} {v}" for k, v in cstyles.most_common()))
    w(f"master page items: {Counter(i.kind for i in doc.master_items)}")
    off = [i for i in doc.items if i.page is None]
    w(f"pasteboard items: {len(off)}")
    for page in doc.pages:
        w("")
        w(f"page {page.position} name={page.name!r} id={page.self_id} size={page.size[0]:.2f}x{page.size[1]:.2f} spread={page.spread}")
        for it in [i for i in doc.items if i.page is page]:
            flags = [f for f, on in (("hidden", not it.visible), ("nonprinting", it.nonprinting),
                                      ("layer-hidden", doc.layer_hidden(it)), ("grouped", it.in_group)) if on]
            r = it.page_rect
            w(f"  {it.kind} {it.self_id} box(pt)=[{r.left:.1f}, {r.top:.1f}, {r.width:.1f}, {r.height:.1f}]"
              + (f" story={it.story}" if it.story else "")
              + (f" thread={it.prev_frame or '-'}>{it.next_frame or '-'}" if it.prev_frame or it.next_frame else "")
              + (f" anchors={it.anchors} subpaths={it.subpaths}" if it.kind != "TextFrame" else "")
              + (f" graphics={it.graphics}" if it.graphics else "") + (f" [{', '.join(flags)}]" if flags else ""))
            st = doc.stories.get(it.story or "")
            if st is None:
                continue
            for b in st.blocks:
                if isinstance(b, Table):
                    w(f"    table {b.self_id} {b.direction} {len(b.col_widths)} cols x {len(b.row_heights)} rows")
                    for c in sorted(b.cells, key=lambda c: (c.row, c.col)):
                        text = " / ".join(p.text for p in _paragraphs(c.blocks))
                        w(f"      cell {c.col}:{c.row} {text[:max_text]!r}")
                else:
                    run = b.runs[0] if b.runs else None
                    w(f"    para {doc.style_label(run.para_style) if run else None!r} "
                      f"char={doc.style_label(run.char_style) if run else None!r} font={run.font if run else None!r}: "
                      f"{b.text[:max_text]!r} {' '.join(f'U+{ord(ch):04X}' for ch in b.text[:12])}")
            for s in st.skipped:
                w(f"    skipped: {s}")
    return "\n".join(out)


def _paragraphs(blocks: list) -> list[Paragraph]:
    out: list[Paragraph] = []
    for b in blocks:
        if isinstance(b, Paragraph):
            out.append(b)
        elif isinstance(b, Table):
            for c in b.cells:
                out.extend(_paragraphs(c.blocks))
    return out
