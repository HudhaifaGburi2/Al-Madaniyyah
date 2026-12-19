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
}
