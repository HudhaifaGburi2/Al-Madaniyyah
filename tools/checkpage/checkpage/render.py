"""Write the teacher's check page for one imported section (tracker P0-11).

The output folder holds index.html, the page pictures and the lesson font with its licence,
all referenced by relative paths, so the folder can be zipped, sent and opened offline.
"""
from __future__ import annotations

import datetime as _dt
import json
import shutil
from dataclasses import dataclass
from html import escape
from pathlib import Path

BOX_SOURCE_TEXT = {
    "pdf": "PDF (exact)",
    "idml-frame": "IDML frame",
    "idml-cell": "IDML cell (estimate)",
}
KIND_AR = {"letter": "حرف", "syllable": "مقطع", "word": "كلمة", "ayah": "آية"}
CATEGORY_TEXT = {
    "r05": "not real Unicode Arabic (R-05): type it from the book",
    "unclassified": "kind unclear",
    "not-arabic": "no Arabic letters",
    "ignored": "left out by a style rule",
    "unplaced": "could not be placed on a page",
}


@dataclass
class Inputs:
    section_path: Path
    out: Path
    app_root: Path | None = None
    report_path: Path | None = None
    font: Path | None = None
    font_licence: Path | None = None


def _attr(v) -> str:
    return escape(str(v), quote=True)


def _size(v) -> tuple[float, float]:
    """A page size as two numbers; anything else (a hand-edited file) falls back to A4."""
    if isinstance(v, (list, tuple)) and len(v) == 2 and all(isinstance(x, (int, float)) and not isinstance(x, bool) and x > 0 for x in v):
        return float(v[0]), float(v[1])
    return 595.0, 842.0


def _pct(v: float) -> str:
    return f"{v * 100:.3f}%"


def _codepoints(text: str) -> str:
    return " ".join(f"U+{ord(c):04X}" for c in text)


def _crop_style(image: str, box: list[float]) -> str:
    """CSS that shows only the item's box of the page picture."""
    l, t, w, h = box
    px = l / (1 - w) if w < 1 else 0
    py = t / (1 - h) if h < 1 else 0
    return (f"background-image:url('{_attr(image)}');background-size:{100 / w:.3f}% {100 / h:.3f}%;"
            f"background-position:{px * 100:.3f}% {py * 100:.3f}%")


def build_html(section: dict, report: dict | None, images: dict[str, str], font_file: str | None,
               generated: str) -> str:
    rep_items: dict[str, dict] = {}
    rep_pages: dict[str, dict] = {}
    if report:
        for p in report.get("pages", []):
            rep_pages[p["id"]] = p
            for it in p.get("items", []):
                rep_items[it["id"]] = it
    note = section.get("source", {}).get("note", "")
    synthetic = "SYNTHETIC" in note or bool(report and report.get("inputs", {}).get("synthetic"))
    title = section["title"]["ar"]
    n_items = sum(len(p["items"]) for p in section["pages"])
    h: list[str] = []
    w = h.append
    w("<!DOCTYPE html>")
    w('<html lang="en"><head><meta charset="utf-8">')
    w('<meta name="viewport" content="width=device-width, initial-scale=1">')
    w(f"<title>Check page: {escape(section['id'])}</title>")
    w("<style>")
    if font_file:
        w(f"@font-face{{font-family:'Qaida';src:url('{_attr(font_file)}') format('truetype');}}")
    w(CSS)
    w("</style></head><body>")
    if synthetic:
        w('<div class="synthetic">SYNTHETIC TEST FIXTURE: not book content. Do not sign.</div>')
    w("<header>")
    w(f'<h1>Check page <span class="sub">صفحة المراجعة</span></h1>')
    w(f'<p class="title qaida" dir="rtl" lang="ar">{escape(title)}</p>')
    w(f"<p>Section <code>{escape(section['id'])}</code>, {len(section['pages'])} page(s), {n_items} item(s). "
      f"Source: {escape(section.get('source', {}).get('kind', ''))} "
      f"<code>{escape(section.get('source', {}).get('file') or '')}</code>. {escape(note)}</p>")
    w(f"<p class=\"muted\">Made {escape(generated)}. Lesson font: {escape(Path(font_file).name if font_file else 'none found')}.</p>")
    w('<div class="howto"><h2>How to check <span class="sub">طريقة المراجعة</span></h2><ol>'
      "<li>For each page, compare every numbered box on the book page with the same number in the list.</li>"
      "<li>Check the letters and every harakah: the app's text (large) must read exactly like the book (the small "
      "picture beside it). A harakah that sits differently is a change to note (tracker R-06).</li>"
      "<li>Check the kind (letter, syllable, word, ayah) and that nothing on the page is missing.</li>"
      "<li>Tick OK or write the change, then sign the page at the bottom. Print the file or fill it in and save it as PDF.</li>"
      "</ol></div>")
    left_all = [(p, n) for p in (report or {}).get("pages", []) for n in p.get("not_imported", [])
                if n.get("category") != "ignored"]
    if left_all:
        w('<div class="leftout"><h2>Not imported: needs a decision <span class="sub">لم يُستورد</span></h2><ul>')
        for p, n in left_all:
            w(f'<li>Page {escape(str(p["number"]))}: <span class="qaida inline" dir="rtl" lang="ar">{escape(n["text"])}</span> '
              f'({escape(CATEGORY_TEXT.get(n["category"], n["category"]))}) {escape(n.get("reason", ""))}</li>')
        w("</ul></div>")
    w("</header>")

    for page in section["pages"]:
        pid = page["id"]
        size = _size(page.get("size"))
        number = escape(str(page["number"]))
        img = images.get(pid)
        rp = rep_pages.get(pid, {})
        w(f'<section class="page" id="{_attr(pid)}">')
        w(f'<h2>Page {number} <span class="sub">الصفحة {number}</span> <code>{escape(pid)}</code></h2>')
        for r in rp.get("r05", []):
            w(f'<p class="warn">R-05: {escape(r)}</p>')
        w('<div class="layout">')
        w(f'<figure class="book"><div class="sheet" style="aspect-ratio:{size[0]} / {size[1]}">')
        if img:
            w(f'<img src="{_attr(img)}" alt="Book page {number}">')
        else:
            w('<div class="noimg">No page picture</div>')
        for n, it in enumerate(page["items"], 1):
            if not it.get("box"):
                continue
            l, t, bw, bh = it["box"]
            w(f'<div class="box" style="left:{_pct(l)};top:{_pct(t)};width:{_pct(bw)};height:{_pct(bh)}">'
              f'<span>{n}</span></div>')
        w("</div></figure>")
        w('<table class="items"><thead><tr><th>#</th><th>In the app<br><span class="sub">في التطبيق</span></th>'
          '<th>In the book<br><span class="sub">في الكتاب</span></th><th>Item</th>'
          '<th>OK<br><span class="sub">صحيح</span></th><th>Change needed<br><span class="sub">التعديل</span></th></tr></thead><tbody>')
        for n, it in enumerate(page["items"], 1):
            ri = rep_items.get(it["id"], {})
            src = ri.get("box_source")
            crop = ""
            if img and it.get("box"):
                l, t, bw, bh = it["box"]
                ratio = (bw * size[0]) / max(bh * size[1], 1e-6)
                crop = f'<div class="crop" style="aspect-ratio:{ratio:.4f};{_crop_style(img, it["box"])}"></div>'
            notes = "".join(f"<li>{escape(x)}</li>" for x in ri.get("notes", []))
            w(f'<tr id="{_attr(it["id"])}"><td class="num">{n}</td>'
              f'<td><div class="qaida big" dir="rtl" lang="ar">{escape(it["text"])}</div>'
              f'<div class="cp">{escape(_codepoints(it["text"]))}</div></td>'
              f"<td>{crop or '<span class=muted>no picture</span>'}</td>"
              f'<td class="meta"><code>{escape(it["id"])}</code><br>{escape(it["kind"])} '
              f'<span class="sub">{escape(KIND_AR.get(it["kind"], ""))}</span><br>'
              f'box: {escape(BOX_SOURCE_TEXT.get(src, src or "unknown"))}'
              + (f'<ul class="notes">{notes}</ul>' if notes else "") + "</td>"
              f'<td class="ok"><input type="checkbox" aria-label="OK {n}"></td>'
              f'<td class="change"><input type="text" aria-label="Change for {n}"></td></tr>')
        w("</tbody></table></div>")
        w('<div class="signoff"><h3>Sign-off for this page <span class="sub">اعتماد الصفحة</span></h3>'
          '<label>Teacher <span class="sub">المعلم</span> <input type="text"></label>'
          '<label>Date <span class="sub">التاريخ</span> <input type="text"></label>'
          '<label><input type="checkbox"> All right <span class="sub">الصفحة صحيحة</span></label>'
          '<label><input type="checkbox"> Needs changes <span class="sub">تحتاج تعديلا</span></label>'
          '<label class="wide">Notes <span class="sub">ملاحظات</span> <textarea rows="3"></textarea></label></div>')
        w("</section>")
    w("</body></html>")
    return "\n".join(h)


CSS = """
:root{--surface:#fbf6ec;--raised:#fff;--sunken:#f3ebdc;--ink:#2a2420;--muted:#6b5e52;--line:#e4d8c4;
--brand:#1b7353;--coral:#e2683c;--gold-soft:#fcebc2;--danger:#b3261e}
*{box-sizing:border-box}
body{margin:0;padding:24px;background:var(--surface);color:var(--ink);font:15px/1.45 system-ui,sans-serif}
h1,h2,h3{margin:.2em 0}.sub{color:var(--muted);font-weight:400;font-size:.85em}
code{font-size:.9em;background:var(--sunken);padding:0 .3em;border-radius:4px}
.muted{color:var(--muted)}.qaida{font-family:'Qaida',serif}
.title{font-size:40px;margin:.1em 0}.inline{font-size:1.6em}
.synthetic{background:var(--danger);color:#fff;font-weight:700;padding:10px 16px;border-radius:8px;margin-bottom:16px}
.howto,.leftout{background:var(--raised);border:1px solid var(--line);border-radius:12px;padding:8px 16px;margin:12px 0}
.leftout{border-color:var(--coral)}.warn{background:var(--gold-soft);padding:6px 10px;border-radius:8px}
.page{background:var(--raised);border:1px solid var(--line);border-radius:16px;padding:16px;margin:24px 0}
.layout{display:flex;gap:20px;align-items:flex-start;flex-wrap:wrap}
.book{margin:0;flex:0 0 420px;max-width:100%;position:sticky;top:12px}
.sheet{position:relative;width:100%;background:var(--sunken);border:1px solid var(--line)}
.sheet img{position:absolute;inset:0;width:100%;height:100%}
.noimg{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;color:var(--muted)}
.box{position:absolute;border:2px solid var(--brand);border-radius:3px}
.box span{position:absolute;top:-2px;left:-2px;transform:translateY(-100%);background:var(--brand);color:#fff;
font-size:11px;font-weight:700;padding:0 4px;border-radius:4px;line-height:16px}
.items{flex:1 1 480px;border-collapse:collapse}
.items th,.items td{border-bottom:1px solid var(--line);padding:6px 8px;text-align:left;vertical-align:middle}
.num{font-weight:700;color:var(--brand)}
.big{font-size:56px;line-height:1.9;padding-bottom:6px;text-align:center;min-width:110px}
.cp{font:11px/1.2 ui-monospace,monospace;color:var(--muted);text-align:center}
.crop{height:72px;max-width:220px;border:1px solid var(--line);background-repeat:no-repeat;background-color:var(--sunken)}
.meta{font-size:13px}.notes{margin:4px 0 0;padding-left:16px;color:var(--muted)}
.ok input{width:22px;height:22px}.change input{width:100%;min-width:140px;font:inherit;padding:4px}
.signoff{display:flex;flex-wrap:wrap;gap:12px 24px;margin-top:16px;padding-top:12px;border-top:2px dashed var(--line)}
.signoff h3{flex-basis:100%;font-size:16px}.signoff input[type=text]{font:inherit;padding:4px;min-width:200px}
.signoff .wide{flex-basis:100%}.signoff textarea{width:100%;font:inherit}
@media print{*{-webkit-print-color-adjust:exact;print-color-adjust:exact}
body{background:#fff;padding:0;font-size:11px}.page{break-before:page;border:none;padding:0;margin:0}
.layout{flex-wrap:nowrap;gap:10px}.book{flex:0 0 36%;position:static}.items{flex:1 1 auto}
.items th,.items td{padding:2px 4px}.big{font-size:34px;line-height:1.7;min-width:60px;padding-bottom:2px}
.crop{height:44px;max-width:120px}.meta{font-size:10px}.change input{min-width:70px}
.howto,.leftout,.signoff{break-inside:avoid}.items tr{break-inside:avoid}input,textarea{border:1px solid #999}}
"""


def write_check_page(inp: Inputs) -> Path:
    section = json.loads(inp.section_path.read_text(encoding="utf-8"))
    report = json.loads(inp.report_path.read_text(encoding="utf-8")) if inp.report_path else None
    if report and report.get("section", {}).get("id") not in (None, section["id"]):
        raise ValueError(f"the report is for section {report['section']['id']}, not {section['id']}")
    inp.out.mkdir(parents=True, exist_ok=True)
    font_rel = None
    if inp.font and inp.font.exists():
        (inp.out / "fonts").mkdir(exist_ok=True)
        shutil.copy2(inp.font, inp.out / "fonts" / inp.font.name)
        font_rel = f"fonts/{inp.font.name}"
        if inp.font_licence and inp.font_licence.exists():
            shutil.copy2(inp.font_licence, inp.out / "fonts" / inp.font_licence.name)
    images: dict[str, str] = {}
    for page in section["pages"]:
        rel = page.get("image")
        if not rel or inp.app_root is None:
            continue
        root = inp.app_root.resolve()
        src = (inp.app_root / rel).resolve()
        # Only pictures inside the app are copied: this folder is sent to the teacher.
        if not Path(rel).is_absolute() and src.is_relative_to(root) and src.is_file():
            (inp.out / "pages").mkdir(exist_ok=True)
            name = f"{page['id']}{src.suffix}"
            shutil.copy2(src, inp.out / "pages" / name)
            images[page["id"]] = f"pages/{name}"
    html = build_html(section, report, images, font_rel, _dt.datetime.now().strftime("%Y-%m-%d %H:%M"))
    out = inp.out / "index.html"
    out.write_text(html, encoding="utf-8")
    return out
