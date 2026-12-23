"""Command line: python -m importer PACKAGE --section-id ID --order N --title-ar TITLE --out app/assets/content"""
from __future__ import annotations

import argparse
import sys
import zipfile
from xml.etree import ElementTree
from pathlib import Path

from . import images
from .config import ConfigError, SPLITS
from .contentindex import IndexError_
from .pipeline import ImportError_, Options, build, find_inputs, write

DEFAULT_REPORTS = Path(__file__).resolve().parents[1] / "reports"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(prog="python -m importer",
                                 description="Turn an InDesign Package (IDML + PDF) into a lesson section for the app.")
    ap.add_argument("package", type=Path, help="the folder InDesign's File > Package made")
    ap.add_argument("--inspect", action="store_true", help="only print what the IDML holds, write nothing")
    ap.add_argument("--section-id", help="section id, also the file name: letters -> letters.json")
    ap.add_argument("--order", type=int, help="the section's place in the book (1 = first)")
    ap.add_argument("--title-ar", help="the section's Arabic title as the book prints it")
    ap.add_argument("--out", type=Path, help="content folder to write, e.g. app/assets/content")
    ap.add_argument("--app-root", type=Path, help="the Flutter app folder (default: two levels above --out)")
    ap.add_argument("--report-dir", type=Path, default=DEFAULT_REPORTS, help=f"where the report goes (default {DEFAULT_REPORTS})")
    ap.add_argument("--config", type=Path, help="TOML file with split and style rules (see README)")
    ap.add_argument("--split", choices=SPLITS, help="default split rule, overrides the config (default: frame)")
    ap.add_argument("--pages", help="document pages to import, e.g. 3-14 or 3,5,7-9 (default: all)")
    ap.add_argument("--idml", type=Path, help="the .idml file, if the package has several")
    ap.add_argument("--pdf", type=Path, help="the .pdf file, if the package has several")
    ap.add_argument("--no-pdf", action="store_true", help="ignore the PDF: boxes from the IDML, no pictures")
    ap.add_argument("--no-images", action="store_true", help="do not render page pictures")
    ap.add_argument("--image-width", type=int, default=images.DEFAULT_WIDTH, help="page picture width in pixels")
    ap.add_argument("--image-quality", type=int, default=images.DEFAULT_QUALITY, help="WebP quality 1-100")
    ap.add_argument("--date", help="import date for the source note (default today), for reproducible files")
    ap.add_argument("--names-from", type=Path, help="copy item names from this section file where the text is the same")
    ap.add_argument("--keep-empty-pages", action="store_true", help="keep pages that end up with no items")
    ap.add_argument("--strict", action="store_true", help="refuse to write if anything was left out or unmatched")
    ap.add_argument("--dry-run", action="store_true", help="write only the report")
    a = ap.parse_args(argv)

    try:
        if a.inspect:
            from .idml import read_idml
            from .inspect_idml import describe
            idml, _, _ = find_inputs(Options(a.package, "", 0, "", idml=a.idml, use_pdf=False))
            print(describe(read_idml(idml)))
            return 0
        missing = [f"--{n.replace('_', '-')}" for n in ("section_id", "order", "title_ar") if getattr(a, n) in (None, "")]
        if missing:
            ap.error(f"{', '.join(missing)} required")
        if a.out is None and not a.dry_run:
            ap.error("--out is required (or use --dry-run)")
        app_root = a.app_root
        if app_root is None and a.out is not None:
            if a.out.resolve().parts[-2:] == ("assets", "content"):
                app_root = a.out.resolve().parents[1]
            elif not a.no_images:
                ap.error("--app-root is required when --out is not <app>/assets/content")
        opts = Options(package=a.package, section_id=a.section_id, order=a.order, title_ar=a.title_ar, out=a.out,
                       app_root=app_root, report_dir=a.report_dir, config=a.config, split=a.split, pages=a.pages,
                       idml=a.idml, pdf=a.pdf, use_pdf=not a.no_pdf, images=not a.no_images,
                       image_width=a.image_width, image_quality=a.image_quality, date=a.date,
                       names_from=a.names_from, keep_empty_pages=a.keep_empty_pages, strict=a.strict, dry_run=a.dry_run)
        result = build(opts)
        written = write(result, opts)
    except (ImportError_, ConfigError, IndexError_, images.RenderError, ValueError, OSError) as e:
        print(f"import stopped: {e}", file=sys.stderr)
        return 1
    except (zipfile.BadZipFile, ElementTree.ParseError, KeyError, ZeroDivisionError) as e:
        print(f"import stopped: the package could not be read ({type(e).__name__}: {e}); "
              "make it again with InDesign's File > Package, with Include IDML ticked", file=sys.stderr)
        return 1

    s = result.report["summary"]
    print(f"{s['pages']} page(s), {s['items']} item(s): {s['kinds']}; boxes from {s['box_sources']}")
    if s["not_imported"]:
        print(f"left out: {s['not_imported']} (see the report)")
    if s["r05_page_findings"]:
        print(f"R-05 page findings: {s['r05_page_findings']} (see the report)")
    pub = result.report.get("pubspec")
    if pub and pub.get("listed") is False:
        print(f"add '- {pub['folder']}' under flutter: assets: in pubspec.yaml")
    for path in written.get("report", []):
        print(f"report: {path}")
    if written["refused"]:
        print(f"NOT WRITTEN: {written['refused']}", file=sys.stderr)
        for e in result.errors:
            print(f"  {e}", file=sys.stderr)
        return 2 if not (a.strict and "--strict" in written["refused"]) else 3
    if written["section"]:
        print(f"wrote {written['section']} ({written['index']}), {len(written['images'])} picture(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
