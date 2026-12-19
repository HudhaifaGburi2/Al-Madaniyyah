"""index.json: the list of section files in book order. The importer only ever adds to it."""
from __future__ import annotations

import json
from pathlib import Path

from .validate import FORMAT_VERSION, check_index


class IndexError_(ValueError):
    pass


def _order_of(content_dir: Path, name: str) -> int | None:
    try:
        v = json.loads((content_dir / name).read_text(encoding="utf-8")).get("order")
    except (OSError, ValueError, AttributeError):
        return None
    return v if isinstance(v, int) and not isinstance(v, bool) else None


def merged_index(content_dir: Path, file_name: str, order: int) -> tuple[dict, str]:
    """The index with `file_name` added in book order, and what changed. Other sections are kept
    as they are, in their order; a file already listed keeps its place."""
    path = content_dir / "index.json"
    if path.exists():
        data = json.loads(path.read_text(encoding="utf-8"))
        errors = check_index(data)
        if errors:
            raise IndexError_("; ".join(errors) + f" ({path}): fix it by hand first")
    else:
        data = {"format": FORMAT_VERSION, "sections": []}
    sections: list[str] = list(data["sections"])
    if file_name in sections:
        return data, f"{file_name} already listed"
    pos = 0
    for i, name in enumerate(sections):
        o = _order_of(content_dir, name)
        if o is not None and o <= order:
            pos = i + 1
    sections.insert(pos, file_name)
    out = dict(data)
    out["sections"] = sections
    return out, f"{file_name} added at position {pos + 1} of {len(sections)}"


def dumps(data: dict, like: Path | None = None) -> str:
    """JSON as the repo writes it: one-space indent, Arabic as is, the same final newline as before."""
    text = json.dumps(data, ensure_ascii=False, indent=1)
    if like is not None and like.exists():
        if like.read_bytes().endswith(b"\n"):
            text += "\n"
    else:
        text += "\n"
    return text
