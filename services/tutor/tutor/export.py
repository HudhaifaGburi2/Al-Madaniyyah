"""Writes the tutor's lines and answers for the app: `python -m tutor.export`.

tutor/lines.py and tutor/answers.py are the one place the words are written; the app reads the result and a test
fails if the two differ. "{name}" in `clips` stands for the name's file in names.json."""

from __future__ import annotations

import json
from pathlib import Path

from .answers import ANSWERS, SOUND
from .curriculum import LETTERS
from .lines import FORMS, LINES, render
from .names import SPELLINGS
from .record import clips
from .translations import ANSWERS_IN, LETTER_IN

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


_BY_ID = {f"letter_{x.id}": x for x in LETTERS}


def answer_in(language: str, answer_id: str) -> tuple[str, str]:
    """An answer's question and text in one of the other languages."""
    if (x := _BY_ID.get(answer_id)) is None:
        return ANSWERS_IN[language][answer_id]
    words = {"glyph": x.glyph, "name": x.name.removesuffix("ْ"), "sound": SOUND[x.id]}
    ask, text = LETTER_IN[language]
    return ask.format(**words), text.format(**words)


def answers_json() -> str:
    out = []
    for x in ANSWERS.values():
        more = {language: answer_in(language, x.id) for language in ANSWERS_IN}
        out.append({
            "id": x.id, "page": x.page,
            "ask": {"ar": x.about_ar, "en": x.about_en} | {k: v[0] for k, v in more.items()},
            "text": {"ar": x.ar, "en": x.en} | {k: v[1] for k, v in more.items()},
            "suggest": x.suggest,
        })
    return json.dumps(out, ensure_ascii=False, indent=1) + "\n"


def names_json() -> str:
    return json.dumps(SPELLINGS, ensure_ascii=False, indent=0) + "\n"


FILES = {"lines.json": lines_json, "answers.json": answers_json, "names.json": names_json}

if __name__ == "__main__":
    APP_DIR.mkdir(parents=True, exist_ok=True)
    for name, make in FILES.items():
        (APP_DIR / name).write_text(make(), "utf-8")
