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
import 'app_localizations_ky.dart';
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
    Locale('ky'),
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

  /// No description provided for @languageFollowPhone.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get languageFollowPhone;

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

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get chooseLanguage;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @parentAreaButton.
  ///
  /// In en, this message translates to:
  /// **'For grown-ups'**
  String get parentAreaButton;

  /// No description provided for @stickerBook.
  ///
  /// In en, this message translates to:
  /// **'Sticker book'**
  String get stickerBook;

  /// Heading of the full-screen moment when a sticker is earned.
  ///
  /// In en, this message translates to:
  /// **'A new sticker!'**
  String get stickerNew;

  /// The one button on the sticker moment; closes it.
  ///
  /// In en, this message translates to:
  /// **'Put it in my book'**
  String get actionPutInBook;

  /// No description provided for @stickerCount.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total}'**
  String stickerCount(String earned, String total);

  /// No description provided for @restTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to rest'**
  String get restTitle;

  /// No description provided for @restBody.
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow to grow your palm.'**
  String get restBody;

  /// No description provided for @actionAskGrownUp.
  ///
  /// In en, this message translates to:
  /// **'Ask a grown-up'**
  String get actionAskGrownUp;

  /// No description provided for @reviewTime.
  ///
  /// In en, this message translates to:
  /// **'Let\'s look again'**
  String get reviewTime;

  /// No description provided for @streakDayPlayed.
  ///
  /// In en, this message translates to:
  /// **'{day}: played'**
  String streakDayPlayed(String day);

  /// No description provided for @streakDayShielded.
  ///
  /// In en, this message translates to:
  /// **'{day}: kept by the shield'**
  String streakDayShielded(String day);

  /// No description provided for @streakDayNotPlayed.
  ///
  /// In en, this message translates to:
  /// **'{day}: not played'**
  String streakDayNotPlayed(String day);

  /// No description provided for @streakDayToday.
  ///
  /// In en, this message translates to:
  /// **'{day}: today'**
  String streakDayToday(String day);

  /// No description provided for @streakShieldUsed.
  ///
  /// In en, this message translates to:
  /// **'This week\'s shield is used'**
  String get streakShieldUsed;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1 day in a row} other{{count} days in a row}}'**
  String streakTitle(int count);

  /// No description provided for @badgeFirstLevel.
  ///
  /// In en, this message translates to:
  /// **'First level'**
  String get badgeFirstLevel;

  /// No description provided for @badgeFirstWorld.
  ///
  /// In en, this message translates to:
  /// **'A whole lesson'**
  String get badgeFirstWorld;

  /// No description provided for @badgeAllLetters.
  ///
  /// In en, this message translates to:
  /// **'All the letters'**
  String get badgeAllLetters;

  /// No description provided for @badgeThreeStarsTen.
  ///
  /// In en, this message translates to:
  /// **'Star collector'**
  String get badgeThreeStarsTen;

  /// No description provided for @badgeWholeBook.
  ///
  /// In en, this message translates to:
  /// **'The whole book'**
  String get badgeWholeBook;

  /// No description provided for @badgeFirstWord.
  ///
  /// In en, this message translates to:
  /// **'First word'**
  String get badgeFirstWord;

  /// No description provided for @badgeMastered10.
  ///
  /// In en, this message translates to:
  /// **'Sound explorer'**
  String get badgeMastered10;

  /// No description provided for @badgeMastered50.
  ///
  /// In en, this message translates to:
  /// **'Sound master'**
  String get badgeMastered50;

  /// No description provided for @badgeMixupFixed.
  ///
  /// In en, this message translates to:
  /// **'Mix-up fixed'**
  String get badgeMixupFixed;

  /// No description provided for @badgeTraced10.
  ///
  /// In en, this message translates to:
  /// **'Careful hand'**
  String get badgeTraced10;

  /// No description provided for @badgeStreak3.
  ///
  /// In en, this message translates to:
  /// **'Three days'**
  String get badgeStreak3;

  /// No description provided for @badgeStreak7.
  ///
  /// In en, this message translates to:
  /// **'A whole week'**
  String get badgeStreak7;

  /// No description provided for @badgeStreak30.
  ///
  /// In en, this message translates to:
  /// **'A whole month'**
  String get badgeStreak30;

  /// No description provided for @badgeShieldSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved by the shield'**
  String get badgeShieldSaved;

  /// No description provided for @badgeDays10.
  ///
  /// In en, this message translates to:
  /// **'Ten days of practice'**
  String get badgeDays10;

  /// No description provided for @parentTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent area'**
  String get parentTitle;

  /// No description provided for @childrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get childrenTitle;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addChild;

  /// No description provided for @editChild.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editChild(String name);

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Use a nickname, not a real name'**
  String get nicknameHint;

  /// No description provided for @avatarLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get avatarLabel;

  /// No description provided for @avatarName.
  ///
  /// In en, this message translates to:
  /// **'{n, select, 0{Star} 1{Moon} 2{Leaf} 3{Drop} 4{Sun} 5{Book} 6{Flower} 7{Mountain} other{Picture}}'**
  String avatarName(String n);

  /// No description provided for @unnamedChild.
  ///
  /// In en, this message translates to:
  /// **'Child {n}'**
  String unnamedChild(String n);

  /// No description provided for @playingNow.
  ///
  /// In en, this message translates to:
  /// **'Playing now'**
  String get playingNow;

  /// No description provided for @actionPlayAs.
  ///
  /// In en, this message translates to:
  /// **'Play as {name}'**
  String actionPlayAs(String name);

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @deleteChildQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all their progress?'**
  String deleteChildQuestion(String name);

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressSummary.
  ///
  /// In en, this message translates to:
  /// **'Levels done: {levels} · Stars: {stars}'**
  String progressSummary(String levels, String stars);

  /// No description provided for @keepsMissing.
  ///
  /// In en, this message translates to:
  /// **'Keeps missing'**
  String get keepsMissing;

  /// No description provided for @nothingMissed.
  ///
  /// In en, this message translates to:
  /// **'Nothing missed yet.'**
  String get nothingMissed;

  /// No description provided for @practiseTogether.
  ///
  /// In en, this message translates to:
  /// **'Practise together'**
  String get practiseTogether;

  /// The child's own practice button on the map: what smart review brings back today (P1-23). Read aloud by screen readers.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get practiseAlone;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @dailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily time limit'**
  String get dailyLimit;

  /// No description provided for @limitOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get limitOff;

  /// No description provided for @limitMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String limitMinutes(String n);

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsNote.
  ///
  /// In en, this message translates to:
  /// **'The reciter is never muted.'**
  String get soundEffectsNote;

  /// No description provided for @speakingChecks.
  ///
  /// In en, this message translates to:
  /// **'Speaking checks'**
  String get speakingChecks;

  /// No description provided for @speakingNote.
  ///
  /// In en, this message translates to:
  /// **'Off: your child listens and taps only.'**
  String get speakingNote;

  /// No description provided for @speakingNotReady.
  ///
  /// In en, this message translates to:
  /// **'Speaking checks are still being tested. They will start in an update once they are ready.'**
  String get speakingNotReady;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @micConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'May we use your child\'s voice?'**
  String get micConsentTitle;

  /// No description provided for @micConsentBody.
  ///
  /// In en, this message translates to:
  /// **'What is sent: a short clip of your child reading a letter.\nWhy: only to check the reading, for learning.\nWhere: to our own server, and to no other company.\nNothing is kept: the clip is deleted as soon as it is checked.\nYou can turn this off at any time in the parent area.\nThis has not started yet, and the microphone stays off until it is ready.'**
  String get micConsentBody;

  /// No description provided for @actionAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get actionAgree;

  /// No description provided for @actionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionNotNow;

  /// No description provided for @micConsentGiven.
  ///
  /// In en, this message translates to:
  /// **'Microphone allowed'**
  String get micConsentGiven;

  /// No description provided for @withdrawConsent.
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent'**
  String get withdrawConsent;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'No ads, no purchases and no tracking. Progress is kept on this phone and is not sent to us; your phone\'s own backup may copy it.'**
  String get privacyNote;

  /// No description provided for @gateTitle.
  ///
  /// In en, this message translates to:
  /// **'For grown-ups'**
  String get gateTitle;

  /// A row in the parent's progress list: the sound's name and the sound it is mixed up with. One sentence so each language can order them.
  ///
  /// In en, this message translates to:
  /// **'{name} · mixed with {letter}'**
  String progressRowMixed(String name, String letter);

  /// What a screen reader says for the stars of a finished level, with digits in the UI's numerals.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} stars'**
  String starsOfThree(String earned, String total);

  /// No description provided for @openingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String openingWelcome(String name);

  /// No description provided for @openingAskName.
  ///
  /// In en, this message translates to:
  /// **'What is your name?'**
  String get openingAskName;

  /// No description provided for @openingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name or nickname'**
  String get openingNameLabel;

  /// No description provided for @openGate.
  ///
  /// In en, this message translates to:
  /// **'Open the gate'**
  String get openGate;

  /// No description provided for @enterWithoutName.
  ///
  /// In en, this message translates to:
  /// **'Go in without a name'**
  String get enterWithoutName;

  /// No description provided for @gateSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get gateSoon;

  /// No description provided for @gateSoonNote.
  ///
  /// In en, this message translates to:
  /// **'This gate opens soon, in sha Allah.'**
  String get gateSoonNote;

  /// No description provided for @lessonSoonNote.
  ///
  /// In en, this message translates to:
  /// **'This lesson opens soon, in sha Allah.'**
  String get lessonSoonNote;

  /// No description provided for @nextLetter.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextLetter(String name);

  /// No description provided for @whereIsLetter.
  ///
  /// In en, this message translates to:
  /// **'Where is {name}?'**
  String whereIsLetter(String name);

  /// No description provided for @drawLetter.
  ///
  /// In en, this message translates to:
  /// **'{who, select, other{Draw}} {name}'**
  String drawLetter(String who, String name);

  /// No description provided for @drawLetterFor.
  ///
  /// In en, this message translates to:
  /// **'{who, select, other{Draw}} {name}, {child}'**
  String drawLetterFor(String who, String name, String child);

  /// No description provided for @praiseDraw.
  ///
  /// In en, this message translates to:
  /// **'May Allah bless you. {who, select, other{Well done!}}'**
  String praiseDraw(String who);

  /// No description provided for @praiseDrawFor.
  ///
  /// In en, this message translates to:
  /// **'May Allah bless you, {child}. {who, select, other{Well done!}}'**
  String praiseDrawFor(String who, String child);

  /// No description provided for @childBoy.
  ///
  /// In en, this message translates to:
  /// **'Boy'**
  String get childBoy;

  /// No description provided for @childGirl.
  ///
  /// In en, this message translates to:
  /// **'Girl'**
  String get childGirl;

  /// No description provided for @familySession.
  ///
  /// In en, this message translates to:
  /// **'Family session'**
  String get familySession;

  /// No description provided for @reviewRow.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewRow;

  /// No description provided for @familyYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get familyYes;

  /// No description provided for @familyNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get familyNo;

  /// No description provided for @familyAgain.
  ///
  /// In en, this message translates to:
  /// **'Say it again'**
  String get familyAgain;

  /// What the tutor's Arabic words in the family session mean, shown under them. The Arabic is in services/tutor/tutor/lines.py.
  ///
  /// In en, this message translates to:
  /// **'{line, select, fam_hello{Peace be upon you. I am an AI tutor for the Qaida Madaniyyah. Is a grown-up from your family with you?} fam_next{Is a grown-up from your family with you now?} fam_call{Call a grown-up from your family. Are they here?} fam_later{That\'s all right. We will meet when someone from your family is with you.} fam_welcome{Welcome, everyone.} fam_grown{The grown-up\'s turn. Read the letter\'s name, {letter}, then say it again together. Was it read correctly?} fam_child{Now it is your turn. Read the letter\'s name, {letter}, while your family listens. Was it read correctly?} fam_again{That\'s all right. Listen to the letter {letter}, then say it together. Is it read correctly now?} fam_well_done{May Allah bless you all.} fam_thank{Thank the person who sat with you.} fam_wait{Take your time. Have you finished?} fam_teach{Now you are the teacher. Point to one letter after another, and your family reads it. Have you finished?} fam_point{The grown-up says a letter\'s name, and you put your finger on it. Then swap turns. Have you finished?} fam_palm{Draw a letter with your finger on your partner\'s palm, and let them guess it. Then swap turns. Have you finished?} fam_draw{Now take a sheet of paper and draw the letter {letter} together. Have you finished?} fam_shapes{Take a sheet of paper, and each of you draws one shape of the letter {letter}. Have you finished?} fam_search{Open the book and look on the page together for the letter {letter}. Have you finished?} fam_show{Teach the person with you how to draw the letter {letter}, then draw it together. Have you finished?} other{}}'**
  String familySays(String line, String letter);

  /// No description provided for @familyStop.
  ///
  /// In en, this message translates to:
  /// **'End the session'**
  String get familyStop;

  /// No description provided for @familyGrownUp.
  ///
  /// In en, this message translates to:
  /// **'A grown-up answers'**
  String get familyGrownUp;

  /// No description provided for @askTutor.
  ///
  /// In en, this message translates to:
  /// **'Ask the tutor'**
  String get askTutor;

  /// No description provided for @askTutorNote.
  ///
  /// In en, this message translates to:
  /// **'For parents: ask how to teach your child with the Qaida Madaniyyah. The answers are the book\'s own words, and an AI picks the right page.'**
  String get askTutorNote;

  /// No description provided for @askTutorHint.
  ///
  /// In en, this message translates to:
  /// **'Type your question'**
  String get askTutorHint;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @askTutorPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Only your question is sent, to an AI service. Please don\'t write your child\'s name.'**
  String get askTutorPrivacy;

  /// No description provided for @askTutorPage.
  ///
  /// In en, this message translates to:
  /// **'From the book, page {page}'**
  String askTutorPage(String page);

  /// No description provided for @askTutorOutside.
  ///
  /// In en, this message translates to:
  /// **'That is outside what I teach. I only answer from the first chapter of the Qaida Madaniyyah.'**
  String get askTutorOutside;

  /// No description provided for @askTutorUnclear.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t understand. Try asking another way, or pick a question above.'**
  String get askTutorUnclear;

  /// No description provided for @askTutorAway.
  ///
  /// In en, this message translates to:
  /// **'The tutor can\'t be reached right now. The ready questions above work without internet.'**
  String get askTutorAway;

  /// No description provided for @askTutorWaiting.
  ///
  /// In en, this message translates to:
  /// **'Looking in the book…'**
  String get askTutorWaiting;

  /// No description provided for @askTutorOpen.
  ///
  /// In en, this message translates to:
  /// **'Questions about teaching your child, answered from the book'**
  String get askTutorOpen;

  /// No description provided for @sameLetterName.
  ///
  /// In en, this message translates to:
  /// **'A new shape, the same name: {letter}'**
  String sameLetterName(String letter);

  /// No description provided for @allLessonsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open all lessons'**
  String get allLessonsOpen;

  /// No description provided for @allLessonsOpenNote.
  ///
  /// In en, this message translates to:
  /// **'Start any lesson or family session, and skip drawings, without waiting.'**
  String get allLessonsOpenNote;

  /// No description provided for @babDone.
  ///
  /// In en, this message translates to:
  /// **'You finished {bab}!'**
  String babDone(String bab);

  /// No description provided for @farmTitle.
  ///
  /// In en, this message translates to:
  /// **'My farm'**
  String get farmTitle;

  /// No description provided for @farmCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} palms planted'**
  String farmCount(String done, String total);

  /// No description provided for @farmEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a letter to plant your first palm'**
  String get farmEmpty;

  /// No description provided for @farmPalm.
  ///
  /// In en, this message translates to:
  /// **'Palm of {name}'**
  String farmPalm(String name);

  /// No description provided for @farmPlace.
  ///
  /// In en, this message translates to:
  /// **'Place for the palm of {name}'**
  String farmPlace(String name);

  /// No description provided for @palmPlanted.
  ///
  /// In en, this message translates to:
  /// **'{who, select, other{You planted}} the palm of {name}'**
  String palmPlanted(String who, String name);

  /// No description provided for @familyMember.
  ///
  /// In en, this message translates to:
  /// **'{who, select, mother{Mother} father{Father} grandmother{Grandmother} grandfather{Grandfather} sibling{Brother or sister} other{Another grown-up}}'**
  String familyMember(String who);

  /// No description provided for @familyStart.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start'**
  String get familyStart;

  /// No description provided for @familyNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody now'**
  String get familyNobody;

  /// No description provided for @familyTutor.
  ///
  /// In en, this message translates to:
  /// **'AI tutor'**
  String get familyTutor;

  /// No description provided for @familyChild.
  ///
  /// In en, this message translates to:
  /// **'{who, select, other{Student}}'**
  String familyChild(String who);

  /// No description provided for @familyElder.
  ///
  /// In en, this message translates to:
  /// **'Grown-up'**
  String get familyElder;

  /// No description provided for @familyTurnOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s turn'**
  String familyTurnOf(String name);

  /// No description provided for @familyTogether.
  ///
  /// In en, this message translates to:
  /// **'All together'**
  String get familyTogether;

  /// No description provided for @familyHear.
  ///
  /// In en, this message translates to:
  /// **'Tap a letter to hear it'**
  String get familyHear;

  /// No description provided for @familyInvite.
  ///
  /// In en, this message translates to:
  /// **'{name}: student, parent and tutor'**
  String familyInvite(String name);

  /// No description provided for @familyHeld.
  ///
  /// In en, this message translates to:
  /// **'The family sat together'**
  String get familyHeld;

  /// No description provided for @gateWho.
  ///
  /// In en, this message translates to:
  /// **'Who is learning today?'**
  String get gateWho;

  /// No description provided for @gateSomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get gateSomeoneElse;

  /// No description provided for @familyCount.
  ///
  /// In en, this message translates to:
  /// **'Family sessions: {done} of {total}'**
  String familyCount(String done, String total);

  /// No description provided for @welcomeOverline.
  ///
  /// In en, this message translates to:
  /// **'For parents'**
  String get welcomeOverline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Al-Madaniyyah'**
  String get welcomeTitle;

  /// No description provided for @welcomeLearn.
  ///
  /// In en, this message translates to:
  /// **'Your child learns the letters from the Qaida: listen, find, draw, then a moment with the family.'**
  String get welcomeLearn;

  /// No description provided for @welcomeFollow.
  ///
  /// In en, this message translates to:
  /// **'You add your children, up to 4, and follow what each one has learned.'**
  String get welcomeFollow;

  /// No description provided for @welcomeGifts.
  ///
  /// In en, this message translates to:
  /// **'After every three letters we suggest a fruit for you to give, and a healthy habit to do together.'**
  String get welcomeGifts;

  /// No description provided for @welcomeKept.
  ///
  /// In en, this message translates to:
  /// **'Names and progress are kept on this phone and are not sent to us. Your phone\'s own backup may copy them.'**
  String get welcomeKept;

  /// No description provided for @welcomeNoVoice.
  ///
  /// In en, this message translates to:
  /// **'The app does not record your child. No ads, no purchases, no tracking.'**
  String get welcomeNoVoice;

  /// No description provided for @welcomeWithdraw.
  ///
  /// In en, this message translates to:
  /// **'You can take your consent back in the parents\' area at any time.'**
  String get welcomeWithdraw;

  /// No description provided for @welcomeAgree.
  ///
  /// In en, this message translates to:
  /// **'I am the parent, and I agree'**
  String get welcomeAgree;

  /// No description provided for @whoLearnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who will learn?'**
  String get whoLearnsTitle;

  /// No description provided for @whoLearnsBody.
  ///
  /// In en, this message translates to:
  /// **'Add your children now, or let your child write a name at the gate.'**
  String get whoLearnsBody;

  /// No description provided for @consentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent\'s consent'**
  String get consentCardTitle;

  /// No description provided for @consentGivenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on {date}'**
  String consentGivenOn(String date);

  /// No description provided for @consentWithdrawQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take your consent back? The app closes to your children until you agree again. Their progress stays on this phone; delete a child to remove it.'**
  String get consentWithdrawQuestion;

  /// No description provided for @childProgressOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps'**
  String childProgressOf(String done, String total);

  /// No description provided for @childLetters.
  ///
  /// In en, this message translates to:
  /// **'Steps finished'**
  String get childLetters;

  /// No description provided for @childStars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get childStars;

  /// No description provided for @childDays.
  ///
  /// In en, this message translates to:
  /// **'Days this week'**
  String get childDays;

  /// No description provided for @lessonsProgress.
  ///
  /// In en, this message translates to:
  /// **'Lesson by lesson'**
  String get lessonsProgress;

  /// No description provided for @fruitTitle.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get fruitTitle;

  /// No description provided for @fruitNext.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One more step to the next fruit} other{{n} more steps to the next fruit}}'**
  String fruitNext(int n);

  /// No description provided for @fruitWaitingFor.
  ///
  /// In en, this message translates to:
  /// **'A fruit for {name}'**
  String fruitWaitingFor(String name);

  /// No description provided for @fruitEarnedBy.
  ///
  /// In en, this message translates to:
  /// **'{who, select, girl{She} other{He}} finished three new steps. We suggest: {fruit}.'**
  String fruitEarnedBy(String who, String fruit);

  /// No description provided for @fruitAnother.
  ///
  /// In en, this message translates to:
  /// **'Another fruit'**
  String get fruitAnother;

  /// No description provided for @fruitGive.
  ///
  /// In en, this message translates to:
  /// **'We gave it'**
  String get fruitGive;

  /// No description provided for @fruitGivenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on {date}'**
  String fruitGivenOn(String date);

  /// No description provided for @fruitWaits.
  ///
  /// In en, this message translates to:
  /// **'Not given yet'**
  String get fruitWaits;

  /// No description provided for @fruitCare.
  ///
  /// In en, this message translates to:
  /// **'Any fruit you have at home is fine. Choose one that suits your child, and cut it small for little ones.'**
  String get fruitCare;

  /// No description provided for @fruitSwitch.
  ///
  /// In en, this message translates to:
  /// **'Suggest a fruit after every three letters'**
  String get fruitSwitch;

  /// No description provided for @fruitSwitchNote.
  ///
  /// In en, this message translates to:
  /// **'A suggestion for you. The app sells nothing.'**
  String get fruitSwitchNote;

  /// No description provided for @fruitName.
  ///
  /// In en, this message translates to:
  /// **'{f, select, dates{dates} banana{bananas} apple{apples} orange{oranges} grapes{grapes} pomegranate{pomegranate} figs{figs} watermelon{watermelon} other{fruit}}'**
  String fruitName(String f);

  /// No description provided for @giftKidTitle.
  ///
  /// In en, this message translates to:
  /// **'Three new ones done!'**
  String get giftKidTitle;

  /// No description provided for @giftKidCall.
  ///
  /// In en, this message translates to:
  /// **'Call your mother or father'**
  String get giftKidCall;

  /// No description provided for @giftTogether.
  ///
  /// In en, this message translates to:
  /// **'We are together'**
  String get giftTogether;

  /// No description provided for @giftLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get giftLater;

  /// No description provided for @giftParentTitle.
  ///
  /// In en, this message translates to:
  /// **'A fruit to celebrate {name}'**
  String giftParentTitle(String name);

  /// No description provided for @giftParentTitlePlain.
  ///
  /// In en, this message translates to:
  /// **'A fruit to celebrate together'**
  String get giftParentTitlePlain;

  /// No description provided for @giftParentBody.
  ///
  /// In en, this message translates to:
  /// **'We suggest buying {fruit} to eat together.'**
  String giftParentBody(String fruit);

  /// No description provided for @giftHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'A healthy habit to start together'**
  String get giftHabitTitle;

  /// No description provided for @giftKeep.
  ///
  /// In en, this message translates to:
  /// **'Remind us in the parents\' area'**
  String get giftKeep;

  /// No description provided for @habitsTitle.
  ///
  /// In en, this message translates to:
  /// **'My healthy habits'**
  String get habitsTitle;

  /// No description provided for @habitsAsk.
  ///
  /// In en, this message translates to:
  /// **'What did you do today?'**
  String get habitsAsk;

  /// No description provided for @habitsMore.
  ///
  /// In en, this message translates to:
  /// **'A new habit comes with every fruit'**
  String get habitsMore;

  /// No description provided for @habitsWeek.
  ///
  /// In en, this message translates to:
  /// **'Habits this week'**
  String get habitsWeek;

  /// No description provided for @habitDoneToday.
  ///
  /// In en, this message translates to:
  /// **'{habit}: done today'**
  String habitDoneToday(String habit);

  /// No description provided for @habitDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Not yet} =1{1 day} other{{n} days}}'**
  String habitDays(int n);

  /// No description provided for @habitWashHands.
  ///
  /// In en, this message translates to:
  /// **'I wash my hands before I eat'**
  String get habitWashHands;

  /// No description provided for @habitWater.
  ///
  /// In en, this message translates to:
  /// **'I drink water'**
  String get habitWater;

  /// No description provided for @habitTeeth.
  ///
  /// In en, this message translates to:
  /// **'I brush my teeth'**
  String get habitTeeth;

  /// No description provided for @habitSleep.
  ///
  /// In en, this message translates to:
  /// **'I go to sleep early'**
  String get habitSleep;

  /// No description provided for @habitFruit.
  ///
  /// In en, this message translates to:
  /// **'I eat fruit every day'**
  String get habitFruit;

  /// No description provided for @habitMove.
  ///
  /// In en, this message translates to:
  /// **'I play and move'**
  String get habitMove;

  /// No description provided for @habitRightHand.
  ///
  /// In en, this message translates to:
  /// **'I say Bismillah and eat with my right hand'**
  String get habitRightHand;

  /// No description provided for @habitChew.
  ///
  /// In en, this message translates to:
  /// **'I chew my food well'**
  String get habitChew;

  /// No description provided for @familySessions.
  ///
  /// In en, this message translates to:
  /// **'Family sessions'**
  String get familySessions;

  /// No description provided for @familyLocked.
  ///
  /// In en, this message translates to:
  /// **'Draw the letter first, then the family session opens'**
  String get familyLocked;

  /// No description provided for @familyAfterDrawing.
  ///
  /// In en, this message translates to:
  /// **'Opens after drawing {name}'**
  String familyAfterDrawing(String name);

  /// No description provided for @letterStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, listen{Listen} find{Find it} draw{Draw} other{Family session}}'**
  String letterStage(String stage);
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
    'ky',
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
    case 'ky':
      return L10nKy();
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
