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

  @override
  String get companionLabel => 'Your palm tree';

  @override
  String badgeNotYet(String title) {
    return '$title, not yet';
  }

  @override
  String get streakShieldReady => 'Streak shield ready';

  @override
  String get languageNote =>
      'Lessons are always in Arabic. This changes the app\'s words and voice.';

  @override
  String get languageFollowPhone => 'Same as the phone';

  @override
  String numberWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '2': 'two',
      '3': 'three',
      '4': 'four',
      '5': 'five',
      '6': 'six',
      '7': 'seven',
      '8': 'eight',
      '9': 'nine',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String gateQuestion(String a, String b) {
    return 'Grown-ups: what is $a plus $b?';
  }

  @override
  String get actionOk => 'OK';

  @override
  String get actionDelete => 'Delete';

  @override
  String get weekTitle => 'This week';

  @override
  String get tagMastered => 'Mastered';

  @override
  String get tagPractise => 'Practise';

  @override
  String get tagNew => 'New';

  @override
  String mixedWith(String letter) {
    return 'mixed with $letter';
  }

  @override
  String get noRecordingsNote =>
      'No recordings are kept, so there is nothing to play back.';

  @override
  String get chooseLanguage => 'Choose a language';

  @override
  String get actionStart => 'Start';

  @override
  String get parentAreaButton => 'For grown-ups';

  @override
  String get stickerBook => 'Sticker book';

  @override
  String get stickerNew => 'A new sticker!';

  @override
  String get actionPutInBook => 'Put it in my book';

  @override
  String stickerCount(String earned, String total) {
    return '$earned of $total';
  }

  @override
  String get restTitle => 'Time to rest';

  @override
  String get restBody => 'Come back tomorrow to grow your palm.';

  @override
  String get actionAskGrownUp => 'Ask a grown-up';

  @override
  String get reviewTime => 'Let\'s look again';

  @override
  String streakDayPlayed(String day) {
    return '$day: played';
  }

  @override
  String streakDayShielded(String day) {
    return '$day: kept by the shield';
  }

  @override
  String streakDayNotPlayed(String day) {
    return '$day: not played';
  }

  @override
  String streakDayToday(String day) {
    return '$day: today';
  }

  @override
  String get streakShieldUsed => 'This week\'s shield is used';

  @override
  String streakTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String get badgeFirstLevel => 'First level';

  @override
  String get badgeFirstWorld => 'A whole lesson';

  @override
  String get badgeAllLetters => 'All the letters';

  @override
  String get badgeThreeStarsTen => 'Star collector';

  @override
  String get badgeWholeBook => 'The whole book';

  @override
  String get badgeFirstWord => 'First word';

  @override
  String get badgeMastered10 => 'Sound explorer';

  @override
  String get badgeMastered50 => 'Sound master';

  @override
  String get badgeMixupFixed => 'Mix-up fixed';

  @override
  String get badgeTraced10 => 'Careful hand';

  @override
  String get badgeStreak3 => 'Three days';

  @override
  String get badgeStreak7 => 'A whole week';

  @override
  String get badgeStreak30 => 'A whole month';

  @override
  String get badgeShieldSaved => 'Saved by the shield';

  @override
  String get badgeDays10 => 'Ten days of practice';

  @override
  String get parentTitle => 'Parent area';

  @override
  String get childrenTitle => 'Children';

  @override
  String get addChild => 'Add a child';

  @override
  String editChild(String name) {
    return 'Edit $name';
  }

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameHint => 'Use a nickname, not a real name';

  @override
  String get avatarLabel => 'Picture';

  @override
  String avatarName(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'Star',
      '1': 'Moon',
      '2': 'Leaf',
      '3': 'Drop',
      '4': 'Sun',
      '5': 'Book',
      '6': 'Flower',
      '7': 'Mountain',
      'other': 'Picture',
    });
    return '$_temp0';
  }

  @override
  String unnamedChild(String n) {
    return 'Child $n';
  }

  @override
  String get playingNow => 'Playing now';

  @override
  String actionPlayAs(String name) {
    return 'Play as $name';
  }

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String deleteChildQuestion(String name) {
    return 'Delete $name and all their progress?';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String progressSummary(String levels, String stars) {
    return 'Levels done: $levels · Stars: $stars';
  }

  @override
  String get keepsMissing => 'Keeps missing';

  @override
  String get nothingMissed => 'Nothing missed yet.';

  @override
  String get practiseTogether => 'Practise together';

  @override
  String get practiseAlone => 'Practise';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get dailyLimit => 'Daily time limit';

  @override
  String get limitOff => 'Off';

  @override
  String limitMinutes(String n) {
    return '$n min';
  }

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get soundEffectsNote => 'The reciter is never muted.';

  @override
  String get speakingChecks => 'Speaking checks';

  @override
  String get speakingNote => 'Off: your child listens and taps only.';

  @override
  String get speakingNotReady =>
      'Speaking checks are still being tested. They will start in an update once they are ready.';

  @override
  String get languageTitle => 'Language';

  @override
  String get micConsentTitle => 'May we use your child\'s voice?';

  @override
  String get micConsentBody =>
      'What is sent: a short clip of your child reading a letter.\nWhy: only to check the reading, for learning.\nWhere: to our own server, and to no other company.\nNothing is kept: the clip is deleted as soon as it is checked.\nYou can turn this off at any time in the parent area.\nThis has not started yet, and the microphone stays off until it is ready.';

  @override
  String get actionAgree => 'I agree';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get micConsentGiven => 'Microphone allowed';

  @override
  String get withdrawConsent => 'Withdraw consent';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyNote =>
      'No ads, no purchases and no tracking. Progress is kept on this phone and is not sent to us; your phone\'s own backup may copy it.';

  @override
  String get gateTitle => 'For grown-ups';

  @override
  String progressRowMixed(String name, String letter) {
    return '$name · mixed with $letter';
  }

  @override
  String starsOfThree(String earned, String total) {
    return '$earned of $total stars';
  }

  @override
  String openingWelcome(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get openingAskName => 'What is your name?';

  @override
  String get openingNameLabel => 'First name or nickname';

  @override
  String get openGate => 'Open the gate';

  @override
  String get enterWithoutName => 'Go in without a name';

  @override
  String get gateSoon => 'Soon';

  @override
  String get gateSoonNote => 'This gate opens soon, in sha Allah.';

  @override
  String get lessonSoonNote => 'This lesson opens soon, in sha Allah.';

  @override
  String nextLetter(String name) {
    return 'Next: $name';
  }

  @override
  String whereIsLetter(String name) {
    return 'Where is $name?';
  }

  @override
  String drawLetter(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Draw'});
    return '$_temp0 $name';
  }

  @override
  String drawLetterFor(String who, String name, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Draw'});
    return '$_temp0 $name, $child';
  }

  @override
  String praiseDraw(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Well done!'});
    return 'May Allah bless you. $_temp0';
  }

  @override
  String praiseDrawFor(String who, String child) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Well done!'});
    return 'May Allah bless you, $child. $_temp0';
  }

  @override
  String get childBoy => 'Boy';

  @override
  String get childGirl => 'Girl';

  @override
  String get familySession => 'Family session';

  @override
  String get reviewRow => 'Review';

  @override
  String get familyYes => 'Yes';

  @override
  String get familyNo => 'No';

  @override
  String get familyAgain => 'Say it again';

  @override
  String familySays(String line, String letter) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'fam_hello': 'Peace be upon you. I am an AI tutor for the Qaida Madaniyyah. Is a grown-up from your family with you?',
      'fam_next': 'Is a grown-up from your family with you now?',
      'fam_call': 'Call a grown-up from your family. Are they here?',
      'fam_later': 'That\'s all right. We will meet when someone from your family is with you.',
      'fam_welcome': 'Welcome, everyone.',
      'fam_grown':
          'The grown-up\'s turn. Read the letter\'s name, $letter, then say it again together. Was it read correctly?',
      'fam_child':
          'Now it is your turn. Read the letter\'s name, $letter, while your family listens. Was it read correctly?',
      'fam_again':
          'That\'s all right. Listen to the letter $letter, then say it together. Is it read correctly now?',
      'fam_well_done': 'May Allah bless you all.',
      'fam_thank': 'Thank the person who sat with you.',
      'fam_wait': 'Take your time. Have you finished?',
      'fam_teach': 'Now you are the teacher. Point to one letter after another, and your family reads it. Have you finished?',
      'fam_point': 'The grown-up says a letter\'s name, and you put your finger on it. Then swap turns. Have you finished?',
      'fam_palm': 'Draw a letter with your finger on your partner\'s palm, and let them guess it. Then swap turns. Have you finished?',
      'fam_draw':
          'Now take a sheet of paper and draw the letter $letter together. Have you finished?',
      'fam_shapes':
          'Take a sheet of paper, and each of you draws one shape of the letter $letter. Have you finished?',
      'fam_search':
          'Open the book and look on the page together for the letter $letter. Have you finished?',
      'fam_show':
          'Teach the person with you how to draw the letter $letter, then draw it together. Have you finished?',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get familyStop => 'End the session';

  @override
  String get familyGrownUp => 'A grown-up answers';

  @override
  String get askTutor => 'Ask the tutor';

  @override
  String get askTutorNote =>
      'For parents: ask how to teach your child with the Qaida Madaniyyah. The answers are the book\'s own words, and an AI picks the right page.';

  @override
  String get askTutorHint => 'Type your question';

  @override
  String get actionSend => 'Send';

  @override
  String get askTutorPrivacy =>
      'Only your question is sent, to an AI service. Please don\'t write your child\'s name.';

  @override
  String askTutorPage(String page) {
    return 'From the book, page $page';
  }

  @override
  String get askTutorOutside =>
      'That is outside what I teach. I only answer from the first chapter of the Qaida Madaniyyah.';

  @override
  String get askTutorUnclear =>
      'I didn\'t understand. Try asking another way, or pick a question above.';

  @override
  String get askTutorAway =>
      'The tutor can\'t be reached right now. The ready questions above work without internet.';

  @override
  String get askTutorWaiting => 'Looking in the book…';

  @override
  String get askTutorOpen =>
      'Questions about teaching your child, answered from the book';

  @override
  String sameLetterName(String letter) {
    return 'A new shape, the same name: $letter';
  }

  @override
  String get allLessonsOpen => 'Open all lessons';

  @override
  String get allLessonsOpenNote =>
      'Start any lesson or family session, and skip drawings, without waiting.';

  @override
  String babDone(String bab) {
    return 'You finished $bab!';
  }

  @override
  String get farmTitle => 'My farm';

  @override
  String farmCount(String done, String total) {
    return '$done of $total palms planted';
  }

  @override
  String get farmEmpty => 'Finish a letter to plant your first palm';

  @override
  String farmPalm(String name) {
    return 'Palm of $name';
  }

  @override
  String farmPlace(String name) {
    return 'Place for the palm of $name';
  }

  @override
  String palmPlanted(String who, String name) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'You planted'});
    return '$_temp0 the palm of $name';
  }

  @override
  String familyMember(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'mother': 'Mother',
      'father': 'Father',
      'grandmother': 'Grandmother',
      'grandfather': 'Grandfather',
      'sibling': 'Brother or sister',
      'other': 'Another grown-up',
    });
    return '$_temp0';
  }

  @override
  String get familyStart => 'Let\'s start';

  @override
  String get familyNobody => 'Nobody now';

  @override
  String get familyTutor => 'AI tutor';

  @override
  String familyChild(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'other': 'Student'});
    return '$_temp0';
  }

  @override
  String get familyElder => 'Grown-up';

  @override
  String familyTurnOf(String name) {
    return '$name\'s turn';
  }

  @override
  String get familyTogether => 'All together';

  @override
  String get familyHear => 'Tap a letter to hear it';

  @override
  String familyInvite(String name) {
    return '$name: student, parent and tutor';
  }

  @override
  String get familyHeld => 'The family sat together';

  @override
  String get gateWho => 'Who is learning today?';

  @override
  String get gateSomeoneElse => 'Someone else';

  @override
  String familyCount(String done, String total) {
    return 'Family sessions: $done of $total';
  }

  @override
  String get welcomeOverline => 'For parents';

  @override
  String get welcomeTitle => 'Welcome to Al-Madaniyyah';

  @override
  String get welcomeLearn =>
      'Your child learns the letters from the Qaida: listen, find, draw, then a moment with the family.';

  @override
  String get welcomeFollow =>
      'You add your children, up to 4, and follow what each one has learned.';

  @override
  String get welcomeGifts =>
      'After every three letters we suggest a fruit for you to give, and a healthy habit to do together.';

  @override
  String get welcomeKept =>
      'Names and progress are kept on this phone and are not sent to us. Your phone\'s own backup may copy them.';

  @override
  String get welcomeNoVoice =>
      'The app does not record your child. No ads, no purchases, no tracking.';

  @override
  String get welcomeWithdraw =>
      'You can take your consent back in the parents\' area at any time.';

  @override
  String get welcomeAgree => 'I am the parent, and I agree';

  @override
  String get whoLearnsTitle => 'Who will learn?';

  @override
  String get whoLearnsBody =>
      'Add your children now, or let your child write a name at the gate.';

  @override
  String get consentCardTitle => 'Parent\'s consent';

  @override
  String consentGivenOn(String date) {
    return 'Given on $date';
  }

  @override
  String get consentWithdrawQuestion =>
      'Take your consent back? The app closes to your children until you agree again. Their progress stays on this phone; delete a child to remove it.';

  @override
  String childProgressOf(String done, String total) {
    return '$done of $total steps';
  }

  @override
  String get childLetters => 'Steps finished';

  @override
  String get childStars => 'Stars';

  @override
  String get childDays => 'Days this week';

  @override
  String get lessonsProgress => 'Lesson by lesson';

  @override
  String get fruitTitle => 'Fruits';

  @override
  String fruitNext(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more steps to the next fruit',
      one: 'One more step to the next fruit',
    );
    return '$_temp0';
  }

  @override
  String fruitWaitingFor(String name) {
    return 'A fruit for $name';
  }

  @override
  String fruitEarnedBy(String who, String fruit) {
    String _temp0 = intl.Intl.selectLogic(who, {'girl': 'She', 'other': 'He'});
    return '$_temp0 finished three new steps. We suggest: $fruit.';
  }

  @override
  String get fruitAnother => 'Another fruit';

  @override
  String get fruitGive => 'We gave it';

  @override
  String fruitGivenOn(String date) {
    return 'Given on $date';
  }

  @override
  String get fruitWaits => 'Not given yet';

  @override
  String get fruitCare =>
      'Any fruit you have at home is fine. Choose one that suits your child, and cut it small for little ones.';

  @override
  String get fruitSwitch => 'Suggest a fruit after every three letters';

  @override
  String get fruitSwitchNote => 'A suggestion for you. The app sells nothing.';

  @override
  String fruitName(String f) {
    String _temp0 = intl.Intl.selectLogic(f, {
      'dates': 'dates',
      'banana': 'bananas',
      'apple': 'apples',
      'orange': 'oranges',
      'grapes': 'grapes',
      'pomegranate': 'pomegranate',
      'figs': 'figs',
      'watermelon': 'watermelon',
      'other': 'fruit',
    });
    return '$_temp0';
  }

  @override
  String get giftKidTitle => 'Three new ones done!';

  @override
  String get giftKidCall => 'Call your mother or father';

  @override
  String get giftTogether => 'We are together';

  @override
  String get giftLater => 'Later';

  @override
  String giftParentTitle(String name) {
    return 'A fruit to celebrate $name';
  }

  @override
  String get giftParentTitlePlain => 'A fruit to celebrate together';

  @override
  String giftParentBody(String fruit) {
    return 'We suggest buying $fruit to eat together.';
  }

  @override
  String get giftHabitTitle => 'A healthy habit to start together';

  @override
  String get giftKeep => 'Remind us in the parents\' area';

  @override
  String get habitsTitle => 'My healthy habits';

  @override
  String get habitsAsk => 'What did you do today?';

  @override
  String get habitsMore => 'A new habit comes with every fruit';

  @override
  String get habitsWeek => 'Habits this week';

  @override
  String habitDoneToday(String habit) {
    return '$habit: done today';
  }

  @override
  String habitDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
      zero: 'Not yet',
    );
    return '$_temp0';
  }

  @override
  String get habitWashHands => 'I wash my hands before I eat';

  @override
  String get habitWater => 'I drink water';

  @override
  String get habitTeeth => 'I brush my teeth';

  @override
  String get habitSleep => 'I go to sleep early';

  @override
  String get habitFruit => 'I eat fruit every day';

  @override
  String get habitMove => 'I play and move';

  @override
  String get habitRightHand => 'I say Bismillah and eat with my right hand';

  @override
  String get habitChew => 'I chew my food well';

  @override
  String get familySessions => 'Family sessions';

  @override
  String get familyLocked =>
      'Draw the letter first, then the family session opens';

  @override
  String familyAfterDrawing(String name) {
    return 'Opens after drawing $name';
  }

  @override
  String letterStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'listen': 'Listen',
      'find': 'Find it',
      'draw': 'Draw',
      'other': 'Family session',
    });
    return '$_temp0';
  }
}

/// The translations for Panjabi Punjabi, using the Arabic script (`pa_Arab`).
class L10nPaArab extends L10nPa {
  L10nPaArab() : super('pa_Arab');

  @override
  String get appTitle => 'المدنية';
}
