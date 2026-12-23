"""The import report: <section>.report.md for people, <section>.report.json for the check page."""
from __future__ import annotations

import json
from pathlib import Path

CATEGORY_TEXT = {
    "r05": "Not real Unicode Arabic (R-05): type it from the PDF, then the teacher checks it",
    "unclassified": "Could not decide the kind: fix the text, or add a style rule",
    "not-arabic": "No Arabic letters (notes, numbers, headings in other scripts)",
    "ignored": "Left out by a style rule",
    "unplaced": "Could not be placed on a page",
}


def write_report(report: dict, folder: Path) -> list[Path]:
    folder.mkdir(parents=True, exist_ok=True)
    sid = report["section"]["id"]
    js = folder / f"{sid}.report.json"
    md = folder / f"{sid}.report.md"
    js.write_text(json.dumps(report, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    md.write_text(markdown(report), encoding="utf-8")
    return [md, js]


def _cell(v) -> str:
    return "" if v is None else str(v).replace("|", "\\|").replace("\n", " / ")


def markdown(r: dict) -> str:
    s = r["summary"]
    inp = r["inputs"]
    out: list[str] = []
    w = out.append
    w(f"# Import report: {r['section']['id']}")
    w("")
    if inp["synthetic"]:
        w("> **SYNTHETIC TEST FIXTURE.** This package was generated for the tests. It is not book content.")
        w("")
    w(f"- Date: {r['date']}")
    w(f"- Package: `{inp['package']}`")
    w(f"- IDML: `{inp['idml']['name']}` (sha256 `{inp['idml']['sha256'][:16]}...`)")
    if inp["pdf"]:
        used = "used" if inp["pdf"]["used"] else "NOT used"
        w(f"- PDF: `{inp['pdf']['name']}` (sha256 `{inp['pdf']['sha256'][:16]}...`), {used}")
    else:
        w("- PDF: none")
    w(f"- Split rule: `{inp['split']}`; madd items: `{inp['madd']}`; config: `{inp['config'] or 'none'}`")
    w(f"- Page binding in the document: `{inp['page_binding']}`")
    for n in r.get("pdf_notes", []):
        w(f"- Note: {n}")
    w("")
    w("## Result")
    w("")
    val = r["validation"]
    written = r.get("written", {})
    if written.get("refused"):
        w(f"**Nothing was written to the app: {written['refused']}.**")
    elif written.get("section"):
        w(f"Written: `{written['section']}`; index.json: {written.get('index')}; {len(written.get('images', []))} page picture(s).")
    else:
        w("Dry run: nothing was written to the app.")
    if not val["ok"]:
        w("")
        w("Validation errors (the app would refuse the file):")
        for e in val["errors"]:
            w(f"- {e}")
    pub = r.get("pubspec")
    if pub and pub.get("listed") is False:
        w("")
        w(f"**Add the page pictures to `app/pubspec.yaml`** under `flutter: assets:`, or the app will not find them:")
        w("")
        w("```yaml")
        w(f"    - {pub['folder']}")
        w("```")
    w("")
    w("## Summary")
    w("")
    w(f"- Pages: {s['pages']}; items: {s['items']}")
    w(f"- Kinds: {', '.join(f'{k} {v}' for k, v in sorted(s['kinds'].items())) or 'none'}")
    w(f"- Box sources: {', '.join(f'{k} {v}' for k, v in sorted(s['box_sources'].items())) or 'none'}")
    w(f"- Left out: {', '.join(f'{k} {v}' for k, v in sorted(s['not_imported'].items())) or 'nothing'}")
    w(f"- R-05 page findings: {s['r05_page_findings']}")
    w(f"- Items without recordings: {s['items_without_audio']} of {s['items']} (recordings are matched later, tracker P0-13)")
    sk = r["skipped"]
    w(f"- Not looked at: {sk['master_page_text_frames']} text frame(s) on master pages, {sk['pasteboard_items']} item(s) on the pasteboard")
    for p in sk["pages_left_out"]:
        w(f"- Page {p['number']} (document page {p['position']}) left out: {p['reason']}")
    co = r.get("carried_over") or {}
    if co.get("names_and_audio_kept") or co.get("new_ids") or co.get("gone_ids") or co.get("names_from_file"):
        w(f"- From the earlier import: names/recordings kept on {co.get('names_and_audio_kept', 0)} item(s); "
          f"{len(co.get('new_ids', []))} new id(s); {len(co.get('gone_ids', []))} id(s) gone (their stars start fresh)")
        if co.get("gone_ids"):
            w(f"  - Gone: {', '.join(co['gone_ids'])}")
        if co.get("names_from_file"):
            w(f"- Names copied from --names-from: {co['names_from_file']}")
    if co.get("warning"):
        w(f"- Warning: {co['warning']}")

    r05_any = [(p, x) for p in r["pages"] for x in p["r05"]] + \
              [(p, n) for p in r["pages"] for n in p["not_imported"] if n["category"] == "r05"]
    w("")
    w("## R-05: text that is not real Unicode Arabic")
    w("")
    if not r05_any:
        w("None found.")
    for p, x in r05_any:
        if isinstance(x, str):
            w(f"- Page {p['number']}: {x}")
        else:
            w(f"- Page {p['number']}, frame `{x['frame']}`: `{x['text']}` ({x['font'] or 'font unknown'}): {x['reason']}")

    w("")
    w("## Pages")
    for p in r["pages"]:
        w("")
        w(f"### Page {p['number']} (`{p['id']}`, document page {p['position']}, {p['size'][0]} x {p['size'][1]} pt)")
        w("")
        for n in p["notes"]:
            w(f"- {n}")
        if p.get("skipped"):
            w(f"- Skipped: {', '.join(f'{v} {k}' for k, v in p['skipped'].items())}")
        if p["items"]:
            w("")
            w("| # | id | text | kind | why | box [l, t, w, h] | box from | style | notes |")
            w("|---|----|------|------|-----|------------------|----------|-------|-------|")
            for i, it in enumerate(p["items"], 1):
                style = " / ".join(x for x in [it["paragraph_style"], it["character_style"]] if x)
                w(f"| {i} | `{it['id']}` | {_cell(it['text'])} | {it['kind']} | {_cell(it['rule'])} | "
                  f"{it['box']} | {it['box_source']} | {_cell(style)} | {_cell('; '.join(it['notes']))} |")
        else:
            w("")
            w("No items.")
        if p["not_imported"]:
            w("")
            w("Left out:")
            w("")
            for n in p["not_imported"]:
                where = f"frame `{n['frame']}`" + (f" cell {n['cell']}" if n["cell"] else "")
                w(f"- `{_cell(n['text'])}` ({where}): {CATEGORY_TEXT.get(n['category'], n['category'])}. {n['reason']}")

    w("")
    w("## What to do next")
    w("")
    w("1. Read the R-05 and Left out lists. Fix the InDesign file, add style rules (see tools/importer/README.md), or type the item by hand and mark it for the teacher.")
    w("2. Make the check page: `python -m checkpage <section.json> --report <this report's .json> --app-root app`.")
    w("3. The teacher signs each page of the check page. Nothing reaches children before that (tracker P0-12).")
    w("")
    return "\n".join(out)
