"""Which recording belongs to which item.

Matching is exact, never fuzzy: the sample section alone has ha/hha, ta/tta and
dal/dhal, so guessing from a near name would put the wrong reciter's sound under a
letter. A file is matched, in this order, by:

1. a row of the mapping CSV (the reciter's folder and the file's path in it);
2. its name without extension equal to an item id (one-item file);
3. its name equal to an item's Arabic text or Arabic name, when only one item has it;
4. its name equal to a page id (a long file for the whole page, cut at silences);
5. its name equal to the section id (a long file for the whole section).

Anything else is reported as unmatched, with a ready-to-fill mapping row.
"""

from __future__ import annotations

import csv
import unicodedata
from dataclasses import dataclass, field
from pathlib import Path

from .section import Section

AUDIO_EXTENSIONS = {
    ".wav", ".wave", ".mp3", ".m4a", ".aac", ".mp4", ".flac", ".ogg", ".oga", ".opus",
    ".aif", ".aiff", ".caf", ".wma", ".webm",
}

MAPPING_COLUMNS = [
    "reciter", "file", "item", "page", "items",
    "skip_start", "skip_end", "silence_db", "min_gap", "min_sound",
]


@dataclass(frozen=True)
class Source:
    reciter: str
    path: Path
    rel: str
    kind: str
    """'item': one file for one item, trimmed whole. 'run': cut at silences into `items`."""
    items: tuple[str, ...]
    how: str
    skip_start: int = 0
    skip_end: int = 0
    overrides: tuple[tuple[str, float], ...] = ()


@dataclass(frozen=True)
class Unmatched:
    reciter: str
    rel: str
    reason: str


@dataclass(frozen=True)
class Conflict:
    reciter: str
    item: str
    files: tuple[str, ...]


@dataclass
class Discovery:
    sources: list[Source] = field(default_factory=list)
    unmatched: list[Unmatched] = field(default_factory=list)
    conflicts: list[Conflict] = field(default_factory=list)
    errors: list[str] = field(default_factory=list)

    def conflicted(self) -> set[tuple[str, str]]:
        return {(c.reciter, c.item) for c in self.conflicts}


@dataclass(frozen=True)
class MappingRow:
    line: int
    reciter: str
    file: str
    item: str
    page: str
    items: str
    skip_start: int
    skip_end: int
    overrides: tuple[tuple[str, float], ...]


def read_mapping(path: Path) -> tuple[list[MappingRow], list[str]]:
    rows: list[MappingRow] = []
    errors: list[str] = []
    with path.open(newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        unknown = [c for c in (reader.fieldnames or []) if c not in MAPPING_COLUMNS]
        if unknown or "file" not in (reader.fieldnames or []):
            return [], [f"{path.name}: columns must be among {', '.join(MAPPING_COLUMNS)} "
                        f"and include 'file' (unknown: {', '.join(unknown) or 'none'})"]
        for n, raw in enumerate(reader, start=2):
            r = {k: (v or "").strip() for k, v in raw.items() if k is not None}
            if not any(r.values()):
                continue
            try:
                skip_start = int(r.get("skip_start") or 0)
                skip_end = int(r.get("skip_end") or 0)
                if skip_start < 0 or skip_end < 0:
                    raise ValueError
                overrides = tuple(
                    (k, float(r[k])) for k in ("silence_db", "min_gap", "min_sound") if r.get(k)
                )
            except ValueError:
                errors.append(f"{path.name} line {n}: skip_start, skip_end, silence_db, min_gap and "
                              "min_sound must be numbers (skips whole and not negative)")
                continue
            rows.append(MappingRow(line=n, reciter=r.get("reciter", ""), file=r.get("file", ""),
                                   item=r.get("item", ""), page=r.get("page", ""), items=r.get("items", ""),
                                   skip_start=skip_start, skip_end=skip_end, overrides=overrides))
    return rows, errors


def list_audio(folder: Path) -> list[tuple[str, Path]]:
    """Audio files under `folder` (sub-folders included), as (relative posix path, path), sorted."""
    found = [p for p in folder.rglob("*")
             if p.is_file() and p.suffix.lower() in AUDIO_EXTENSIONS and not p.name.startswith(".")]
    return sorted(((p.relative_to(folder).as_posix(), p) for p in found), key=lambda t: t[0])


def discover(section: Section, reciters: dict[str, Path], mapping: list[MappingRow]) -> Discovery:
    d = Discovery()
    by_text = section.items_by_unique_text()
    page_ids = {p.id: p for p in section.pages}

    used_rows: set[int] = set()
    for reciter, folder in reciters.items():
        files = list_audio(folder)
        rel_set = {rel for rel, _ in files}
        rows = [m for m in mapping if m.reciter in ("", reciter)]
        for m in rows:
            if m.reciter == reciter and m.file not in rel_set:
                d.errors.append(f"mapping line {m.line}: {reciter} has no file {m.file!r}")
                used_rows.add(m.line)

        for rel, path in files:
            stem = unicodedata.normalize("NFC", Path(rel).stem)
            row = next((m for m in rows if m.file == rel), None)
            if row is not None:
                used_rows.add(row.line)
                src = _from_row(section, reciter, path, rel, row, d)
                if src is not None:
                    d.sources.append(src)
                continue
            if section.item(stem) is not None:
                d.sources.append(Source(reciter, path, rel, "item", (stem,), "file name = item id"))
            elif stem in by_text:
                d.sources.append(Source(reciter, path, rel, "item", (by_text[stem].id,),
                                        "file name = the item's Arabic"))
            elif stem in page_ids:
                d.sources.append(Source(reciter, path, rel, "run",
                                        tuple(i.id for i in page_ids[stem].items), "file name = page id"))
            elif stem == section.id:
                d.sources.append(Source(reciter, path, rel, "run",
                                        tuple(i.id for i in section.items()), "file name = section id"))
            else:
                d.unmatched.append(Unmatched(reciter, rel, "name is not an item id, an item's Arabic, "
                                                           "a page id or the section id"))

    for m in mapping:
        if m.line in used_rows:
            continue
        if m.reciter and m.reciter not in reciters:
            d.errors.append(f"mapping line {m.line}: unknown reciter {m.reciter!r}")
        else:
            d.errors.append(f"mapping line {m.line}: no reciter folder has a file {m.file!r}")

    claims: dict[tuple[str, str], list[str]] = {}
    for s in d.sources:
        for item in s.items:
            claims.setdefault((s.reciter, item), []).append(s.rel)
    for (reciter, item), rels in sorted(claims.items()):
        if len(rels) > 1:
            d.conflicts.append(Conflict(reciter, item, tuple(rels)))
    return d


def _from_row(section: Section, reciter: str, path: Path, rel: str, m: MappingRow, d: Discovery) -> Source | None:
    where = f"mapping line {m.line}"
    given = [k for k in ("item", "page", "items") if getattr(m, k)]
    if len(given) != 1:
        d.errors.append(f"{where}: give exactly one of item, page or items for {rel!r}")
        return None
    how = f"mapping CSV line {m.line}"
    if m.item:
        if section.item(m.item) is None:
            d.errors.append(f"{where}: no item {m.item!r} in section {section.id}")
            return None
        return Source(reciter, path, rel, "item", (m.item,), how, overrides=m.overrides)
    if m.page:
        page = section.page(m.page)
        if page is None:
            d.errors.append(f"{where}: no page {m.page!r} in section {section.id}")
            return None
        ids = tuple(i.id for i in page.items)
    else:
        ids = tuple(m.items.split())
        missing = [i for i in ids if section.item(i) is None]
        if missing:
            d.errors.append(f"{where}: no item(s) {', '.join(missing)} in section {section.id}")
            return None
        if len(set(ids)) != len(ids):
            d.errors.append(f"{where}: an item is listed twice in 'items'")
            return None
    return Source(reciter, path, rel, "run", ids, how, m.skip_start, m.skip_end, m.overrides)
