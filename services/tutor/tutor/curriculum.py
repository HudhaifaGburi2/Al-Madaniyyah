"""What Bab 1 of القاعدة المدنية teaches, copied from the book's own pages.

Letter names: page 11 (for the teacher) and page 14. Lessons 1 to 5: pages 15 to 20.
Nothing here is written by a model. A Qaida teacher signs it off (tracker G-17).
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class Letter:
    id: str
    glyph: str
    name: str      # as the child reads it in lesson 1 (page 11)
    after_harf: str  # after the word حرف: "حَرْفَ الْبَاءِ"
    lesson: int = 1


LETTERS: tuple[Letter, ...] = (
    Letter("alif", "ا", "أَلِفْ", "الْأَلِفِ"),
    Letter("ba", "ب", "بَاءْ", "الْبَاءِ"),
    Letter("ta", "ت", "تَاءْ", "التَّاءِ"),
    Letter("tha", "ث", "ثَاءْ", "الثَّاءِ"),
    Letter("jim", "ج", "جِيمْ", "الْجِيمِ"),
    Letter("hha", "ح", "حَاءْ", "الْحَاءِ"),
    Letter("kha", "خ", "خَاءْ", "الْخَاءِ"),
    Letter("dal", "د", "دَالْ", "الدَّالِ"),
    Letter("dhal", "ذ", "ذَالْ", "الذَّالِ"),
    Letter("ra", "ر", "رَاءْ", "الرَّاءِ"),
    Letter("zay", "ز", "زَايْ", "الزَّايِ"),
    Letter("sin", "س", "سِينْ", "السِّينِ"),
    Letter("shin", "ش", "شِينْ", "الشِّينِ"),
    Letter("sad", "ص", "صَادْ", "الصَّادِ"),
    Letter("dad", "ض", "ضَادْ", "الضَّادِ"),
    Letter("tta", "ط", "طَاءْ", "الطَّاءِ"),
    Letter("zza", "ظ", "ظَاءْ", "الظَّاءِ"),
    Letter("ayn", "ع", "عَيْنْ", "الْعَيْنِ"),
    Letter("ghayn", "غ", "غَيْنْ", "الْغَيْنِ"),
    Letter("fa", "ف", "فَاءْ", "الْفَاءِ"),
    Letter("qaf", "ق", "قَافْ", "الْقَافِ"),
    Letter("kaf", "ك", "كَافْ", "الْكَافِ"),
    Letter("lam", "ل", "لَامْ", "اللَّامِ"),
    Letter("mim", "م", "مِيمْ", "الْمِيمِ"),
    Letter("nun", "ن", "نُونْ", "النُّونِ"),
    Letter("ha", "ه", "هَاءْ", "الْهَاءِ"),
    Letter("waw", "و", "وَاوْ", "الْوَاوِ"),
    Letter("ya", "ي", "يَاءْ", "الْيَاءِ"),
    # Lessons 3, 4 and 5 (pages 14 and 20).
    Letter("hamza", "ء", "هَمْزَةْ", "الْهَمْزَةِ", 3),
    Letter("hamza-mamduda", "آ", "هَمْزَةٌ مَمْدُودَةْ", "الْهَمْزَةِ الْمَمْدُودَةِ", 4),
    Letter("alif-maqsura", "ى", "أَلِفٌ مَقْصُورَةْ", "الْأَلِفِ الْمَقْصُورَةِ", 5),
)

BY_ID: dict[str, Letter] = {x.id: x for x in LETTERS}
