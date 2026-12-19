// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class L10nPa extends L10n {
  L10nPa([String locale = 'pa']) : super(locale);

  @override
  String get appTitle => 'المدنية';

  @override
  String get stepListen => 'Listen';

  @override
  String get stepFindIt => 'Find it';

  @override
  String get stepTraceIt => 'Trace it';

  @override
  String get stepSayIt => 'Say it';

  @override
  String get micHint => 'Press and say it';

  @override
  String get feedbackRight => 'That\'s right!';

  @override
  String get feedbackTryAgain => 'Close! Listen again and try once more.';

  @override
  String get feedbackCouldntHear =>
      'I couldn\'t hear you. Hold the phone closer.';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionListenAgain => 'Listen again';

  @override
  String starsEarned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
      zero: 'No stars yet',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get parentGateHint => 'Grown-ups: press and hold for 3 seconds';

  @override
  String worldTitle(String number) {
    return 'Lesson $number';
  }

  @override
  String get sampleContent => 'Sample content';

  @override
  String levelLabel(String number) {
    return 'Level $number';
  }

  @override
  String levelLockedLabel(String number) {
    return 'Level $number, locked';
  }

  @override
  String levelDoneLabel(String number, String stars, String total) {
    return 'Level $number, $stars of $total stars';
  }

  @override
  String get mapLocked => 'Finish the glowing one first';

  @override
  String get stopLevelQuestion => 'Stop this level?';

  @override
  String get actionKeepGoing => 'Keep going';

  @override
  String get actionStop => 'Stop';

  @override
  String get actionClose => 'Close';

  @override
  String get levelDone => 'You did it!';

  @override
  String traceLabel(String name) {
    return 'Trace $name';
  }

  @override
  String get openBook => 'See the book pages';

  @override
  String pageLabel(String number) {
    return 'Page $number';
  }
}

/// The translations for Panjabi Punjabi, using the Arabic script (`pa_Arab`).
class L10nPaArab extends L10nPa {
  L10nPaArab() : super('pa_Arab');

  @override
  String get appTitle => 'المدنية';
}
