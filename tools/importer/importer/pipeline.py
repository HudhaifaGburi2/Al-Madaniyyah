"""From an InDesign package to a section file, page pictures and an import report."""
from __future__ import annotations

import re

import datetime as _dt
import hashlib
import json
import os
import tempfile
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path

from . import arabic, contentindex, validate
from . import images as page_images
from .classify import classify
from .config import Config, load_config
from .geometry import Rect, reading_order, union_all
from .idml import IdmlDocument, Page, PageItem, read_idml
from .pdfboxes import PdfPage, chars_in, match_frame, read_pdf
from .units import Unit, units_for_frame

SYNTHETIC_MARKER = "SYNTHETIC-FIXTURE.txt"
TOOL_VERSION = 1


class ImportError_(RuntimeError):
    """The import cannot go on; the message says why and what to do."""


@dataclass
class Options:
    package: Path
    section_id: str
    order: int
    title_ar: str
    out: Path | None = None            # content folder, e.g. app/assets/content
    app_root: Path | None = None       # the Flutter app folder; page pictures go under it
    report_dir: Path | None = None
    config: Path | None = None
    split: str | None = None
    pages: str | None = None
    idml: Path | None = None
    pdf: Path | None = None
    use_pdf: bool = True
    images: bool = True
    image_width: int = page_images.DEFAULT_WIDTH
    image_quality: int = page_images.DEFAULT_QUALITY
    date: str | None = None
    names_from: Path | None = None
    keep_empty_pages: bool = False
    strict: bool = False
    dry_run: bool = False


@dataclass
class Result:
    section: dict
    report: dict
    renders: list[tuple[int, tuple[float, float, float, float], Path]] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)


# ---- helpers ---------------------------------------------------------------------------------

def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def find_inputs(opts: Options) -> tuple[Path, Path | None, bool]:
    pkg = opts.package
    if not pkg.is_dir():
        raise ImportError_(f"{pkg} is not a folder: give the folder InDesign's File > Package made")
    idml = opts.idml
    if idml is None:
        found = sorted(p for p in pkg.rglob("*.idml") if not p.name.startswith("."))
        if not found:
            raise ImportError_(f"no .idml file in {pkg}: package again with 'Include IDML' ticked")
        if len(found) > 1:
            raise ImportError_(f"several .idml files in {pkg}: choose one with --idml ({', '.join(p.name for p in found)})")
        idml = found[0]
    pdf = None
    if opts.use_pdf:
        pdf = opts.pdf
        if pdf is None:
            found = sorted(p for p in pkg.rglob("*.pdf") if not p.name.startswith(".") and "Links" not in p.parts)
            if len(found) > 1:
                raise ImportError_(f"several .pdf files in {pkg}: choose one with --pdf or use --no-pdf")
            pdf = found[0] if found else None
    synthetic = (pkg / SYNTHETIC_MARKER).exists()
    return idml, pdf, synthetic


def parse_pages(spec: str | None, count: int) -> list[int]:
    if not spec:
        return list(range(1, count + 1))
    out: list[int] = []
    for part in spec.split(","):
        part = part.strip()
        if "-" in part:
            a, b = (int(v) for v in part.split("-", 1))
            out.extend(range(a, b + 1))
        elif part:
            out.append(int(part))
    bad = [p for p in out if p < 1 or p > count]
    if bad:
        raise ImportError_(f"--pages: the document has pages 1 to {count}, not {bad}")
    return list(dict.fromkeys(out))


def fraction_box(r: Rect, size: tuple[float, float]) -> tuple[list[float] | None, str | None]:
    """[left, top, width, height] as fractions of the page, clamped to it; None if off the page."""
    w, h = size
    left, top = max(0.0, r.left / w), max(0.0, r.top / h)
    right, bottom = min(1.0, r.right / w), min(1.0, r.bottom / h)
    if right - left <= 0 or bottom - top <= 0:
        return None, "box is off the page"
    note = None
    if r.left < -0.5 or r.top < -0.5 or r.right > w + 0.5 or r.bottom > h + 0.5:
        note = "box reached past the page edge and was cut to it"
    l4, t4 = round(left, 4), round(top, 4)
    w4, h4 = round(right - left, 4), round(bottom - top, 4)
    w4 = min(w4, round(1 - l4, 4))
    h4 = min(h4, round(1 - t4, 4))
    if w4 <= 0 or h4 <= 0:
        return None, "box is off the page"
    return [l4, t4, w4, h4], note


def page_number(page: Page) -> tuple[int, str | None]:
    name = page.name.strip()
    if name.isdigit():
        return int(name), None
    return page.position, f'page name "{page.name}" is not a whole number: numbered {page.position} by its place in the document'


# ---- build -----------------------------------------------------------------------------------

SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")
"""The ids tools/audio and the ear accept; the section id also names files and asset folders."""


def build(opts: Options) -> Result:
    if not SAFE_ID.match(opts.section_id):
        raise ImportError_(f"--section-id {opts.section_id!r}: use ASCII letters, digits, dots, dashes or underscores, "
                           "starting with a letter or digit (it names the section's file and asset folder)")
    if opts.section_id == validate.SAMPLE_ID:
        raise ImportError_(f'"{validate.SAMPLE_ID}" is the hand-typed sample\'s id; choose another --section-id')
    if not opts.title_ar.strip():
        raise ImportError_("--title-ar is required: the section's Arabic title as the book prints it")
    idml_path, pdf_path, synthetic = find_inputs(opts)
    cfg = load_config(opts.config, opts.split)
    doc = read_idml(idml_path)
    date = opts.date or _dt.date.today().isoformat()

    pdf_pages: list[PdfPage] | None = None
    pdf_notes: list[str] = []
    if pdf_path is not None:
        pdf_pages = read_pdf(pdf_path)
        if len(pdf_pages) != len(doc.pages):
            pdf_notes.append(f"the PDF has {len(pdf_pages)} pages and the IDML {len(doc.pages)}: the PDF was not used "
                             "(export every page, as pages not spreads)")
            pdf_pages = None
    else:
        pdf_notes.append("no PDF in the package: boxes come from the IDML and there are no page pictures")

    selected = parse_pages(opts.pages, len(doc.pages))
    report_pages: list[dict] = []
    section_pages: list[dict] = []
    renders: list[tuple[int, tuple[float, float, float, float], Path]] = []
    left_out_pages: list[dict] = []
    seen_threads: set[str] = set()

    for pos in selected:
        page = doc.pages[pos - 1]
        number, number_note = page_number(page)
        pid = f"p{number}"
        rp: dict = {"position": pos, "number": number, "id": pid, "idml_page": page.self_id,
                    "size": [round(page.size[0], 2), round(page.size[1], 2)], "items": [], "not_imported": [],
                    "r05": [], "notes": [n for n in [number_note] if n], "skipped": Counter()}
        pdf_page = _pdf_page_for(page, pdf_pages, rp) if pdf_pages else None

        on_page = [i for i in doc.items if i.page is page]
        frames: list[tuple[PageItem, str, Rect, list[str]]] = []
        for it in on_page:
            if not it.visible or it.nonprinting or doc.layer_hidden(it):
                rp["skipped"]["hidden or non-printing items"] += 1
                continue
            if it.kind != "TextFrame" or not it.story:
                continue
            chain = [f for f in doc.frames_of_story(it.story) if f.visible and not f.nonprinting and not doc.layer_hidden(f)]
            if len(chain) <= 1:
                frames.append((it, it.story, it.page_rect, []))
                continue
            if it.story in seen_threads:
                continue
            seen_threads.add(it.story)
            pages_of_chain = {f.page.position if f.page else None for f in chain}
            if pages_of_chain == {page.position}:
                rect = union_all([f.page_rect for f in chain])
                frames.append((it, it.story, rect, [f"story threaded over {len(chain)} frames on this page: box is all of them"]))
            else:
                where = ", ".join(str(p) if p else "pasteboard" for p in sorted(pages_of_chain, key=lambda v: v or 0))
                for u in units_for_frame(doc, cfg, it, it.story, it.page_rect, []):
                    rp["not_imported"].append(_left_out(u, "unplaced",
                                                        f"story threaded over frames on pages {where}: the IDML does not say which text is on which page"))

        # Units per frame, frames in reading order.
        order = reading_order([f[2] for f in frames])
        containers: list[list[Unit]] = []
        for i in order:
            frame, story_id, rect, notes = frames[i]
            units = units_for_frame(doc, cfg, frame, story_id, rect, notes)
            story = doc.stories.get(story_id)
            if story is not None:
                for s in story.skipped:
                    rp["notes"].append(f"frame {frame.self_id}: {s}")
                for a in story.anchored_stories:
                    rp["notes"].append(f"frame {frame.self_id}: text in anchored frame (story {a}) left out")
            if units:
                containers.append(units)

        # Exact boxes from the PDF, frame by frame.
        arabic_frames = matched = 0
        for units in containers:
            if pdf_page is None:
                continue
            boxes, why = match_frame(units[0].container_rect, [u.text for u in units], pdf_page)
            if any(arabic.skeleton(u.text) for u in units):
                arabic_frames += 1
                matched += boxes is not None
            if boxes is None:
                rp["notes"].append(f"frame {units[0].container}: PDF boxes not used: {why}")
                for u in units:
                    u.notes.append(f"PDF boxes not used: {why}")
                continue
            for u, b in zip(units, boxes):
                u.est_rect, u.box_source, u.shared_box = b, "pdf", False
                if why:
                    u.notes.append(why)

        if pdf_page is not None and arabic_frames and not matched:
            rp["notes"].append("no frame on this page matched the PDF's text: check the PDF's pages are in the "
                               "IDML's order (right-to-left books) and are not outlines")

        # Arabic in the PDF outside every text frame: placed artwork holding text (R-05).
        if pdf_page is not None:
            inside = [u.container_rect for units in containers for u in units[:1]]
            inside += [i.page_rect for i in doc.master_items  # running heads and page numbers
                       if i.kind == "TextFrame" and i.page_rect is not None and i.spread == page.applied_master]
            inside += [f[2] for f in frames]
            stray = [c for c in pdf_page.chars
                     if arabic.skeleton(c.text) and not any(r.expanded(2).contains(*c.rect.center) for r in inside)]
            if stray:
                rp["r05"].append(f"the PDF has {len(stray)} Arabic letters outside every IDML text frame and master "
                                 "page frame (placed artwork, or a story threaded from another page?): check them on the page")

        # Kinds, R-05, ignore rules.
        kept: list[Unit] = []
        for units in containers:
            for u in units:
                if u.rule is not None and u.rule.ignore:
                    rp["not_imported"].append(_left_out(u, "ignored", f"ignored by the rule for {u.rule.describe()}"))
                    continue
                legacy = arabic.legacy_findings(u.text, u.font, cfg.arabic_fonts)
                if legacy:
                    rp["not_imported"].append(_left_out(u, "r05", "; ".join(legacy)))
                    continue
                verdict = classify(u.text, u.rule.kind if u.rule else None, cfg.madd)
                if verdict.kind is None:
                    rp["not_imported"].append(_left_out(u, verdict.category, verdict.rule))
                    continue
                u.kind, u.kind_rule = verdict.kind, verdict.rule
                kept.append(u)

        _page_r05(doc, page, on_page, kept, rp)

        # Items with ids and boxes.
        occurrences: Counter = Counter()
        items: list[dict] = []
        for u in kept:
            box, box_note = fraction_box(u.est_rect, page.size)
            if box is None:
                rp["not_imported"].append(_left_out(u, "unplaced", box_note or "box is off the page"))
                continue
            # Numbered by the id itself, so two texts that spell to the same slug
            # (جأ and جاء) get their own ids instead of a duplicate.
            slug = arabic.slug(u.text)
            occurrences[slug] += 1
            k = occurrences[slug]
            iid = f"{pid}-{slug}" + (f"-{k}" if k > 1 else "")
            item = {"id": iid, "text": u.text, "kind": u.kind, "box": box}
            items.append(item)
            notes = u.notes + (u.estimate_notes if u.box_source != "pdf" else [])
            notes = list(dict.fromkeys(notes + ([box_note] if box_note else [])))
            if u.shared_box:
                notes.append("several items share this frame's box (no PDF match)")
            rp["items"].append({
                "id": iid, "text": u.text, "kind": u.kind, "rule": u.kind_rule,
                "box": box, "box_source": u.box_source, "box_points": u.est_rect.as_list(),
                "frame": u.container, "cell": u.cell, "split": u.split,
                "paragraph_style": u.para_style, "character_style": u.char_style, "font": u.font, "notes": notes})

        rp["skipped"] = dict(rp["skipped"])
        if not items and not opts.keep_empty_pages:
            left_out_pages.append({"position": pos, "number": number, "reason": "no importable items"})
            report_pages.append(rp)
            continue
        sp: dict = {"id": pid, "number": number}
        if pdf_page is not None and opts.images:
            rel = f"assets/pages/{opts.section_id}/{pid}.webp"
            sp["image"] = rel
            rp["image"] = rel
            if opts.app_root is not None:
                renders.append((pdf_page.number, pdf_page.trim_in_media, opts.app_root / rel))
        sp["size"] = rp["size"]
        sp["items"] = items
        section_pages.append(sp)
        report_pages.append(rp)

    note = f"Imported {date} from {idml_path.name}" + (f" with boxes and pictures from {pdf_path.name}" if pdf_pages else "")
    if synthetic:
        note = "SYNTHETIC TEST FIXTURE, not book content. " + note
    section = {"format": validate.FORMAT_VERSION, "id": opts.section_id, "order": opts.order,
               "title": {"ar": opts.title_ar}, "sample": False,
               "source": {"kind": "indesign", "file": idml_path.name, "note": note},
               "pages": section_pages}

    carried = _carry_over(section, opts)

    errors = validate.check_section(section)
    master_text = sum(1 for i in doc.master_items if i.kind == "TextFrame")
    pasteboard = sum(1 for i in doc.items if i.page is None)
    report = {
        "tool": "madaniyyah-importer", "tool_version": TOOL_VERSION, "date": date,
        "section": {"id": opts.section_id, "order": opts.order, "file": f"{opts.section_id}.json"},
        "inputs": {
            "package": opts.package.name, "synthetic": synthetic,
            "idml": {"name": idml_path.name, "sha256": sha256(idml_path)},
            "pdf": {"name": pdf_path.name, "sha256": sha256(pdf_path), "used": pdf_pages is not None} if pdf_path else None,
            "config": cfg.source, "split": cfg.split, "madd": cfg.madd, "page_binding": doc.page_binding,
            "pages_selected": selected,
        },
        "pdf_notes": pdf_notes,
        "skipped": {"master_page_text_frames": master_text, "pasteboard_items": pasteboard,
                    "pages_left_out": left_out_pages},
        "pages": report_pages,
        "carried_over": carried,
        "validation": {"ok": not errors, "errors": errors},
    }
    report["summary"] = _summary(report, section)
    return Result(section=section, report=report, renders=renders, errors=errors)


def _left_out(u: Unit, category: str, reason: str) -> dict:
    return {"text": u.text, "category": category, "reason": reason, "frame": u.container, "cell": u.cell,
            "paragraph_style": u.para_style, "character_style": u.char_style, "font": u.font,
            "box_points": u.est_rect.as_list()}


def _pdf_page_for(page: Page, pdf_pages: list[PdfPage], rp: dict) -> PdfPage | None:
    pp = pdf_pages[page.position - 1]
    w, h = page.size
    if pp.rotation:
        rp["notes"].append(f"PDF page {pp.number} is rotated {pp.rotation} degrees: PDF not used for this page")
        return None
    if abs(pp.size[0] - w) > 1.5 or abs(pp.size[1] - h) > 1.5:
        hint = " (exported as spreads?)" if abs(pp.size[0] - 2 * w) < 3 else ""
        rp["notes"].append(f"PDF page {pp.number} is {pp.size[0]:.1f} x {pp.size[1]:.1f} pt but the IDML page is "
                           f"{w:.1f} x {h:.1f}{hint}: PDF not used for this page")
        return None
    if pp.box_used != "TrimBox":
        rp["notes"].append(f"PDF page {pp.number} has no TrimBox: used its {pp.box_used}")
    return pp


def _page_r05(doc: IdmlDocument, page: Page, on_page: list[PageItem], kept: list[Unit], rp: dict) -> None:
    visible = [i for i in on_page if i.visible and not i.nonprinting and not doc.layer_hidden(i)]
    pictures = [g for i in visible for g in i.graphics]
    shapes = [i for i in visible if i.kind in ("Polygon", "Rectangle", "Oval") and not i.graphics
              and (i.anchors >= 24 or i.subpaths >= 3)]
    has_text = any(arabic.base_letters(u.text) for u in kept) or any(n["category"] == "r05" for n in rp["not_imported"])
    if not has_text and (pictures or shapes):
        rp["r05"].append("no live Arabic text on this page, but it has "
                         + ", ".join(x for x in [f"{len(pictures)} placed picture(s)" if pictures else "",
                                                  f"{len(shapes)} complex vector shape(s)" if shapes else ""] if x)
                         + ": its Arabic may be outlines or a picture; type it from the PDF and have the teacher check it")
    # On a page that has live text, pictures and ornaments are usually decoration: a note, not an
    # R-05 finding, so a decorated book does not drown the real findings (or block --strict).
    elif pictures or shapes:
        rp["notes"].append("the page also has "
                           + ", ".join(x for x in [f"placed picture(s) ({'; '.join(pictures)})" if pictures else "",
                                                    f"{len(shapes)} complex vector shape(s)" if shapes else ""] if x)
                           + ": any Arabic inside them is not imported (R-05); the check page shows the whole page")


def _carry_over(section: dict, opts: Options) -> dict:
    """Keep names and recordings an earlier import (or a later hand edit) gave an item whose id and text are unchanged."""
    info: dict = {"names_and_audio_kept": 0, "names_from_file": 0, "new_ids": [], "gone_ids": []}
    new_items = [i for p in section["pages"] for i in p["items"]]
    old: dict[str, dict] = {}
    if opts.out is not None:
        prev = opts.out / f"{opts.section_id}.json"
        if prev.exists():
            try:
                data = json.loads(prev.read_text(encoding="utf-8"))
                old = {i["id"]: i for p in data.get("pages", []) for i in p.get("items", []) if isinstance(i, dict) and "id" in i}
            except (ValueError, KeyError, TypeError, AttributeError) as e:
                # Going on would overwrite it and lose every name and recording it holds.
                raise ImportError_(f"could not read the earlier {prev.name} ({e}): fix it, or move it away to import "
                                   "without its names and recordings") from e
    for it in new_items:
        o = old.get(it["id"])
        if o is not None and o.get("text") == it["text"]:
            kept = False
            for k in ("names", "audio"):
                if o.get(k):
                    it[k] = o[k]
                    kept = True
            info["names_and_audio_kept"] += int(kept)
    if old:
        ids = {i["id"] for i in new_items}
        info["new_ids"] = sorted(ids - set(old))
        info["gone_ids"] = sorted(set(old) - ids)
    if opts.names_from is not None:
        data = json.loads(opts.names_from.read_text(encoding="utf-8"))
        by_text = {}
        for p in data.get("pages", []):
            for i in p.get("items", []):
                if i.get("names"):
                    by_text.setdefault(i.get("text"), i["names"])
        for it in new_items:
            if not it.get("names") and it["text"] in by_text:
                it["names"] = dict(by_text[it["text"]])
                info["names_from_file"] += 1
    # Keep the documented key order: id, text, kind, names, box, audio.
    for p in section["pages"]:
        p["items"] = [{k: i[k] for k in ("id", "text", "kind", "names", "box", "audio") if k in i} for i in p["items"]]
    return info


def _summary(report: dict, section: dict) -> dict:
    items = [i for p in report["pages"] for i in p["items"] if any(p["id"] == sp["id"] for sp in section["pages"])]
    left = [n for p in report["pages"] for n in p["not_imported"]]
    section_items = [i for p in section["pages"] for i in p["items"]]
    return {
        "pages": len(section["pages"]),
        "items": len(section_items),
        "kinds": dict(Counter(i["kind"] for i in items)),
        "box_sources": dict(Counter(i["box_source"] for i in items)),
        "not_imported": dict(Counter(n["category"] for n in left)),
        "r05_page_findings": sum(len(p["r05"]) for p in report["pages"]),
        "items_without_audio": sum(1 for i in section_items if not i.get("audio")),
    }


# ---- write -----------------------------------------------------------------------------------

def _atomic_write(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    umask = os.umask(0)
    os.umask(umask)
    os.chmod(tmp, 0o666 & ~umask)
    os.replace(tmp, path)


def flutter_app_of(path: Path | None) -> Path | None:
    """The Flutter app folder (one holding pubspec.yaml) that `path` is in, if any."""
    if path is None:
        return None
    p = path.resolve()
    for q in (p, *p.parents):
        if (q / "pubspec.yaml").exists():
            return q
    return None


def pubspec_lists(app_root: Path, folder: str) -> bool | None:
    spec = app_root / "pubspec.yaml"
    if not spec.exists():
        return None
    return any(line.strip().lstrip("-").strip() == folder for line in spec.read_text(encoding="utf-8").splitlines())


def write(result: Result, opts: Options) -> dict:
    """Render pictures, then write the section and index, but only if everything is valid.
    The report is always written. Returns what was written."""
    from .report import write_report

    written: dict = {"section": None, "index": None, "images": [], "refused": None}
    # Check again here, whatever happened to the section since build().
    result.errors = list(dict.fromkeys(result.errors + validate.check_section(result.section)))
    result.report["validation"] = {"ok": not result.errors, "errors": result.errors}
    synthetic = result.report["inputs"]["synthetic"]
    app = next((a for a in (flutter_app_of(opts.out), flutter_app_of(opts.app_root)) if a is not None), None)
    if synthetic and app is not None:
        written["refused"] = ("this package is a synthetic test fixture: it is never written into a Flutter app "
                              f"({app}); write it to a scratch folder")
    elif result.errors:
        written["refused"] = "the section would not pass the app's checks (see validation)"
    elif opts.strict and _strict_problems(result.report):
        written["refused"] = "--strict: " + _strict_problems(result.report)
    elif opts.out is None and not opts.dry_run:
        written["refused"] = "no --out folder given"

    if written["refused"] is None and not opts.dry_run:
        for page_number, trim, out in result.renders:
            page_images.render_page(Path(_pdf_path(result, opts)), page_number, trim, out, opts.image_width, opts.image_quality)
            written["images"].append(str(out))
        errors = validate.check_section(result.section, app_root=opts.app_root if result.renders else None)
        if errors:
            result.errors.extend(errors)
            result.report["validation"] = {"ok": False, "errors": result.errors}
            written["refused"] = "the section would not pass the app's checks (see validation)"
        else:
            assert opts.out is not None
            sec_path = opts.out / f"{opts.section_id}.json"
            # The index first: if it is broken, nothing is written.
            index, change = contentindex.merged_index(opts.out, sec_path.name, opts.order)
            _atomic_write(sec_path, contentindex.dumps(result.section, like=sec_path))
            idx_path = opts.out / "index.json"
            _atomic_write(idx_path, contentindex.dumps(index, like=idx_path))
            written["section"], written["index"] = str(sec_path), change
    if opts.app_root is not None and result.renders:
        folder = f"assets/pages/{opts.section_id}/"
        result.report["pubspec"] = {"folder": folder, "listed": pubspec_lists(opts.app_root, folder)}
    result.report["written"] = written
    if opts.report_dir is not None:
        written["report"] = [str(p) for p in write_report(result.report, opts.report_dir)]
    return written


def _pdf_path(result: Result, opts: Options) -> Path:
    _, pdf, _ = find_inputs(opts)
    assert pdf is not None
    return pdf


def _strict_problems(report: dict) -> str:
    s = report["summary"]
    left = sum(v for k, v in s["not_imported"].items() if k in ("unclassified", "r05", "unplaced"))
    problems = []
    if left:
        problems.append(f"{left} item(s) could not be imported")
    if s["r05_page_findings"]:
        problems.append(f"{s['r05_page_findings']} R-05 page finding(s)")
    pdf_misses = sum(1 for p in report["pages"] for n in p["notes"] if "PDF boxes not used" in n)
    if pdf_misses:
        problems.append(f"{pdf_misses} frame(s) without PDF boxes")
    if report.get("pdf_notes"):
        problems.append("PDF not used: " + "; ".join(report["pdf_notes"]))
    not_from_pdf = sum(1 for p in report["pages"] for i in p["items"] if i.get("box_source") != "pdf")
    if not_from_pdf:
        problems.append(f"{not_from_pdf} item box(es) not from the PDF")
    return ", ".join(problems)
