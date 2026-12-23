"""Writes the tutor's lines and answers for the app: `python -m tutor.export`.

tutor/lines.py and tutor/answers.py are the one place the words are written; the app reads the result and a test
fails if the two differ. "{name}" in `clips` stands for the name's file in names.json."""

from __future__ import annotations

import json
from pathlib import Path

from .answers import ANSWERS
from .curriculum import LETTERS
from .lines import FORMS, LINES, render
from .names import SPELLINGS
from .record import clips

APP_DIR = Path(__file__).resolve().parents[3] / "app" / "assets" / "tutor"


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


def answers_json() -> str:
    return json.dumps([
        {"id": x.id, "page": x.page, "ask": {"ar": x.about_ar, "en": x.about_en},
         "text": {"ar": x.ar, "en": x.en}, "suggest": x.suggest}
        for x in ANSWERS.values()], ensure_ascii=False, indent=1) + "\n"


def names_json() -> str:
    return json.dumps(SPELLINGS, ensure_ascii=False, indent=0) + "\n"


FILES = {"lines.json": lines_json, "answers.json": answers_json, "names.json": names_json}

if __name__ == "__main__":
    APP_DIR.mkdir(parents=True, exist_ok=True)
    for name, make in FILES.items():
        (APP_DIR / name).write_text(make(), "utf-8")
