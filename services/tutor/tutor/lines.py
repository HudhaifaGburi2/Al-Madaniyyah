"""Every sentence the tutor can say. There is no other source of speech.

A model never writes a sentence for a child. It only tells us which of a few meanings
it heard (tutor/understand.py); tutor/family.py and tutor/ask.py then pick a line from
this file. So a reply outside القاعدة المدنية is not blocked: it does not exist.

A line is a list of parts, and each part is one recorded clip:
- a fixed phrase, in a form for a boy and a form for a girl where Arabic needs it;
- {letter}: a letter as said after the word حرف;
- {ya_name}: "يَا" and the child's name.
"""

from __future__ import annotations

import re
from dataclasses import dataclass

from .curriculum import BY_ID, LETTERS

FORMS = ("m", "f")


@dataclass(frozen=True)
class Line:
    id: str
    m: str
    f: str | None = None   # None: the same words for a boy and a girl
    source: str = ""       # the page it comes from, or who asked for it

    def text(self, form: str) -> str:
        return self.f if form == "f" and self.f else self.m

    @property
    def needs_letter(self) -> bool:
        return "{letter}" in self.m


_ALL = (
    # Lessons
    Line("repeat", "اسْتَمِعْ، ثُمَّ قُلْ مِثْلَهُ.", "اسْتَمِعِي، ثُمَّ قُولِي مِثْلَهُ.", "ص ١٤"),
    Line("find", "أَيْنَ حَرْفُ {letter}؟", None, "Hg"),
    Line("draw", "ارْسُمْ حَرْفَ {letter}، {ya_name}.", "ارْسُمِي حَرْفَ {letter}، {ya_name}.", "Hg"),
    Line("draw_again", "ارْسُمْهُ مَرَّةً أُخْرَى.", "ارْسُمِيهِ مَرَّةً أُخْرَى.", "Hg"),
    Line("praise", "بَارَكَ اللَّهُ فِيكَ {ya_name}، أَحْسَنْتَ!",
         "بَارَكَ اللَّهُ فِيكِ {ya_name}، أَحْسَنْتِ!", "Hg"),
    Line("try_again", "لَا بَأْسَ. اسْتَمِعْ مَرَّةً أُخْرَى.", "لَا بَأْسَ. اسْتَمِعِي مَرَّةً أُخْرَى.", "G-08"),
    Line("same_letter", "تَغَيَّرَ شَكْلُهُ، وَاسْمُهُ وَاحِدٌ: حَرْفُ {letter}.", None, "ص ١٤، الدرس الثاني"),
    Line("review", "هَيَّا نُرَاجِعْ مَا تَعَلَّمْنَاهُ.", None, "Hg"),
    # Answers from the book
    Line("this_is", "هَذَا حَرْفُ {letter}.", None, "ص ١١"),
    Line("how_many", "عَدَدُ الْحُرُوفِ ثَمَانِيَةٌ وَعِشْرُونَ حَرْفًا.", None, "ص ١١"),
    Line("only_qaida", "أَنَا أُعَلِّمُ الْقَاعِدَةَ الْمَدَنِيَّةَ فَقَطْ. هَيَّا نَعُودُ إِلَى دَرْسِنَا.", None, "Hg"),
    Line("grown_up", "نَادِ أَبَاكَ أَوْ أُمَّكَ الْآنَ، وَأَخْبِرْهُمَا.", "نَادِي أَبَاكِ أَوْ أُمَّكِ الْآنَ، وَأَخْبِرِيهِمَا.", "safety"),
    Line("not_heard", "لَمْ أَسْمَعْ جَيِّدًا. قُلْهَا مَرَّةً أُخْرَى.", "لَمْ أَسْمَعْ جَيِّدًا. قُولِيهَا مَرَّةً أُخْرَى.", "G-08"),
    # Family session. The grown-up judges the reading; the tutor never does.
    Line("fam_hello", "السَّلَامُ عَلَيْكُمْ. أَنَا مُعَلِّمٌ آلِيٌّ لِلْقَاعِدَةِ الْمَدَنِيَّةِ. هَلْ مَعَكَ أَحَدٌ كَبِيرٌ مِنْ أَهْلِكَ، {ya_name}؟",
         "السَّلَامُ عَلَيْكُمْ. أَنَا مُعَلِّمَةٌ آلِيَّةٌ لِلْقَاعِدَةِ الْمَدَنِيَّةِ. هَلْ مَعَكِ أَحَدٌ كَبِيرٌ مِنْ أَهْلِكِ، {ya_name}؟", "Hg"),
    Line("fam_call", "نَادِ أَحَدًا كَبِيرًا مِنْ أَهْلِكَ. هَلْ حَضَرَ؟", "نَادِي أَحَدًا كَبِيرًا مِنْ أَهْلِكِ. هَلْ حَضَرَ؟", "Hg"),
    Line("fam_later", "لَا بَأْسَ. نَجْتَمِعُ حِينَ يَكُونُ مَعَكَ أَحَدٌ مِنْ أَهْلِكَ.",
         "لَا بَأْسَ. نَجْتَمِعُ حِينَ يَكُونُ مَعَكِ أَحَدٌ مِنْ أَهْلِكِ.", "Hg"),
    Line("fam_welcome", "أَهْلًا بِكُمْ جَمِيعًا.", None, "Hg"),
    Line("fam_read", "افْتَحُوا الْكِتَابَ مَعًا، وَأَشِيرُوا إِلَى حَرْفِ {letter}، وَاقْرَؤُوا اسْمَهُ. هَلْ كَانَتِ الْقِرَاءَةُ صَحِيحَةً؟", None, "ص ١٥"),
    Line("fam_again", "لَا بَأْسَ. اسْتَمِعُوا إِلَى حَرْفِ {letter}، ثُمَّ قُولُوهُ مَعًا. هَلْ صَارَتِ الْقِرَاءَةُ صَحِيحَةً؟", None, "ص ١٤"),
    Line("fam_well_done", "بَارَكَ اللَّهُ فِيكُمْ.", None, "Hg"),
    Line("fam_draw", "الْآنَ خُذُوا وَرَقَةً، وَارْسُمُوا حَرْفَ {letter} مَعًا. هَلِ انْتَهَيْتُمْ؟", None, "Hg"),
    # The family step of a letter in the app: the grown-up reads, then the child.
    Line("fam_next", "هَلْ مَعَكَ أَحَدٌ كَبِيرٌ مِنْ أَهْلِكَ الْآنَ، {ya_name}؟", "هَلْ مَعَكِ أَحَدٌ كَبِيرٌ مِنْ أَهْلِكِ الْآنَ، {ya_name}؟", "Hg"),
    Line("fam_child", "الْآنَ دَوْرُكَ {ya_name}. اقْرَأِ اسْمَ حَرْفِ {letter}، وَيَسْمَعُكَ مَنْ مَعَكَ. هَلْ كَانَتِ الْقِرَاءَةُ صَحِيحَةً؟",
         "الْآنَ دَوْرُكِ {ya_name}. اقْرَئِي اسْمَ حَرْفِ {letter}، وَيَسْمَعُكِ مَنْ مَعَكِ. هَلْ كَانَتِ الْقِرَاءَةُ صَحِيحَةً؟", "Hg"),
    Line("fam_grown", "دَوْرُ الْكَبِيرِ. اقْرَأِ اسْمَ حَرْفِ {letter}، ثُمَّ يُعَادُ مَعًا. هَلْ كَانَتِ الْقِرَاءَةُ صَحِيحَةً؟", None, "Hg"),
    # Things to do together after reading (app/lib/tutor/family_session.dart picks them).
    Line("fam_teach", "الْآنَ أَنْتَ الْمُعَلِّمُ، {ya_name}. أَشِرْ إِلَى حَرْفٍ بَعْدَ حَرْفٍ، وَيَقْرَؤُهُ مَنْ مَعَكَ. هَلِ انْتَهَيْتُمْ؟",
         "الْآنَ أَنْتِ الْمُعَلِّمَةُ، {ya_name}. أَشِيرِي إِلَى حَرْفٍ بَعْدَ حَرْفٍ، وَيَقْرَؤُهُ مَنْ مَعَكِ. هَلِ انْتَهَيْتُمْ؟", "Hg"),
    Line("fam_point", "يَقُولُ الْكَبِيرُ اسْمَ حَرْفٍ، وَتَضَعُ أَنْتَ إِصْبَعَكَ عَلَيْهِ. ثُمَّ تَبَادَلُوا الْأَدْوَارَ. هَلِ انْتَهَيْتُمْ؟",
         "يَقُولُ الْكَبِيرُ اسْمَ حَرْفٍ، وَتَضَعِينَ أَنْتِ إِصْبَعَكِ عَلَيْهِ. ثُمَّ تَبَادَلُوا الْأَدْوَارَ. هَلِ انْتَهَيْتُمْ؟", "Hg"),
    Line("fam_palm", "ارْسُمْ حَرْفًا بِإِصْبَعِكَ فِي كَفِّ مَنْ مَعَكَ، لِيَعْرِفَ مَا هُوَ. ثُمَّ تَبَادَلُوا الْأَدْوَارَ. هَلِ انْتَهَيْتُمْ؟",
         "ارْسُمِي حَرْفًا بِإِصْبَعِكِ فِي كَفِّ مَنْ مَعَكِ، لِيَعْرِفَ مَا هُوَ. ثُمَّ تَبَادَلُوا الْأَدْوَارَ. هَلِ انْتَهَيْتُمْ؟", "Hg"),
    Line("fam_shapes", "خُذُوا وَرَقَةً، وَلْيَرْسُمْ كُلُّ وَاحِدٍ مِنْكُمْ شَكْلًا مِنْ أَشْكَالِ حَرْفِ {letter}. هَلِ انْتَهَيْتُمْ؟", None, "Hg"),
    Line("fam_search", "افْتَحُوا الْكِتَابَ، وَابْحَثُوا مَعًا فِي الصَّفْحَةِ عَنْ حَرْفِ {letter}. هَلِ انْتَهَيْتُمْ؟", None, "Hg"),
    Line("fam_show", "عَلِّمْ مَنْ مَعَكَ كَيْفَ يُرْسَمُ حَرْفُ {letter}، ثُمَّ ارْسُمُوهُ مَعًا. هَلِ انْتَهَيْتُمْ؟",
         "عَلِّمِي مَنْ مَعَكِ كَيْفَ يُرْسَمُ حَرْفُ {letter}، ثُمَّ ارْسُمُوهُ مَعًا. هَلِ انْتَهَيْتُمْ؟", "Hg"),
    Line("fam_thank", "اشْكُرْ مَنْ جَلَسَ مَعَكَ، {ya_name}.", "اشْكُرِي مَنْ جَلَسَ مَعَكِ، {ya_name}.", "Hg"),
    Line("fam_wait", "خُذُوا وَقْتَكُمْ. هَلِ انْتَهَيْتُمْ؟", None, "Hg"),
    Line("fam_bye", "بَارَكَ اللَّهُ فِيكُمْ. إِلَى اللِّقَاءِ فِي الدَّرْسِ الْقَادِمِ.", None, "Hg"),
)

LINES: dict[str, Line] = {x.id: x for x in _ALL}

# A name is one or two words of Arabic or Latin letters. Anything else is not spoken.
_NAME = re.compile(r"^[^\W\d_]{2,15}(?: [^\W\d_]{2,15})?$")
_NAME_SCRIPT = re.compile(r"^[A-Za-zÀ-ɏء-يٱ-ۓ ]+$")
_MARKS = re.compile(r"[\u0610-\u061a\u064b-\u065f\u0670\u0640]")


def clean_name(raw: object) -> str | None:
    if not isinstance(raw, str):
        return None
    name = " ".join(_MARKS.sub("", raw).split())
    return name if _NAME.match(name) and _NAME_SCRIPT.match(name) else None


def render(line_id: str, letter: str | None = None, name: str | None = None, form: str = "m") -> str:
    """The sentence in full. Raises KeyError or ValueError rather than say anything unplanned."""
    line = LINES[line_id]
    if form not in FORMS:
        raise ValueError("form")
    if line.needs_letter and letter not in BY_ID:
        raise ValueError("letter")
    text = line.text(form)
    if line.needs_letter:
        text = text.replace("{letter}", BY_ID[letter].after_harf)  # type: ignore[index]
    safe = clean_name(name)
    text = text.replace("{ya_name}", f"يَا {safe}" if safe else "")
    text = re.sub(r"\s+([،؟!.])", r"\1", text)
    return re.sub(r"،+([،؟!.])", r"\1", " ".join(text.split()))


def plain(text: str) -> str:
    """Letters only, to compare sentences whatever happened to their marks and spacing."""
    return "".join(ch for ch in _MARKS.sub("", text) if ch.isalnum())


def all_sentences(name: str | None, form: str) -> dict[str, tuple[str, str | None]]:
    """plain(sentence) -> (line id, letter id) for everything the tutor could say."""
    out: dict[str, tuple[str, str | None]] = {}
    for line in _ALL:
        for letter in ([x.id for x in LETTERS] if line.needs_letter else [None]):
            out[plain(render(line.id, letter, name, form))] = (line.id, letter)
    return out
