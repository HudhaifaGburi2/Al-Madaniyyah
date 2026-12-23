// A level stopped part-way picks up where the child left it, for 24 hours
// (LessonProgress README, tracker P0-20 item 4).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/lesson_progress.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/round_buttons.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/content.dart';

const _src = ContentSource(kind: 'sample');

void main() {
  group('the store', () {
    test('keeps a part-done level for 24 hours, then lets it go', () {
      var now = DateTime(2026, 12, 19, 10);
      final store = ProgressStore.memory(clock: () => now);
      const r = LevelResume(seed: 42, index: 4, firstTryRight: 2, missed: ['i-بِ'], due: ['syl/p2/i-جَ'], known: []);
      store.saveResume('syl-1', r);
      now = now.add(const Duration(hours: 23));
      expect(store.resumeFor('syl-1')?.index, 4);
      now = now.add(const Duration(hours: 2));
      expect(store.resumeFor('syl-1'), isNull);
    });

    test('survives saving to the phone, and is per child', () {
      final store = ProgressStore.memory(clock: () => DateTime(2026, 12, 19, 10));
      const r = LevelResume(seed: 7, index: 3, firstTryRight: 1, missed: ['a'], due: ['s/p/a'], known: ['s/p/b']);
      store.saveResume('syl-1', r);
      final back = ChildProfile.fromJson(jsonDecode(jsonEncode(store.active.toJson())) as Map<String, dynamic>);
      expect(back.resume['syl-1']?.level, r);
      store.switchTo(store.addProfile(nickname: 'Sami', avatar: 1).id);
      expect(store.resumeFor('syl-1'), isNull, reason: 'another child starts the level fresh');
    });
  });

  group('the level', () {
    final content = ContentLibrary(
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
          ],
        ),
      ],
      strokes: const {},
    );
    var now = DateTime(2026, 12, 19, 10);
    late ProgressStore store;
    late RecordingAudio audio;
    setUp(() {
      now = DateTime(2026, 12, 19, 10);
      store = ProgressStore.memory(clock: () => now);
    });

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      audio = RecordingAudio();
      await tester.pumpWidget(
        mdApp(
          LevelScreen(
            key: UniqueKey(),
            level: content.levelsFor('syl').first,
            section: content.sections.single,
            content: content,
            progress: store,
            audio: audio,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> step(WidgetTester tester, {bool miss = false}) async {
      await tester.tap(find.text('Continue').last); // Listen
      await tester.pumpAndSettle();
      final target = audio.items.last;
      if (miss) {
        final wrong = tester.widgetList<ChoiceTile>(find.byType(ChoiceTile)).firstWhere((c) => c.glyph != target).glyph;
        await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(wrong)));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(target)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue').last);
      await tester.pumpAndSettle();
    }

    int done(WidgetTester tester) => tester.widget<LessonProgress>(find.byType(LessonProgress)).done;

    testWidgets('closing part-way and coming back an hour later starts at the same step', (tester) async {
      await open(tester);
      await step(tester, miss: true);
      await step(tester);
      expect(done(tester), 4);
      await tester.pumpWidget(const SizedBox()); // the app closes the level
      now = now.add(const Duration(hours: 1));
      await open(tester);
      expect(done(tester), 4);
      expect(audio.items.last, 'بُ', reason: 'the third sound, where the child stopped');
    });

    testWidgets('a miss before the break still counts: the stars are the same as without the break', (tester) async {
      await open(tester);
      await step(tester, miss: true);
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await step(tester);
      await step(tester);
      await step(tester);
      while (find.byType(ChoiceTile).evaluate().isNotEmpty) {
        await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(audio.items.last)));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue').last);
        await tester.pumpAndSettle();
      }
      expect(store.starsFor(content.levelsFor('syl').first.id), 2, reason: '7 of 8 right first time');
      expect(store.resumeFor(content.levelsFor('syl').first.id), isNull, reason: 'a finished level starts fresh next time');
    });

    testWidgets('answering the last question and leaving before Continue still finishes the level', (tester) async {
      await open(tester);
      for (var i = 0; i < 4; i++) {
        await step(tester);
      }
      while (true) {
        await tester.tap(find.descendant(of: find.byType(ChoiceTile), matching: find.text(audio.items.last)));
        await tester.pumpAndSettle();
        final p = tester.widget<LessonProgress>(find.byType(LessonProgress));
        if (p.done == p.total) break;
        await tester.tap(find.text('Continue').last);
        await tester.pumpAndSettle();
      }
      await tester.pumpWidget(const SizedBox()); // closed before Continue
      final id = content.levelsFor('syl').first.id;
      expect(store.starsFor(id), 3);
      expect(store.resumeFor(id), isNull, reason: 'nothing left to resume');
      expect(store.active.days, contains(store.today), reason: 'today counts as a practice day');
    });

    testWidgets('Stop part-way from the map keeps the place, and nothing goes wrong on the way out', (tester) async {
      store = ProgressStore.memory(
        clock: () => now,
        settings: const AppSettings(firstRunDone: true, localeTag: 'en'),
      );
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      audio = RecordingAudio();
      await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio));
      await tester.pumpAndSettle();
      await openLesson(tester);
      await tester.tap(find.bySemanticsLabel(lookupL10n(const Locale('en')).levelLabel('1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue').last); // Listen
      await tester.pumpAndSettle();
      await tester.tap(find.byType(MdCloseButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle(); // a store change during the level's dispose would be a framework error here
      expect(find.byType(LevelScreen), findsNothing);
      expect(store.resumeFor(content.levelsFor('syl').first.id)?.index, 1);
    });

    testWidgets('after more than a day the level starts again from the beginning', (tester) async {
      await open(tester);
      await step(tester);
      await tester.pumpWidget(const SizedBox());
      now = now.add(const Duration(hours: 25));
      await open(tester);
      expect(done(tester), 0);
    });
  });
}
