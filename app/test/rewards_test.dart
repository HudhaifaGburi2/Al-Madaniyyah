// The growing palm and the sticker book (tracker P1-06): the palm grows as
// worlds are finished, and about 15 badges are each earned by practice.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/companion_plant.dart';
import 'package:madaniyyah/progress/days.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/progress/review.dart';
import 'package:madaniyyah/progress/rewards.dart';

const _source = ContentSource(kind: 'sample');

Section _section(String id, int order, ItemKind kind, List<List<String>> pages) => Section(
  id: id,
  order: order,
  titleAr: id,
  sample: true,
  source: _source,
  pages: [
    for (final (i, texts) in pages.indexed)
      BookPage(
        id: 'p${i + 1}',
        number: i + 1,
        items: [for (final t in texts) Item(id: '$id-$t', text: t, kind: kind)],
      ),
  ],
);

void main() {
  final content = ContentLibrary(
    sections: [
      _section('letters', 1, ItemKind.letter, [
        ['ا', 'ب', 'ت'],
        ['ث', 'ج'],
      ]),
      _section('words', 2, ItemKind.word, [
        ['كَتَبَ', 'بَابٌ'],
      ]),
    ],
    strokes: const {},
  );
  var now = DateTime(2026, 12, 19, 10);
  late ProgressStore store;
  setUp(() {
    now = DateTime(2026, 12, 19, 10);
    store = ProgressStore.memory(clock: () => now);
  });
  Set<Sticker> earned() => earnedStickers(rewardFactsFor(store, content, firstDayOfWeek: 1));
  void finish(String sectionId, {int stars = 3}) {
    for (final l in content.levelsFor(sectionId)) {
      store.recordLevel(l.id, stars);
    }
  }

  test('the sticker book holds about 15 badges in the three families', () {
    expect(Sticker.values.length, inInclusiveRange(12, 18));
    expect(Sticker.values.map((b) => b.family).toSet(), hasLength(3));
  });

  test('a new child has earned nothing and the palm is a seed', () {
    expect(earned(), isEmpty);
    expect(rewardFactsFor(store, content, firstDayOfWeek: 1).palmStage, 0);
  });

  test('finishing levels and worlds earns the Qaida badges', () {
    store.recordLevel(content.levelsFor('letters').first.id, 1);
    expect(earned(), {Sticker.firstLevel});
    finish('letters');
    expect(earned(), containsAll({Sticker.firstLevel, Sticker.firstWorld, Sticker.allLetters}));
    expect(earned(), isNot(contains(Sticker.firstWord)));
    finish('words');
    expect(earned(), containsAll({Sticker.firstWord, Sticker.wholeBook}));
  });

  test('the palm grows with each finished world and is full when the book is done', () {
    int stage() => rewardFactsFor(store, content, firstDayOfWeek: 1).palmStage;
    finish('letters');
    final afterOne = stage();
    expect(afterOne, greaterThan(0));
    finish('words');
    expect(stage(), greaterThan(afterOne));
    expect(stage(), CompanionPlant.maxStage);
  });

  test('a long book still grows the palm on the first world and fills it only at the end', () {
    expect(palmStageFor(worldsDone: 0, totalWorlds: 17), 0);
    expect(palmStageFor(worldsDone: 1, totalWorlds: 17), 1);
    expect(palmStageFor(worldsDone: 16, totalWorlds: 17), lessThan(CompanionPlant.maxStage));
    expect(palmStageFor(worldsDone: 17, totalWorlds: 17), CompanionPlant.maxStage);
    for (var d = 1; d <= 3; d++) {
      expect(
        palmStageFor(worldsDone: d, totalWorlds: 3),
        greaterThan(palmStageFor(worldsDone: d - 1, totalWorlds: 3)),
        reason: 'a stage or more per world',
      );
    }
  });

  test('reading badges come from mastered, fixed and traced items', () {
    var day = '2026-12-19';
    for (var i = 0; i < masteredBox; i++) {
      now = dayDate(day).add(const Duration(hours: 10));
      if (i == 0) store.recordAnswer('letters/p1/letters-ب', firstTry: false);
      store.recordAnswer('letters/p1/letters-ب', firstTry: true);
      day = addDays(day, 1);
    }
    expect(earned(), contains(Sticker.mixupFixed));
    for (var i = 0; i < 10; i++) {
      store.recordTrace('letters/p1/l$i');
    }
    expect(earned(), contains(Sticker.traced10));
    expect(earned(), isNot(contains(Sticker.mastered10)));
  });

  test('habit badges come from practice days, the best streak and a used shield, and stay earned', () {
    var day = '2026-12-01';
    for (var i = 0; i < 8; i++) {
      if (i == 4) day = addDays(day, 1); // one missed day: the shield saves it
      now = dayDate(day).add(const Duration(hours: 10));
      store.recordLevel('letters/p1/x$i', 2);
      day = addDays(day, 1);
    }
    expect(earned(), containsAll({Sticker.streak3, Sticker.streak7, Sticker.shieldSaved}));
    expect(earned(), isNot(contains(Sticker.days10)));
    now = dayDate(addDays(day, 10)).add(const Duration(hours: 10)); // a long break
    expect(rewardFactsFor(store, content, firstDayOfWeek: 1).streak.count, 0);
    expect(earned(), containsAll({Sticker.streak3, Sticker.streak7}), reason: 'a badge is never taken away');
  });
}
