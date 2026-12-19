"""Reading and updating one section file (docs/content-format.md, version 1)."""

from __future__ import annotations

import json
import os
import re
import tempfile
import unicodedata
from dataclasses import dataclass
from pathlib import Path
from typing import Any

SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")
"""Ids used in file names (items, reciters, sections) must match this."""


class SectionError(ValueError):
    """The section file cannot be used."""


@dataclass(frozen=True)
class Item:
    id: str
    text: str
    page_id: str
    page_number: int
    names: dict[str, str]


@dataclass(frozen=True)
class Page:
    id: str
    number: int
    items: tuple[Item, ...]


class Section:
    def __init__(self, path: Path, data: dict[str, Any], raw_text: str):
        self.path = path
        self.data = data
        self._ends_with_newline = raw_text.endswith("\n")
        if data.get("format") != 1:
            raise SectionError(f"{path.name}: format must be 1, found {data.get('format')!r}")
        self.id = _require_str(data, "id", path.name)
        if not SAFE_ID.match(self.id):
            raise SectionError(f"{path.name}: section id {self.id!r} cannot be used in a file name")
        pages_raw = data.get("pages")
        if not isinstance(pages_raw, list) or not pages_raw:
            raise SectionError(f"{path.name}: 'pages' must be a non-empty list")
        pages: list[Page] = []
        seen: set[str] = set()
        for p in pages_raw:
            pid = _require_str(p, "id", f"{path.name} page")
            number = p.get("number")
            if not isinstance(number, int):
                raise SectionError(f"{path.name}: page {pid} has no number")
            items: list[Item] = []
            for it in p.get("items") or []:
                iid = _require_str(it, "id", f"{path.name} page {pid} item")
                if iid in seen:
                    raise SectionError(f"{path.name}: item id {iid!r} is repeated")
                if not SAFE_ID.match(iid):
                    raise SectionError(f"{path.name}: item id {iid!r} cannot be used in a file name")
                seen.add(iid)
                audio = it.get("audio", {})
                if not isinstance(audio, dict):
                    raise SectionError(f"{path.name}: item {iid}: 'audio' must be a map")
                names = it.get("names") or {}
                items.append(Item(id=iid, text=str(it.get("text", "")), page_id=pid, page_number=number,
                                  names={k: str(v) for k, v in names.items()}))
            pages.append(Page(id=pid, number=number, items=tuple(items)))
        self.pages: tuple[Page, ...] = tuple(pages)

    @classmethod
    def load(cls, path: Path) -> "Section":
        try:
            raw = path.read_text(encoding="utf-8")
        except OSError as e:
            raise SectionError(f"cannot read {path}: {e.strerror}") from e
        try:
            data = json.loads(raw)
        except json.JSONDecodeError as e:
            raise SectionError(f"{path.name}: not valid JSON ({e.msg}, line {e.lineno})") from e
        if not isinstance(data, dict):
            raise SectionError(f"{path.name}: the top level must be an object")
        return cls(path, data, raw)

    # -- lookups -------------------------------------------------------------

    def items(self) -> list[Item]:
        return [it for p in self.pages for it in p.items]

    def item(self, item_id: str) -> Item | None:
        return next((it for it in self.items() if it.id == item_id), None)

    def page(self, key: str) -> Page | None:
        """A page by id, or else by printed number written as digits."""
        by_id = next((p for p in self.pages if p.id == key), None)
        if by_id is not None or not key.isdigit():
            return by_id
        numbered = [p for p in self.pages if p.number == int(key)]
        return numbered[0] if len(numbered) == 1 else None

    def items_by_unique_text(self) -> dict[str, Item]:
        """Arabic text or Arabic name -> item, for texts that belong to exactly one item.
        Compared after Unicode NFC normalisation, otherwise exactly."""
        counts: dict[str, list[Item]] = {}
        for it in self.items():
            keys = {_nfc(it.text)}
            if it.names.get("ar"):
                keys.add(_nfc(it.names["ar"]))
            for k in keys:
                if k:
                    counts.setdefault(k, []).append(it)
        return {k: v[0] for k, v in counts.items() if len(v) == 1}

    def audio(self, item_id: str) -> dict[str, str]:
        for p in self.data["pages"]:
            for it in p.get("items") or []:
                if it["id"] == item_id:
                    return dict(it.get("audio") or {})
        raise KeyError(item_id)

    # -- update --------------------------------------------------------------

    def set_audio(self, new: dict[str, dict[str, str]], reciter_order: list[str]) -> None:
        """Merge new clips ({item_id: {reciter: asset path}}) into the items' audio maps.

        Entries for other reciters, and for items without a new clip, are kept.
        Each map is written in `reciter_order` (the default voice first, D-10), then
        any other reciters in their existing order.
        """
        for p in self.data["pages"]:
            for it in p.get("items") or []:
                current: dict[str, str] = dict(it.get("audio") or {})
                current.update(new.get(it["id"], {}))
                if not current and "audio" not in it:
                    continue
                ordered = {r: current[r] for r in reciter_order if r in current}
                ordered.update({r: v for r, v in current.items() if r not in ordered})
                it["audio"] = ordered

    def dumps(self) -> str:
        text = json.dumps(self.data, ensure_ascii=False, indent=1)
        return text + ("\n" if self._ends_with_newline else "")

    def write(self, path: Path | None = None) -> Path:
        target = path or self.path
        target.parent.mkdir(parents=True, exist_ok=True)
        fd, tmp = tempfile.mkstemp(prefix=".tmp-", suffix=".json", dir=target.parent)
        try:
            with os.fdopen(fd, "w", encoding="utf-8") as f:
                f.write(self.dumps())
            os.replace(tmp, target)
        finally:
            Path(tmp).unlink(missing_ok=True)
        return target


def _require_str(obj: Any, key: str, where: str) -> str:
    if not isinstance(obj, dict) or not isinstance(obj.get(key), str) or not obj[key]:
        raise SectionError(f"{where}: missing '{key}'")
    return obj[key]


def _nfc(s: str) -> str:
    return unicodedata.normalize("NFC", s.strip())
