"""Arabic character classes used to classify items, check for legacy text (R-05) and build ids.

Item text is always stored exactly as the IDML has it. Everything here normalises
only for comparison, classification and id keys.
"""
from __future__ import annotations

import hashlib
import unicodedata
from collections import Counter

ARABIC_RANGES = ((0x0600, 0x06FF), (0x0750, 0x077F), (0x08A0, 0x08FF))
# Arabic Presentation Forms-A and -B: pre-shaped glyph codes, never what a Unicode
# Uthmani font expects. U+FEFF (zero width no-break space) is not one of them.
PRESENTATION_RANGES = ((0xFB50, 0xFDFF), (0xFE70, 0xFEFE))
PRIVATE_USE_RANGES = ((0xE000, 0xF8FF), (0xF0000, 0xFFFFD), (0x100000, 0x10FFFD))

TATWEEL = "\u0640"
ZWJ, ZWNJ = "\u200d", "\u200c"
# Direction marks and isolates: invisible, trimmed from the ends of an item.
BIDI_CONTROLS = set("\u200e\u200f\u061c\u202a\u202b\u202c\u202d\u202e\u2066\u2067\u2068\u2069")
END_OF_AYAH = "\u06dd"
# Letters that make a long vowel after a harakah (بَا بُو بِي).
MADD_LETTERS = set("\u0627\u0648\u064a\u0649")


def _in(cp: int, ranges) -> bool:
    return any(lo <= cp <= hi for lo, hi in ranges)


def is_arabic(ch: str) -> bool:
    return _in(ord(ch), ARABIC_RANGES)


def is_base_letter(ch: str) -> bool:
    """An Arabic letter that stands on its own (not a harakah or other mark)."""
    return is_arabic(ch) and unicodedata.category(ch) == "Lo"


def is_mark(ch: str) -> bool:
    """A harakah, tanwin, shadda, sukun or Quranic mark that sits on a letter."""
    return is_arabic(ch) and unicodedata.category(ch) in ("Mn", "Mc", "Me")


def is_arabic_digit(ch: str) -> bool:
    return is_arabic(ch) and unicodedata.category(ch) == "Nd"


def is_presentation_form(ch: str) -> bool:
    return _in(ord(ch), PRESENTATION_RANGES)


def is_private_use(ch: str) -> bool:
    return _in(ord(ch), PRIVATE_USE_RANGES)


def is_latin_letter(ch: str) -> bool:
    if not unicodedata.category(ch).startswith("L"):
        return False
    return unicodedata.name(ch, "").startswith("LATIN")


def trim(text: str) -> str:
    """Strip whitespace and invisible direction marks from both ends."""
    start, end = 0, len(text)
    while start < end and (text[start].isspace() or text[start] in BIDI_CONTROLS):
        start += 1
    while end > start and (text[end - 1].isspace() or text[end - 1] in BIDI_CONTROLS):
        end -= 1
    return text[start:end]


def base_letters(text: str) -> list[str]:
    """Base letters as written; a hamza written as alif + U+0654 counts as one letter."""
    return [ch for ch in text if is_base_letter(ch)]


def skeleton(text: str) -> str:
    """Base letters only, after folding presentation forms and ligatures (NFKC).

    Used to compare IDML text with text read back from the PDF, whose glyph codes
    may be presentation forms, in visual order, with harakat dropped or moved.
    """
    return "".join(ch for ch in unicodedata.normalize("NFKC", text) if is_base_letter(ch))


def letter_counter(text: str) -> Counter:
    return Counter(skeleton(text))


def font_looks_arabic(font: str | None, extra_patterns: tuple[str, ...] = ()) -> bool:
    if not font:
        return False
    f = font.lower()
    patterns = (
        "arab", "naskh", "quran", "qur'an", "uthman", "othman", "kfgqpc", "mushaf", "amiri",
        "kufi", "thuluth", "diwani", "ruqa", "nastaliq", "hafs", "warsh", "scheherazade",
        "lotus", "yakout", "badr", "mitra", "nazanin", "madinah", "madina",
    ) + tuple(p.lower() for p in extra_patterns)
    return any(p in f for p in patterns)


def legacy_findings(text: str, font: str | None, extra_font_patterns: tuple[str, ...] = ()) -> list[str]:
    """Reasons to think this text is not real Unicode Arabic (risk R-05). Empty when it looks fine."""
    reasons: list[str] = []
    pua = [ch for ch in text if is_private_use(ch)]
    if pua:
        reasons.append("private-use code points " + _cps(pua) + ": glyph codes of a symbol or old non-Unicode font")
    pres = [ch for ch in text if is_presentation_form(ch)]
    if pres:
        reasons.append("Arabic presentation forms " + _cps(pres) + ": pre-shaped glyph codes, not plain letters")
    bad = [ch for ch in text if ch == "\ufffd" or (unicodedata.category(ch) == "Cc" and ch not in "\t\n\r")]
    if bad:
        reasons.append("control or replacement characters " + _cps(bad))
    latin = [ch for ch in text if is_latin_letter(ch)]
    high_latin1 = [ch for ch in text if 0x80 <= ord(ch) <= 0xFF and not ch.isspace()]
    arabic_letters = base_letters(text)
    if (latin or high_latin1) and arabic_letters:
        reasons.append("Arabic and Latin code points mixed in one item " + _cps(latin + high_latin1))
    elif (latin or high_latin1) and font_looks_arabic(font, extra_font_patterns):
        reasons.append(f"Latin code points {_cps(latin + high_latin1)} set in the Arabic font '{font}': an old font that draws Arabic on Latin codes")
    return reasons


def _cps(chars: list[str], limit: int = 6) -> str:
    seen: list[str] = []
    for ch in chars:
        code = f"U+{ord(ch):04X}"
        if code not in seen:
            seen.append(code)
    more = f" and {len(seen) - limit} more" if len(seen) > limit else ""
    return " ".join(seen[:limit]) + more


# ---- ids -------------------------------------------------------------------------------------

LETTER_SLUGS = {
    "\u0621": "hamza", "\u0622": "alif-madda", "\u0623": "alif-hamza", "\u0624": "waw-hamza",
    "\u0625": "alif-hamza-below", "\u0626": "ya-hamza", "\u0627": "alif", "\u0628": "ba",
    "\u0629": "ta-marbuta", "\u062a": "ta", "\u062b": "tha", "\u062c": "jim", "\u062d": "hha",
    "\u062e": "kha", "\u062f": "dal", "\u0630": "dhal", "\u0631": "ra", "\u0632": "zay",
    "\u0633": "sin", "\u0634": "shin", "\u0635": "sad", "\u0636": "dad", "\u0637": "tta",
    "\u0638": "zza", "\u0639": "ayn", "\u063a": "ghayn", "\u0641": "fa", "\u0642": "qaf",
    "\u0643": "kaf", "\u0644": "lam", "\u0645": "mim", "\u0646": "nun", "\u0647": "ha",
    "\u0648": "waw", "\u0649": "alif-maqsura", "\u064a": "ya", "\u0671": "alif-wasla",
}
MARK_SLUGS = {
    "\u064b": "fathatan", "\u064c": "dammatan", "\u064d": "kasratan", "\u064e": "fatha",
    "\u064f": "damma", "\u0650": "kasra", "\u0651": "shadda", "\u0652": "sukun",
    "\u0653": "madda", "\u0654": "hamza-above", "\u0655": "hamza-below", "\u0670": "dagger-alif",
    TATWEEL: "tatweel", ZWJ: "zwj", ZWNJ: "zwnj",
}
MAX_SLUG = 40


def id_key(text: str) -> str:
    """What makes two items 'the same text' for ids: NFC, with runs of whitespace as one space.

    Tatweel and ZWJ are kept: they select a letter's positional form (بـ ـبـ ـب).
    """
    return " ".join(unicodedata.normalize("NFC", text).split())


def slug(text: str) -> str:
    """A readable ASCII name for the text, e.g. بَ -> 'ba-fatha'. Long text ends in a short hash."""
    parts: list[str] = []
    for ch in id_key(text):
        if ch == " ":
            parts.append("_")
        elif ch in LETTER_SLUGS:
            parts.append(LETTER_SLUGS[ch])
        elif ch in MARK_SLUGS:
            parts.append(MARK_SLUGS[ch])
        else:
            parts.append(f"u{ord(ch):04x}")
    s = "-".join(parts).replace("-_-", "_")
    if len(s) <= MAX_SLUG:
        return s
    digest = hashlib.sha1(id_key(text).encode("utf-8")).hexdigest()[:8]
    cut = s[: MAX_SLUG - 9]
    if "-" in cut:
        cut = cut[: cut.rindex("-")]
    return f"{cut}-{digest}"
