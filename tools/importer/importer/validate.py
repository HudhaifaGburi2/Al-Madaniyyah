"""The rules app/lib/content/model.dart applies when it reads a section, plus the import's own.

If model.dart changes, change this file to match: the importer must never write a file
the app would refuse.
"""
from __future__ import annotations

from pathlib import Path

FORMAT_VERSION = 1
KINDS = ("letter", "syllable", "word", "ayah")
SAMPLE_ID = "sample-letters"


def _is_int(v) -> bool:
    return isinstance(v, int) and not isinstance(v, bool)


def _is_num(v) -> bool:
    return isinstance(v, (int, float)) and not isinstance(v, bool)


def _str(j: dict, key: str, where: str, errors: list[str]) -> str | None:
    v = j.get(key)
    if not isinstance(v, str) or not v:
        errors.append(f'{where}: "{key}" is missing')
        return None
    return v


def _str_map(v, where: str, errors: list[str]) -> None:
    if v is None:
        return
    if not isinstance(v, dict) or any(not isinstance(k, str) or not isinstance(x, str) for k, x in v.items()):
        errors.append(f"{where} must map text to text")
    elif any(not k or not x.strip() for k, x in v.items()):
        errors.append(f"{where} has an empty entry, which the app refuses")


def check_section(j: dict, app_root: Path | None = None, imported: bool = True) -> list[str]:
    """Every reason the app (or the import rules) would refuse this section. Empty when fine."""
    errors: list[str] = []
    if not isinstance(j, dict):
        return ["section must be a JSON object"]
    if j.get("format") != FORMAT_VERSION or isinstance(j.get("format"), bool):
        errors.append(f"content format {j.get('format')} is not supported (expected {FORMAT_VERSION})")
    sid = _str(j, "id", "section", errors) or "?"
    if "order" in j and j["order"] is not None and not _is_int(j["order"]):
        errors.append(f"section {sid}: order must be a whole number")
    title = j.get("title")
    if not isinstance(title, dict):
        errors.append(f'section {sid} title: "ar" is missing')
    else:
        _str(title, "ar", f"section {sid} title", errors)
    source = j.get("source")
    if source is not None and not isinstance(source, dict):
        errors.append(f"section {sid}: source must be an object")
    elif isinstance(source, dict):
        _str(source, "kind", "source", errors)
        for k in ("file", "note"):
            if source.get(k) is not None and not isinstance(source[k], str):
                errors.append(f"source: {k} must be text")
    if imported:
        if sid == SAMPLE_ID:
            errors.append(f'section id "{SAMPLE_ID}" belongs to the hand-typed sample; an import must not use it')
        if j.get("sample") is not False:
            errors.append(f"section {sid}: an import must say sample: false")
        if not isinstance(source, dict) or source.get("kind") != "indesign":
            errors.append(f'section {sid}: an import must have source kind "indesign"')
    pages = j.get("pages")
    if not isinstance(pages, list):
        errors.append(f'section {sid}: "pages" must be a list')
        return errors
    seen_items: set[str] = set()
    seen_pages: set[str] = set()
    for p in pages:
        if not isinstance(p, dict):
            errors.append(f"section {sid}: every page must be an object")
            continue
        pid = _str(p, "id", "page", errors) or "?"
        if pid in seen_pages:
            errors.append(f'section {sid}: page id "{pid}" is used twice')
        seen_pages.add(pid)
        if not _is_int(p.get("number")):
            errors.append(f"page {pid}: number must be a whole number")
        size = p.get("size")
        if size is not None and (not isinstance(size, list) or len(size) != 2 or any(not _is_num(v) or v <= 0 for v in size)):
            errors.append(f"page {pid}: size must be [width, height]")
        image = p.get("image")
        if image is not None:
            if not isinstance(image, str) or not image:
                errors.append(f"page {pid}: image must be an asset path")
            elif app_root is not None and not (app_root / image).is_file():
                errors.append(f"page {pid}: image {image} does not exist under {app_root}")
        items = p.get("items")
        if not isinstance(items, list):
            errors.append(f'page {pid}: "items" must be a list')
            continue
        for it in items:
            if not isinstance(it, dict):
                errors.append(f"page {pid}: every item must be an object")
                continue
            iid = _str(it, "id", "item", errors) or "?"
            kind = _str(it, "kind", f"item {iid}", errors)
            if kind is not None and kind not in KINDS:
                errors.append(f'item {iid}: unknown kind "{kind}"')
            _str(it, "text", f"item {iid}", errors)
            _str_map(it.get("names"), f"item {iid}: names", errors)
            _str_map(it.get("audio"), f"item {iid}: audio", errors)
            box = it.get("box")
            if box is not None:
                if not isinstance(box, list) or len(box) != 4 or any(not _is_num(v) for v in box):
                    errors.append(f"item {iid}: box must be [left, top, width, height]")
                else:
                    l, t, w, h = box
                    if not (l >= 0 and t >= 0 and w > 0 and h > 0 and l + w <= 1.0001 and t + h <= 1.0001):
                        errors.append(f"item {iid}: box {box} is outside the page")
            if iid in seen_items:
                errors.append(f'section {sid}: item id "{iid}" is used twice')
            seen_items.add(iid)
    if imported and not seen_items:
        errors.append(f"section {sid}: no items were imported")
    return errors


def check_index(j) -> list[str]:
    if not isinstance(j, dict) or j.get("format") != FORMAT_VERSION:
        return [f"index.json: format must be {FORMAT_VERSION}"]
    secs = j.get("sections")
    if not isinstance(secs, list) or any(not isinstance(s, str) or not s for s in secs):
        return ["index.json: sections must be a list of file names"]
    if len(set(secs)) != len(secs):
        return ["index.json: a section file is listed twice"]
    return []
