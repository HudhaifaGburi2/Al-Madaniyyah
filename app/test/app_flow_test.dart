// A child's path through the letters world, in Arabic and English:
// map -> level 1 (Listen, Find it, Trace it) -> stars -> back on the map.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/lesson_progress.dart';
import 'package:madaniyyah/design/components/letter_card.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/progress/rewards.dart';
import 'package:madaniyyah/screens/sticker_moment_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';
import 'helpers/content.dart';

late ContentLibrary content;

Future<RecordingAudio> pumpApp(WidgetTester tester, Locale locale, ProgressStore progress) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final audio = RecordingAudio();
  await tester.pumpWidget(MadaniyyahApp(content: content, audio: audio, progress: progress, initialLocale: locale));
  await tester.pumpAndSettle();
  return audio;
}

Future<void> traceLetter(WidgetTester tester) async {
  final pad = tester.getRect(find.byType(TracePad));
  final letter = tester.widget<TracePad>(find.byType(TracePad)).letter;
  Offset at(Offset u) => pad.topLeft + Offset(u.dx * pad.width, u.dy * pad.height);
  for (final stroke in letter.strokes) {
    final g = await tester.startGesture(at(stroke.first));
    for (var i = 1; i < stroke.length; i++) {
      for (var t = 1; t <= 10; t++) {
        await g.moveTo(at(Offset.lerp(stroke[i - 1], stroke[i], t / 10)!));
      }
    }
    await g.up();
    await tester.pump();
  }
  for (final dot in letter.dots) {
    await tester.tapAt(at(dot));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// A family that has already picked its language (first run is tested in first_run_test.dart).
const pastFirstRun = AppSettings(firstRunDone: true);

void main() {
  setUpAll(() async {
    await loadMdFonts();
    content = sampleContent();
  });

  test('the content library loads the sample section, its levels and the draft strokes', () {
    expect(content.sections.single.items, hasLength(28));
    expect(content.sections.single.id, 'sample-letters', reason: 'never the id a real import will use');
    expect(content.levelsFor('sample-letters'), hasLength(8));
    expect(content.strokes.keys, containsAll(['ا', 'ب', 'ت']));
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    final t = lookupL10n(locale);

    testWidgets('the first gate leads to lesson 1 with level 1 glowing and level 2 locked ($locale)', (tester) async {
      await pumpApp(tester, locale, ProgressStore.memory(settings: pastFirstRun));
      await openLesson(tester);
      expect(find.text(t.worldTitle('1')), findsOneWidget);
      expect(find.text(t.sampleContent), findsOneWidget);
      expect(find.bySemanticsLabel(t.levelLabel('1')), findsOneWidget);
      expect(find.bySemanticsLabel(t.levelLockedLabel('2')), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(Scaffold))), mdLocaleFor(locale).direction);
    });

    testWidgets('a child plays level 1 from Listen to stars and comes back to the map ($locale)', (tester) async {
      final progress = ProgressStore.memory(settings: pastFirstRun);
      final audio = await pumpApp(tester, locale, progress);
      await openLesson(tester);
      await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
      await tester.pumpAndSettle();
      expect(find.byType(LessonProgress), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(LessonProgress))), mdLocaleFor(locale).direction);

      final seen = <String>[];
      String? lastHeard;
      var missedOnce = false;
      for (var guard = 0; guard < 30 && find.text(t.levelDone).evaluate().isEmpty; guard++) {
        if (find.byType(LetterCard).evaluate().isNotEmpty) {
          lastHeard = tester.widget<LetterCard>(find.byType(LetterCard)).glyph;
          expect(audio.items.last, lastHeard, reason: 'the reciter plays once on entry');
          seen.add('listen:$lastHeard');
          await tester.tap(find.text(t.actionContinue));
        } else if (find.byType(ChoiceTile).evaluate().isNotEmpty) {
          lastHeard = audio.items.last; // the child finds the letter the reciter just said
          seen.add('find:$lastHeard');
          final tiles = tester.widgetList<ChoiceTile>(find.byType(ChoiceTile)).toList();
          expect(tiles, hasLength(3));
          if (!missedOnce) {
            missedOnce = true;
            final wrongGlyph = tiles.firstWhere((c) => c.glyph != lastHeard).glyph;
            final wrong = find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == wrongGlyph);
            final heardBefore = audio.items.length;
            await tester.tap(wrong);
            await tester.pumpAndSettle();
            expect(tester.widget<ChoiceTile>(wrong).state, ChoiceState.tryAgain);
            expect(audio.items.sublist(heardBefore), [
              wrongGlyph,
              lastHeard,
            ], reason: 'a wrong tap plays the item picked, then the model again (P1-22)');
            expect(find.text(t.feedbackRight), findsNothing, reason: 'a wrong tap never ends the round');
          }
          await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == lastHeard));
          await tester.pumpAndSettle();
          expect(find.text(t.feedbackRight), findsOneWidget);
          await tester.tap(find.text(t.actionContinue));
        } else if (find.byType(TracePad).evaluate().isNotEmpty) {
          seen.add('trace');
          await traceLetter(tester);
          expect(find.descendant(of: find.byType(FeedbackBanner), matching: find.text(t.praiseDraw('boy'))), findsOneWidget);
          await tester.tap(find.text(t.actionContinue));
        } else {
          fail('no step on screen after ${seen.join(', ')}');
        }
        await tester.pumpAndSettle();
      }

      expect(seen.take(12), [
        'listen:ا',
        'find:ا',
        'listen:ب',
        'find:ب',
        'listen:ت',
        'find:ت',
        'listen:ث',
        'find:ث',
        'trace',
        'trace',
        'trace',
        'trace',
      ]);
      expect(seen.skip(12).toSet(), {'find:ا', 'find:ب', 'find:ت', 'find:ث'}, reason: 'a review round brings each letter back');
      expect(tester.widget<StarRow>(find.byType(StarRow)).earned, 2, reason: '7 of 8 right first try');
      expect(progress.starsFor(content.levelsFor('sample-letters').first.id), 2);

      // Leave the stars screen by its button in English and by the system back gesture in
      // Arabic: once the level is finished, back must go straight to the map.
      if (locale.languageCode == 'en') {
        await tester.tap(find.text(t.actionContinue));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(find.byType(LessonProgress), findsNothing);
      expect(find.byType(StarRow), findsNothing);
      // The first level earns the first sticker: its moment, then the map.
      expect(tester.widget<StickerMomentScreen>(find.byType(StickerMomentScreen)).sticker, Sticker.firstLevel);
      expect(
        audio.log.lastIndexOf('stop'),
        lessThan(audio.log.lastIndexOf('effect:stars')),
        reason: 'the leaving level never cuts the chime',
      );
      await tester.tap(find.text(t.actionPutInBook));
      await tester.pumpAndSettle();
      final two = mdDigits(2, mdLocaleFor(locale));
      expect(find.bySemanticsLabel(t.levelDoneLabel('1', two, mdDigits(3, mdLocaleFor(locale)))), findsOneWidget);
      expect(find.bySemanticsLabel(t.levelLabel('2')), findsOneWidget, reason: 'level 2 glows next');
    });
  }

  testWidgets('tapping a locked level says to finish the glowing one first', (tester) async {
    final t = lookupL10n(const Locale('en'));
    final audio = await pumpApp(tester, const Locale('en'), ProgressStore.memory(settings: pastFirstRun));
    await openLesson(tester);
    await tester.tap(find.bySemanticsLabel(t.levelLockedLabel('2')));
    await tester.pumpAndSettle();
    expect(audio.prompts, ['mapLocked']);
    expect(find.byType(LessonProgress), findsNothing);
  });

  testWidgets('closing a level asks first, and Stop goes back with nothing recorded', (tester) async {
    final t = lookupL10n(const Locale('en'));
    final progress = ProgressStore.memory(settings: pastFirstRun);
    await pumpApp(tester, const Locale('en'), progress);
    await openLesson(tester);
    await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel(t.actionClose));
    await tester.pumpAndSettle();
    expect(find.text(t.stopLevelQuestion), findsOneWidget);
    await tester.tap(find.text(t.actionKeepGoing));
    await tester.pumpAndSettle();
    expect(find.byType(LessonProgress), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(t.actionClose));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionStop));
    await tester.pumpAndSettle();
    expect(find.byType(LessonProgress), findsNothing);
    expect(progress.starsFor(content.levelsFor('sample-letters').first.id), isNull);
    expect(find.bySemanticsLabel(t.levelLabel('1')), findsOneWidget);
  });

  testWidgets('on iPhone the edge swipe cannot leave a level mid-way', (tester) async {
    final t = lookupL10n(const Locale('en'));
    await pumpApp(tester, const Locale('en'), ProgressStore.memory(settings: pastFirstRun));
    await openLesson(tester);
    await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
    await tester.pumpAndSettle();
    final g = await tester.startGesture(const Offset(5, 400));
    for (var i = 1; i <= 20; i++) {
      await g.moveTo(Offset(5 + 15.0 * i, 400));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
    expect(find.byType(LessonProgress), findsOneWidget, reason: 'the swipe is switched off while a level is open');
    expect(find.text(t.stopLevelQuestion), findsNothing, reason: 'iOS turns the swipe off rather than asking; the close button asks');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('in landscape on a phone, Trace it still inks, fits the screen and completes', (tester) async {
    final t = lookupL10n(const Locale('en'));
    tester.view.physicalSize = const Size(872, 392);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final audio = RecordingAudio();
    await tester.pumpWidget(
      MadaniyyahApp(
        content: content,
        audio: audio,
        progress: ProgressStore.memory(settings: pastFirstRun),
        initialLocale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();
    await openLesson(tester);
    final first = find.bySemanticsLabel(t.levelLabel('1'));
    await tester.ensureVisible(first);
    await tester.pumpAndSettle();
    await tester.tap(first);
    await tester.pumpAndSettle();
    Future<void> tapVisible(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    for (var guard = 0; guard < 12 && find.byType(TracePad).evaluate().isEmpty; guard++) {
      if (find.byType(ChoiceTile).evaluate().isNotEmpty) {
        await tapVisible(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == audio.items.last));
      }
      await tapVisible(find.text(t.actionContinue));
    }
    final pad = tester.getRect(find.byType(TracePad));
    expect(pad.top, greaterThanOrEqualTo(0));
    expect(pad.bottom, lessThanOrEqualTo(392), reason: 'the whole pad is on screen');
    await traceLetter(tester);
    expect(find.byType(FeedbackBanner), findsOneWidget, reason: 'the stroke inked instead of scrolling the page');
  });

  testWidgets('with lesson 1 finished, lesson 2 opens scrolled to its glowing level', (tester) async {
    final t = lookupL10n(const Locale('en'));
    final raw = json.decode(File('test/fixtures/sample-letters.json').readAsStringSync()) as Map<String, dynamic>;
    final two = ContentLibrary(
      sections: [
        content.sections.single,
        Section.fromJson({...raw, 'id': 'second-world', 'order': 2}),
      ],
      strokes: content.strokes,
    );
    final progress = ProgressStore.memory(settings: pastFirstRun);
    for (final l in two.levelsFor('sample-letters')) {
      progress.recordLevel(l.id, 3);
    }
    tester.view.physicalSize = const Size(392, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: two, progress: progress, initialLocale: const Locale('en')));
    await tester.pumpAndSettle();
    await openLesson(tester, number: 2);
    final glowing = find.bySemanticsLabel(t.levelLabel('1'));
    expect(glowing, findsOneWidget, reason: 'world 2 level 1 glows');
    final r = tester.getRect(glowing);
    expect(r.top, greaterThanOrEqualTo(0));
    expect(r.bottom, lessThanOrEqualTo(873), reason: 'the child sees the glowing level without searching');
  });

  testWidgets('Find it shows its tiles in the same order in Arabic and English (shapes, not reading order)', (tester) async {
    Future<List<String>> tilesLeftToRight(Locale locale) async {
      final section = content.sections.single;
      await tester.pumpWidget(const SizedBox()); // a fresh level, not the previous one's state
      await tester.pumpWidget(
        mdApp(
          LevelScreen(
            level: content.levelsFor(section.id).first,
            section: section,
            content: content,
            progress: ProgressStore.memory(settings: pastFirstRun),
            audio: const SilentLessonAudio(),
            random: Random(7),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(lookupL10n(locale).actionContinue));
      await tester.pumpAndSettle();
      final tiles = find.byType(ChoiceTile).evaluate().toList()
        ..sort((a, b) => tester.getCenter(find.byWidget(a.widget)).dx.compareTo(tester.getCenter(find.byWidget(b.widget)).dx));
      return [for (final e in tiles) (e.widget as ChoiceTile).glyph];
    }

    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final english = await tilesLeftToRight(const Locale('en'));
    final arabic = await tilesLeftToRight(const Locale('ar'));
    expect(english, hasLength(3));
    expect(arabic, english);
  });

  testWidgets('a level done after an unfinished one keeps its stars, and the unfinished one glows', (tester) async {
    // Happens after a content update: level 1 now holds new letters, level 2 did not change.
    final t = lookupL10n(const Locale('en'));
    final levels = content.levelsFor('sample-letters');
    await pumpApp(tester, const Locale('en'), ProgressStore.memory(settings: pastFirstRun)..recordLevel(levels[1].id, 3));
    await openLesson(tester);
    expect(find.bySemanticsLabel(t.levelLabel('1')), findsOneWidget, reason: 'the first unfinished level glows');
    expect(find.bySemanticsLabel(t.levelDoneLabel('2', '3', '3')), findsOneWidget);
    expect(find.bySemanticsLabel(t.levelLockedLabel('3')), findsOneWidget);
  });

  testWidgets('the system back gesture mid-level asks first too, and a second back just closes the question', (tester) async {
    final t = lookupL10n(const Locale('en'));
    final progress = ProgressStore.memory(settings: pastFirstRun);
    await pumpApp(tester, const Locale('en'), progress);
    await openLesson(tester);
    await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute(); // Android back, or the iOS edge swipe
    await tester.pumpAndSettle();
    expect(find.text(t.stopLevelQuestion), findsOneWidget);
    expect(find.byType(LessonProgress), findsOneWidget, reason: 'the level is still there under the question');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(t.stopLevelQuestion), findsNothing);
    expect(find.byType(LessonProgress), findsOneWidget, reason: 'back on the question means keep going');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionStop));
    await tester.pumpAndSettle();
    expect(find.byType(LessonProgress), findsNothing);
    expect(progress.starsFor(content.levelsFor('sample-letters').first.id), isNull);
  });

  testWidgets('the book pages open from the lesson, in book order, and a tapped item plays', (tester) async {
    final t = lookupL10n(const Locale('en'));
    final audio = await pumpApp(tester, const Locale('en'), ProgressStore.memory(settings: pastFirstRun));
    await openLesson(tester);
    await tester.ensureVisible(find.bySemanticsLabel(t.openBook));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(t.openBook));
    await tester.pumpAndSettle();
    expect(find.text(t.pageLabel('1')), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(PageView))), TextDirection.rtl);
    await tester.tap(find.text('ب'));
    await tester.pump();
    expect(audio.items, ['ب']);
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000); // an Arabic book turns to the left
    await tester.pumpAndSettle();
    expect(find.text(t.pageLabel('2')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(t.actionClose));
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
  });

  test('the silent audio stands in until the reciters are matched', () async {
    const audio = SilentLessonAudio();
    await audio.playPrompt('mapLocked');
    await audio.playEffect(SoundEffect.right);
  });
}
