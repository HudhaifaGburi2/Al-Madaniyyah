// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kirghiz Kyrgyz (`ky`).
class L10nKy extends L10n {
  L10nKy([String locale = 'ky']) : super(locale);

  @override
  String get appTitle => 'Al-Madaniyyah';

  @override
  String get stepListen => 'Ук';

  @override
  String get stepFindIt => 'Тап';

  @override
  String get stepTraceIt => 'Жаз';

  @override
  String get stepSayIt => 'Айт';

  @override
  String get micHint => 'Басып туруп айт';

  @override
  String get feedbackRight => 'Туура!';

  @override
  String get feedbackTryAgain =>
      'Аз калды! Кайра угуп, дагы бир жолу аракет кыл.';

  @override
  String get feedbackCouldntHear =>
      'Сени укпай калдым. Телефонду жакыныраак карма.';

  @override
  String get actionContinue => 'Улантуу';

  @override
  String get actionListenAgain => 'Кайра угуу';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жылдыз',
      one: '1 жылдыз',
      zero: 'Азырынча жылдыз жок',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Катары менен $count күн',
      one: 'Катары менен 1 күн',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'Чоңдор үчүн: басып, 3 секунд кармап туруңуз';

  @override
  String worldTitle(String number) {
    return '$number-сабак';
  }

  @override
  String get sampleContent => 'Үлгү мазмун';

  @override
  String levelLabel(String number) {
    return '$number-деңгээл';
  }

  @override
  String levelLockedLabel(String number) {
    return '$number-деңгээл, кулпуланган';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return '$number-деңгээл, $total жылдыздан $stars алынды';
  }

  @override
  String get mapLocked => 'Адегенде жаркырап турганын бүтүр';

  @override
  String get stopLevelQuestion => 'Бул деңгээлди токтотосуңбу?';

  @override
  String get actionKeepGoing => 'Улантуу';

  @override
  String get actionStop => 'Токтотуу';

  @override
  String get actionClose => 'Жабуу';

  @override
  String get levelDone => 'Азаматсың, бүтүрдүң!';

  @override
  String traceLabel(String name) {
    return '$name тамгасын жаз';
  }

  @override
  String get openBook => 'Китептин беттерин көрүү';

  @override
  String pageLabel(String number) {
    return '$number-бет';
  }

  @override
  String get companionLabel => 'Сенин курма дарагың';

  @override
  String badgeNotYet(String title) {
    return '$title, азырынча алынган жок';
  }

  @override
  String get streakShieldReady => 'Катар күндөрдүн калканы даяр';

  @override
  String get languageNote =>
      'Сабактар дайыма араб тилинде. Бул колдонмонун сөздөрүн жана үнүн гана өзгөртөт.';

  @override
  String get languageFollowPhone => 'Телефондун тилиндей';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'эки',
      '3': 'үч',
      '4': 'төрт',
      '5': 'беш',
      '6': 'алты',
      '7': 'жети',
      '8': 'сегиз',
      '9': 'тогуз',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'Чоңдор үчүн: $a кошуу $b канча болот?';
  }

  @override
  String get actionOk => 'Макул';

  @override
  String get actionDelete => 'Өчүрүү';

  @override
  String get weekTitle => 'Ушул апта';

  @override
  String get tagMastered => 'Өздөштүрүлдү';

  @override
  String get tagPractise => 'Машыгуу керек';

  @override
  String get tagNew => 'Жаңы';

  @override
  String mixedWith(String letter) {
    return '$letter тамгасы менен чаташтырат';
  }

  @override
  String get noRecordingsNote =>
      'Эч кандай жазуу сакталбайт, ошондуктан кайра уга турган эч нерсе жок.';

  @override
  String get chooseLanguage => 'Тилди тандаңыз';

  @override
  String get actionStart => 'Баштоо';

  @override
  String get parentAreaButton => 'Чоңдор үчүн';

  @override
  String get stickerBook => 'Чаптамалар дептери';

  @override
  String get stickerNew => 'Жаңы чаптама!';

  @override
  String get actionPutInBook => 'Дептериме салуу';

  @override
  String stickerCount(String earned, String total) {
    return '$earned / $total';
  }

  @override
  String get restTitle => 'Эс алуу убактысы';

  @override
  String get restBody => 'Курма дарагың өсүшү үчүн эртең кайра кел.';

  @override
  String get actionAskGrownUp => 'Чоң кишини чакыр';

  @override
  String get reviewTime => 'Кел, кайталайлы';

  @override
  String streakDayPlayed(String day) {
    return '$day: окуду';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: калкан сактап калды';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: окуган жок';
  }

  @override
  String streakDayToday(String day) {
    return '$day: бүгүн';
  }

  @override
  String get streakShieldUsed => 'Бул аптанын калканы колдонулду';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Катары менен $count күн',
      one: 'Катары менен 1 күн',
      zero: 'Катар күндөр азырынча жок',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'Биринчи деңгээл';

  @override
  String get badgeFirstWorld => 'Толук сабак';

  @override
  String get badgeAllLetters => 'Бардык тамгалар';

  @override
  String get badgeThreeStarsTen => 'Жылдыз жыйноочу';

  @override
  String get badgeWholeBook => 'Бүт китеп';

  @override
  String get badgeFirstWord => 'Биринчи сөз';

  @override
  String get badgeMastered10 => 'Тыбыш изилдөөчү';

  @override
  String get badgeMastered50 => 'Тыбыш чебери';

  @override
  String get badgeMixupFixed => 'Чаташуу оңдолду';

  @override
  String get badgeTraced10 => 'Тыкан кол';

  @override
  String get badgeStreak3 => 'Үч күн';

  @override
  String get badgeStreak7 => 'Толук апта';

  @override
  String get badgeStreak30 => 'Толук ай';

  @override
  String get badgeShieldSaved => 'Калкан сактап калды';

  @override
  String get badgeDays10 => 'Он күн машыгуу';

  @override
  String get parentTitle => 'Ата-энелер бөлүмү';

  @override
  String get childrenTitle => 'Балдар';

  @override
  String get addChild => 'Бала кошуу';

  @override
  String editChild(String name) {
    return '$name: өзгөртүү';
  }

  @override
  String get nicknameLabel => 'Лакап аты';

  @override
  String get nicknameHint => 'Чыныгы атын эмес, лакап атын жазыңыз';

  @override
  String get avatarLabel => 'Сүрөт';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'Жылдыз',
      '1': 'Ай',
      '2': 'Жалбырак',
      '3': 'Тамчы',
      '4': 'Күн',
      '5': 'Китеп',
      '6': 'Гүл',
      '7': 'Тоо',
      'other': 'Сүрөт',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return '$n-бала';
  }

  @override
  String get playingNow => 'Азыр окуп жатат';

  @override
  String actionPlayAs(String name) {
    return '$name болуп баштоо';
  }

  @override
  String get actionSave => 'Сактоо';

  @override
  String get actionCancel => 'Жокко чыгаруу';

  @override
  String deleteChildQuestion(String name) {
    return '$name жана анын бардык жетишкендиги өчүрүлсүнбү?';
  }

  @override
  String get progressTitle => 'Жетишкендиктер';

  @override
  String progressSummary(String levels, String stars) {
    return 'Бүткөн деңгээлдер: $levels · Жылдыздар: $stars';
  }

  @override
  String get keepsMissing => 'Көп жаңылат';

  @override
  String get nothingMissed => 'Азырынча ката жок.';

  @override
  String get practiseTogether => 'Чогуу машыгуу';

  @override
  String get practiseAlone => 'Машыгуу';

  @override
  String get settingsTitle => 'Жөндөөлөр';

  @override
  String get dailyLimit => 'Күндүк убакыт чеги';

  @override
  String get limitOff => 'Чексиз';

  @override
  String limitMinutes(String n) {
    return '$n мүн';
  }

  @override
  String get soundEffects => 'Үн эффекттери';

  @override
  String get soundEffectsNote => 'Каринин үнү эч качан өчүрүлбөйт.';

  @override
  String get speakingChecks => 'Айтылышын текшерүү';

  @override
  String get speakingNote => 'Өчүк болсо, бала угат жана басат гана.';

  @override
  String get speakingNotReady =>
      'Айтылышын текшерүү дагы эле сыналып жатат. Даяр болгондо, жаңыртуу менен ишке кирет.';

  @override
  String get languageTitle => 'Тил';

  @override
  String get micConsentTitle => 'Балаңыздын үнүн колдонууга уруксат бересизби?';

  @override
  String get micConsentBody =>
      'Эмне жөнөтүлөт: балаңыз тамга окуган кыска жазуу.\nЭмне үчүн: окуу максатында, окуганын текшерүү үчүн гана.\nКайда: өзүбүздүн серверге, башка эч бир компанияга эмес.\nЭч нерсе сакталбайт: жазуу текшерилери менен өчүрүлөт.\nМуну ата-энелер бөлүмүнөн каалаган убакта өчүрө аласыз.\nБул азырынча баштала элек, даяр болгончо микрофон өчүк турат.';

  @override
  String get actionAgree => 'Макулмун';

  @override
  String get actionNotNow => 'Азыр эмес';

  @override
  String get micConsentGiven => 'Микрофонго уруксат берилди';

  @override
  String get withdrawConsent => 'Макулдукту кайтарып алуу';

  @override
  String get privacyTitle => 'Купуялык';

  @override
  String get privacyNote =>
      'Жарнама да, сатып алуу да, көз салуу да жок. Жетишкендиктер ушул телефондо сакталат жана бизге жөнөтүлбөйт; телефондун өзүнүн камдык көчүрмөсү аларды көчүрүшү мүмкүн.';

  @override
  String get gateTitle => 'Чоңдор үчүн';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · $letter тамгасы менен чаташтырат';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned / $total жылдыз';
  }

  @override
  String openingWelcome(String name) {
    return 'Кош келдиң, $name!';
  }

  @override
  String get openingAskName => 'Сенин атың ким?';

  @override
  String get openingNameLabel => 'Аты же лакап аты';

  @override
  String get openGate => 'Дарбазаны ач';

  @override
  String get enterWithoutName => 'Атын жазбай кирүү';

  @override
  String get gateSoon => 'Жакында';

  @override
  String get gateSoonNote => 'Бул дарбаза жакында ачылат, иншааллах.';

  @override
  String get lessonSoonNote => 'Бул сабак жакында ачылат, иншааллах.';

  @override
  String nextLetter(String name) {
    return 'Кийинки: $name';
  }

  @override
  String whereIsLetter(String name) {
    return '$name кайда?';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'жаз'});
    return '$name тамгасын $_temp0';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'жаз'});
    return '$child, $name тамгасын $_temp0';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Азаматсың!'});
    return 'Аллах сага береке берсин. $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Азаматсың!'});
    return '$child, Аллах сага береке берсин. $_temp0';
  }

  @override
  String get childBoy => 'Уул';

  @override
  String get childGirl => 'Кыз';

  @override
  String get familySession => 'Үй-бүлөлүк сабак';

  @override
  String get reviewRow => 'Кайталоо';

  @override
  String get familyYes => 'Ооба';

  @override
  String get familyNo => 'Жок';

  @override
  String get familyAgain => 'Кайра айт';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'fam_hello': 'Ассалому алейкум. Мен «Мадания» алиппесин үйрөткөн жасалма интеллект устатмын. Жаныңда үй-бүлөңдөн чоң киши барбы?',
      'fam_next': 'Азыр жаныңда үй-бүлөңдөн чоң киши барбы?',
      'fam_call': 'Үй-бүлөңдөн чоң кишини чакыр. Келдиби?',
      'fam_later': 'Эчтеке эмес. Жаныңда үй-бүлөңдөн бирөө болгондо чогулабыз.',
      'fam_welcome': 'Баарыңыздарга кош келиңиздер.',
      'fam_grown':
          'Чоң кишинин кезеги. Бул тамганын атын окуңуз: $letter. Андан кийин чогуу кайталаңыздар. Туура окулдубу?',
      'fam_child':
          'Эми сенин кезегиң. Бул тамганын атын оку: $letter. Үй-бүлөң угуп турат. Туура окулдубу?',
      'fam_again':
          'Эчтеке эмес. Бул тамганы угуп, чогуу айткыла: $letter. Эми туура окулдубу?',
      'fam_well_done': 'Аллах баарыңыздарга береке берсин.',
      'fam_thank': 'Жаныңда отурган кишиге рахмат айт.',
      'fam_wait': 'Шашпаңыздар. Бүттүңүздөрбү?',
      'fam_teach': 'Эми сен устатсың. Тамгаларды биринин артынан бирин көрсөт, үй-бүлөң окусун. Бүттүңүздөрбү?',
      'fam_point': 'Чоң киши тамганын атын айтат, сен аны манжаң менен көрсөтөсүң. Андан кийин орун алмашкыла. Бүттүңүздөрбү?',
      'fam_palm': 'Жаныңдагы кишинин алаканына манжаң менен тамга жаз, ал кайсы тамга экенин тапсын. Андан кийин орун алмашкыла. Бүттүңүздөрбү?',
      'fam_draw':
          'Эми кагаз алып, бул тамганы чогуу жазгыла: $letter. Бүттүңүздөрбү?',
      'fam_shapes':
          'Кагаз алып, ар бириңиздер бул тамганын бир формасын жазгыла: $letter. Бүттүңүздөрбү?',
      'fam_search':
          'Китепти ачып, беттен бул тамганы чогуу издегиле: $letter. Бүттүңүздөрбү?',
      'fam_show':
          'Жаныңдагы кишиге бул тамга кантип жазыларын үйрөт: $letter. Андан кийин аны чогуу жазгыла. Бүттүңүздөрбү?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get familyStop => 'Сабакты бүтүрүү';

  @override
  String get familyGrownUp => 'Чоң киши жооп берет';

  @override
  String get askTutor => 'Устаттан суроо';

  @override
  String get askTutorNote =>
      'Ата-энелер үчүн: «Мадания» алиппеси боюнча баланы кантип окутууну сураңыз. Жооптор китептин өз сөздөрүнөн алынат, ал эми керектүү бетти жасалма интеллект тандайт.';

  @override
  String get askTutorHint => 'Сурооңузду жазыңыз';

  @override
  String get actionSend => 'Жөнөтүү';

  @override
  String get askTutorPrivacy =>
      'Жасалма интеллект кызматына сурооңуз гана жөнөтүлөт. Балаңыздын атын жазбаңыз.';

  @override
  String askTutorPage(String page) {
    return 'Китептен, $page-бет';
  }

  @override
  String get askTutorOutside =>
      'Бул мен үйрөткөн темадан тышкары. Мен «Мадания» алиппесинин биринчи бөлүмү боюнча гана жооп берем.';

  @override
  String get askTutorUnclear =>
      'Түшүнгөн жокмун. Башкача сурап көрүңүз же жогорудагы суроолордун бирин тандаңыз.';

  @override
  String get askTutorAway =>
      'Азыр устат менен байланыш жок. Жогорудагы даяр суроолор интернетсиз иштейт.';

  @override
  String get askTutorWaiting => 'Китептен издеп жатам…';

  @override
  String get askTutorOpen => 'Баланы окутуу боюнча суроолор, жооптору китептен';

  @override
  String sameLetterName(String letter) {
    return 'Формасы жаңы, аты ошол эле: $letter';
  }

  @override
  String get allLessonsOpen => 'Бардык сабактарды ачуу';

  @override
  String get allLessonsOpenNote =>
      'Каалаган сабакты же үй-бүлөлүк сабакты күтпөй баштоого жана жазууну өткөрүп жиберүүгө болот.';

  @override
  String babDone(String bab) {
    return 'Бүтүрдүң: $bab!';
  }

  @override
  String get farmTitle => 'Менин курма багым';

  @override
  String farmCount(String done, String total) {
    return 'Отургузулган курма дарагы: $done / $total';
  }

  @override
  String get farmEmpty =>
      'Биринчи курма дарагын отургузуу үчүн бир тамганы бүтүр';

  @override
  String farmPalm(String name) {
    return 'Курма дарагы: $name';
  }

  @override
  String farmPlace(String name) {
    return 'Курма дарагынын орду: $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'отургуздуң'});
    return 'Курма дарагын $_temp0: $name';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'Апам',
      'father': 'Атам',
      'grandmother': 'Чоң энем',
      'grandfather': 'Чоң атам',
      'sibling': 'Бир тууганым',
      'other': 'Башка чоң киши',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'Баштайлы';

  @override
  String get familyNobody => 'Азыр эч ким жок';

  @override
  String get familyTutor => 'ЖИ устат';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Окуучу'});
    return '$_temp0';
  }

  @override
  String get familyElder => 'Чоң киши';

  @override
  String familyTurnOf(String name) {
    return 'Кезек: $name';
  }

  @override
  String get familyTogether => 'Баарыбыз чогуу';

  @override
  String get familyHear => 'Угуу үчүн тамганы басыңыз';

  @override
  String familyInvite(String name) {
    return '$name: окуучу, ата-эне жана устат';
  }

  @override
  String get familyHeld => 'Үй-бүлө чогуу отурду';

  @override
  String get gateWho => 'Бүгүн ким окуйт?';

  @override
  String get gateSomeoneElse => 'Башка бала';

  @override
  String familyCount(String done, String total) {
    return 'Үй-бүлөлүк сабактар: $done / $total';
  }

  @override
  String get welcomeOverline => 'Ата-энелер үчүн';

  @override
  String get welcomeTitle => 'Al-Madaniyyah колдонмосуна кош келиңиз';

  @override
  String get welcomeLearn =>
      'Балаңыз тамгаларды «Мадания» алиппесинен үйрөнөт: угат, табат, жазат, андан кийин үй-бүлөсү менен чогуу отурат.';

  @override
  String get welcomeFollow =>
      'Балдарыңызды кошосуз (4 балага чейин) жана ар биринин эмнени үйрөнгөнүн көрүп турасыз.';

  @override
  String get welcomeGifts =>
      'Ар бир үч тамгадан кийин балаңызга бере турган бир мөмө жана чогуу аткара турган пайдалуу адат сунуштайбыз.';

  @override
  String get welcomeKept =>
      'Аттар жана жетишкендиктер ушул телефондо сакталат жана бизге жөнөтүлбөйт. Телефондун өзүнүн камдык көчүрмөсү аларды көчүрүшү мүмкүн.';

  @override
  String get welcomeNoVoice =>
      'Колдонмо балаңыздын үнүн жазбайт. Жарнама да, сатып алуу да, көз салуу да жок.';

  @override
  String get welcomeWithdraw =>
      'Макулдугуңузду ата-энелер бөлүмүнөн каалаган убакта кайтарып ала аласыз.';

  @override
  String get welcomeAgree => 'Мен ата-энесимин жана макулмун';

  @override
  String get whoLearnsTitle => 'Ким окуйт?';

  @override
  String get whoLearnsBody =>
      'Балдарыңызды азыр кошуңуз же бала дарбазанын алдында атын өзү жазсын.';

  @override
  String get consentCardTitle => 'Ата-эненин макулдугу';

  @override
  String consentGivenOn(String date) {
    return 'Берилген күнү: $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'Макулдугуңузду кайтарып аласызбы? Кайра макул болгонго чейин колдонмо балдарыңызга жабылат. Алардын жетишкендиги ушул телефондо калат; аны өчүрүү үчүн баланы тизмеден өчүрүңүз.';

  @override
  String childProgressOf(String done, String total) {
    return '$done / $total кадам';
  }

  @override
  String get childLetters => 'Бүткөн кадамдар';

  @override
  String get childStars => 'Жылдыз';

  @override
  String get childDays => 'Ушул аптадагы күндөр';

  @override
  String get lessonsProgress => 'Сабактар боюнча';

  @override
  String get fruitTitle => 'Мөмөлөр';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Кийинки мөмөгө чейин $n кадам калды',
      one: 'Кийинки мөмөгө чейин бир кадам калды',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'Мөмө: $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Балаңыз'});
    return '$_temp0 үч жаңы кадамды бүтүрдү. Сунушубуз: $fruit.';
  }

  @override
  String get fruitAnother => 'Башка мөмө';

  @override
  String get fruitGive => 'Бердик';

  @override
  String fruitGivenOn(String date) {
    return 'Берилген күнү: $date';
  }

  @override
  String get fruitWaits => 'Азырынча бериле элек';

  @override
  String get fruitCare =>
      'Үйдөгү каалаган мөмө жарайт. Балаңызга ылайыктуусун тандап, кичинекейлерге майдалап туурап бериңиз.';

  @override
  String get fruitSwitch => 'Ар бир үч тамгадан кийин мөмө сунуштоо';

  @override
  String get fruitSwitchNote =>
      'Бул сизге сунуш гана. Колдонмо эч нерсе сатпайт.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'курма',
      'banana': 'банан',
      'apple': 'алма',
      'orange': 'апельсин',
      'grapes': 'жүзүм',
      'pomegranate': 'анар',
      'figs': 'анжир',
      'watermelon': 'дарбыз',
      'other': 'мөмө',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'Үч жаңы кадам бүттү!';

  @override
  String get giftKidCall => 'Апаңды же атаңды чакыр';

  @override
  String get giftTogether => 'Биз чогуубуз';

  @override
  String get giftLater => 'Кийинчерээк';

  @override
  String giftParentTitle(String name) {
    return 'Кубанычка арналган мөмө: $name';
  }

  @override
  String get giftParentTitlePlain => 'Чогуу кубануу үчүн мөмө';

  @override
  String giftParentBody(String fruit) {
    return 'Чогуу жеш үчүн сатып алууну сунуштайбыз: $fruit.';
  }

  @override
  String get giftHabitTitle => 'Чогуу баштай турган пайдалуу адат';

  @override
  String get giftKeep => 'Ата-энелер бөлүмүндө эскертүү';

  @override
  String get habitsTitle => 'Менин пайдалуу адаттарым';

  @override
  String get habitsAsk => 'Бүгүн эмне кылдың?';

  @override
  String get habitsMore => 'Ар бир мөмө менен жаңы адат кошулат';

  @override
  String get habitsWeek => 'Ушул аптадагы адаттар';

  @override
  String habitDoneToday(String habit) {
    return '$habit: бүгүн аткарылды';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n күн',
      one: '1 күн',
      zero: 'Азырынча жок',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'Тамактан мурун колумду жууйм';

  @override
  String get habitWater => 'Суу ичем';

  @override
  String get habitTeeth => 'Тишимди жууйм';

  @override
  String get habitSleep => 'Эрте уктайм';

  @override
  String get habitFruit => 'Күн сайын мөмө жейм';

  @override
  String get habitMove => 'Ойнойм жана кыймылдайм';

  @override
  String get habitRightHand => '«Бисмиллах» деп, оң колум менен жейм';

  @override
  String get habitChew => 'Тамакты жакшылап чайнайм';

  @override
  String get familySessions => 'Үй-бүлөлүк сабактар';

  @override
  String get familyLocked =>
      'Адегенде тамганы жаз, андан кийин үй-бүлөлүк сабак ачылат';

  @override
  String familyAfterDrawing(String name) {
    return 'Бул тамганы жазгандан кийин ачылат: $name';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'Угуу',
      'find': 'Табуу',
      'draw': 'Жазуу',
      'other': 'Үй-бүлөлүк сабак',
    });
    return '$_temp0';
  }
}
