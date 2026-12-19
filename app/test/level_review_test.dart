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

  // P1-22: the tutor helps with the exact mix-up. When an item comes back, the
  // item the child picked instead of it is among its choices.
  test('a missed item comes back with the one it was mixed up with among its choices', () {
    final bi = four.items.firstWhere((i) => i.text == 'بِ');
    for (final seed in [1, 2, 3, 4, 5, 6]) {
      final review = buildReview(
        level: four,
        section: s,
        missedHere: [bi],
        mixedWith: {four.keyFor(bi): 'ثِ'}, // ثِ is on page 2, not in this level
        count: reviewCount(four),
        random: Random(seed),
      );
      final step = review.first;
      expect(step.item, bi);
      expect(step.choices.map((c) => c.text), contains('ثِ'), reason: 'seed $seed');
      expect(step.choices.map((c) => c.text).toSet(), hasLength(findChoices));
      expect(step.choices, contains(bi));
    }
  });

  test('an item due from another page comes back with its mix-up too', () {
    final due = [placed(1, 1)]; // تُ
    for (final seed in [1, 2, 3, 4, 5, 6]) {
      final review = buildReview(
        level: four,
        section: s,
        missedHere: const [],
        due: due,
        mixedWith: {'syl/p2/${s.pages[1].items[1].id}': 'بُ'},
        count: reviewCount(four, extra: 1),
        random: Random(seed),
      );
      final step = review.firstWhere((f) => f.item.text == 'تُ');
      expect(step.choices.map((c) => c.text), contains('بُ'), reason: 'seed $seed');
    }
  });

  test('a mix-up that is not in the book, or is the item itself, is left out', () {
    final bi = four.items.firstWhere((i) => i.text == 'بِ');
    for (final other in ['زَ', 'بِ']) {
      final review = buildReview(
        level: four,
        section: s,
        missedHere: [bi],
        mixedWith: {four.keyFor(bi): other},
        count: reviewCount(four),
        random: Random(1),
      );
      expect(review.first.choices.map((c) => c.text).toSet(), hasLength(findChoices));
      expect(review.first.choices, contains(bi));
    }
  });

  test('every review question offers 3 different choices that include the answer', () {
    final review = buildReview(level: four, section: s, missedHere: const [], due: [placed(2, 0)], count: 6, random: Random(4));
    for (final f in review) {
      expect(f.choices, contains(f.item));
      expect(f.choices.map((c) => c.text).toSet(), hasLength(findChoices));
    }
  });
}
