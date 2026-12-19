import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_az.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_ckb.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_id.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ps.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sd.dart';
import 'app_localizations_so.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('az'),
    Locale('bn'),
    Locale('ckb'),
    Locale('en'),
    Locale('fa'),
    Locale('fr'),
    Locale('ha'),
    Locale('id'),
    Locale('kk'),
    Locale('ms'),
    Locale('pa'),
    Locale.fromSubtags(languageCode: 'pa', scriptCode: 'Arab'),
    Locale('ps'),
    Locale('ru'),
    Locale('sd'),
    Locale('so'),
    Locale('sw'),
    Locale('tr'),
    Locale('ur'),
    Locale('uz'),
  ];

  /// App name in Latin letters. Arabic-script locales use المدنية.
  ///
  /// In en, this message translates to:
  /// **'Al-Madaniyyah'**
  String get appTitle;

  /// No description provided for @stepListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get stepListen;

  /// No description provided for @stepFindIt.
  ///
  /// In en, this message translates to:
  /// **'Find it'**
  String get stepFindIt;

  /// No description provided for @stepTraceIt.
  ///
  /// In en, this message translates to:
  /// **'Trace it'**
  String get stepTraceIt;

  /// No description provided for @stepSayIt.
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get stepSayIt;

  /// No description provided for @micHint.
  ///
  /// In en, this message translates to:
  /// **'Press and say it'**
  String get micHint;

  /// No description provided for @feedbackRight.
  ///
  /// In en, this message translates to:
  /// **'That\'s right!'**
  String get feedbackRight;

  /// No description provided for @feedbackTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Close! Listen again and try once more.'**
  String get feedbackTryAgain;

  /// No description provided for @feedbackCouldntHear.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t hear you. Hold the phone closer.'**
  String get feedbackCouldntHear;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionListenAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get actionListenAgain;

  /// No description provided for @starsEarned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No stars yet} =1{1 star} other{{count} stars}}'**
  String starsEarned(int count);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String streakDays(int count);

  /// No description provided for @parentGateHint.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups: press and hold for 3 seconds'**
  String get parentGateHint;

  /// No description provided for @worldTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String worldTitle(String number);

  /// Marks stand-in lesson content that was typed by hand, not imported from the book.
  ///
  /// In en, this message translates to:
  /// **'Sample content'**
  String get sampleContent;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelLabel(String number);

  /// No description provided for @levelLockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {number}, locked'**
  String levelLockedLabel(String number);

  /// No description provided for @levelDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {number}, {stars} of {total} stars'**
  String levelDoneLabel(String number, String stars, String total);

  /// Spoken when a child taps a locked level.
  ///
  /// In en, this message translates to:
  /// **'Finish the glowing one first'**
  String get mapLocked;

  /// No description provided for @stopLevelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop this level?'**
  String get stopLevelQuestion;

  /// No description provided for @actionKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get actionKeepGoing;

  /// No description provided for @actionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get actionStop;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @levelDone.
  ///
  /// In en, this message translates to:
  /// **'You did it!'**
  String get levelDone;

  /// No description provided for @traceLabel.
  ///
  /// In en, this message translates to:
  /// **'Trace {name}'**
  String traceLabel(String name);

  /// Button on a world's band that opens the printed pages.
  ///
  /// In en, this message translates to:
  /// **'See the book pages'**
  String get openBook;

  /// No description provided for @pageLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageLabel(String number);

  /// No description provided for @companionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your palm tree'**
  String get companionLabel;

  /// No description provided for @badgeNotYet.
  ///
  /// In en, this message translates to:
  /// **'{title}, not yet'**
  String badgeNotYet(String title);

  /// No description provided for @streakShieldReady.
  ///
  /// In en, this message translates to:
  /// **'Streak shield ready'**
  String get streakShieldReady;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'Lessons are always in Arabic. This changes the app\'s words and voice.'**
  String get languageNote;

  /// Small numbers in words for the parent gate, so a pre-reader cannot match digits.
  ///
  /// In en, this message translates to:
  /// **'{n, select, 2{two} 3{three} 4{four} 5{five} 6{six} 7{seven} 8{eight} 9{nine} other{{n}}}'**
  String numberWord(String n);

  /// No description provided for @gateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups: what is {a} plus {b}?'**
  String gateQuestion(String a, String b);

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @weekTitle.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekTitle;

  /// No description provided for @tagMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get tagMastered;

  /// No description provided for @tagPractise.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get tagPractise;

  /// No description provided for @tagNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tagNew;

  /// No description provided for @mixedWith.
  ///
  /// In en, this message translates to:
  /// **'mixed with {letter}'**
  String mixedWith(String letter);

  /// No description provided for @noRecordingsNote.
  ///
  /// In en, this message translates to:
  /// **'No recordings are kept, so there is nothing to play back.'**
  String get noRecordingsNote;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'az',
    'bn',
    'ckb',
    'en',
    'fa',
    'fr',
    'ha',
    'id',
    'kk',
    'ms',
    'pa',
    'ps',
    'ru',
    'sd',
    'so',
    'sw',
    'tr',
    'ur',
    'uz',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'pa':
      {
        switch (locale.scriptCode) {
          case 'Arab':
            return L10nPaArab();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return L10nAr();
    case 'az':
      return L10nAz();
    case 'bn':
      return L10nBn();
    case 'ckb':
      return L10nCkb();
    case 'en':
      return L10nEn();
    case 'fa':
      return L10nFa();
    case 'fr':
      return L10nFr();
    case 'ha':
      return L10nHa();
    case 'id':
      return L10nId();
    case 'kk':
      return L10nKk();
    case 'ms':
      return L10nMs();
    case 'pa':
      return L10nPa();
    case 'ps':
      return L10nPs();
    case 'ru':
      return L10nRu();
    case 'sd':
      return L10nSd();
    case 'so':
      return L10nSo();
    case 'sw':
      return L10nSw();
    case 'tr':
      return L10nTr();
    case 'ur':
      return L10nUr();
    case 'uz':
      return L10nUz();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
