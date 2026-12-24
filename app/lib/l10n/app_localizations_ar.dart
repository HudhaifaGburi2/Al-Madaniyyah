// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المدنية';

  @override
  String get stepListen => 'استمع';

  @override
  String get stepFindIt => 'اعثر عليه';

  @override
  String get stepTraceIt => 'ارسمه';

  @override
  String get stepSayIt => 'قُله';

  @override
  String get micHint => 'اضغط وقُله';

  @override
  String get feedbackRight => 'أحسنت!';

  @override
  String get feedbackTryAgain => 'قريب! استمع مرة أخرى وحاول من جديد.';

  @override
  String get feedbackCouldntHear => 'لم أسمعك. قرّب الهاتف قليلًا.';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionListenAgain => 'استمع مرة أخرى';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      many: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
      zero: 'لا نجوم بعد',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'للكبار: اضغط مطوّلًا ثلاث ثوانٍ';

  @override
  String worldTitle(String number) {
    return 'الدرس $number';
  }

  @override
  String get sampleContent => 'محتوى تجريبي';

  @override
  String levelLabel(String number) {
    return 'المستوى $number';
  }

  @override
  String levelLockedLabel(String number) {
    return 'المستوى $number، مقفل';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return 'المستوى $number، $stars من $total نجوم';
  }

  @override
  String get mapLocked => 'أنهِ المستوى المضيء أولًا';

  @override
  String get stopLevelQuestion => 'هل تريد إيقاف هذا المستوى؟';

  @override
  String get actionKeepGoing => 'أكمل';

  @override
  String get actionStop => 'توقف';

  @override
  String get actionClose => 'إغلاق';

  @override
  String get levelDone => 'أنهيت المستوى!';

  @override
  String traceLabel(String name) {
    return 'ارسم $name';
  }

  @override
  String get openBook => 'صفحات الكتاب';

  @override
  String pageLabel(String number) {
    return 'صفحة $number';
  }

  @override
  String get companionLabel => 'نخلتك';

  @override
  String badgeNotYet(String title) {
    return '$title، ليس بعد';
  }

  @override
  String get streakShieldReady => 'درع السلسلة جاهز';

  @override
  String get languageNote =>
      'الدروس بالعربية دائمًا. هذا يغيّر كلمات التطبيق وصوته.';

  @override
  String get languageFollowPhone => 'مثل لغة الهاتف';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'اثنان',
      '3': 'ثلاثة',
      '4': 'أربعة',
      '5': 'خمسة',
      '6': 'ستة',
      '7': 'سبعة',
      '8': 'ثمانية',
      '9': 'تسعة',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'للكبار: كم يساوي $a زائد $b؟';
  }

  @override
  String get actionOk => 'تم';

  @override
  String get actionDelete => 'حذف';

  @override
  String get weekTitle => 'هذا الأسبوع';

  @override
  String get tagMastered => 'أتقنه';

  @override
  String get tagPractise => 'يحتاج تدريبًا';

  @override
  String get tagNew => 'جديد';

  @override
  String mixedWith(String letter) {
    return 'يخلطه مع $letter';
  }

  @override
  String get noRecordingsNote =>
      'لا نحتفظ بأي تسجيل، فلا يوجد ما يُعاد تشغيله.';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get actionStart => 'ابدأ';

  @override
  String get parentAreaButton => 'للكبار';

  @override
  String get stickerBook => 'دفتر الملصقات';

  @override
  String get stickerNew => 'ملصق جديد!';

  @override
  String get actionPutInBook => 'ضعه في دفتري';

  @override
  String stickerCount(String earned, String total) {
    return '$earned من $total';
  }

  @override
  String get restTitle => 'وقت الراحة';

  @override
  String get restBody => 'عُد غدًا لتنمو نخلتك.';

  @override
  String get actionAskGrownUp => 'اسأل أحد الكبار';

  @override
  String get reviewTime => 'لنراجع معًا';

  @override
  String streakDayPlayed(String day) {
    return '$day: تمرّن';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: حفظه الدرع';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: لم يتمرّن';
  }

  @override
  String streakDayToday(String day) {
    return '$day: اليوم';
  }

  @override
  String get streakShieldUsed => 'استُخدم درع هذا الأسبوع';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
      zero: 'لا سلسلة بعد',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'أول مستوى';

  @override
  String get badgeFirstWorld => 'درس كامل';

  @override
  String get badgeAllLetters => 'كل الحروف';

  @override
  String get badgeThreeStarsTen => 'جامع النجوم';

  @override
  String get badgeWholeBook => 'الكتاب كله';

  @override
  String get badgeFirstWord => 'أول كلمة';

  @override
  String get badgeMastered10 => 'مستكشف الأصوات';

  @override
  String get badgeMastered50 => 'متقن الأصوات';

  @override
  String get badgeMixupFixed => 'تصحيح الخلط';

  @override
  String get badgeTraced10 => 'يد ماهرة';

  @override
  String get badgeStreak3 => 'ثلاثة أيام';

  @override
  String get badgeStreak7 => 'أسبوع كامل';

  @override
  String get badgeStreak30 => 'شهر كامل';

  @override
  String get badgeShieldSaved => 'حفظها الدرع';

  @override
  String get badgeDays10 => 'عشرة أيام من التمرّن';

  @override
  String get parentTitle => 'ركن الوالدين';

  @override
  String get childrenTitle => 'الأطفال';

  @override
  String get addChild => 'إضافة طفل';

  @override
  String editChild(String name) {
    return 'تعديل $name';
  }

  @override
  String get nicknameLabel => 'اسم مستعار';

  @override
  String get nicknameHint => 'استخدم اسمًا مستعارًا، لا الاسم الحقيقي';

  @override
  String get avatarLabel => 'الصورة';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'نجمة',
      '1': 'هلال',
      '2': 'ورقة',
      '3': 'قطرة',
      '4': 'شمس',
      '5': 'كتاب',
      '6': 'زهرة',
      '7': 'جبل',
      'other': 'صورة',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return 'الطفل $n';
  }

  @override
  String get playingNow => 'يلعب الآن';

  @override
  String actionPlayAs(String name) {
    return 'العب باسم $name';
  }

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String deleteChildQuestion(String name) {
    return 'حذف $name وكل تقدّمه؟';
  }

  @override
  String get progressTitle => 'التقدّم';

  @override
  String progressSummary(String levels, String stars) {
    return 'المستويات المنجزة: $levels · النجوم: $stars';
  }

  @override
  String get keepsMissing => 'يخطئ فيها كثيرًا';

  @override
  String get nothingMissed => 'لا أخطاء حتى الآن.';

  @override
  String get practiseTogether => 'تمرّنا معًا';

  @override
  String get practiseAlone => 'تمرّن';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get dailyLimit => 'الحد اليومي للوقت';

  @override
  String get limitOff => 'بلا حد';

  @override
  String limitMinutes(String n) {
    return '$n دقيقة';
  }

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get soundEffectsNote => 'صوت القارئ لا يُكتم أبدًا.';

  @override
  String get speakingChecks => 'التحقق من النطق';

  @override
  String get speakingNote => 'عند الإيقاف: يستمع طفلك وينقر فقط.';

  @override
  String get speakingNotReady =>
      'ما زال التحقق من النطق قيد الاختبار، وسيبدأ في تحديث قادم حين يكون جاهزًا.';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get micConsentTitle => 'هل توافقون على استخدام صوت الطفل؟';

  @override
  String get micConsentBody =>
      'ماذا نرسل: مقطعًا قصيرًا من صوت طفلك وهو يقرأ الحرف.\nلماذا: للتحقق من قراءته فقط، لغرض التعليم.\nإلى أين: إلى خادمنا نحن، ولا يصل إلى أي شركة أخرى.\nلا نحتفظ بشيء: يُحذف المقطع فور التحقق منه.\nيمكنكم إيقاف ذلك في أي وقت من ركن الوالدين.\nهذه الميزة لم تبدأ بعد، ولن يعمل الميكروفون قبل أن تصبح جاهزة.';

  @override
  String get actionAgree => 'أوافق';

  @override
  String get actionNotNow => 'ليس الآن';

  @override
  String get micConsentGiven => 'الميكروفون مسموح';

  @override
  String get withdrawConsent => 'سحب الموافقة';

  @override
  String get privacyTitle => 'الخصوصية';

  @override
  String get privacyNote =>
      'لا إعلانات ولا مشتريات ولا تتبّع. يُحفظ التقدّم على هذا الهاتف ولا يُرسَل إلينا، وقد تنسخه النسخة الاحتياطية لهاتفك.';

  @override
  String get gateTitle => 'للكبار';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · يخلطه مع $letter';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned من $total نجوم';
  }

  @override
  String openingWelcome(String name) {
    return 'أهلًا وسهلًا يا $name';
  }

  @override
  String get openingAskName => 'ما اسمك؟';

  @override
  String get openingNameLabel => 'الاسم الأول أو اللقب';

  @override
  String get openGate => 'افتح الباب';

  @override
  String get enterWithoutName => 'ادخل بلا اسم';

  @override
  String get gateSoon => 'قريبًا';

  @override
  String get gateSoonNote => 'يُفتح هذا الباب قريبًا إن شاء الله.';

  @override
  String get lessonSoonNote => 'يُفتح هذا الدرس قريبًا إن شاء الله.';

  @override
  String nextLetter(String name) {
    return 'التالي: $name';
  }

  @override
  String whereIsLetter(String name) {
    return 'أين $name؟';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'ارسمي',
      'other': 'ارسم',
    });
    return '$_temp0 حرف $name';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'ارسمي',
      'other': 'ارسم',
    });
    return '$_temp0 حرف $name يا $child';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'أحسنتِ',
      'other': 'أحسنت',
    });
    return 'بارك الله فيك، $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'أحسنتِ',
      'other': 'أحسنت',
    });
    return 'بارك الله فيك يا $child، $_temp0';
  }

  @override
  String get childBoy => 'ولد';

  @override
  String get childGirl => 'بنت';

  @override
  String get familySession => 'جلسة العائلة';

  @override
  String get reviewRow => 'مراجعة';

  @override
  String get familyYes => 'نعم';

  @override
  String get familyNo => 'لا';

  @override
  String get familyAgain => 'أعد الكلام';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {'other': ''});
    return '$_temp0';
  }

  @override
  String get familyStop => 'إنهاء الجلسة';

  @override
  String get familyGrownUp => 'يجيب عن الأسئلة أحد الكبار';

  @override
  String get askTutor => 'اسأل المعلّم';

  @override
  String get askTutorNote =>
      'للأب والأم: اسألوا كيف تعلّمون طفلكم من القاعدة المدنية. الجواب من كلام الكتاب نفسه، ومعلّم آلي يختار الصفحة المناسبة.';

  @override
  String get askTutorHint => 'اكتب سؤالك';

  @override
  String get actionSend => 'إرسال';

  @override
  String get askTutorPrivacy =>
      'يُرسَل سؤالك وحده إلى خدمة ذكاء اصطناعي. لا تكتب اسم طفلك.';

  @override
  String askTutorPage(String page) {
    return 'من الكتاب، ص $page';
  }

  @override
  String get askTutorOutside =>
      'هذا خارج ما أعلّمه. أنا أجيب من الباب الأول من القاعدة المدنية فقط.';

  @override
  String get askTutorUnclear =>
      'لم أفهم السؤال. اكتبه بطريقة أخرى، أو اختر سؤالًا من الأعلى.';

  @override
  String get askTutorAway =>
      'لا يمكن الوصول إلى المعلّم الآن. الأسئلة الجاهزة في الأعلى تعمل بلا إنترنت.';

  @override
  String get askTutorWaiting => 'أبحث في الكتاب…';

  @override
  String get askTutorOpen => 'أسئلة عن تعليم طفلك، وجوابها من الكتاب';

  @override
  String sameLetterName(String letter) {
    return 'تغيّر شكله، واسمه واحد: $letter';
  }

  @override
  String get allLessonsOpen => 'فتح كل الدروس';

  @override
  String get allLessonsOpenNote =>
      'يمكن بدء أي درس أو جلسة عائلة، وتخطي الرسم، دون انتظار.';

  @override
  String babDone(String bab) {
    return 'أتممت $bab!';
  }

  @override
  String get farmTitle => 'مزرعتي';

  @override
  String farmCount(String done, String total) {
    return 'غُرست $done من $total نخلة';
  }

  @override
  String get farmEmpty => 'أتمم حرفًا لتُغرس أول نخلة في مزرعتك';

  @override
  String farmPalm(String name) {
    return 'نخلة $name';
  }

  @override
  String farmPlace(String name) {
    return 'مكان نخلة $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'غرستِ',
      'other': 'غرستَ',
    });
    return '$_temp0 نخلة $name';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'أمي',
      'father': 'أبي',
      'grandmother': 'جدتي',
      'grandfather': 'جدي',
      'sibling': 'أخي أو أختي',
      'other': 'كبير من أهلي',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'هيا نبدأ';

  @override
  String get familyNobody => 'لا أحد الآن';

  @override
  String get familyTutor => 'المعلّم الآلي';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'الطالبة',
      'other': 'الطالب',
    });
    return '$_temp0';
  }

  @override
  String get familyElder => 'الكبير';

  @override
  String familyTurnOf(String name) {
    return 'دور $name';
  }

  @override
  String get familyTogether => 'معًا';

  @override
  String get familyHear => 'المسوا الحرف لتسمعوه';

  @override
  String familyInvite(String name) {
    return '$name: الطالب ووالداه والمعلّم';
  }

  @override
  String get familyHeld => 'جلست العائلة معًا';

  @override
  String get gateWho => 'من يتعلّم اليوم؟';

  @override
  String get gateSomeoneElse => 'طالب آخر';

  @override
  String familyCount(String done, String total) {
    return 'جلسات العائلة: $done من $total';
  }

  @override
  String get welcomeOverline => 'للوالدين';

  @override
  String get welcomeTitle => 'أهلًا بكم في المدنية';

  @override
  String get welcomeLearn =>
      'يتعلّم طفلكم الحروف من القاعدة المدنية: يستمع، ثم يبحث، ثم يرسم، ثم جلسة مع العائلة.';

  @override
  String get welcomeFollow =>
      'تضيفون أطفالكم، حتى أربعة، وتتابعون ما تعلّمه كل واحد منهم.';

  @override
  String get welcomeGifts =>
      'بعد كل ثلاثة أحرف نقترح عليكم ثمرة تكافئون بها طفلكم، وعادة صحية تفعلونها معًا.';

  @override
  String get welcomeKept =>
      'تُحفظ الأسماء والتقدّم على هذا الهاتف ولا تُرسَل إلينا، وقد تنسخها النسخة الاحتياطية لهاتفك.';

  @override
  String get welcomeNoVoice =>
      'لا يسجّل التطبيق صوت طفلكم. لا إعلانات ولا مشتريات ولا تتبّع.';

  @override
  String get welcomeWithdraw =>
      'يمكنكم سحب الموافقة في أي وقت من ركن الوالدين.';

  @override
  String get welcomeAgree => 'أنا وليّ الأمر، وأوافق';

  @override
  String get whoLearnsTitle => 'من سيتعلّم؟';

  @override
  String get whoLearnsBody =>
      'أضيفوا أطفالكم الآن، أو اتركوا الطفل يكتب اسمه عند الباب.';

  @override
  String get consentCardTitle => 'موافقة وليّ الأمر';

  @override
  String consentGivenOn(String date) {
    return 'مُنحت في $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'سحب الموافقة؟ يتوقف التطبيق لأطفالكم حتى توافقوا من جديد. يبقى تقدّمهم على هذا الهاتف، ولحذفه احذفوا الطفل من القائمة.';

  @override
  String childProgressOf(String done, String total) {
    return '$done من $total خطوة';
  }

  @override
  String get childLetters => 'خطوات أتمّها';

  @override
  String get childStars => 'نجوم';

  @override
  String get childDays => 'أيام هذا الأسبوع';

  @override
  String get lessonsProgress => 'درسًا درسًا';

  @override
  String get fruitTitle => 'الثمار';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بقيت $n خطوة على الثمرة القادمة',
      many: 'بقيت $n خطوة على الثمرة القادمة',
      few: 'بقيت $n خطوات على الثمرة القادمة',
      two: 'بقيت خطوتان على الثمرة القادمة',
      one: 'بقيت خطوة واحدة على الثمرة القادمة',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'ثمرة $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'girl': 'أتمّت',
      'other': 'أتمّ',
    });
    return '$_temp0 ثلاث خطوات جديدة. نقترح: $fruit.';
  }

  @override
  String get fruitAnother => 'ثمرة أخرى';

  @override
  String get fruitGive => 'أعطينا الثمرة';

  @override
  String fruitGivenOn(String date) {
    return 'أُعطيت في $date';
  }

  @override
  String get fruitWaits => 'لم تُعطَ بعد';

  @override
  String get fruitCare =>
      'أي فاكهة في البيت تكفي. اختاروا ما يناسب طفلكم وليس لديه حساسية منه، وقطّعوها للصغار.';

  @override
  String get fruitSwitch => 'اقتراح ثمرة بعد كل ثلاثة أحرف';

  @override
  String get fruitSwitchNote => 'اقتراح لكم فقط، والتطبيق لا يبيع شيئًا.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'التمر',
      'banana': 'الموز',
      'apple': 'التفاح',
      'orange': 'البرتقال',
      'grapes': 'العنب',
      'pomegranate': 'الرمّان',
      'figs': 'التين',
      'watermelon': 'البطيخ',
      'other': 'الفاكهة',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'أتممت ثلاثة جديدة!';

  @override
  String get giftKidCall => 'نادِ أمك أو أباك';

  @override
  String get giftTogether => 'نحن معًا الآن';

  @override
  String get giftLater => 'لاحقًا';

  @override
  String giftParentTitle(String name) {
    return 'ثمرة نفرح بها مع $name';
  }

  @override
  String get giftParentTitlePlain => 'ثمرة نفرح بها معًا';

  @override
  String giftParentBody(String fruit) {
    return 'نقترح أن تشتروا $fruit وتأكلوه معًا.';
  }

  @override
  String get giftHabitTitle => 'عادة صحية نبدؤها معًا';

  @override
  String get giftKeep => 'ذكّرونا في ركن الوالدين';

  @override
  String get habitsTitle => 'عاداتي الصحية';

  @override
  String get habitsAsk => 'ماذا فعلت اليوم؟';

  @override
  String get habitsMore => 'مع كل ثمرة عادة جديدة';

  @override
  String get habitsWeek => 'عادات هذا الأسبوع';

  @override
  String habitDoneToday(String habit) {
    return '$habit: تمّت اليوم';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: 'ليس بعد',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'أغسل يديّ قبل الأكل';

  @override
  String get habitWater => 'أشرب الماء';

  @override
  String get habitTeeth => 'أنظّف أسناني';

  @override
  String get habitSleep => 'أنام مبكرًا';

  @override
  String get habitFruit => 'آكل الفاكهة كل يوم';

  @override
  String get habitMove => 'ألعب وأتحرّك';

  @override
  String get habitRightHand => 'أسمّي الله وآكل بيميني';

  @override
  String get habitChew => 'أمضغ طعامي جيدًا';

  @override
  String get familySessions => 'جلسات العائلة';

  @override
  String get familyLocked => 'ارسم الحرف أولًا، ثم تُفتح جلسة العائلة';

  @override
  String familyAfterDrawing(String name) {
    return 'تُفتح بعد رسم: $name';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'استماع',
      'find': 'بحث',
      'draw': 'رسم',
      'other': 'جلسة العائلة',
    });
    return '$_temp0';
  }
}
