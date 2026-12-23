"""Writes the tutor's lines for the app: `python -m tutor.export`.

tutor/lines.py is the one place a line is written; the app reads the result and a test
fails if the two differ. "{name}" in `clips` stands for the child's name."""

from __future__ import annotations

import json
from pathlib import Path

from .curriculum import LETTERS
from .lines import FORMS, LINES, render
from .record import clips

APP_FILE = Path(__file__).resolve().parents[3] / "app" / "assets" / "tutor" / "lines.json"


def lines_json() -> str:
    out: dict[str, dict] = {}
    for line in LINES.values():
        for form in FORMS:
            for letter in [x.id for x in LETTERS] if line.needs_letter else [None]:
                key = ".".join(x for x in (line.id, form, letter) if x)
                named = render(line.id, letter, "اسم", form)
                out[key] = {
                    "text": render(line.id, letter, None, form),
                    "named": named.replace("يَا اسم", "يَا {name}"),
                    "clips": clips(line.id, letter, form, "{name}"),
                }
    return json.dumps(out, ensure_ascii=False, indent=1) + "\n"


if __name__ == "__main__":
    APP_FILE.parent.mkdir(parents=True, exist_ok=True)
    APP_FILE.write_text(lines_json(), "utf-8")
