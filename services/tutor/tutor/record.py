"""Makes the tutor's voice files once, before release, with Eleven v4 through OpenRouter.

    OPENROUTER_API_KEY=... python -m tutor.record --out DIR [--voice NAME] [--dry-run]

The app then plays files: no key in the app, no wait, no internet, and no child's name
sent anywhere. A teacher listens to every file before it ships (G-17). Files already in
DIR are kept, so a run can be repeated after deleting only the bad ones.

Each line is cut where the name goes, so one recording serves every child:
    draw.m.ba.1.mp3        "ارسم حرف الباء"
    names/muhammad.mp3     "يا محمد"
clips() gives the order to play them in.
"""

from __future__ import annotations

import argparse
import os
import re
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import httpx

from .curriculum import LETTERS
from .lines import FORMS, LINES, Line
from .names import NAMES

MODEL = "elevenlabs/eleven-v4"
URL = "https://openrouter.ai/api/v1/audio/speech"
_MARK = "\u0000"


def _pieces(line: Line, letter: str | None, form: str) -> list[str]:
    """The sentence's fixed pieces, with _MARK where the name is spoken."""
    after = next((x.after_harf for x in LETTERS if x.id == letter), "")
    text = line.text(form).replace("{letter}", after)
    out: list[str] = []
    for i, part in enumerate(text.split("{ya_name}")):
        if i:
            out.append(_MARK)
        part = re.sub(r"^[\s،.؟!]+", "", part)
        part = re.sub(r"[\s،]+$", "", part)
        if part:
            out.append(part)
    return out


def clips(line_id: str, letter: str | None, form: str, name: str | None) -> list[str]:
    """The files to play, in order. A child whose name has no recording just doesn't hear it."""
    line = LINES[line_id]
    form = form if line.f else "m"
    base = ".".join(x for x in (line_id, form, letter if line.needs_letter else None) if x)
    out, n = [], 0
    for piece in _pieces(line, letter, form):
        if piece == _MARK:
            if name:
                out.append(f"names/{name}.mp3")
        else:
            n += 1
            out.append(f"{base}.{n}.mp3")
    return out


def script() -> dict[str, str]:
    """file name -> the words to record."""
    out: dict[str, str] = {}
    for line in LINES.values():
        for form in FORMS if line.f else ("m",):
            for letter in [x.id for x in LETTERS] if line.needs_letter else [None]:
                words = [p for p in _pieces(line, letter, form) if p != _MARK]
                out.update(zip(clips(line.id, letter, form, None), words, strict=True))
    return out | {f"names/{file}.mp3": f"يَا {name}!" for file, name in NAMES.items()}


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="tutor.record")
    p.add_argument("--voice", default="sarah")
    p.add_argument("--model", default=MODEL)
    p.add_argument("--out", type=Path, required=True)
    p.add_argument("--only", nargs="*", default=[], help="file names that start with one of these, to compare voices")
    p.add_argument("--dry-run", action="store_true", help="only write script.tsv, for the teacher or a human reader")
    a = p.parse_args(argv)
    todo = {f: w for f, w in script().items() if not a.only or f.startswith(tuple(a.only))}
    a.out.mkdir(parents=True, exist_ok=True)
    (a.out / "script.tsv").write_text("".join(f"{f}\t{t}\n" for f, t in todo.items()), "utf-8")
    print(f"{len(todo)} files, {sum(map(len, todo.values()))} characters")
    if a.dry_run:
        return 0
    key = os.environ.get("OPENROUTER_API_KEY", "")
    if not key:
        print("needs OPENROUTER_API_KEY", file=sys.stderr)
        return 2

    def one(client: httpx.Client, file: str, words: str) -> str | None:
        path = a.out / file
        if path.exists():
            return None
        r = client.post(URL, headers={"Authorization": f"Bearer {key}"}, json={
            "model": a.model, "input": words, "voice": a.voice, "response_format": "mp3",
            "provider": {"options": {"elevenlabs": {"language_code": "ar"}}}})
        if r.status_code != 200 or not r.headers.get("content-type", "").startswith("audio/"):
            return f"{file}: refused with {r.status_code}"
        path.parent.mkdir(exist_ok=True)
        path.write_bytes(r.content)
        return None

    with httpx.Client(timeout=60) as client, ThreadPoolExecutor(4) as pool:
        failed = [x for x in pool.map(lambda fw: one(client, *fw), todo.items()) if x]
    if failed:
        print(*failed[:5], f"{len(failed)} files failed; run again to go on", sep="\n", file=sys.stderr)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
