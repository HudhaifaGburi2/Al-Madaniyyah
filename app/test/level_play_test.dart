// Playing one level against the saved history (tracker P1-03, P0-20 items 1 and
// 5, P1-08): answers are saved, a miss comes back in the review round, sounds
// never overlap, instructions are spoken, and a child who cannot trace yet can
// still move on.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/lesson/levels.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';

const _src = ContentSource(kind: 'sample');

Section _section(ItemKind kind, List<String> texts) => Section(
  id: 'syl',
  order: 1,
  titleAr: 'syl',
  sample: true,
  source: _src,
  pages: [
    BookPage(
      id: 'p1',
      number: 1,
      items: [for (final t in texts) Item(id: 'i-$t', text: t, kind: kind)],
    ),
  ],
);

void main() {
  var now = DateTime(2026, 12, 19, 10);
  late ProgressStore store;
  late RecordingAudio audio;
  setUp(() {
    now = DateTime(2026, 12, 19, 10);
    store = ProgressStore.memory(clock: () => now);
    audio = RecordingAudio();
  });

  Future<void> open(WidgetTester tester, ContentLibrary content, {bool practice = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final section = content.sections.single;
    await tester.pumpWidget(
      mdApp(
        LevelScreen(
          level: content.levelsFor(section.id).first,
          section: section,
          content: content,
          progress: store,
          audio: audio,
          random: Random(7),
          practice: practice,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapContinue(WidgetTester tester) async {
    await tester.tap(find.text('Continue').last);
    await tester.pumpAndSettle();
  }

  /// Answers the Find it on screen: the target is the last item the reciter said.
  Future<void> find_(WidgetTester tester, {String? wrongFirst}) async {
    final target = audio.items.last;
    if (wrongFirst != null) {
      await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(wrongFirst)));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(target)));
    await tester.pumpAndSettle();
    await tapContinue(tester);
  }

  final syllables = ContentLibrary(
    sections: [
      _section(ItemKind.syllable, ['بَ', 'بِ', 'بُ', 'تَ']),
    ],
    strokes: const {},
  );

  final twoPages = ContentLibrary(
    sections: [
      Section(
        id: 'syl',
        order: 1,
        titleAr: 'syl',
        sample: true,
        source: _src,
        pages: [
          BookPage(
            id: 'p1',
            number: 1,
            items: [
              for (final t in ['بَ', 'بِ', 'بُ', 'تَ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
            ],
          ),
          BookPage(
            id: 'p2',
            number: 2,
            items: [
              for (final t in ['جَ', 'جِ', 'جُ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
            ],
          ),
        ],
      ),
    ],
    strokes: const {},
  );

  testWidgets('a miss is saved with what it was mixed with, and comes back first in the review', (tester) async {
    await open(tester, syllables);
    final targets = <String>[];
    // Listen and Find it for each of the 4 items; the first one is missed once.
    for (var i = 0; i < 4; i++) {
      await tapContinue(tester); // Listen
      targets.add(audio.items.last);
      await find_(tester, wrongFirst: i == 0 ? (targets.first == 'تَ' ? 'بَ' : 'تَ') : null);
    }
    expect(audio.prompts, contains('reviewTime'));
    expect(audio.items.last, targets.first, reason: 'the missed item is the first review question');
    while (find.byType(ChoiceTile).evaluate().isNotEmpty) {
      now = now.add(const Duration(seconds: 30));
      await find_(tester);
    }
    expect(find.text('You did it!'), findsOneWidget);

    final missed = store.active.items['syl/p1/i-${targets.first}']!;
    expect(missed.missed, 1);
    expect(missed.mixedWith, targets.first == 'تَ' ? 'بَ' : 'تَ');
    expect(store.active.items['syl/p1/i-${targets[1]}']!.right, greaterThanOrEqualTo(1));
    expect(store.starsFor(syllables.levelsFor('syl').first.id), 2);
    expect(store.playedToday, greaterThan(Duration.zero), reason: 'level time counts toward the daily limit');
  });

  testWidgets('an item missed yesterday on another page comes back in today\'s review', (tester) async {
    now = DateTime(2026, 12, 18, 10);
    store.recordAnswer('syl/p2/i-جِ', firstTry: false);
    now = DateTime(2026, 12, 19, 10);
    await open(tester, twoPages);
    final asked = <String>[];
    for (var i = 0; i < 4; i++) {
      await tapContinue(tester);
      await find_(tester);
    }
    while (find.byType(ChoiceTile).evaluate().isNotEmpty) {
      asked.add(audio.items.last);
      await find_(tester);
    }
    expect(asked, contains('جِ'));
    expect(store.active.items['syl/p2/i-جِ']!.right, 1, reason: 'saved under its own page');
  });

  testWidgets('a wrong tap plays the try-again sound, the item picked, then the reciter\'s model, one after the other', (tester) async {
    await open(tester, syllables);
    await tapContinue(tester);
    final target = audio.items.last;
    final wrong = target == 'تَ' ? 'بَ' : 'تَ';
    audio.log.clear();
    await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(wrong)));
    await tester.pumpAndSettle();
    // The tutor lets the child hear the two side by side (P1-22): what they
    // picked, then the one to find.
    expect(audio.log, ['stop', 'effect:tryAgain', 'item:$wrong', 'prompt:feedbackTryAgain', 'item:$target']);
  });

  testWidgets('yesterday\'s mix-up is among the choices when the item comes back today', (tester) async {
    // جِ is on page 2, whose 3 items are its usual choices; yesterday the child
    // picked تَ from page 1 instead of it.
    now = DateTime(2026, 12, 18, 10);
    store.recordAnswer('syl/p2/i-جِ', firstTry: false, mixedWith: 'تَ');
    now = DateTime(2026, 12, 19, 10);
    await open(tester, twoPages);
    for (var i = 0; i < 4; i++) {
      await tapContinue(tester);
      await find_(tester);
    }
    List<String>? offered;
    while (find.byType(ChoiceTile).evaluate().isNotEmpty) {
      if (audio.items.last == 'جِ') {
        offered = [for (final t in tester.widgetList<ChoiceTile>(find.byType(ChoiceTile))) t.glyph];
      }
      await find_(tester);
    }
    expect(offered, isNotNull, reason: 'جِ was due today');
    expect(offered, contains('تَ'));
  });

  testWidgets('each step stops what was playing and speaks its instruction', (tester) async {
    await open(tester, syllables);
    expect(audio.prompts.first, 'stepListen');
    audio.log.clear();
    await tapContinue(tester);
    expect(audio.log.first, 'stop', reason: 'the last step\'s sound ends before the next one starts');
    expect(audio.log, containsAllInOrder(['prompt:stepFindIt', 'item:${audio.items.last}']));
  });

  testWidgets('practising together saves answers but no level stars', (tester) async {
    await open(tester, syllables, practice: true);
    for (var i = 0; i < 4; i++) {
      await tapContinue(tester);
      await find_(tester);
    }
    while (find.byType(ChoiceTile).evaluate().isNotEmpty) {
      await find_(tester);
    }
    expect(store.active.levels, isEmpty);
    expect(store.active.items, isNotEmpty);
  });

  testWidgets('practising one missed letter mixes in letters the child knows, so it is not asked again and again', (tester) async {
    final section = syllables.sections.single;
    // Met before (yesterday): بَ, بُ and تَ. Missed and practised now: بِ.
    now = DateTime(2026, 12, 18, 10);
    for (final t in ['بَ', 'بُ', 'تَ']) {
      store.recordAnswer('syl/p1/i-$t', firstTry: true);
    }
    store.recordAnswer('syl/p1/i-بِ', firstTry: false);
    now = DateTime(2026, 12, 19, 10);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      mdApp(
        LevelScreen(
          level: LevelPlan(
            id: 'practice',
            number: 0,
            sectionId: 'syl',
            pageId: 'p1',
            items: [section.pages.single.items[1]],
            itemKeys: const ['syl/p1/i-بِ'],
          ),
          section: section,
          content: syllables,
          progress: store,
          audio: audio,
          random: Random(7),
          practice: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final asked = <String>[];
    while (find.byType(ChoiceTile).evaluate().isNotEmpty || find.text('Continue').evaluate().isNotEmpty) {
      if (find.byType(ChoiceTile).evaluate().isNotEmpty) {
        asked.add(audio.items.last);
        await find_(tester);
      } else {
        await tapContinue(tester);
      }
      if (find.text('You did it!').evaluate().isNotEmpty) break;
    }
    expect(asked.where((t) => t == 'بِ').length, lessThan(asked.length), reason: 'asked: $asked');
    expect(asked.toSet().length, greaterThan(1), reason: 'asked: $asked');
    expect(store.active.levels, isEmpty, reason: 'practice still earns no level stars');
  });

  testWidgets('time asleep in the middle of a level does not count toward the daily limit', (tester) async {
    await open(tester, syllables);
    now = now.add(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(const Duration(hours: 3)); // the phone sleeps
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    now = now.add(const Duration(minutes: 1));
    await tester.pumpWidget(const SizedBox()); // the level closes
    expect(store.playedToday, const Duration(minutes: 3));
  });

  testWidgets('a level left open on the table counts at most 15 minutes', (tester) async {
    await open(tester, syllables);
    now = now.add(const Duration(hours: 2));
    await tester.pumpWidget(const SizedBox());
    expect(store.playedToday, const Duration(minutes: 15));
  });

  testWidgets('Practise together across pages saves each answer under its own page', (tester) async {
    final twoPages = ContentLibrary(
      sections: [
        Section(
          id: 'syl',
          order: 1,
          titleAr: 'syl',
          sample: true,
          source: _src,
          pages: [
            BookPage(
              id: 'p1',
              number: 1,
              items: [
                for (final t in ['بَ', 'بِ', 'بُ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
              ],
            ),
            BookPage(
              id: 'p2',
              number: 2,
              items: [
                for (final t in ['جَ', 'جِ', 'جُ']) Item(id: 'i-$t', text: t, kind: ItemKind.syllable),
              ],
            ),
          ],
        ),
      ],
      strokes: const {},
    );
    final section = twoPages.sections.single;
    final picked = [section.pages[0].items[1], section.pages[1].items[2]];
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      mdApp(
        LevelScreen(
          level: LevelPlan(
            id: 'practice',
            number: 1,
            sectionId: 'syl',
            pageId: 'p1',
            items: picked,
            itemKeys: const ['syl/p1/i-بِ', 'syl/p2/i-جُ'],
          ),
          section: section,
          content: twoPages,
          progress: store,
          audio: audio,
          random: Random(7),
          practice: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    while (find.byType(ChoiceTile).evaluate().isNotEmpty || find.text('Continue').evaluate().isNotEmpty) {
      if (find.byType(ChoiceTile).evaluate().isNotEmpty) {
        await find_(tester);
      } else {
        await tapContinue(tester);
      }
      if (find.text('You did it!').evaluate().isNotEmpty) break;
    }
    expect(store.active.items.keys.toSet(), {'syl/p1/i-بِ', 'syl/p2/i-جُ'});
    expect(store.active.levels, isEmpty);
  });

  testWidgets('after a few missed strokes, Continue lets the child move past Trace it', (tester) async {
    final letters = ContentLibrary(
      sections: [
        _section(ItemKind.letter, ['ب']),
      ],
      strokes: const {
        'ب': LetterStrokes(
          strokes: [
            [Offset(.8, .5), Offset(.2, .5)],
          ],
          dots: [],
        ),
      },
    );
    await open(tester, letters);
    await tapContinue(tester); // Listen
    await find_(tester); // Find it
    expect(find.byType(TracePad), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    final pad = tester.getRect(find.byType(TracePad));
    for (var i = 0; i < 3; i++) {
      // Up the side of the pad: nowhere near the stroke.
      await tester.dragFrom(pad.bottomLeft + const Offset(12, -12), Offset(0, -pad.height + 24));
      await tester.pumpAndSettle();
    }
    expect(find.text('Continue'), findsOneWidget);
    await tapContinue(tester);
    expect(find.byType(TracePad), findsNothing);
    expect(store.active.items['syl/p1/i-ب']!.traced, isFalse, reason: 'skipping is not tracing');
  });

  testWidgets('a child who traced the strokes but keeps missing the dot can still move on', (tester) async {
    final letters = ContentLibrary(
      sections: [
        _section(ItemKind.letter, ['ب']),
      ],
      strokes: const {
        'ب': LetterStrokes(
          strokes: [
            [Offset(.8, .5), Offset(.2, .5)],
          ],
          dots: [Offset(.5, .85)],
        ),
      },
    );
    await open(tester, letters);
    await tapContinue(tester); // Listen
    await find_(tester); // Find it
    final pad = tester.getRect(find.byType(TracePad));
    Offset at(double x, double y) => pad.topLeft + Offset(x * pad.width, y * pad.height);
    await tester.dragFrom(at(.8, .5), at(.2, .5) - at(.8, .5)); // the stroke, traced well
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsNothing);
    // Pokes and a drag, all far from the dot.
    await tester.tapAt(at(.1, .1));
    await tester.pumpAndSettle();
    await tester.tapAt(at(.9, .15));
    await tester.pumpAndSettle();
    await tester.dragFrom(at(.15, .2), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget, reason: 'missed dot taps count like missed strokes (C-31)');
    await tapContinue(tester);
    expect(find.byType(TracePad), findsNothing);
    expect(store.active.items['syl/p1/i-ب']!.traced, isFalse);
  });

  testWidgets('with a screen reader or switch access, Trace it offers Continue at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final letters = ContentLibrary(
      sections: [
        _section(ItemKind.letter, ['ب']),
      ],
      strokes: const {
        'ب': LetterStrokes(
          strokes: [
            [Offset(.8, .5), Offset(.2, .5)],
          ],
          dots: [],
        ),
      },
    );
    await open(tester, letters);
    await tapContinue(tester); // Listen
    await find_(tester); // Find it
    expect(find.byType(TracePad), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget, reason: 'a finger stroke is the only way to miss, so these children would be stuck');
  });
}
