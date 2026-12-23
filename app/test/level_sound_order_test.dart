// Sounds in a level never play over each other (tracker P0-20 item 5, D-12: the
// reciter is never covered). The fake player keeps each sound playing until the
// test lets it end, as a real one does, so a sound started too early shows.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';

const _src = ContentSource(kind: 'sample');

void main() {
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
  late PlayingAudio audio;

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    audio = PlayingAudio();
    final section = content.sections.single;
    await tester.pumpWidget(
      mdApp(
        LevelScreen(
          level: content.levelsFor('syl').first,
          section: section,
          content: content,
          progress: ProgressStore.memory(),
          audio: audio,
          random: Random(3),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tile(String text) => find.descendant(of: find.byType(ChoiceTile), matching: find.text(text));

  Future<void> tapContinue(WidgetTester tester) async {
    await tester.tap(find.text('Continue').last);
    await tester.pumpAndSettle();
  }

  Future<void> answer(WidgetTester tester) async {
    await audio.drain(tester);
    await tester.tap(tile(audio.lastItem));
    await tester.pumpAndSettle();
    await audio.drain(tester);
  }

  testWidgets('the review round\'s cue ends before Find it is spoken', (tester) async {
    await open(tester);
    for (var i = 0; i < 4; i++) {
      await audio.drain(tester);
      await tapContinue(tester); // Listen
      await answer(tester);
      if (i < 3) await tapContinue(tester);
    }
    audio.log.clear();
    await tapContinue(tester); // into the review round
    await audio.drain(tester);
    expect(audio.overlaps, isEmpty);
    expect(audio.log, containsAllInOrder(['prompt:reviewTime', 'prompt:stepFindIt']));
    expect(audio.log.last, startsWith('item:'));
  });

  testWidgets('a right tap during the try-again sound: the reciter does not start over the cheer', (tester) async {
    await open(tester);
    await audio.drain(tester);
    await tapContinue(tester);
    await audio.drain(tester);
    final target = audio.lastItem;
    await tester.tap(tile(target == 'تَ' ? 'بَ' : 'تَ'));
    await tester.pump(); // the try-again sound is playing
    audio.log.clear();
    await tester.tap(tile(target));
    await tester.pumpAndSettle();
    await audio.drain(tester);
    expect(audio.overlaps, isEmpty);
    expect(audio.log.where((e) => e.startsWith('item:')), isEmpty, reason: 'the old try-again chain is cancelled');
  });

  testWidgets('Continue during the cheer: Well done is not said over the next step', (tester) async {
    await open(tester);
    await audio.drain(tester);
    await tapContinue(tester);
    await audio.drain(tester);
    await tester.tap(tile(audio.lastItem));
    await tester.pumpAndSettle(); // the right sound is still playing
    audio.log.clear();
    await tapContinue(tester);
    await audio.drain(tester);
    expect(audio.overlaps, isEmpty);
    expect(audio.log, isNot(contains('prompt:feedbackRight')));
    expect(audio.log, containsAllInOrder(['prompt:stepListen']));
  });

  testWidgets('leaving the level stops the sound', (tester) async {
    await open(tester);
    expect(audio.isPlaying, isTrue);
    await tester.pumpWidget(const SizedBox());
    expect(audio.isPlaying, isFalse);
  });
}
