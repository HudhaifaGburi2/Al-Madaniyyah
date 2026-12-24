"""The app's own short prompts (app/lib/audio/prompts.dart), recorded in the same voices as
the tutor's lines. The Arabic is the app's text with its vowel marks, so it is read right;
a test compares both languages with the app's texts."""

PROMPTS: dict[str, tuple[str, str]] = {
    "chooseLanguage": ("اخْتَرِ اللُّغَةَ", "Choose a language"),
    "mapLocked": ("أَنْهِ الْمُسْتَوَى الْمُضِيءَ أَوَّلًا", "Finish the glowing one first"),
    "restBody": ("عُدْ غَدًا لِتَنْمُوَ نَخْلَتُكَ.", "Come back tomorrow to grow your palm."),
    "parentGateHint": ("لِلْكِبَارِ: اضْغَطْ مُطَوَّلًا ثَلَاثَ ثَوَانٍ", "Grown-ups: press and hold for 3 seconds"),
    "stepListen": ("اسْتَمِعْ", "Listen"),
    "stepFindIt": ("اعْثُرْ عَلَيْهِ", "Find it"),
    "stepTraceIt": ("ارْسُمْهُ", "Trace it"),
    "feedbackRight": ("أَحْسَنْتَ!", "That's right!"),
    "feedbackTryAgain": ("قَرِيبٌ! اسْتَمِعْ مَرَّةً أُخْرَى وَحَاوِلْ مِنْ جَدِيدٍ.", "Close! Listen again and try once more."),
    "reviewTime": ("لِنُرَاجِعْ مَعًا", "Let's look again"),
    "levelDone": ("أَنْهَيْتَ الْمُسْتَوَى!", "You did it!"),
    "stopLevelQuestion": ("هَلْ تُرِيدُ إِيقَافَ هَذَا الْمُسْتَوَى؟", "Stop this level?"),
    "giftKidCall": ("نَادِ أُمَّكَ أَوْ أَبَاكَ", "Call your mother or father"),
    "habitsAsk": ("مَاذَا فَعَلْتَ الْيَوْمَ؟", "What did you do today?"),
    "habitWashHands": ("أَغْسِلُ يَدَيَّ قَبْلَ الْأَكْلِ", "I wash my hands before I eat"),
    "habitWater": ("أَشْرَبُ الْمَاءَ", "I drink water"),
    "habitTeeth": ("أُنَظِّفُ أَسْنَانِي", "I brush my teeth"),
    "habitSleep": ("أَنَامُ مُبَكِّرًا", "I go to sleep early"),
    "habitFruit": ("آكُلُ الْفَاكِهَةَ كُلَّ يَوْمٍ", "I eat fruit every day"),
    "habitMove": ("أَلْعَبُ وَأَتَحَرَّكُ", "I play and move"),
    "habitRightHand": ("أُسَمِّي اللَّهَ وَآكُلُ بِيَمِينِي", "I say Bismillah and eat with my right hand"),
    "habitChew": ("أَمْضَغُ طَعَامِي جَيِّدًا", "I chew my food well"),
    "stepSayIt": ("قُلْهُ", "Say it"),
    "micHint": ("اضْغَطْ وَقُلْهُ", "Press and say it"),
    "feedbackCouldntHear": ("لَمْ أَسْمَعْكَ. قَرِّبِ الْهَاتِفَ قَلِيلًا.", "I couldn't hear you. Hold the phone closer."),
}

# What the woman's voice says to a girl, where Arabic needs other words.
GIRL: dict[str, str] = {
    "chooseLanguage": "اخْتَارِي اللُّغَةَ",
    "mapLocked": "أَنْهِي الْمُسْتَوَى الْمُضِيءَ أَوَّلًا",
    "restBody": "عُودِي غَدًا لِتَنْمُوَ نَخْلَتُكِ.",
    "stepListen": "اسْتَمِعِي",
    "stepFindIt": "اعْثُرِي عَلَيْهِ",
    "stepTraceIt": "ارْسُمِيهِ",
    "feedbackRight": "أَحْسَنْتِ!",
    "feedbackTryAgain": "قَرِيبٌ! اسْتَمِعِي مَرَّةً أُخْرَى وَحَاوِلِي مِنْ جَدِيدٍ.",
    "levelDone": "أَنْهَيْتِ الْمُسْتَوَى!",
    "stopLevelQuestion": "هَلْ تُرِيدِينَ إِيقَافَ هَذَا الْمُسْتَوَى؟",
    "giftKidCall": "نَادِي أُمَّكِ أَوْ أَبَاكِ",
    "habitsAsk": "مَاذَا فَعَلْتِ الْيَوْمَ؟",
    "stepSayIt": "قُولِيهِ",
    "micHint": "اضْغَطِي وَقُولِيهِ",
    "feedbackCouldntHear": "لَمْ أَسْمَعْكِ. قَرِّبِي الْهَاتِفَ قَلِيلًا.",
}
