// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kazakh (`kk`).
class L10nKk extends L10n {
  L10nKk([String locale = 'kk']) : super(locale);

  @override
  String get appTitle => 'Al-Madaniyyah';

  @override
  String get stepListen => 'Тыңда';

  @override
  String get stepFindIt => 'Тап';

  @override
  String get stepTraceIt => 'Жаз';

  @override
  String get stepSayIt => 'Айт';

  @override
  String get micHint => 'Басып тұрып айт';

  @override
  String get feedbackRight => 'Дұрыс!';

  @override
  String get feedbackTryAgain =>
      'Сәл қалды! Қайта тыңдап, тағы бір рет байқап көр.';

  @override
  String get feedbackCouldntHear => 'Сені естімедім. Телефонды жақынырақ ұста.';

  @override
  String get actionContinue => 'Жалғастыру';

  @override
  String get actionListenAgain => 'Қайта тыңдау';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count жұлдыз',
      one: '1 жұлдыз',
      zero: 'Әзірге жұлдыз жоқ',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн қатарынан',
      one: '1 күн қатарынан',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'Ересектерге: басып, 3 секунд ұстап тұрыңыз';

  @override
  String worldTitle(String number) {
    return '$number-сабақ';
  }

  @override
  String get sampleContent => 'Үлгі мазмұн';

  @override
  String levelLabel(String number) {
    return '$number-деңгей';
  }

  @override
  String levelLockedLabel(String number) {
    return '$number-деңгей, құлыптаулы';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return '$number-деңгей, $total жұлдыздың $stars алынды';
  }

  @override
  String get mapLocked => 'Алдымен жарқырап тұрғанын аяқта';

  @override
  String get stopLevelQuestion => 'Бұл деңгейді тоқтатасың ба?';

  @override
  String get actionKeepGoing => 'Жалғастыру';

  @override
  String get actionStop => 'Тоқтату';

  @override
  String get actionClose => 'Жабу';

  @override
  String get levelDone => 'Жарайсың, аяқтадың!';

  @override
  String traceLabel(String name) {
    return '$name әрпін жаз';
  }

  @override
  String get openBook => 'Кітап беттерін көру';

  @override
  String pageLabel(String number) {
    return '$number-бет';
  }

  @override
  String get companionLabel => 'Сенің құрма ағашың';

  @override
  String badgeNotYet(String title) {
    return '$title, әзірге алынған жоқ';
  }

  @override
  String get streakShieldReady => 'Қатар күндердің қалқаны дайын';

  @override
  String get languageNote =>
      'Сабақтар әрқашан араб тілінде. Бұл қолданбаның сөздері мен дауысын ғана өзгертеді.';

  @override
  String get languageFollowPhone => 'Телефон тіліндей';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'екі',
      '3': 'үш',
      '4': 'төрт',
      '5': 'бес',
      '6': 'алты',
      '7': 'жеті',
      '8': 'сегіз',
      '9': 'тоғыз',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'Ересектерге: $a қосу $b нешеге тең?';
  }

  @override
  String get actionOk => 'Жарайды';

  @override
  String get actionDelete => 'Жою';

  @override
  String get weekTitle => 'Осы апта';

  @override
  String get tagMastered => 'Меңгерілді';

  @override
  String get tagPractise => 'Жаттығу керек';

  @override
  String get tagNew => 'Жаңа';

  @override
  String mixedWith(String letter) {
    return '$letter әрпімен шатастырады';
  }

  @override
  String get noRecordingsNote =>
      'Ешқандай жазба сақталмайды, сондықтан қайта тыңдайтын ештеңе жоқ.';

  @override
  String get chooseLanguage => 'Тілді таңдаңыз';

  @override
  String get actionStart => 'Бастау';

  @override
  String get parentAreaButton => 'Ересектерге';

  @override
  String get stickerBook => 'Жапсырмалар дәптері';

  @override
  String get stickerNew => 'Жаңа жапсырма!';

  @override
  String get actionPutInBook => 'Дәптеріме салу';

  @override
  String stickerCount(String earned, String total) {
    return '$earned / $total';
  }

  @override
  String get restTitle => 'Демалатын уақыт';

  @override
  String get restBody => 'Құрма ағашың өсуі үшін ертең қайта кел.';

  @override
  String get actionAskGrownUp => 'Ересек адамды шақыр';

  @override
  String get reviewTime => 'Қайталап көрейік';

  @override
  String streakDayPlayed(String day) {
    return '$day: оқыды';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: қалқан сақтап қалды';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: оқымады';
  }

  @override
  String streakDayToday(String day) {
    return '$day: бүгін';
  }

  @override
  String get streakShieldUsed => 'Осы аптаның қалқаны жұмсалды';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count күн қатарынан',
      one: '1 күн қатарынан',
      zero: 'Қатар күндер әзірге жоқ',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'Алғашқы деңгей';

  @override
  String get badgeFirstWorld => 'Тұтас сабақ';

  @override
  String get badgeAllLetters => 'Барлық әріптер';

  @override
  String get badgeThreeStarsTen => 'Жұлдыз жинаушы';

  @override
  String get badgeWholeBook => 'Бүкіл кітап';

  @override
  String get badgeFirstWord => 'Алғашқы сөз';

  @override
  String get badgeMastered10 => 'Дыбыс зерттеушісі';

  @override
  String get badgeMastered50 => 'Дыбыс шебері';

  @override
  String get badgeMixupFixed => 'Шатасу түзелді';

  @override
  String get badgeTraced10 => 'Ұқыпты қол';

  @override
  String get badgeStreak3 => 'Үш күн';

  @override
  String get badgeStreak7 => 'Тұтас апта';

  @override
  String get badgeStreak30 => 'Тұтас ай';

  @override
  String get badgeShieldSaved => 'Қалқан сақтап қалды';

  @override
  String get badgeDays10 => 'Он күн жаттығу';

  @override
  String get parentTitle => 'Ата-аналар бөлімі';

  @override
  String get childrenTitle => 'Балалар';

  @override
  String get addChild => 'Бала қосу';

  @override
  String editChild(String name) {
    return '$name: өзгерту';
  }

  @override
  String get nicknameLabel => 'Лақап аты';

  @override
  String get nicknameHint => 'Шын атын емес, лақап атын жазыңыз';

  @override
  String get avatarLabel => 'Сурет';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'Жұлдыз',
      '1': 'Ай',
      '2': 'Жапырақ',
      '3': 'Тамшы',
      '4': 'Күн',
      '5': 'Кітап',
      '6': 'Гүл',
      '7': 'Тау',
      'other': 'Сурет',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return '$n-бала';
  }

  @override
  String get playingNow => 'Қазір оқып жатыр';

  @override
  String actionPlayAs(String name) {
    return '$name болып бастау';
  }

  @override
  String get actionSave => 'Сақтау';

  @override
  String get actionCancel => 'Бас тарту';

  @override
  String deleteChildQuestion(String name) {
    return '$name және оның барлық жетістігі жойылсын ба?';
  }

  @override
  String get progressTitle => 'Жетістіктер';

  @override
  String progressSummary(String levels, String stars) {
    return 'Аяқталған деңгейлер: $levels · Жұлдыздар: $stars';
  }

  @override
  String get keepsMissing => 'Жиі қателеседі';

  @override
  String get nothingMissed => 'Әзірге қате жоқ.';

  @override
  String get practiseTogether => 'Бірге жаттығу';

  @override
  String get practiseAlone => 'Жаттығу';

  @override
  String get settingsTitle => 'Баптаулар';

  @override
  String get dailyLimit => 'Күндік уақыт шегі';

  @override
  String get limitOff => 'Шексіз';

  @override
  String limitMinutes(String n) {
    return '$n мин';
  }

  @override
  String get soundEffects => 'Дыбыс әсерлері';

  @override
  String get soundEffectsNote => 'Қаридың дауысы ешқашан өшірілмейді.';

  @override
  String get speakingChecks => 'Айтылымды тексеру';

  @override
  String get speakingNote => 'Өшірулі болса, бала тек тыңдайды және басады.';

  @override
  String get speakingNotReady =>
      'Айтылымды тексеру әлі сыналып жатыр. Дайын болғанда, жаңартумен бірге іске қосылады.';

  @override
  String get languageTitle => 'Тіл';

  @override
  String get micConsentTitle =>
      'Балаңыздың дауысын пайдалануға рұқсат бересіз бе?';

  @override
  String get micConsentBody =>
      'Не жіберіледі: балаңыздың әріп оқыған қысқа жазбасы.\nНе үшін: тек оқу мақсатында, оқуын тексеру үшін.\nҚайда: біздің өз серверімізге, басқа ешбір компанияға емес.\nЕштеңе сақталмайды: жазба тексерілген бойда жойылады.\nМұны ата-аналар бөлімінде кез келген уақытта өшіре аласыз.\nБұл әлі басталған жоқ, дайын болғанша микрофон өшірулі тұрады.';

  @override
  String get actionAgree => 'Келісемін';

  @override
  String get actionNotNow => 'Қазір емес';

  @override
  String get micConsentGiven => 'Микрофонға рұқсат берілді';

  @override
  String get withdrawConsent => 'Келісімді қайтарып алу';

  @override
  String get privacyTitle => 'Құпиялық';

  @override
  String get privacyNote =>
      'Жарнама да, сатып алу да, бақылау да жоқ. Жетістіктер осы телефонда сақталады және бізге жіберілмейді; телефонның өз сақтық көшірмесі оларды көшіруі мүмкін.';

  @override
  String get gateTitle => 'Ересектерге';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · $letter әрпімен шатастырады';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned / $total жұлдыз';
  }

  @override
  String openingWelcome(String name) {
    return 'Қош келдің, $name!';
  }

  @override
  String get openingAskName => 'Сенің атың кім?';

  @override
  String get openingNameLabel => 'Аты немесе лақап аты';

  @override
  String get openGate => 'Қақпаны аш';

  @override
  String get enterWithoutName => 'Атын жазбай кіру';

  @override
  String get gateSoon => 'Жақында';

  @override
  String get gateSoonNote => 'Бұл қақпа жақында ашылады, иншаАллаһ.';

  @override
  String get lessonSoonNote => 'Бұл сабақ жақында ашылады, иншаАллаһ.';

  @override
  String nextLetter(String name) {
    return 'Келесі: $name';
  }

  @override
  String whereIsLetter(String name) {
    return '$name қайда?';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'жаз'});
    return '$name әрпін $_temp0';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'жаз'});
    return '$child, $name әрпін $_temp0';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Жарайсың!'});
    return 'Алла саған береке берсін. $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Жарайсың!'});
    return '$child, Алла саған береке берсін. $_temp0';
  }

  @override
  String get childBoy => 'Ұл';

  @override
  String get childGirl => 'Қыз';

  @override
  String get familySession => 'Отбасылық сабақ';

  @override
  String get reviewRow => 'Қайталау';

  @override
  String get familyYes => 'Иә';

  @override
  String get familyNo => 'Жоқ';

  @override
  String get familyAgain => 'Қайта айт';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'fam_hello': 'Ассаләму әлейкүм. Мен «Мәдания» әліппесін үйрететін жасанды интеллект ұстазбын. Қасыңда отбасыңнан ересек адам бар ма?',
      'fam_next': 'Қазір қасыңда отбасыңнан ересек адам бар ма?',
      'fam_call': 'Отбасыңнан ересек адамды шақыр. Келді ме?',
      'fam_later': 'Оқасы жоқ. Қасыңда отбасыңнан біреу болғанда жиналамыз.',
      'fam_welcome': 'Бәріңізге қош келдіңіздер.',
      'fam_grown':
          'Ересектің кезегі. Мына әріптің атын оқыңыз: $letter. Содан кейін бірге қайталаңыздар. Дұрыс оқылды ма?',
      'fam_child':
          'Енді сенің кезегің. Мына әріптің атын оқы: $letter. Отбасың тыңдап отырады. Дұрыс оқылды ма?',
      'fam_again':
          'Оқасы жоқ. Мына әріпті тыңдап, бірге айтыңыздар: $letter. Енді дұрыс оқылды ма?',
      'fam_well_done': 'Алла бәріңізге береке берсін.',
      'fam_thank': 'Қасыңда отырған адамға рақмет айт.',
      'fam_wait': 'Асықпаңыздар. Аяқтадыңыздар ма?',
      'fam_teach': 'Енді сен ұстазсың. Әріптерді бірінен соң бірін көрсет, ал отбасың оқысын. Аяқтадыңыздар ма?',
      'fam_point': 'Ересек адам әріптің атын айтады, сен оны саусағыңмен көрсетесің. Содан кейін орын ауысыңыздар. Аяқтадыңыздар ма?',
      'fam_palm': 'Қасыңдағы адамның алақанына саусағыңмен әріп жаз, ол қай әріп екенін тапсын. Содан кейін орын ауысыңыздар. Аяқтадыңыздар ма?',
      'fam_draw':
          'Енді қағаз алып, мына әріпті бірге жазыңыздар: $letter. Аяқтадыңыздар ма?',
      'fam_shapes':
          'Қағаз алыңыздар, әрқайсысыңыз мына әріптің бір пішінін жазыңыз: $letter. Аяқтадыңыздар ма?',
      'fam_search':
          'Кітапты ашып, беттен мына әріпті бірге іздеңіздер: $letter. Аяқтадыңыздар ма?',
      'fam_show':
          'Қасыңдағы адамға мына әріптің қалай жазылатынын үйрет: $letter. Содан кейін оны бірге жазыңыздар. Аяқтадыңыздар ма?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get familyStop => 'Сабақты аяқтау';

  @override
  String get familyGrownUp => 'Ересек адам жауап береді';

  @override
  String get askTutor => 'Ұстаздан сұрау';

  @override
  String get askTutorNote =>
      'Ата-аналарға: «Мәдания» әліппесі бойынша баланы қалай оқыту керегін сұраңыз. Жауаптар кітаптың өз сөзінен алынады, ал керек бетті жасанды интеллект таңдайды.';

  @override
  String get askTutorHint => 'Сұрағыңызды жазыңыз';

  @override
  String get actionSend => 'Жіберу';

  @override
  String get askTutorPrivacy =>
      'Жасанды интеллект қызметіне тек сұрағыңыз жіберіледі. Балаңыздың атын жазбаңыз.';

  @override
  String askTutorPage(String page) {
    return 'Кітаптан, $page-бет';
  }

  @override
  String get askTutorOutside =>
      'Бұл мен үйрететін тақырыптан тыс. Мен тек «Мәдания» әліппесінің бірінші тарауы бойынша жауап беремін.';

  @override
  String get askTutorUnclear =>
      'Түсінбедім. Басқаша сұрап көріңіз немесе жоғарыдағы сұрақтардың бірін таңдаңыз.';

  @override
  String get askTutorAway =>
      'Қазір ұстазбен байланыс жоқ. Жоғарыдағы дайын сұрақтар интернетсіз жұмыс істейді.';

  @override
  String get askTutorWaiting => 'Кітаптан іздеп жатырмын…';

  @override
  String get askTutorOpen => 'Баланы оқыту туралы сұрақтар, жауаптары кітаптан';

  @override
  String sameLetterName(String letter) {
    return 'Пішіні жаңа, аты сол: $letter';
  }

  @override
  String get allLessonsOpen => 'Барлық сабақты ашу';

  @override
  String get allLessonsOpenNote =>
      'Кез келген сабақты немесе отбасылық сабақты күтпей бастауға және жазуды өткізіп жіберуге болады.';

  @override
  String babDone(String bab) {
    return 'Аяқтадың: $bab!';
  }

  @override
  String get farmTitle => 'Менің құрма бағым';

  @override
  String farmCount(String done, String total) {
    return 'Отырғызылған құрма ағашы: $done / $total';
  }

  @override
  String get farmEmpty => 'Алғашқы құрма ағашын отырғызу үшін бір әріпті аяқта';

  @override
  String farmPalm(String name) {
    return 'Құрма ағашы: $name';
  }

  @override
  String farmPlace(String name) {
    return 'Құрма ағашының орны: $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'отырғыздың'});
    return 'Құрма ағашын $_temp0: $name';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'Анам',
      'father': 'Әкем',
      'grandmother': 'Әжем',
      'grandfather': 'Атам',
      'sibling': 'Бауырым',
      'other': 'Басқа ересек',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'Бастайық';

  @override
  String get familyNobody => 'Қазір ешкім жоқ';

  @override
  String get familyTutor => 'ЖИ ұстаз';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Оқушы'});
    return '$_temp0';
  }

  @override
  String get familyElder => 'Ересек';

  @override
  String familyTurnOf(String name) {
    return 'Кезек: $name';
  }

  @override
  String get familyTogether => 'Бәріміз бірге';

  @override
  String get familyHear => 'Тыңдау үшін әріпті басыңыз';

  @override
  String familyInvite(String name) {
    return '$name: оқушы, ата-ана және ұстаз';
  }

  @override
  String get familyHeld => 'Отбасы бірге отырды';

  @override
  String get gateWho => 'Бүгін кім оқиды?';

  @override
  String get gateSomeoneElse => 'Басқа бала';

  @override
  String familyCount(String done, String total) {
    return 'Отбасылық сабақтар: $done / $total';
  }

  @override
  String get welcomeOverline => 'Ата-аналарға';

  @override
  String get welcomeTitle => 'Al-Madaniyyah қолданбасына қош келдіңіз';

  @override
  String get welcomeLearn =>
      'Балаңыз әріптерді «Мәдания» әліппесінен үйренеді: тыңдайды, табады, жазады, содан кейін отбасымен бірге отырады.';

  @override
  String get welcomeFollow =>
      'Балаларыңызды қосасыз (4 балаға дейін) және әрқайсысының не үйренгенін бақылап отырасыз.';

  @override
  String get welcomeGifts =>
      'Әр үш әріптен кейін балаңызға беретін бір жеміс пен бірге орындайтын пайдалы әдет ұсынамыз.';

  @override
  String get welcomeKept =>
      'Аттар мен жетістіктер осы телефонда сақталады және бізге жіберілмейді. Телефонның өз сақтық көшірмесі оларды көшіруі мүмкін.';

  @override
  String get welcomeNoVoice =>
      'Қолданба балаңыздың дауысын жазбайды. Жарнама да, сатып алу да, бақылау да жоқ.';

  @override
  String get welcomeWithdraw =>
      'Келісіміңізді ата-аналар бөлімінде кез келген уақытта қайтарып ала аласыз.';

  @override
  String get welcomeAgree => 'Мен ата-анасымын және келісемін';

  @override
  String get whoLearnsTitle => 'Кім оқиды?';

  @override
  String get whoLearnsBody =>
      'Балаларыңызды қазір қосыңыз немесе бала қақпаның алдында атын өзі жазсын.';

  @override
  String get consentCardTitle => 'Ата-ананың келісімі';

  @override
  String consentGivenOn(String date) {
    return 'Берілген күні: $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'Келісіміңізді қайтарып аласыз ба? Қайта келіскенше қолданба балаларыңызға жабылады. Олардың жетістігі осы телефонда қалады; оны жою үшін баланы тізімнен жойыңыз.';

  @override
  String childProgressOf(String done, String total) {
    return '$done / $total қадам';
  }

  @override
  String get childLetters => 'Аяқталған қадамдар';

  @override
  String get childStars => 'Жұлдыз';

  @override
  String get childDays => 'Осы аптадағы күндер';

  @override
  String get lessonsProgress => 'Сабақтар бойынша';

  @override
  String get fruitTitle => 'Жемістер';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Келесі жеміске дейін $n қадам қалды',
      one: 'Келесі жеміске дейін бір қадам қалды',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'Жеміс: $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Балаңыз'});
    return '$_temp0 үш жаңа қадамды аяқтады. Ұсынатынымыз: $fruit.';
  }

  @override
  String get fruitAnother => 'Басқа жеміс';

  @override
  String get fruitGive => 'Бердік';

  @override
  String fruitGivenOn(String date) {
    return 'Берілген күні: $date';
  }

  @override
  String get fruitWaits => 'Әлі берілген жоқ';

  @override
  String get fruitCare =>
      'Үйдегі кез келген жеміс жарайды. Балаңызға жарайтынын таңдап, кішкентайларға ұсақтап турап беріңіз.';

  @override
  String get fruitSwitch => 'Әр үш әріптен кейін жеміс ұсыну';

  @override
  String get fruitSwitchNote =>
      'Бұл сізге ұсыныс қана. Қолданба ештеңе сатпайды.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'құрма',
      'banana': 'банан',
      'apple': 'алма',
      'orange': 'апельсин',
      'grapes': 'жүзім',
      'pomegranate': 'анар',
      'figs': 'інжір',
      'watermelon': 'қарбыз',
      'other': 'жеміс',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'Үш жаңа қадам аяқталды!';

  @override
  String get giftKidCall => 'Анаңды немесе әкеңді шақыр';

  @override
  String get giftTogether => 'Біз біргеміз';

  @override
  String get giftLater => 'Кейінірек';

  @override
  String giftParentTitle(String name) {
    return 'Қуанышқа арналған жеміс: $name';
  }

  @override
  String get giftParentTitlePlain => 'Бірге қуануға арналған жеміс';

  @override
  String giftParentBody(String fruit) {
    return 'Бірге жеу үшін сатып алуға кеңес береміз: $fruit.';
  }

  @override
  String get giftHabitTitle => 'Бірге бастайтын пайдалы әдет';

  @override
  String get giftKeep => 'Ата-аналар бөлімінде еске салу';

  @override
  String get habitsTitle => 'Менің пайдалы әдеттерім';

  @override
  String get habitsAsk => 'Бүгін не істедің?';

  @override
  String get habitsMore => 'Әр жеміспен бірге жаңа әдет қосылады';

  @override
  String get habitsWeek => 'Осы аптадағы әдеттер';

  @override
  String habitDoneToday(String habit) {
    return '$habit: бүгін орындалды';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n күн',
      one: '1 күн',
      zero: 'Әзірге жоқ',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'Тамақ алдында қолымды жуамын';

  @override
  String get habitWater => 'Су ішемін';

  @override
  String get habitTeeth => 'Тісімді тазалаймын';

  @override
  String get habitSleep => 'Ерте ұйықтаймын';

  @override
  String get habitFruit => 'Күн сайын жеміс жеймін';

  @override
  String get habitMove => 'Ойнаймын және қимылдаймын';

  @override
  String get habitRightHand => '«Бисмиллаһ» деп, оң қолыммен жеймін';

  @override
  String get habitChew => 'Тамақты жақсылап шайнаймын';

  @override
  String get familySessions => 'Отбасылық сабақтар';

  @override
  String get familyLocked =>
      'Алдымен әріпті жаз, содан кейін отбасылық сабақ ашылады';

  @override
  String familyAfterDrawing(String name) {
    return 'Мына әріпті жазғаннан кейін ашылады: $name';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'Тыңдау',
      'find': 'Табу',
      'draw': 'Жазу',
      'other': 'Отбасылық сабақ',
    });
    return '$_temp0';
  }
}
