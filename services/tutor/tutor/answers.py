"""What the tutor can answer a grown-up: the book's own words, page by page.

`ar` is copied from the book. `en` is our translation, not the author's. A language
model only picks which of these fits the question (tutor/understand.py); it writes
nothing. The app holds the same texts and shows only ids it knows.
"""

from __future__ import annotations

from dataclasses import dataclass

from .curriculum import LETTERS


@dataclass(frozen=True)
class Answer:
    id: str
    page: int | None      # None: said by the app, not by the book
    about_ar: str         # the question, as a grown-up would ask it
    about_en: str
    ar: str
    en: str
    suggest: bool = False  # shown as a ready question; its answer works with no internet


_BOOK = (
    Answer("lesson1", 14, "كيف أعلّم طفلي الدرس الأول؟", "How do I teach lesson 1?",
           "يَقْرَأُ الطَّالِبُ اسْمَ الْحَرْفِ، كَمَا هُوَ مُبَيَّنٌ فِي التَّمْهِيدِ «ص ١١».\nمِثَالُ ذَلِكَ: حَرْفُ: «ا»: يَقْرَؤُهُ «أَلِف»، وَحَرْفُ: «ب»: يَقْرَؤُهُ «بَاء»، وَحَرْفُ: «ج»: يَقْرَؤُهُ «جِيم»، وَحَرْفُ: «ز»: يَقْرَؤُهُ «زَاي»، وَهَكَذَا.",
           "The student reads the letter's name, as shown on page 11. For example, «ا» is read «أَلِف», «ب» is read «بَاء», «ج» is read «جِيم», «ز» is read «زَاي», and so on.", True),
    Answer("lesson2", 14, "كيف أعلّم طفلي أشكال الحروف؟", "How do I teach the letters' shapes?",
           "يَقْرَأُ اسْمَ الْحَرْفِ بِاخْتِلَافِ شَكْلِهِ، كَمَا هُوَ مُبَيَّنٌ فِي التَّمْهِيدِ «ص ١١».\nمِثَالُ ذَلِكَ: حَرْفُ الْجِيمِ وَسَطَ الْكَلِمَةِ وَآخِرَهَا «ـجـ - ـج»: يَقْرَؤُهُ «جِيم»، وَهَكَذَا.",
           "The student reads the letter's name whatever its shape. For example, jim in the middle and at the end of a word, «ـجـ - ـج», is read «جِيم», and so on.", True),
    Answer("where_in_word", 14, "هل أقول لطفلي إن الحرف في أول الكلمة أو آخرها؟", "Should I say the letter is at the start or end of a word?",
           "لَا يُقَالُ لِلطَّالِبِ فِي هَذَا الدَّرْسِ: إِنَّ هَذَا الْحَرْفَ يَكُونُ فِي أَوَّلِ الْكَلِمَةِ، أَوْ آخِرِهَا؛ وَإِنَّمَا يُكْتَفَى بِمَعْرِفَةِ قِرَاءَةِ اسْمِ الْحَرْفِ أَيّاً كَانَ مَوْضِعُهُ، وَعَلَى اخْتِلَافِ شَكْلِهِ.",
           "In this lesson the student is not told that a letter comes at the start or end of a word. It is enough to read the letter's name wherever it is and whatever its shape.", True),
    Answer("lesson3", 14, "كيف يقرأ طفلي الهمزة؟", "How does my child read the hamza?",
           "الْهَمْزَةُ بِاخْتِلَافِ مَوَاضِعِهَا - سَوَاءً كَانَتْ عَلَى السَّطْرِ، أَوْ فَوْقَ الْأَلِفِ، أَوْ تَحْتَهُ، أَوْ فَوْقَ الْوَاوِ، أَوْ فَوْقَ الْيَاءِ «ء - أ - إ - ؤ - ئـ - ئ» -: يَقْرَؤُهَا فِي هَذَا الدَّرْسِ «هَمْزَة»، وَفِي بَقِيَّةِ الدُّرُوسِ يَقْرَؤُهَا بِصَوْتِهَا: «ءَ».",
           "Wherever the hamza sits, on the line, above or below the alif, above the waw or above the ya, it is read «هَمْزَة» in this lesson. In the other lessons it is read by its sound: «ءَ».", True),
    Answer("lesson4", 14, "كيف يقرأ طفلي الهمزة الممدودة؟", "How does my child read the long hamza?",
           "الْهَمْزَةُ الْمَمْدُودَةُ: تُكْتَبُ أَلِفاً عَلَيْهَا عَلَامَةُ الْمَدِّ «آ».\nيَقْرَأُ اسْمَهَا فِي هَذَا الدَّرْسِ «هَمْزَةٌ مَمْدُودَة»، وَفِي بَقِيَّةِ الدُّرُوسِ يَقْرَؤُهَا بِصَوْتِهَا «آ».",
           "The long hamza is written as an alif with the madd sign: «آ». In this lesson its name is read, «هَمْزَةٌ مَمْدُودَة». In the other lessons it is read by its sound: «آ».", True),
    Answer("madda_cases", 14, "متى تُكتب الهمزة الممدودة؟", "When is the long hamza written?",
           "١- إِذَا كَانَ فِي أَوَّلِ الْكَلِمَةِ هَمْزَةٌ مَفْتُوحَةٌ وَبَعْدَهَا هَمْزَةٌ سَاكِنَةٌ، مِثْلَ: «أَأْسَى»: فَإِنَّهَا تُكْتَبُ «آسَى».\n٢- إِذَا كَانَ فِي أَوَّلِ الْكَلِمَةِ هَمْزَةٌ مَفْتُوحَةٌ وَبَعْدَهَا أَلِفُ مَدٍّ سَاكِنَةٌ، مِثْلَ: «أَاذَانٌ»: فَإِنَّهَا تُكْتَبُ «آذَانٌ»، أَوْ فِي وَسَطِ الْكَلِمَةِ، مِثْلَ: «رَأَاهُ»: فَإِنَّهَا تُكْتَبُ «رَآهُ»، وَمِثْلَ: «قُرْءَانٌ»: فَإِنَّهَا تُكْتَبُ «قُرْآنٌ».",
           "1. When a word starts with a hamza with fatha followed by a still hamza: «أَأْسَى» is written «آسَى».\n2. When a hamza with fatha is followed by a long alif, at the start of a word («أَاذَانٌ» is written «آذَانٌ») or in the middle («رَأَاهُ» is written «رَآهُ», «قُرْءَانٌ» is written «قُرْآنٌ»)."),
    Answer("lesson5", 14, "ما الألف المقصورة؟", "What is the short alif (alif maqsura)?",
           "الْأَلِفُ الْمَقْصُورَةُ: تُكْتَبُ يَاءً فِي آخِرِ الْكَلِمَةِ بِغَيْرِ نُقْطَتَيْنِ «ى».\nيَقْرَأُ اسْمَهَا فِي هَذَا الدَّرْسِ «أَلِفٌ مَقْصُورَةٌ»، وَفِي بَقِيَّةِ الدُّرُوسِ يَقْرَؤُهَا بِصَوْتِهَا «ا».",
           "It is written as a ya without two dots at the end of a word: «ى». In this lesson its name is read, «أَلِفٌ مَقْصُورَةٌ». In the other lessons it is read by its sound: «ا».", True),
    Answer("letters", 11, "كم عدد الحروف؟", "How many letters are there?",
           "عَدَدُ الْحُرُوفِ «٢٨» حَرْفاً، وَكُلُّ حَرْفٍ لَهُ رَسْمٌ وَاسْمٌ وَصَوْتٌ.",
           "There are 28 letters. Each has a written form, a name and a sound.", True),
    Answer("names_ending", 11, "كيف يُنطق آخر اسم الحرف؟", "How is the end of a letter's name read?",
           "أَسْمَاءُ الْحُرُوفِ تُقْرَأُ بِسُكُونِ الْحَرْفِ الْأَخِيرِ، وَمَعَ الْوَصْلِ؛ بِالتَّنْوِينِ الْمَرْفُوعِ.",
           "Letters' names are read with a still last letter, and when joined to what follows, with tanween damm."),
    Answer("alif_sound", 11, "ما صوت الألف؟", "What sound does the alif make?",
           "الْأَلِفُ حَرْفٌ لَيِّنٌ سَاكِنٌ، مَفْتُوحٌ مَا قَبْلَهُ؛ لِذَا لَا يَظْهَرُ صَوْتُهُ إِلَّا إِذَا قُرِئَ مَعَ حَرْفٍ قَبْلَهُ، مِثْلَ: «بَا - تَا»، وَصَوْتُهُ بِمِقْدَارِ حَرَكَتَيْنِ.",
           "The alif is a soft, still letter after a fatha, so its sound is only heard with a letter before it, as in «بَا - تَا». It lasts two counts."),
    Answer("sound_length", 11, "كم يطول صوت الحرف؟", "How long is a letter's sound?",
           "صَوْتُ الْبَاءِ بِمِقْدَارِ حَرَكَةٍ وَاحِدَةٍ، وَكَذَا بَقِيَّةُ الْحُرُوفِ بَعْدَهُ.",
           "The sound of ba lasts one count, and so do the letters after it."),
    Answer("bab1_goals", 13, "ماذا سيتقن طفلي في الباب الأول؟", "What will my child learn in the first chapter?",
           "بَعْدَ الِانْتِهَاءِ مِنْ هَذَا الْبَابِ يُصْبِحُ الطَّالِبُ قَادِراً - بِإِذْنِ اللَّهِ - عَلَى أَنْ:\n• يَتَعَرَّفَ عَلَى الْحُرُوفِ الْهِجَائِيَّةِ.\n• يَقْرَأَ الْحُرُوفَ الْهِجَائِيَّةَ قِرَاءَةً صَحِيحَةً.\n• يَتَعَرَّفَ عَلَى أَشْكَالِ الْحُرُوفِ الْهِجَائِيَّةِ.\n• يَقْرَأَ الْحُرُوفَ الْهِجَائِيَّةَ بِأَشْكَالِهَا الْمُخْتَلِفَةِ.\n• يَتَعَرَّفَ عَلَى الْهَمْزَةِ بِأَشْكَالِهَا وَيَقْرَأَهَا.\n• يَتَعَرَّفَ عَلَى الْهَمْزَةِ الْمَمْدُودَةِ وَيَقْرَأَهَا.\n• يَتَعَرَّفَ عَلَى الْأَلِفِ الْمَقْصُورَةِ وَيَقْرَأَهَا.",
           "After this chapter the student will, God willing, be able to:\n• know the letters\n• read them correctly\n• know their shapes\n• read them in their different shapes\n• know and read the hamza in its shapes\n• know and read the long hamza\n• know and read the short alif.", True),
    Answer("chapters", 10, "ما أبواب القاعدة المدنية؟", "What are the book's chapters?",
           "١- الْحُرُوفُ الْهِجَائِيَّةُ.\n٢- الْحُرُوفُ مَعَ الْحَرَكَاتِ وَالسُّكُونِ.\n٣- الْحُرُوفُ مَعَ التَّنْوِينِ.\n٤- الْحُرُوفُ مَعَ الشَّدَّةِ وَالْحَرَكَاتِ.\n٥- الْحُرُوفُ مَعَ الشَّدَّةِ وَالتَّنْوِينِ.\n٦- هَمْزَةُ الْقَطْعِ وَهَمْزَةُ الْوَصْلِ.\n٧- الْمَدُّ الطَّبِيعِيُّ.\n٨- الْأَلِفُ بَعْدَ وَاوِ الْجَمَاعَةِ.\n٩- التَّاءُ الْمَرْبُوطَةُ.\n١٠- اللَّامُ الْقَمَرِيَّةُ وَاللَّامُ الشَّمْسِيَّةُ.\n١١- قِرَاءَةُ الْكَلِمَاتِ.\n١٢- مُصْطَلَحَاتُ رَسْمِ الْمُصْحَفِ.\n١٣- الْأَرْقَامُ.",
           "1. The letters\n2. Letters with short vowels and sukun\n3. Letters with tanween\n4. Letters with shadda and short vowels\n5. Letters with shadda and tanween\n6. The cutting and joining hamza\n7. Natural madd\n8. The alif after the plural waw\n9. The tied ta\n10. The moon and sun lam\n11. Reading words\n12. The signs of the Mushaf's script\n13. Numbers"),
    Answer("order", 6, "لماذا رُتبت الدروس هكذا؟", "Why are the lessons in this order?",
           "رَاعَيْتُ فِي تَرْتِيبِ الْكِتَابِ: التَّسَلْسُلَ الذِّهْنِيَّ، وَالتَّدَرُّجَ فِي التَّعْلِيمِ.\nرَبَطْتُ الدُّرُوسَ بَعْضَهَا بِبَعْضٍ؛ لِيَسْتَحْضِرَ الطَّالِبُ مَا سَبَقَ أَخْذُهُ.",
           "The author ordered the book in a logical sequence, step by step, and linked the lessons to each other so the student recalls what came before."),
    Answer("why_separate", 6, "لماذا للهمزة والألف المقصورة دروس مستقلة؟", "Why do the hamza and short alif have their own lessons?",
           "«الْهَمْزَةُ»؛ لِكَوْنِهَا دَائِرَةً بَيْنَ الْحَرْفِ وَالْحَرَكَةِ، وَلَا تَكُونُ إِلَّا بَعْدَ حُرُوفِ الْعِلَّةِ أَوْ مَعَهَا غَالِباً.\n«الْهَمْزَةُ الْمَمْدُودَةُ»؛ لِاجْتِمَاعِ هَمْزَتَيْنِ فِيهَا، أَوْ هَمْزَةٍ وَأَلِفٍ.\n«الْأَلِفُ الْمَقْصُورَةُ»؛ لِشَبَهِهَا بِالْيَاءِ فِي رَسْمِهَا.",
           "The hamza, because it stands between a letter and a vowel, and mostly comes after or with the weak letters. The long hamza, because it joins two hamzas, or a hamza and an alif. The short alif, because it is written like a ya."),
    Answer("listening", 7, "ما فائدة الاستماع إلى التسجيل؟", "Why listen to the recordings?",
           "جَعَلْتُ لِلْكِتَابِ تَطْبِيقاً إِلِكْتُرُونِيّاً، مَعَ تَسْجِيلٍ صَوْتِيٍّ لِحُرُوفِهِ وَكَلِمَاتِهِ؛ لِيُحَقِّقَ الطَّالِبُ بِذَلِكَ مَهَارَةَ السَّمَاعِ، وَيَقْرَأَ قِرَاءَةً صَحِيحَةً.",
           "The author made recordings of the book's letters and words so the student gains the skill of listening and reads correctly."),
    Answer("writing", 7, "هل يتعلم طفلي الكتابة أيضًا؟", "Does my child learn to write too?",
           "وَضَعْتُ مَعَ هَذَا الْكِتَابِ كِتَاباً خَاصّاً بِالْكِتَابَةِ، سَمَّيْتُهُ: (الْقَاعِدَةُ الْمَدَنِيَّةُ - تَعْلِيمُ الْكِتَابَةِ لِلْمُبْتَدِئِينَ -)؛ لِيَجْمَعَ الطَّالِبُ بَيْنَ مَهَارَتَيِ الْقِرَاءَةِ وَالْكِتَابَةِ.",
           "The author wrote a separate book for writing, to go with this one, so the student gains both reading and writing."),
    Answer("examples", 7, "من أين أمثلة الكتاب؟", "Where do the book's examples come from?",
           "قَصَرْتُ الْأَمْثِلَةَ عَلَى كَلِمَاتِ الْقُرْآنِ الْكَرِيمِ وَالسُّنَّةِ النَّبَوِيَّةِ؛ لِكَوْنِهِمَا أَصْلَ اللُّغَةِ.\nرَاعَيْتُ فِي اخْتِيَارِ الْأَمْثِلَةِ: أَنْ تَكُونَ سَهْلَةَ الْقِرَاءَةِ وَالْفَهْمِ، وَاضِحَةَ الْمَعْنَى.",
           "Only from words of the Noble Quran and the Prophet's Sunnah, chosen to be easy to read and understand."),
    Answer("vowels_order", 7, "بأي حركة نبدأ؟", "Which short vowel comes first?",
           "بَدَأْتُ الدُّرُوسَ بِالْفَتْحَةِ، ثُمَّ الْكَسْرَةِ، فَالضَّمَّةِ - لِأَنَّ الْفَتْحَ أَخَفُّ الْحَرَكَاتِ وَيَلِيهِ الْكَسْرُ -، ثُمَّ أَتْبَعْتُهَا بِالسُّكُونِ.",
           "Fatha, then kasra, then damma, because fatha is the lightest and kasra comes next. Sukun follows them."),
    Answer("features", 8, "بمَ تتميز القاعدة المدنية؟", "What is special about this book?",
           "• شَامِلَةٌ لِقَوَاعِدِ الْقِرَاءَةِ.\n• الْيُسْرُ وَالسُّهُولَةُ فِي تَعَلُّمِ الْقِرَاءَةِ.\n• التَّدَرُّجُ فِي تَعَلُّمِ الْقِرَاءَةِ.\n• أَمْثِلَتُهَا مِنَ الْقُرْآنِ الْكَرِيمِ وَالسُّنَّةِ النَّبَوِيَّةِ.\n• سُهُولَةُ الْأَمْثِلَةِ وَوُضُوحُهَا.",
           "It covers the rules of reading, is easy to learn from, goes step by step, and takes its clear, easy examples from the Noble Quran and the Prophet's Sunnah."),
    Answer("how_often", None, "كم مرة يكرر طفلي الحرف؟", "How many times should my child repeat a letter?",
           "لم نجد في صفحات الكتاب التي عندنا عددًا محددًا للتكرار.",
           "We found no set number of repetitions in the pages of the book we have."),
)

# Page 11's table: each letter's name and sound.
_SOUND = {x.id: x.glyph + "َ" for x in LETTERS if x.lesson == 1 and x.id != "alif"}
_LETTERS = tuple(
    Answer(f"letter_{x.id}", 11, f"ما اسم حرف «{x.glyph}» وصوته؟", f"What are the name and sound of «{x.glyph}»?",
           f"«{x.glyph}»: اسْمُهُ «{x.name.removesuffix('ْ')}»، وَصَوْتُهُ «{_SOUND[x.id]}».",
           f"«{x.glyph}»: its name is «{x.name.removesuffix('ْ')}» and its sound is «{_SOUND[x.id]}».")
    for x in LETTERS if x.id in _SOUND
)

ANSWERS: dict[str, Answer] = {x.id: x for x in _BOOK + _LETTERS}
