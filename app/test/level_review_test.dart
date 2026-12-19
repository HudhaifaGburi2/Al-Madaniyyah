// The review round at the end of a level (tracker P1-03, C-20, P0-20 item 12):
// what the child missed here comes back first, then items due from earlier
// days, then the level's own items; a one-item level borrows letters the child
// already knows rather than asking the same one four times.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/lesson/levels.dart';
import 'package:madaniyyah/lesson/steps.dart';

const _src = ContentSource(kind: 'sample');

Section _section(String id, List<List<String>> pages) => Section(
  id: id,
  order: 1,
  titleAr: id,
  sample: true,
  source: _src,
  pages: [
    for (final (i, texts) in pages.indexed)
      BookPage(
        id: 'p${i + 1}',
        number: i + 1,
        items: [for (final t in texts) Item(id: '$id-$t', text: t, kind: ItemKind.syllable)],
      ),
  ],
);

void main() {
  final s = _section('syl', [
    ['بَ', 'بِ', 'بُ', 'تَ'],
    ['تِ', 'تُ', 'ثَ', 'ثِ'],
    ['جَ'],
  ]);
  final levels = buildLevels(s);
  final four = levels[0], one = levels[2];
  PlacedItem placed(int page, int i) => (section: s, page: s.pages[page], item: s.pages[page].items[i]);

  test('what was missed here comes back first, in the order missed, once each', () {
    final missed = [four.items[2], four.items[0], four.items[2]];
    final review = buildReview(level: four, section: s, missedHere: missed, count: reviewCount(four), random: Random(1));
    expect(review.take(2).map((f) => f.item.text), [four.items[2].text, four.items[0].text]);
    expect(review, hasLength(reviewCount(four)));
  });

  test('after the misses, every item of the level comes back once before any comes back twice', () {
    for (final seed in [1, 2, 3, 4, 5]) {
      final review = buildReview(level: four, section: s, missedHere: [four.items[3]], count: reviewCount(four), random: Random(seed));
      expect(review.map((f) => f.item.text).toSet(), four.items.map((i) => i.text).toSet());
    }
  });

  test('items due from earlier days follow, with choices from their own page', () {
    final due = [placed(1, 1), placed(1, 3)];
    final review = buildReview(
      level: four,
      section: s,
      missedHere: [four.items[1]],
      due: due,
      count: reviewCount(four, extra: due.length),
      random: Random(2),
    );
    expect(review.take(3).map((f) => f.item.text), [four.items[1].text, 'تُ', 'ثِ']);
    for (final f in review.skip(1).take(2)) {
      expect(f.choices.every(s.pages[1].items.contains), isTrue);
      expect(f.key, 'syl/p2/${f.item.id}');
    }
  });

  test('more misses than room: the misses win', () {
    final review = buildReview(level: four, section: s, missedHere: four.items, due: [placed(1, 0)], count: 4, random: Random(3));
    expect(review.map((f) => f.item.text), four.items.map((i) => i.text));
  });

  test('a one-item level mixes in letters the child already knows', () {
    final known = [placed(0, 0), placed(0, 1), placed(1, 2)];
    for (final seed in [1, 2, 3, 4, 5]) {
      final review = buildReview(level: one, section: s, missedHere: const [], known: known, count: reviewCount(one), random: Random(seed));
      expect(review, hasLength(reviewCount(one)));
      final sameAsLevel = review.where((f) => f.item.id == one.items.single.id).length;
      expect(sameAsLevel, lessThanOrEqualTo(1), reason: 'with the first Find it, at most twice in the level');
    }
  });

  test('with nothing known yet, a one-item level still has its 4 checked steps', () {
    final review = buildReview(level: one, section: s, missedHere: const [], count: reviewCount(one), random: Random(1));
    expect(review, hasLength(minCheckedSteps - 1));
  });

  test('every review question offers 3 different choices that include the answer', () {
    final review = buildReview(level: four, section: s, missedHere: const [], due: [placed(2, 0)], count: 6, random: Random(4));
    for (final f in review) {
      expect(f.choices, contains(f.item));
      expect(f.choices.map((c) => c.text).toSet(), hasLength(findChoices));
    }
  });
}
