"""Decide an item's kind, or say plainly why it cannot be decided.

The rules (docs/content-format.md names the kinds but does not define them):
- letter:   exactly one base letter and no harakat (a tatweel for a joined form is allowed).
- syllable: exactly one base letter carrying harakat, tanwin, shadda, sukun or a Quranic mark.
- word:     two or more base letters with no space.
- ayah:     only when a style rule says so.
- One letter with a harakah followed by a madd letter (بَا بُو بِي) could be a syllable or a
  word: the [classify] madd setting decides, and by default ("ask") it is left out and listed.
Anything else (no Arabic letter, digits, an end-of-ayah sign, several words in one item,
Latin or other characters) is left out and listed in the report, never guessed.
"""
from __future__ import annotations

from dataclasses import dataclass

from . import arabic

ALLOWED_EXTRA = {arabic.TATWEEL, arabic.ZWJ, arabic.ZWNJ} | arabic.BIDI_CONTROLS


@dataclass(frozen=True)
class Verdict:
    kind: str | None      # None: left out
    rule: str             # which rule decided, for the report
    category: str = ""    # when left out: "unclassified" or "not-arabic"


def classify(text: str, forced_kind: str | None = None, madd: str = "ask") -> Verdict:
    letters = arabic.base_letters(text)
    marks = [ch for ch in text if arabic.is_mark(ch)]
    has_space = any(ch.isspace() for ch in text)
    numbers = [ch for ch in text if arabic.is_arabic_digit(ch) or ch.isdigit()]
    ayah_sign = arabic.END_OF_AYAH in text
    other = sorted({ch for ch in text
                    if not (arabic.is_base_letter(ch) or arabic.is_mark(ch) or ch.isspace() or ch in ALLOWED_EXTRA
                            or ch in numbers or ch == arabic.END_OF_AYAH)})

    if not letters:
        return Verdict(None, "no Arabic letter in it", "not-arabic")
    if other:
        return Verdict(None, "has characters that are not Arabic letters or harakat: "
                       + " ".join(f"U+{ord(c):04X}" for c in other), "unclassified")

    if forced_kind:
        problem = None
        if forced_kind == "letter" and len(letters) != 1:
            problem = f"a style says letter but it has {len(letters)} letters"
        elif forced_kind == "syllable" and (len(letters) > 3 or has_space):
            problem = "a style says syllable but it has a space or more than 3 letters"
        elif forced_kind == "word" and has_space:
            problem = "a style says word but it has a space"
        elif forced_kind != "ayah" and (numbers or ayah_sign):
            problem = f"a style says {forced_kind} but it has an ayah number or end-of-ayah sign"
        if problem:
            return Verdict(None, problem, "unclassified")
        return Verdict(forced_kind, f"style rule: {forced_kind}")

    if numbers or ayah_sign:
        return Verdict(None, "has an ayah number or end-of-ayah sign: mark ayat with a style rule (kind = \"ayah\")", "unclassified")
    if has_space:
        return Verdict(None, "several words in one item: use split = \"token\", or mark ayat with a style rule", "unclassified")
    if len(letters) == 1:
        return Verdict("syllable", "one letter with harakat") if marks else Verdict("letter", "one letter, no harakat")
    if len(letters) == 2 and letters[1] in arabic.MADD_LETTERS and _has_mark_before(text, letters[1]):
        if madd == "ask":
            return Verdict(None, "letter + madd letter: syllable or word? set [classify] madd in the config", "unclassified")
        return Verdict(madd, f"letter + madd letter, config says {madd}")
    return Verdict("word", f"{len(letters)} letters")


def _has_mark_before(text: str, madd_letter: str) -> bool:
    idx = text.rfind(madd_letter)
    return any(arabic.is_mark(ch) for ch in text[:idx])
