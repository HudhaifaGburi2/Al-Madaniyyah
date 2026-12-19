"""The review sheet: every cut with its start and end, for the teacher to check (R-07).

review.html  listen to each clip beside its item, with the times it was cut at.
review.csv   the same rows, with an empty teacher_ok column to fill in.
missing.csv  every item still without a clip, per reciter.
unmatched.csv  files nothing was matched to, as mapping rows ready to fill in.
"""

from __future__ import annotations

import csv
import html
import os
from pathlib import Path

from .discover import MAPPING_COLUMNS
from .pipeline import Result

CUT_COLUMNS = ["reciter", "file", "number", "status", "start", "end", "duration",
               "page", "item", "text", "clip", "note", "teacher_ok"]


def write(result: Result, out_dir: Path) -> dict[str, Path]:
    out_dir.mkdir(parents=True, exist_ok=True)
    paths = {
        "html": out_dir / "review.html",
        "csv": out_dir / "review.csv",
        "missing": out_dir / "missing.csv",
        "unmatched": out_dir / "unmatched.csv",
    }
    _write_csv(result, paths["csv"])
    _write_missing(result, paths["missing"])
    _write_unmatched(result, paths["unmatched"])
    paths["html"].write_text(_html(result, out_dir), encoding="utf-8")
    return paths


def _write_csv(result: Result, path: Path) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(CUT_COLUMNS)
        for c in result.cuts:
            w.writerow([c.reciter, c.file, c.number, c.status, f"{c.start:.3f}", f"{c.end:.3f}",
                        f"{c.end - c.start:.3f}", c.page, c.item, c.text, c.asset, c.note, ""])


def _write_missing(result: Result, path: Path) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["page", "item", "text", "reciter", "reason"])
        for m in result.missing:
            w.writerow([m.page, m.item, m.text, m.reciter, m.reason])


def _write_unmatched(result: Result, path: Path) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(MAPPING_COLUMNS)
        for u in result.discovery.unmatched:
            w.writerow([u.reciter, u.rel] + [""] * (len(MAPPING_COLUMNS) - 2))


def _e(s: object) -> str:
    return html.escape(str(s), quote=True)


def _html(result: Result, out_dir: Path) -> str:
    s = result.section
    d = result.discovery
    parts: list[str] = []
    add = parts.append
    add("<!DOCTYPE html><html lang='en'><head><meta charset='utf-8'>")
    add(f"<title>Recordings review: {_e(s.id)}</title>")
    add("<style>body{font-family:system-ui,sans-serif;margin:1.5rem;max-width:72rem}"
        "table{border-collapse:collapse;width:100%;margin:.5rem 0 1.5rem}"
        "th,td{border:1px solid #ccc;padding:.3rem .5rem;text-align:start;vertical-align:middle}"
        "th{background:#f3f3f3}.ar{font-size:1.6rem}.refused{background:#fdecea}"
        ".conflict{background:#fff4e5}.ignored,.skipped{color:#666}.num{font-variant-numeric:tabular-nums}"
        "audio{height:2rem}</style></head><body>")
    add(f"<h1>Recordings review: section {_e(s.id)}</h1>")
    if result.dry_run:
        add("<p><strong>Dry run:</strong> nothing was written. The cuts below are what would be made.</p>")
    add("<p>Listen to every clip. Check that it is the item shown, said once, and not cut off at either end. "
        "Mark each row in review.csv (teacher_ok: yes or no). Times are seconds from the start of the "
        "reciter's file.</p>")

    add("<h2>Summary</h2><ul>")
    add(f"<li>Clips written: {sum(1 for c in result.cuts if c.status == 'clip')}</li>")
    add(f"<li>Files refused (count did not match): {len(result.refusals)}</li>")
    add(f"<li>Files with no match: {len(d.unmatched)}</li>")
    add(f"<li>Items claimed by more than one file: {len(d.conflicts)}</li>")
    add(f"<li>Missing clips: {len(result.missing)}</li></ul>")

    for title, lines in (("Problems with the mapping", d.errors), ("Files that could not be read", result.failures)):
        if lines:
            add(f"<h2>{_e(title)}</h2><ul>" + "".join(f"<li>{_e(x)}</li>" for x in lines) + "</ul>")

    if result.refusals:
        add("<h2>Refused: not cut</h2>")
        for r in result.refusals:
            add(f"<h3 class='refused'>{_e(r.reciter)} / {_e(r.file)}</h3>")
            add(f"<p>Found {r.found} sound(s) for {len(r.items)} item(s): {_e(' '.join(r.items))}. "
                "No clip was written from this file.</p><ul>")
            add("".join(f"<li>{_e(h)}</li>" for h in r.hints) + "</ul>")

    add("<h2>Every cut</h2>")
    files: dict[tuple[str, str], list] = {}
    for c in result.cuts:
        files.setdefault((c.reciter, c.file), []).append(c)
    for (reciter, file), cuts in files.items():
        add(f"<h3>{_e(reciter)} / {_e(file)}</h3><table><tr><th>#</th><th>Status</th><th>Start</th>"
            "<th>End</th><th>Length</th><th>Page</th><th>Item</th><th>Text</th><th>Listen</th><th>Note</th></tr>")
        for c in sorted(cuts, key=lambda c: c.start):
            player = ""
            if c.clip is not None:
                rel = Path(os.path.relpath(c.clip, out_dir)).as_posix()
                player = f"<audio controls preload='none' src='{_e(rel)}'></audio>"
            add(f"<tr class='{_e(c.status)}'><td class='num'>{c.number or ''}</td><td>{_e(c.status)}</td>"
                f"<td class='num'>{c.start:.3f}</td><td class='num'>{c.end:.3f}</td>"
                f"<td class='num'>{c.end - c.start:.3f}</td><td>{_e(c.page)}</td><td>{_e(c.item)}</td>"
                f"<td class='ar' dir='rtl' lang='ar'>{_e(c.text)}</td><td>{player}</td><td>{_e(c.note)}</td></tr>")
        add("</table>")

    if d.unmatched:
        add("<h2>Files with no match</h2><p>Add a row for each to a mapping CSV "
            "(unmatched.csv is a template) and run again.</p><ul>")
        add("".join(f"<li>{_e(u.reciter)} / {_e(u.rel)}: {_e(u.reason)}</li>" for u in d.unmatched) + "</ul>")
    if d.conflicts:
        add("<h2>Items claimed by more than one file</h2><ul>")
        add("".join(f"<li>{_e(c.reciter)}: {_e(c.item)} from {_e(', '.join(c.files))}</li>" for c in d.conflicts))
        add("</ul>")

    add("<h2>Items still without a clip</h2>")
    if result.missing:
        add("<table><tr><th>Page</th><th>Item</th><th>Text</th><th>Reciter</th><th>Why</th></tr>")
        for m in result.missing:
            add(f"<tr><td>{_e(m.page)}</td><td>{_e(m.item)}</td><td class='ar' dir='rtl' lang='ar'>{_e(m.text)}</td>"
                f"<td>{_e(m.reciter)}</td><td>{_e(m.reason)}</td></tr>")
        add("</table>")
    else:
        add("<p>None: every item has a clip from every reciter.</p>")
    add("</body></html>\n")
    return "\n".join(parts)
