"""Command line: python -m checkpage app/assets/content/letters.json [--report ...] [--out ...]"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from .render import Inputs, write_check_page

TOOLS = Path(__file__).resolve().parents[2]


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="python -m checkpage",
                                 description="Write the teacher's check page for an imported section.")
    ap.add_argument("section", type=Path, help="the section file, e.g. app/assets/content/letters.json")
    ap.add_argument("--report", type=Path, help="the importer's <id>.report.json (default: tools/importer/reports/<id>.report.json)")
    ap.add_argument("--app-root", type=Path, help="the Flutter app folder (default: two levels above the section file)")
    ap.add_argument("--out", type=Path, help="output folder (default: tools/checkpage/out/<id>)")
    ap.add_argument("--font", type=Path, help="lesson font (default: <app>/assets/fonts/AmiriQuran-Regular.ttf)")
    a = ap.parse_args(argv)

    section = a.section.resolve()
    if not section.exists():
        print(f"no such file: {section}", file=sys.stderr)
        return 1
    sid = section.stem
    app_root = a.app_root
    if app_root is None and section.parent.parts[-2:] == ("assets", "content"):
        app_root = section.parents[2]
    report = a.report
    if report is None:
        guess = TOOLS / "importer" / "reports" / f"{sid}.report.json"
        report = guess if guess.exists() else None
    font = a.font
    licence = None
    if font is None and app_root is not None:
        font = app_root / "assets" / "fonts" / "AmiriQuran-Regular.ttf"
    if font is not None:
        candidate = font.parent / "licenses" / "OFL-amiriquran.txt"
        licence = candidate if font.name == "AmiriQuran-Regular.ttf" and candidate.exists() else None
    out = a.out or TOOLS / "checkpage" / "out" / sid
    try:
        path = write_check_page(Inputs(section, out, app_root, report, font, licence))
    except (OSError, ValueError, KeyError) as e:
        print(f"check page not written: {e}", file=sys.stderr)
        return 1
    if report is None:
        print("no import report given: box sources and left-out items are not shown")
    print(f"wrote {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
