"""Makes the tutor's voice files once, before release, with Eleven v4.

    python -m tutor.record --voice VOICE_ID --out DIR [--names names.txt] [--dry-run]

The app then plays files: no key in the app, no wait, no internet, and no child's name
sent anywhere. A teacher listens to every file before it ships (G-17). Files already in
DIR are kept, so a run can be repeated after deleting only the bad ones.

Each line is cut where the name goes, so one recording serves every child:
    draw.m.ba.1.mp3        "ارسم حرف الباء"
    names/محمد.mp3         "يا محمد"
clips() gives the order to play them in.
"""

from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path

import httpx

from .curriculum import LETTERS
from .lines import FORMS, LINES, Line, clean_name

MODEL = "eleven_v4"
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


def script(names: list[str]) -> dict[str, str]:
    """file name -> the words to record."""
    out: dict[str, str] = {}
    for line in LINES.values():
        for form in FORMS if line.f else ("m",):
            for letter in [x.id for x in LETTERS] if line.needs_letter else [None]:
                words = [p for p in _pieces(line, letter, form) if p != _MARK]
                files = [c for c in clips(line.id, letter, form, None)]
                out.update(zip(files, words, strict=True))
    for name in names:
        if clean_name(name) is None:
            raise ValueError(f"not a name: {name!r}")
        out[f"names/{clean_name(name)}.mp3"] = f"يَا {name}"
    return out


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(prog="tutor.record")
    p.add_argument("--voice", default="")
    p.add_argument("--out", type=Path, required=True)
    p.add_argument("--names", type=Path)
    p.add_argument("--dry-run", action="store_true", help="only write script.tsv, for the teacher or a human reader")
    a = p.parse_args(argv)
    names = [x.strip() for x in a.names.read_text("utf-8").splitlines() if x.strip()] if a.names else []
    todo = script(names)
    a.out.mkdir(parents=True, exist_ok=True)
    (a.out / "script.tsv").write_text("".join(f"{f}\t{t}\n" for f, t in todo.items()), "utf-8")
    print(f"{len(todo)} files, {sum(map(len, todo.values()))} characters")
    if a.dry_run:
        return 0
    key = os.environ.get("ELEVENLABS_API_KEY", "")
    if not key or not a.voice:
        print("needs ELEVENLABS_API_KEY and --voice", file=sys.stderr)
        return 2
    with httpx.Client(timeout=60) as client:
        for file, words in todo.items():
            path = a.out / file
            if path.exists():
                continue
            r = client.post(f"https://api.elevenlabs.io/v1/text-to-speech/{a.voice}/stream",
                            params={"output_format": "mp3_44100_128"}, headers={"xi-api-key": key},
                            json={"text": words, "model_id": MODEL, "language_code": "ar"})
            if r.status_code != 200:
                print(f"{file}: refused with {r.status_code}; run again to go on", file=sys.stderr)
                return 1
            path.parent.mkdir(exist_ok=True)
            path.write_bytes(r.content)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
