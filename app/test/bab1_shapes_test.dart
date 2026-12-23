// Lessons 2 to 5 of Bab 1: the shapes of the letters, the hamza, the long hamza and
// the short alif. The child reads the letter's name whatever its shape (book, page 14).
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/letter_tile.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/lesson/levels.dart';
import 'package:madaniyyah/lesson/steps.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/family_screen.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/map_screen.dart';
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
  Iterable<Section> later() => content.sections.skip(1);
  Section section(String id) => content.sectionById(id)!;

  test('lesson 2 is pages 16 to 19: a level for each of the 28 letters, with its row of shapes', () {
    final levels = content.levelsFor('bab1-shapes');
    expect(levels.map((l) => l.letter!.letter), content.sections.first.items.map((i) => i.id));
    expect(levels.map((l) => l.items.length), [4, 4, 6, for (var i = 3; i < 25; i++) 4, 5, 4, 4]);
    expect(levels.first.distinct.map((i) => i.text), ['ا', 'ـا'], reason: 'a shape printed twice is taught once');
    expect(section('bab1-shapes').pages.map((p) => p.number), [16, 17, 18, 19]);
  });

  test('lessons 3 to 5 are page 20, each about one letter', () {
    expect([for (final s in later().skip(1)) s.items.length], [11, 2, 2]);
    for (final s in later().skip(1)) {
      expect(s.items.map((i) => i.letter).toSet(), hasLength(1));
      expect(s.pages.single.number, 20);
    }
  });

  test('every item has its recording, its place on the page and a drawing guide', () async {
    for (final s in later()) {
      for (final p in s.pages) {
        await rootBundle.load(p.image!);
        for (final i in p.items) {
          expect(i.box, isNotNull, reason: i.id);
          expect(content.strokes, contains(i.text), reason: i.id);
          expect((await rootBundle.load(i.audio.values.single)).lengthInBytes, greaterThan(3000), reason: i.id);
        }
      }
    }
  });

  test('Find it never offers two shapes of the letter it asks for, and always has three', () {
    for (final s in later()) {
      for (final l in content.levelsFor(s.id)) {
        for (var seed = 0; seed < 5; seed++) {
          final random = Random(seed);
          final steps = [
            ...buildSteps(l, s, content.strokes, random, itemById: content.itemById),
            ...buildReview(
              level: l,
              section: s,
              missedHere: [l.items.last],
              count: reviewCount(l),
              random: random,
              itemById: content.itemById,
            ),
          ];
          for (final f in steps.whereType<FindStep>()) {
            expect(f.choices, hasLength(findChoices), reason: f.item.id);
            expect(f.choices.where((c) => c.sameName(f.item)), [f.item], reason: f.item.id);
          }
        }
      }
    }
  });

  test('look-alikes come first: ـبـ beside ـتـ ـثـ ـنـ ـيـ', () {
    final s = section('bab1-shapes');
    final steps = buildSteps(content.levelsFor(s.id)[1], s, content.strokes, Random(3), itemById: content.itemById);
    final middle = steps.whereType<FindStep>().firstWhere((f) => f.item.id == 'ba-3');
    expect(middle.choices.map((c) => c.text).toSet().difference({'ـبـ', 'ـتـ', 'ـثـ', 'ـنـ', 'ـيـ'}), isEmpty);
  });

  test('an item compared with one that is not there fails at load', () {
    const bad = Item(id: 'x', text: 'ب', kind: ItemKind.letter, alike: ['nope']);
    expect(
      () => ContentLibrary(
        sections: [
          const Section(
            id: 's',
            order: 1,
            titleAr: 'x',
            sample: false,
            source: ContentSource(kind: 'book-page'),
            pages: [
              BookPage(id: 'p', number: 1, items: [bad]),
            ],
          ),
        ],
        strokes: const {},
      ),
      throwsFormatException,
    );
  });

  test('a review goes over letters from one page of the book at a time', () {
    final s = section('bab1-shapes');
    final groups = reviewGroups(s, content.levelsFor(s.id));
    expect(groups.map((g) => g.length), [4, 3, 4, 4, 3, 3, 4, 3]);
    expect(groups.every((g) => g.map((l) => l.pageId).toSet().length == 1), isTrue);
    expect(reviewGroups(section('bab1-hamza'), content.levelsFor('bab1-hamza')), hasLength(1));
  });

  test('names with two words take the article on both', () {
    expect(section('bab1-hamza-mamduda').items.first.calledFor(ar), 'الهمزة الممدودة');
    expect(section('bab1-alif-maqsura').items.first.calledFor(ar), 'الألف المقصورة');
  });

  group('playing', () {
    late ProgressStore store;
    late RecordingAudio audio;
    Future<void> launch(WidgetTester tester, {bool allOpen = false}) async {
      store = ProgressStore.memory(
        settings: AppSettings(firstRunDone: true, localeTag: 'ar', allOpen: allOpen),
      );
      audio = RecordingAudio();
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio, tutorLines: tutor));
      await tester.pumpAndSettle();
    }

    testWidgets('lesson 2 waits for lesson 1, unless a grown-up opened every lesson', (tester) async {
      await launch(tester);
      await openLesson(tester, number: 2);
      Iterable<LevelState> states() => tester.widgetList<LetterTile>(find.byType(LetterTile)).map((w) => w.state);
      expect(states(), everyElement(LevelState.locked));
      await tester.tap(find.byType(LetterTile).at(1));
      await tester.pumpAndSettle();
      expect(find.byType(LevelScreen), findsNothing);

      store.updateSettings((s) => s.copyWith(allOpen: true));
      await tester.pumpAndSettle();
      expect(states(), everyElement(LevelState.open));
      await tester.tap(find.byType(LetterTile).at(1));
      await tester.pumpAndSettle();
      expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).level.letter!.letter, 'ba');
    });

    testWidgets('a new shape is heard with the same name', (tester) async {
      await launch(tester, allOpen: true);
      await openLesson(tester, number: 2);
      await tester.tap(find.byType(LetterTile).at(1));
      await tester.pumpAndSettle();
      expect(find.text(t.stepListen), findsOneWidget);
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == 'ب'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      expect(find.text(t.sameLetterName('الباء')), findsOneWidget);
      expect(audio.log, containsAllInOrder(['line:sameLetter:ba-2', 'item:بـ']));
    });

    testWidgets('a level of the hamza offers its own shapes to the family, and its row a short review', (tester) async {
      await launch(tester);
      for (final l in content.levelsFor('bab1-hamza')) {
        store.recordLevel(l.id, 3);
      }
      for (final id in ['bab1-letters', 'bab1-shapes']) {
        for (final l in content.levelsFor(id)) {
          store.recordFamily(l.id, {FamilyMember.mother});
        }
      }
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(MapScreen.familyKey));
      await tap(find.text(t.familyStart)); // mother, as last time
      final here = content.levelsFor('bab1-hamza').first.items.length;
      expect(find.descendant(of: find.byType(FamilyScreen), matching: find.byType(QaidaText)), findsNWidgets(here));
      await tap(find.text(t.familyStop));
      await tap(find.text(t.actionContinue));
      await openLesson(tester, number: 3);
      await tap(find.text(t.reviewRow));
      expect(tester.widget<LevelScreen>(find.byType(LevelScreen)).level.items, hasLength(6));
    });
  });
}
