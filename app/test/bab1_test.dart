// The journey Hg asked for (2026-12-23): the opening walk with the basmala, the
// child's name and the gate; the hill of 13 babs; and lesson 1 of Bab 1, one letter
// at a time, each drawn ten times with praise by name.
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/device_audio.dart';
import 'package:madaniyyah/audio/lines.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/letter_tile.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/design/grove/breeze.dart';
import 'package:madaniyyah/design/grove/palm.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/family_screen.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/opening_screen.dart';
import 'package:madaniyyah/tutor/tutor_lines.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/content.dart';
import 'helpers/fonts.dart';

void main() {
  late ContentLibrary content;
  late TutorLines tutor;
  final t = lookupL10n(ar);
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
    tutor = await TutorLines.load(rootBundle);
  });

  late ProgressStore store;
  late RecordingAudio audio;
  var now = DateTime(2026, 12, 23, 9);

  Future<void> launch(WidgetTester tester, {String name = '', bool opening = false, bool settle = true}) async {
    OpeningScreen.enabled = opening;
    addTearDown(() => OpeningScreen.enabled = false);
    now = DateTime(2026, 12, 23, 9);
    store = ProgressStore.memory(
      clock: () => now,
      settings: const AppSettings(firstRunDone: true, localeTag: 'ar'),
    );
    if (name.isNotEmpty) store.editProfile('p1', nickname: name);
    audio = RecordingAudio();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio, tutorLines: tutor));
    if (settle) await tester.pumpAndSettle();
  }

  Future<void> draw(WidgetTester tester) async {
    final pad = tester.getRect(find.byType(TracePad));
    final letter = tester.widget<TracePad>(find.byType(TracePad)).letter;
    Offset at(Offset u) => pad.topLeft + Offset(u.dx * pad.width, u.dy * pad.height);
    for (final s in letter.strokes) {
      final g = await tester.startGesture(at(s.first));
      for (var i = 1; i < s.length; i++) {
        for (var k = 1; k <= 8; k++) {
          await g.moveTo(at(Offset.lerp(s[i - 1], s[i], k / 8)!));
        }
      }
      await g.up();
      await tester.pump();
    }
    for (final d in letter.dots) {
      await tester.tapAt(at(d));
      await tester.pump();
    }
  }

  group('content', () {
    test('the book\'s 13 babs, with only the first open, and all its 5 lessons ready', () {
      expect(content.babs.map((b) => b.number), [for (var i = 1; i <= 13; i++) i]);
      expect(content.babs.where((b) => b.ready).map((b) => b.number), [1]);
      expect(content.babs.first.lessons.map((l) => l.sectionId != null), everyElement(isTrue));
    });

    test('lesson 1 is page 15: 28 letters in the book\'s order, each a stage of its own, drawn 10 times', () {
      final s = content.sections.first;
      expect(s.sample, isFalse);
      expect(s.items.map((i) => i.text.replaceAll('\u200d', '')).join(), 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي');
      expect(content.levelsFor(s.id), hasLength(28));
      expect(s.method.draw, 10);
      expect(s.method.listen, 3);
      expect(s.items.every((i) => i.box != null && i.names.containsKey('ar') && content.strokes.containsKey(i.text)), isTrue);
    });

    test('a bab that names a lesson file that is not there fails at load', () {
      expect(
        () => ContentLibrary(
          sections: content.sections,
          strokes: const {},
          babs: const [
            Bab(
              number: 1,
              nameAr: 'أ',
              titleAr: 'ب',
              lessons: [BabLesson(number: 1, titleAr: 'ج', sectionId: 'nope')],
            ),
          ],
        ),
        throwsFormatException,
      );
    });

    test('a teaching number that makes no sense fails at load', () {
      expect(() => TeachingMethod.fromJson({'draw': 0}, 'x'), throwsFormatException);
      expect(() => TeachingMethod.fromJson({'draw': '10'}, 'x'), throwsFormatException);
    });
  });

  group('the opening', () {
    testWidgets('the basmala, the walk, the name, then the gate opens on the hill', (tester) async {
      await launch(tester, opening: true, settle: false);
      expect(audio.log, ['line:basmala']);
      expect(find.text(basmalaText), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(t.openingAskName), findsNothing, reason: 'still walking');
      await tester.pumpAndSettle();
      expect(find.text(t.openingAskName), findsOneWidget);

      await tester.enterText(find.byKey(OpeningScreen.nameKey), 'مريم');
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.childGirl));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      expect(store.active.nickname, 'مريم');
      expect(store.active.girl, isTrue);

      // The voice stays off: it is asked about only in the parent area.
      await tester.tap(find.byKey(OpeningScreen.openKey));
      await tester.pumpAndSettle();
      expect(find.byType(MapScreen), findsOneWidget);
      expect(canUseMicrophone(store.settings), isFalse);
    });

    testWidgets('another child gives a name at the gate and starts fresh, and the first can come back', (tester) async {
      await launch(tester, name: 'يوسف', opening: true);
      store.recordLevel(content.levelsFor('bab1-letters').first.id, 3);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OpeningScreen.otherKey));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byKey(OpeningScreen.nameKey)).controller!.text, isEmpty);
      await tester.enterText(find.byKey(OpeningScreen.nameKey), 'مريم');
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      expect(store.active.nickname, 'مريم');
      expect(store.active.levels, isEmpty);
      await tester.ensureVisible(find.text('يوسف'));
      await tester.tap(find.text('يوسف'));
      await tester.pumpAndSettle();
      expect(store.active.nickname, 'يوسف');
      expect(store.active.levels, hasLength(1));
    });

    testWidgets('a tap skips the walk', (tester) async {
      await launch(tester, name: 'يوسف', opening: true, settle: false);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tapAt(const Offset(200, 500));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(OpeningScreen.openKey), findsOneWidget);
    });

    testWidgets('coming back after half an hour is a new session with the basmala; a short break is not', (tester) async {
      await launch(tester, name: 'يوسف', opening: true);
      await tester.tap(find.byKey(OpeningScreen.openKey));
      await tester.pumpAndSettle();
      Future<void> away(Duration d) async {
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        now = now.add(d);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pumpAndSettle();
      }

      await away(const Duration(minutes: 5));
      expect(find.byType(MapScreen), findsOneWidget);
      await tester.tap(find.byKey(MapScreen.continueKey)); // a level left open
      await tester.pumpAndSettle();
      await away(const Duration(minutes: 31));
      expect(find.byType(OpeningScreen), findsOneWidget);
      expect(find.byType(LevelScreen), findsNothing);
      expect(audio.log.where((e) => e == 'line:basmala'), hasLength(2));
    });
  });

  testWidgets('a gate that is not ready says it opens soon', (tester) async {
    await launch(tester);
    await tester.tap(find.byKey(MapScreen.gateKey(2)));
    await tester.pump();
    expect(find.text(t.gateSoonNote), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('alif: listen, find, then ten drawings, each asked and praised by name, before ba', (tester) async {
    await launch(tester, name: 'يوسف');
    expect(find.text(t.nextLetter('ألف')), findsOneWidget);
    await tester.tap(find.byKey(MapScreen.continueKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionContinue));
    await tester.pumpAndSettle();
    expect(find.text('أين الألف؟'), findsOneWidget);
    expect(audio.log, containsAllInOrder(['line:findLetter:alif', 'item:ا']));
    await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == 'ا'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionContinue));
    await tester.pumpAndSettle();

    for (var n = 1; n <= 10; n++) {
      expect(find.text('ارسم حرف الألف يا يوسف'), findsOneWidget);
      expect(find.bySemanticsLabel(t.stickerCount('${n - 1}', '10')), findsOneWidget, reason: 'drawing $n');
      expect(audio.log.last, 'line:drawLetter:alif:يوسف');
      await draw(tester);
      expect(audio.log.last, 'line:praiseDraw:يوسف');
      if (n < 10) expect(find.byType(FeedbackBanner), findsNothing, reason: 'the next pad comes by itself');
      await tester.pumpAndSettle();
    }
    expect(find.descendant(of: find.byType(FeedbackBanner), matching: find.text('بارك الله فيك يا يوسف، أحسنت')), findsOneWidget);
    await tester.tap(find.text(t.actionContinue));
    await tester.pumpAndSettle();
    // The fourth step, with nobody there: the child goes on.
    for (final label in [t.familyNobody, t.familyNobody, t.actionContinue]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    for (var guard = 0; guard < 6 && find.byType(ChoiceTile).evaluate().isNotEmpty; guard++) {
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == audio.items.last));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
    }
    expect(find.text(t.levelDone), findsOneWidget);
    await tester.tap(find.text(t.nextLetter('باء')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionPutInBook)); // the first sticker
    await tester.pumpAndSettle();
    expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).level.items.single.id, 'ba');
  });

  testWidgets('leaving after some drawings comes back to the same one', (tester) async {
    await launch(tester);
    final level = content.levelsFor('bab1-letters').first;
    store.saveResume(level.id, const LevelResume(seed: 1, index: 5, firstTryRight: 1, missed: [], due: [], known: []));
    await tester.tap(find.byKey(MapScreen.continueKey));
    await tester.pumpAndSettle();
    expect(find.text('ارسم حرف الألف'), findsOneWidget);
    expect(find.bySemanticsLabel(t.stickerCount('3', '10')), findsOneWidget);
    await draw(tester);
    await tester.pumpAndSettle();
    expect(store.resumeFor(level.id)!.index, 6);
  });

  testWidgets('a child who cannot follow the strokes can leave all the drawings of that letter', (tester) async {
    await launch(tester);
    store.saveResume(
      content.levelsFor('bab1-letters').first.id,
      const LevelResume(seed: 1, index: 2, firstTryRight: 1, missed: [], due: [], known: []),
    );
    await tester.tap(find.byKey(MapScreen.continueKey));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.timedDrag(find.byType(TracePad), const Offset(60, 0), const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text(t.actionContinue));
    await tester.tap(find.text(t.actionContinue));
    await tester.pumpAndSettle();
    expect(find.byType(TracePad), findsNothing);
    // The fourth step, with nobody there: the child goes on.
    for (final label in [t.familyNobody, t.familyNobody, t.actionContinue]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.byType(ChoiceTile), findsWidgets);
  });

  group('the family session', () {
    Future<void> answer(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label).last);
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    Future<void> pick(WidgetTester tester, FamilyMember m) async {
      await tester.ensureVisible(find.byKey(FamilyScreen.memberKey(m)));
      await tester.tap(find.byKey(FamilyScreen.memberKey(m)));
      await tester.pumpAndSettle();
    }

    /// Opens alif at its last drawing and leaves the drawings.
    Future<void> toFourthStep(WidgetTester tester) async {
      await launch(tester);
      final alif = content.levelsFor('bab1-letters').first;
      store.saveResume(alif.id, const LevelResume(seed: 1, index: 11, firstTryRight: 1, missed: [], due: [], known: []));
      await tester.tap(find.byKey(MapScreen.continueKey));
      await tester.pumpAndSettle();
      expect(find.byType(TracePad), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.timedDrag(find.byType(TracePad), const Offset(60, 0), const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
      }
      await answer(tester, t.actionContinue);
    }

    testWidgets('is the fourth step of a letter: listen, find, draw, family', (tester) async {
      await toFourthStep(tester);
      expect(find.byType(FamilyScreen), findsOneWidget);
      // A brother alone is not enough: a grown-up answers.
      await pick(tester, FamilyMember.sibling);
      await answer(tester, t.familyStart);
      expect(find.text(t.familyYes), findsNothing);
      await pick(tester, FamilyMember.father);
      await answer(tester, t.familyStart);
      expect(find.text(t.familyTurnOf(t.familyMember('father'))), findsOneWidget);
      audio.log.clear();
      await answer(tester, t.familyNo);
      expect(audio.log.last, 'item:ا', reason: 'the reciter says it before they try again');
      await answer(tester, t.familyYes);
      expect(find.text(t.familyTurnOf(t.familyChild('boy'))), findsOneWidget);
      await answer(tester, t.familyYes);
      await answer(tester, t.familyYes); // done together
      expect(find.text(t.familyYes), findsNothing);
      await answer(tester, t.actionContinue);
      expect(find.byType(ChoiceTile), findsWidgets, reason: 'the letter goes on to its last questions');
      final alif = content.levelsFor('bab1-letters').first.id;
      expect(store.active.families, {alif});
      expect(ChildProfile.fromJson(store.active.toJson().cast()).company, {
        alif: {FamilyMember.father, FamilyMember.sibling},
      });
    });

    testWidgets('a child alone goes on, and the hill keeps offering it', (tester) async {
      await toFourthStep(tester);
      await answer(tester, t.familyNobody);
      await answer(tester, t.familyNobody);
      await answer(tester, t.actionContinue);
      expect(find.byType(ChoiceTile), findsWidgets);
      expect(store.active.families, isEmpty);
    });

    testWidgets('stays locked until the letter is drawn, in the letter and on the hill', (tester) async {
      await launch(tester);
      await tester.tap(find.byKey(MapScreen.familyKey));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyScreen), findsNothing);
      expect(find.text(t.familyAfterDrawing('ألف')), findsOneWidget);
      await tester.tap(find.byKey(MapScreen.continueKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.family)));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyScreen), findsNothing);
      expect(find.text(t.familyLocked), findsOneWidget);
      // Nor can a new letter be drawn before it is heard and found.
      await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.draw)));
      await tester.pumpAndSettle();
      expect(find.byType(TracePad), findsNothing);
    });

    for (var n = 0; n < 5; n++) {
      testWidgets('going back and the lock work in lesson ${n + 1}', (tester) async {
        await launch(tester);
        for (final before in content.sections.take(n)) {
          for (final l in content.levelsFor(before.id)) {
            store.recordLevel(l.id, 3);
            store.recordFamily(l.id, {FamilyMember.mother});
          }
        }
        // The first drawing, after listen and find of every shape.
        final level = content.levelsFor(content.sections[n].id).first;
        store.saveResume(
          level.id,
          LevelResume(seed: 1, index: 2 * level.distinct.length, firstTryRight: 1, missed: const [], due: const [], known: const []),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(MapScreen.continueKey));
        await tester.pumpAndSettle();
        expect(find.byType(TracePad), findsOneWidget);
        await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.family)));
        await tester.pumpAndSettle();
        expect(find.byType(FamilyScreen), findsNothing);
        await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.listen)));
        await tester.pumpAndSettle();
        expect(find.byType(TracePad), findsNothing);
        await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.draw)));
        await tester.pumpAndSettle();
        expect(find.byType(TracePad), findsOneWidget);
      });
    }

    testWidgets('a finished letter the family missed opens from the hill', (tester) async {
      await launch(tester);
      final alif = content.levelsFor('bab1-letters').first;
      store.recordLevel(alif.id, 3);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MapScreen.familyKey));
      await tester.pumpAndSettle();
      await pick(tester, FamilyMember.mother);
      await answer(tester, t.familyStart);
      while (find.text(t.familyYes).evaluate().isNotEmpty) {
        await answer(tester, t.familyYes);
      }
      await answer(tester, t.actionContinue);
      expect(store.active.families, {alif.id});
    });

    testWidgets('the child goes back to listen, find and draw, and loses nothing', (tester) async {
      await launch(tester);
      final alif = content.levelsFor('bab1-letters').first;
      Future<void> stage(LetterStage s) async {
        await tester.tap(find.byKey(LevelScreen.stageKey(s)));
        await tester.pumpAndSettle();
      }

      // At the fifth drawing.
      store.saveResume(alif.id, const LevelResume(seed: 1, index: 6, firstTryRight: 1, missed: [], due: [], known: []));
      await tester.tap(find.byKey(MapScreen.continueKey));
      await tester.pumpAndSettle();
      final fifth = find.bySemanticsLabel(t.stickerCount('4', '10'));
      expect(fifth, findsOneWidget);

      await stage(LetterStage.listen);
      expect(find.byType(TracePad), findsNothing);
      expect(audio.log.last, 'item:ا');
      await answer(tester, t.actionContinue);
      expect(fifth, findsOneWidget, reason: 'back at the same drawing');

      final record = store.active.items.toString();
      await stage(LetterStage.find);
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == 'ا'));
      await tester.pumpAndSettle();
      await answer(tester, t.actionContinue);
      expect(fifth, findsOneWidget);
      expect(store.active.items.toString(), record, reason: 'done again is practice, not a new answer');

      await stage(LetterStage.listen);
      await stage(LetterStage.draw);
      expect(fifth, findsOneWidget, reason: 'the drawing icon leads back too');
      expect(store.resumeFor(alif.id)!.index, 6);
    });

    testWidgets('a finished letter opens at any step, and one drawing is enough to do it again', (tester) async {
      await launch(tester);
      final alif = content.levelsFor('bab1-letters').first;
      store.recordLevel(alif.id, 3);
      store.saveResume(alif.id, const LevelResume(seed: 1, index: 12, firstTryRight: 1, missed: [], due: [], known: []));
      await tester.pumpAndSettle();
      await openLesson(tester);
      await tester.tap(find.byType(LetterTile).first);
      await tester.pumpAndSettle();
      if (find.byType(FamilyScreen).evaluate().isNotEmpty) {
        await answer(tester, t.familyNobody);
        await answer(tester, t.familyNobody);
        await answer(tester, t.actionContinue);
      }
      expect(find.byType(ChoiceTile), findsWidgets);
      await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.draw)));
      await tester.pumpAndSettle();
      expect(find.byType(TracePad), findsOneWidget);
      await draw(tester);
      await tester.pumpAndSettle();
      await answer(tester, t.actionContinue);
      expect(find.byType(ChoiceTile), findsWidgets, reason: 'the last questions go on');
      await tester.tap(find.byKey(LevelScreen.stageKey(LetterStage.family)));
      await tester.pumpAndSettle();
      expect(find.byType(FamilyScreen), findsOneWidget);
      expect(store.starsFor(alif.id), 3);
    });

    testWidgets('the last letter of a row leads to going over the row', (tester) async {
      await launch(tester);
      for (final l in content.levelsFor('bab1-letters').take(3)) {
        store.recordLevel(l.id, 3);
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MapScreen.continueKey));
      await tester.pumpAndSettle();
      final level = tester.widget<LevelScreen>(find.byType(LevelScreen));
      expect(level.level.items.single.id, 'tha');
      expect(level.nextLabel, t.nextLetter(t.reviewRow));
    });
  });

  testWidgets('the lesson is laid out as page 15, from the right', (tester) async {
    await launch(tester);
    await openLesson(tester);
    final tiles = tester.widgetList<LetterTile>(find.byType(LetterTile)).toList();
    expect(tiles, hasLength(28));
    Rect at(int i) => tester.getRect(find.byWidget(tiles[i]));
    expect([for (var i = 1; i < 4; i++) at(i).top], everyElement(at(0).top));
    expect(at(0).left, greaterThan(at(1).left));
    expect(at(4).top, greaterThan(at(3).top), reason: 'ج starts the second row');
    expect([for (var i = 24; i < 28; i++) at(i).top], everyElement(at(23).top), reason: 'five letters in the last row');
  });

  test('small letters are drawn big, in the middle, with every point on the pad', () {
    for (final MapEntry(key: letter, value: s) in content.strokes.entries) {
      final f = s.fitted();
      final all = [...f.strokes.expand((x) => x), ...f.dots];
      expect(all.every((p) => p.dx >= .1 && p.dx <= .9 && p.dy >= .1 && p.dy <= .9), isTrue, reason: letter);
    }
  });

  group('the breeze', () {
    Future<bool> moves(WidgetTester tester, {required bool reduced}) async {
      Breeze.enabled = true;
      addTearDown(() => Breeze.enabled = false);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: const Directionality(
            textDirection: TextDirection.rtl,
            child: Breeze(child: SwayingPalm(height: 200)),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final moving = tester.binding.hasScheduledFrame;
      await tester.pumpWidget(const SizedBox());
      return moving;
    }

    testWidgets('sways the palms', (tester) async => expect(await moves(tester, reduced: false), isTrue));
    testWidgets('stops when the phone asks for less motion', (tester) async => expect(await moves(tester, reduced: true), isFalse));
  });

  group('lines', () {
    const alif = Item(id: 'alif', text: 'ا', kind: ItemKind.letter);
    Future<List<String>> play(SpokenLine line, Set<String> files, {TutorLines? tutor, String language = 'en'}) async {
      final backend = _Files(files);
      await DeviceLessonAudio(
        backend: backend,
        settings: ValueNotifier(const AppSettings()),
        languageCode: () => language,
        tutorLines: tutor,
      ).playLine(line);
      return backend.played;
    }

    test('the basmala is the sheikh\'s Arabic recording in every language, and silent until it is there', () async {
      expect(await play(const SpokenLine(LineKey.basmala), {}), isEmpty);
      expect(await play(const SpokenLine(LineKey.basmala), {'assets/audio/lines/ar/basmala.mp3'}), ['assets/audio/lines/ar/basmala.mp3']);
    });

    test('the letter\'s own recording comes first, then the general one, then the old prompt', () async {
      const line = SpokenLine(LineKey.drawLetter, item: alif, childName: 'Yusuf');
      const own = 'assets/audio/lines/en/drawLetter_alif.m4a',
          all = 'assets/audio/lines/en/drawLetter.m4a',
          old = 'assets/audio/prompts/en/stepTraceIt.m4a';
      expect(await play(line, {own, all, old}), [own]);
      expect(await play(line, {all, old}), [all]);
      expect(await play(line, {old}), [old]);
    });

    test('in Arabic the tutor\'s own clip comes before those, and is skipped until it is recorded', () async {
      final tutor = await TutorLines.load(rootBundle);
      const line = SpokenLine(LineKey.findLetter, item: alif);
      const own = 'assets/audio/lines/ar/findLetter_alif.m4a';
      final clip = tutor.speechFor(line)!.clips.first;
      expect(await play(line, {own, clip}, tutor: tutor, language: 'ar'), [clip]);
      expect(await play(line, {own}, tutor: tutor, language: 'ar'), [own]);
      expect(await play(line, {clip}, tutor: tutor), isEmpty);
    });

    test('every letter of lesson 1 has the reciter\'s recording', () async {
      final section = Section.fromJson(jsonDecode(await rootBundle.loadString('assets/content/bab1-letters.json')) as Map<String, dynamic>);
      for (final item in section.pages.single.items) {
        final path = item.audio.values.single;
        expect((await rootBundle.load(path)).lengthInBytes, greaterThan(5000), reason: path);
      }
    });
  });
}

class _Files implements AudioBackend {
  _Files(this.files);
  final Set<String> files;
  final played = <String>[];

  @override
  Future<bool> hasAsset(String path) async => files.contains(path);
  @override
  Future<void> playAsset(String path) async => played.add(path);
  @override
  Future<void> playFile(String path) async => played.add('file:$path');
  @override
  Future<void> playOver(String path) async {}
  @override
  Future<void> stopAll() async {}
  @override
  Future<void> haptic(Haptic kind) async {}
}
