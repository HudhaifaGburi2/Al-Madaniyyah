// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class L10nFa extends L10n {
  L10nFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'المدنية';

  @override
  String get stepListen => 'گوش کن';

  @override
  String get stepFindIt => 'پیدایش کن';

  @override
  String get stepTraceIt => 'بنویسش';

  @override
  String get stepSayIt => 'بگو';

  @override
  String get micHint => 'نگه دار و بگو';

  @override
  String get feedbackRight => 'آفرین، درست است!';

  @override
  String get feedbackTryAgain =>
      'نزدیک بود! دوباره گوش کن و یک بار دیگر امتحان کن.';

  @override
  String get feedbackCouldntHear => 'صدایت را نشنیدم. گوشی را نزدیک‌تر بگیر.';

  @override
  String get actionContinue => 'ادامه';

  @override
  String get actionListenAgain => 'دوباره گوش کن';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ستاره',
      one: '۱ ستاره',
      zero: 'هنوز ستاره‌ای نیست',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز پشت سر هم',
      one: '۱ روز پشت سر هم',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'برای بزرگ‌ترها: ۳ ثانیه فشار دهید و نگه دارید';

  @override
  String worldTitle(String number) {
    return 'درس $number';
  }

  @override
  String get sampleContent => 'محتوای نمونه';

  @override
  String levelLabel(String number) {
    return 'مرحلهٔ $number';
  }

  @override
  String levelLockedLabel(String number) {
    return 'مرحلهٔ $number، قفل';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return 'مرحلهٔ $number، $stars از $total ستاره';
  }

  @override
  String get mapLocked => 'اول آن را که می‌درخشد تمام کن';

  @override
  String get stopLevelQuestion => 'این مرحله را متوقف می‌کنی؟';

  @override
  String get actionKeepGoing => 'ادامه می‌دهم';

  @override
  String get actionStop => 'توقف';

  @override
  String get actionClose => 'بستن';

  @override
  String get levelDone => 'آفرین، تمامش کردی!';

  @override
  String traceLabel(String name) {
    return '$name را بنویس';
  }

  @override
  String get openBook => 'دیدن صفحه‌های کتاب';

  @override
  String pageLabel(String number) {
    return 'صفحهٔ $number';
  }

  @override
  String get companionLabel => 'نخل تو';

  @override
  String badgeNotYet(String title) {
    return '$title، هنوز نه';
  }

  @override
  String get streakShieldReady => 'سپر روزهای پیاپی آماده است';

  @override
  String get languageNote =>
      'درس‌ها همیشه به عربی است. این گزینه فقط نوشته‌ها و صدای برنامه را عوض می‌کند.';

  @override
  String get languageFollowPhone => 'مثل زبان گوشی';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'دو',
      '3': 'سه',
      '4': 'چهار',
      '5': 'پنج',
      '6': 'شش',
      '7': 'هفت',
      '8': 'هشت',
      '9': 'نه',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'برای بزرگ‌ترها: $a به‌علاوهٔ $b چند می‌شود؟';
  }

  @override
  String get actionOk => 'باشه';

  @override
  String get actionDelete => 'حذف';

  @override
  String get weekTitle => 'این هفته';

  @override
  String get tagMastered => 'یاد گرفته';

  @override
  String get tagPractise => 'نیاز به تمرین';

  @override
  String get tagNew => 'جدید';

  @override
  String mixedWith(String letter) {
    return 'با $letter اشتباه می‌گیرد';
  }

  @override
  String get noRecordingsNote =>
      'هیچ صدایی ذخیره نمی‌شود، پس چیزی برای پخش دوباره نیست.';

  @override
  String get chooseLanguage => 'زبان را انتخاب کنید';

  @override
  String get actionStart => 'شروع';

  @override
  String get parentAreaButton => 'برای بزرگ‌ترها';

  @override
  String get stickerBook => 'دفتر برچسب‌ها';

  @override
  String get stickerNew => 'یک برچسب جدید!';

  @override
  String get actionPutInBook => 'بگذارش در دفترم';

  @override
  String stickerCount(String earned, String total) {
    return '$earned از $total';
  }

  @override
  String get restTitle => 'وقت استراحت';

  @override
  String get restBody => 'فردا برگرد تا نخلت بزرگ‌تر شود.';

  @override
  String get actionAskGrownUp => 'از یک بزرگ‌تر کمک بگیر';

  @override
  String get reviewTime => 'بیا دوباره مرور کنیم';

  @override
  String streakDayPlayed(String day) {
    return '$day: تمرین کرد';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: سپر نگهش داشت';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: تمرین نکرد';
  }

  @override
  String streakDayToday(String day) {
    return '$day: امروز';
  }

  @override
  String get streakShieldUsed => 'سپر این هفته استفاده شد';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count روز پشت سر هم',
      one: '۱ روز پشت سر هم',
      zero: 'هنوز روز پیاپی نیست',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'اولین مرحله';

  @override
  String get badgeFirstWorld => 'یک درس کامل';

  @override
  String get badgeAllLetters => 'همهٔ حرف‌ها';

  @override
  String get badgeThreeStarsTen => 'ستاره‌جمع‌کن';

  @override
  String get badgeWholeBook => 'همهٔ کتاب';

  @override
  String get badgeFirstWord => 'اولین کلمه';

  @override
  String get badgeMastered10 => 'کاشف صداها';

  @override
  String get badgeMastered50 => 'استاد صداها';

  @override
  String get badgeMixupFixed => 'اشتباه درست شد';

  @override
  String get badgeTraced10 => 'دست دقیق';

  @override
  String get badgeStreak3 => 'سه روز';

  @override
  String get badgeStreak7 => 'یک هفتهٔ کامل';

  @override
  String get badgeStreak30 => 'یک ماه کامل';

  @override
  String get badgeShieldSaved => 'سپر نجاتش داد';

  @override
  String get badgeDays10 => 'ده روز تمرین';

  @override
  String get parentTitle => 'بخش والدین';

  @override
  String get childrenTitle => 'کودکان';

  @override
  String get addChild => 'افزودن کودک';

  @override
  String editChild(String name) {
    return 'ویرایش $name';
  }

  @override
  String get nicknameLabel => 'نام مستعار';

  @override
  String get nicknameHint => 'نام مستعار بنویسید، نه نام واقعی';

  @override
  String get avatarLabel => 'تصویر';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'ستاره',
      '1': 'ماه',
      '2': 'برگ',
      '3': 'قطره',
      '4': 'خورشید',
      '5': 'کتاب',
      '6': 'گل',
      '7': 'کوه',
      'other': 'تصویر',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return 'کودک $n';
  }

  @override
  String get playingNow => 'اکنون مشغول است';

  @override
  String actionPlayAs(String name) {
    return 'شروع با $name';
  }

  @override
  String get actionSave => 'ذخیره';

  @override
  String get actionCancel => 'لغو';

  @override
  String deleteChildQuestion(String name) {
    return '$name و همهٔ پیشرفتش حذف شود؟';
  }

  @override
  String get progressTitle => 'پیشرفت';

  @override
  String progressSummary(String levels, String stars) {
    return 'مرحله‌های تمام‌شده: $levels · ستاره‌ها: $stars';
  }

  @override
  String get keepsMissing => 'زیاد اشتباه می‌کند';

  @override
  String get nothingMissed => 'هنوز اشتباهی نداشته است.';

  @override
  String get practiseTogether => 'با هم تمرین کنید';

  @override
  String get practiseAlone => 'تمرین';

  @override
  String get settingsTitle => 'تنظیمات';

  @override
  String get dailyLimit => 'محدودیت زمان روزانه';

  @override
  String get limitOff => 'نامحدود';

  @override
  String limitMinutes(String n) {
    return '$n دقیقه';
  }

  @override
  String get soundEffects => 'جلوه‌های صوتی';

  @override
  String get soundEffectsNote => 'صدای قاری هیچ‌وقت قطع نمی‌شود.';

  @override
  String get speakingChecks => 'بررسی تلفظ';

  @override
  String get speakingNote =>
      'اگر خاموش باشد، کودک فقط گوش می‌دهد و لمس می‌کند.';

  @override
  String get speakingNotReady =>
      'بررسی تلفظ هنوز در حال آزمایش است و وقتی آماده شود، با یک به‌روزرسانی شروع می‌شود.';

  @override
  String get languageTitle => 'زبان';

  @override
  String get micConsentTitle => 'اجازه می‌دهید از صدای فرزندتان استفاده کنیم؟';

  @override
  String get micConsentBody =>
      'چه چیزی فرستاده می‌شود: صدای کوتاهی از فرزندتان هنگام خواندن یک حرف.\nچرا: فقط برای بررسی خواندن، با هدف آموزش.\nکجا: به سرور خود ما، نه به هیچ شرکت دیگری.\nچیزی نگه داشته نمی‌شود: صدا بلافاصله پس از بررسی پاک می‌شود.\nهر وقت بخواهید می‌توانید آن را در بخش والدین خاموش کنید.\nاین کار هنوز شروع نشده است و تا آماده شدن آن، میکروفون خاموش می‌ماند.';

  @override
  String get actionAgree => 'موافقم';

  @override
  String get actionNotNow => 'الان نه';

  @override
  String get micConsentGiven => 'اجازهٔ میکروفون داده شده';

  @override
  String get withdrawConsent => 'پس گرفتن رضایت';

  @override
  String get privacyTitle => 'حریم خصوصی';

  @override
  String get privacyNote =>
      'نه تبلیغ، نه خرید، نه ردیابی. پیشرفت در همین گوشی نگه داشته می‌شود و برای ما فرستاده نمی‌شود؛ ممکن است نسخهٔ پشتیبان گوشی شما آن را کپی کند.';

  @override
  String get gateTitle => 'برای بزرگ‌ترها';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · با $letter اشتباه می‌گیرد';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned از $total ستاره';
  }

  @override
  String openingWelcome(String name) {
    return 'خوش آمدی $name!';
  }

  @override
  String get openingAskName => 'اسمت چیست؟';

  @override
  String get openingNameLabel => 'نام یا نام مستعار';

  @override
  String get openGate => 'در را باز کن';

  @override
  String get enterWithoutName => 'ورود بدون نام';

  @override
  String get gateSoon => 'به‌زودی';

  @override
  String get gateSoonNote => 'این در به‌زودی باز می‌شود، ان‌شاءالله.';

  @override
  String get lessonSoonNote => 'این درس به‌زودی باز می‌شود، ان‌شاءالله.';

  @override
  String nextLetter(String name) {
    return 'بعدی: $name';
  }

  @override
  String whereIsLetter(String name) {
    return '$name کجاست؟';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'بنویس'});
    return 'حرف $name را $_temp0';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'بنویس'});
    return '$child، حرف $name را $_temp0';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'آفرین!'});
    return 'خدا به تو برکت بدهد. $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'آفرین!'});
    return '$child، خدا به تو برکت بدهد. $_temp0';
  }

  @override
  String get childBoy => 'پسر';

  @override
  String get childGirl => 'دختر';

  @override
  String get familySession => 'جلسهٔ خانوادگی';

  @override
  String get reviewRow => 'مرور';

  @override
  String get familyYes => 'بله';

  @override
  String get familyNo => 'نه';

  @override
  String get familyAgain => 'دوباره بگو';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'fam_hello': 'سلام علیکم. من معلم هوش مصنوعی برای «القاعدة المدنیة» هستم. آیا بزرگ‌تری از خانواده کنارت هست؟',
      'fam_next': 'الان بزرگ‌تری از خانواده کنارت هست؟',
      'fam_call': 'یک بزرگ‌تر از خانواده را صدا کن. آمد؟',
      'fam_later':
          'اشکالی ندارد. وقتی کسی از خانواده کنارت بود، دور هم جمع می‌شویم.',
      'fam_welcome': 'همگی خوش آمدید.',
      'fam_grown':
          'نوبت بزرگ‌تر است. نام حرف $letter را بخوانید، سپس با هم تکرار کنید. درست خوانده شد؟',
      'fam_child':
          'حالا نوبت توست. نام حرف $letter را بخوان تا خانواده گوش بدهند. درست خوانده شد؟',
      'fam_again':
          'اشکالی ندارد. به حرف $letter گوش کنید، سپس با هم بگویید. حالا درست خوانده شد؟',
      'fam_well_done': 'خدا به همهٔ شما برکت بدهد.',
      'fam_thank': 'از کسی که کنارت نشست تشکر کن.',
      'fam_wait': 'عجله نکنید. تمام شد؟',
      'fam_teach': 'حالا تو معلمی. حرف‌ها را یکی‌یکی نشان بده تا خانواده بخوانند. تمام شد؟',
      'fam_point': 'بزرگ‌تر نام یک حرف را می‌گوید و تو انگشتت را روی آن می‌گذاری. سپس جایتان را عوض کنید. تمام شد؟',
      'fam_palm': 'با انگشتت حرفی را کف دست همراهت بنویس تا حدس بزند چیست. سپس جایتان را عوض کنید. تمام شد؟',
      'fam_draw':
          'حالا یک کاغذ بردارید و حرف $letter را با هم بنویسید. تمام شد؟',
      'fam_shapes':
          'یک کاغذ بردارید و هر کدام یکی از شکل‌های حرف $letter را بنویسید. تمام شد؟',
      'fam_search':
          'کتاب را باز کنید و حرف $letter را با هم در صفحه پیدا کنید. تمام شد؟',
      'fam_show':
          'به همراهت یاد بده حرف $letter چگونه نوشته می‌شود، سپس آن را با هم بنویسید. تمام شد؟',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get familyStop => 'پایان جلسه';

  @override
  String get familyGrownUp => 'یک بزرگ‌تر پاسخ می‌دهد';

  @override
  String get askTutor => 'از معلم بپرسید';

  @override
  String get askTutorNote =>
      'برای والدین: بپرسید چگونه با کتاب «القاعدة المدنیة» به فرزندتان آموزش دهید. پاسخ‌ها سخن خود کتاب است و هوش مصنوعی فقط صفحهٔ مناسب را انتخاب می‌کند.';

  @override
  String get askTutorHint => 'سؤالتان را بنویسید';

  @override
  String get actionSend => 'فرستادن';

  @override
  String get askTutorPrivacy =>
      'فقط سؤال شما برای یک سرویس هوش مصنوعی فرستاده می‌شود. لطفاً نام فرزندتان را ننویسید.';

  @override
  String askTutorPage(String page) {
    return 'از کتاب، صفحهٔ $page';
  }

  @override
  String get askTutorOutside =>
      'این بیرون از چیزی است که آموزش می‌دهم. من فقط از باب اول «القاعدة المدنیة» پاسخ می‌دهم.';

  @override
  String get askTutorUnclear =>
      'متوجه نشدم. جور دیگری بپرسید یا یکی از سؤال‌های بالا را انتخاب کنید.';

  @override
  String get askTutorAway =>
      'الان دسترسی به معلم ممکن نیست. سؤال‌های آمادهٔ بالا بدون اینترنت کار می‌کنند.';

  @override
  String get askTutorWaiting => 'در کتاب جست‌وجو می‌کنم…';

  @override
  String get askTutorOpen =>
      'سؤال‌هایی دربارهٔ آموزش فرزندتان، با پاسخ از کتاب';

  @override
  String sameLetterName(String letter) {
    return 'شکل تازه، همان نام: $letter';
  }

  @override
  String get allLessonsOpen => 'باز کردن همهٔ درس‌ها';

  @override
  String get allLessonsOpenNote =>
      'هر درس یا جلسهٔ خانوادگی را بدون انتظار شروع کنید و از نوشتن بگذرید.';

  @override
  String babDone(String bab) {
    return '$bab را تمام کردی!';
  }

  @override
  String get farmTitle => 'نخلستان من';

  @override
  String farmCount(String done, String total) {
    return '$done از $total نخل کاشته شده';
  }

  @override
  String get farmEmpty => 'یک حرف را تمام کن تا اولین نخلت را بکاری';

  @override
  String farmPalm(String name) {
    return 'نخل $name';
  }

  @override
  String farmPlace(String name) {
    return 'جای نخل $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'کاشتی'});
    return 'نخل $name را $_temp0';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'مادر',
      'father': 'پدر',
      'grandmother': 'مادربزرگ',
      'grandfather': 'پدربزرگ',
      'sibling': 'برادر یا خواهر',
      'other': 'یک بزرگ‌تر دیگر',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'شروع کنیم';

  @override
  String get familyNobody => 'الان هیچ‌کس نیست';

  @override
  String get familyTutor => 'معلم هوشمند';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'شاگرد'});
    return '$_temp0';
  }

  @override
  String get familyElder => 'بزرگ‌تر';

  @override
  String familyTurnOf(String name) {
    return 'نوبت $name';
  }

  @override
  String get familyTogether => 'همه با هم';

  @override
  String get familyHear => 'برای شنیدن، حرف را لمس کنید';

  @override
  String familyInvite(String name) {
    return '$name: شاگرد، پدر یا مادر، و معلم';
  }

  @override
  String get familyHeld => 'خانواده کنار هم نشستند';

  @override
  String get gateWho => 'امروز چه کسی یاد می‌گیرد؟';

  @override
  String get gateSomeoneElse => 'یک نفر دیگر';

  @override
  String familyCount(String done, String total) {
    return 'جلسه‌های خانوادگی: $done از $total';
  }

  @override
  String get welcomeOverline => 'برای والدین';

  @override
  String get welcomeTitle => 'به المدنية خوش آمدید';

  @override
  String get welcomeLearn =>
      'فرزندتان حرف‌ها را از کتاب «القاعدة المدنیة» یاد می‌گیرد: گوش می‌دهد، پیدا می‌کند، می‌نویسد و سپس کنار خانواده می‌نشیند.';

  @override
  String get welcomeFollow =>
      'فرزندانتان را اضافه می‌کنید (تا ۴ نفر) و می‌بینید هر کدام چه یاد گرفته است.';

  @override
  String get welcomeGifts =>
      'پس از هر سه حرف، یک میوه برای هدیه دادن به فرزندتان و یک عادت سالم برای انجام دادن با هم پیشنهاد می‌کنیم.';

  @override
  String get welcomeKept =>
      'نام‌ها و پیشرفت در همین گوشی نگه داشته می‌شود و برای ما فرستاده نمی‌شود. ممکن است نسخهٔ پشتیبان گوشی شما آن‌ها را کپی کند.';

  @override
  String get welcomeNoVoice =>
      'برنامه صدای فرزندتان را ضبط نمی‌کند. نه تبلیغ، نه خرید، نه ردیابی.';

  @override
  String get welcomeWithdraw =>
      'هر وقت بخواهید می‌توانید رضایتتان را در بخش والدین پس بگیرید.';

  @override
  String get welcomeAgree => 'من پدر یا مادر هستم و موافقم';

  @override
  String get whoLearnsTitle => 'چه کسی یاد می‌گیرد؟';

  @override
  String get whoLearnsBody =>
      'فرزندانتان را الان اضافه کنید، یا بگذارید کودک نامش را کنار در بنویسد.';

  @override
  String get consentCardTitle => 'رضایت والدین';

  @override
  String consentGivenOn(String date) {
    return 'تاریخ رضایت: $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'رضایتتان را پس می‌گیرید؟ برنامه تا موافقت دوبارهٔ شما برای فرزندانتان بسته می‌شود. پیشرفتشان در همین گوشی می‌ماند؛ برای پاک کردن آن، کودک را حذف کنید.';

  @override
  String childProgressOf(String done, String total) {
    return '$done از $total گام';
  }

  @override
  String get childLetters => 'گام‌های تمام‌شده';

  @override
  String get childStars => 'ستاره‌ها';

  @override
  String get childDays => 'روزهای این هفته';

  @override
  String get lessonsProgress => 'درس به درس';

  @override
  String get fruitTitle => 'میوه‌ها';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n گام دیگر تا میوهٔ بعدی',
      one: 'یک گام دیگر تا میوهٔ بعدی',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'میوه‌ای برای $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'او'});
    return '$_temp0 سه گام تازه را تمام کرد. پیشنهاد ما: $fruit.';
  }

  @override
  String get fruitAnother => 'یک میوهٔ دیگر';

  @override
  String get fruitGive => 'به او دادیم';

  @override
  String fruitGivenOn(String date) {
    return 'تاریخ دادن: $date';
  }

  @override
  String get fruitWaits => 'هنوز داده نشده';

  @override
  String get fruitCare =>
      'هر میوه‌ای که در خانه دارید خوب است. میوه‌ای مناسب فرزندتان انتخاب کنید و برای کوچک‌ترها ریز خرد کنید.';

  @override
  String get fruitSwitch => 'پیشنهاد میوه پس از هر سه حرف';

  @override
  String get fruitSwitchNote =>
      'این فقط پیشنهادی برای شماست. برنامه چیزی نمی‌فروشد.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'خرما',
      'banana': 'موز',
      'apple': 'سیب',
      'orange': 'پرتقال',
      'grapes': 'انگور',
      'pomegranate': 'انار',
      'figs': 'انجیر',
      'watermelon': 'هندوانه',
      'other': 'میوه',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'سه گام تازه تمام شد!';

  @override
  String get giftKidCall => 'مادر یا پدرت را صدا کن';

  @override
  String get giftTogether => 'با هم هستیم';

  @override
  String get giftLater => 'بعداً';

  @override
  String giftParentTitle(String name) {
    return 'میوه‌ای به شادی $name';
  }

  @override
  String get giftParentTitlePlain => 'میوه‌ای برای شادی با هم';

  @override
  String giftParentBody(String fruit) {
    return 'پیشنهاد می‌کنیم $fruit بخرید و با هم بخورید.';
  }

  @override
  String get giftHabitTitle => 'یک عادت سالم برای شروع با هم';

  @override
  String get giftKeep => 'یادآوری در بخش والدین';

  @override
  String get habitsTitle => 'عادت‌های سالم من';

  @override
  String get habitsAsk => 'امروز چه کارهایی کردی؟';

  @override
  String get habitsMore => 'با هر میوه یک عادت تازه می‌آید';

  @override
  String get habitsWeek => 'عادت‌های این هفته';

  @override
  String habitDoneToday(String habit) {
    return '$habit: امروز انجام شد';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n روز',
      one: '۱ روز',
      zero: 'هنوز نه',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'پیش از غذا دست‌هایم را می‌شویم';

  @override
  String get habitWater => 'آب می‌نوشم';

  @override
  String get habitTeeth => 'دندان‌هایم را مسواک می‌زنم';

  @override
  String get habitSleep => 'زود می‌خوابم';

  @override
  String get habitFruit => 'هر روز میوه می‌خورم';

  @override
  String get habitMove => 'بازی و ورزش می‌کنم';

  @override
  String get habitRightHand => 'بسم‌الله می‌گویم و با دست راست غذا می‌خورم';

  @override
  String get habitChew => 'غذایم را خوب می‌جوم';

  @override
  String get familySessions => 'جلسه‌های خانوادگی';

  @override
  String get familyLocked => 'اول حرف را بنویس، بعد جلسهٔ خانوادگی باز می‌شود';

  @override
  String familyAfterDrawing(String name) {
    return 'پس از نوشتن $name باز می‌شود';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'گوش دادن',
      'find': 'پیدا کردن',
      'draw': 'نوشتن',
      'other': 'جلسهٔ خانوادگی',
    });
    return '$_temp0';
  }
}
