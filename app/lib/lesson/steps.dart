// The short steps inside one level: Listen and Find it for each item, Trace it for
// letters that have strokes, then a review round of Find it so a level always has
// at least 4 checked steps and one miss still earns 2 stars (tracker C-20).
// The review round is planned when the child reaches it (tracker P1-03): what was
// missed in this level first, then items due from earlier days, then this
// level's own items, mixed with letters already known when the level is small.
// When an item comes back, the item the child last picked instead of it is among
// its choices, so the two are told apart (tracker P1-22).
// Say it joins once the AI ear passes its gate (tracker G-09, C-12).
import 'dart:math';

import '../content/model.dart';
import '../content/strokes.dart';
import 'levels.dart';

const findChoices = 3;

/// An item with the page and section it comes from, so its Find it choices are
/// its own neighbours and its progress is saved under its own key.
typedef PlacedItem = ({Section section, BookPage page, Item item});

sealed class LessonStep {
  const LessonStep(this.item, {required this.key});
  final Item item;

  /// Where the item's progress is saved: `section/page/item`.
  final String key;

  /// Steps that check the child's answer count toward stars.
  bool get isChecked => false;
}

class ListenStep extends LessonStep {
  const ListenStep(super.item, {required super.key, this.sameLetter = false});

  /// Another shape of the letter just heard: a new look, the same name.
  final bool sameLetter;
}

class FindStep extends LessonStep {
  const FindStep(super.item, this.choices, {required super.key});

  /// The item and others to pick from, already shuffled.
  final List<Item> choices;

  @override
  bool get isChecked => true;
}

class TraceStep extends LessonStep {
  const TraceStep(super.item, this.strokes, {required super.key, this.round = 1, this.rounds = 1});
  final LetterStrokes strokes;

  /// This drawing of the letter, out of all its drawings in the level (TeachingMethod.draw).
  final int round, rounds;
}

String itemKey(String sectionId, String pageId, Item item) => '$sectionId/$pageId/${item.id}';

/// Listen and Find it for each item, then Trace it for the letters. The review
/// round comes after these, from [buildReview]. [mixedWith] is as in [buildReview]:
/// an item the child mixed up before is offered beside its mix-up.
List<LessonStep> buildSteps(
  LevelPlan level,
  Section section,
  Map<String, LetterStrokes> strokes,
  Random random, {
  Map<String, String> mixedWith = const {},
  Item? Function(String id)? itemById,
}) {
  String key(Item i) => level.keyFor(i);
  final page = _pageOf(section, level.pageId);
  final steps = <LessonStep>[];
  for (final (n, item) in level.distinct.indexed) {
    steps
      ..add(ListenStep(item, key: key(item), sameLetter: n > 0 && level.letter != null))
      ..add(
        FindStep(
          item,
          _choicesFor(item, [level.items, page.items, section.items], random, mixedWith: mixedWith[key(item)], itemById: itemById),
          key: key(item),
        ),
      );
  }
  for (final item in level.distinct) {
    final s = item.kind == ItemKind.letter ? strokes[item.text] : null;
    if (s == null) continue;
    final fitted = s.fitted();
    final rounds = level.isReview ? section.method.reviewDraw : section.method.draw;
    for (var r = 1; r <= rounds; r++) {
      steps.add(TraceStep(item, fitted, key: key(item), round: r, rounds: rounds));
    }
  }
  return steps;
}

/// With 4 checked steps one miss is 75%, which the stars rule counts as 2.
const minCheckedSteps = 4;

/// How many review questions a level ends with: enough for [minCheckedSteps]
/// checked steps, at least one per item, plus [extra] for items due from earlier days.
int reviewCount(LevelPlan level, {int extra = 0}) => max(minCheckedSteps - level.distinct.length, level.distinct.length) + extra;

/// The review round, planned when the child reaches it.
///
/// - [missedHere]: items missed in this level, in the order missed; each comes back once, first.
/// - [due]: items from elsewhere that smart review says are due today.
/// - [known]: items from elsewhere the child has met, mixed in when the level has
///   fewer than [minCheckedSteps] items so one letter is not asked again and again.
/// - [mixedWith]: by item key, the text the child last picked instead of that item.
List<FindStep> buildReview({
  required LevelPlan level,
  required Section section,
  required List<Item> missedHere,
  List<PlacedItem> due = const [],
  List<PlacedItem> known = const [],
  Map<String, String> mixedWith = const {},
  required int count,
  required Random random,
  Item? Function(String id)? itemById,
}) {
  final page = _pageOf(section, level.pageId);
  PlacedItem here(Item i) => (section: section, page: page, item: i);
  bool same(PlacedItem a, PlacedItem b) => a.section.id == b.section.id && a.page.id == b.page.id && a.item.id == b.item.id;
  final queue = <PlacedItem>[];

  for (final i in missedHere) {
    if (!queue.any((q) => same(q, here(i)))) queue.add(here(i));
  }
  for (final p in due) {
    if (!queue.any((q) => same(q, p))) queue.add(p);
  }

  final pool = [
    for (final i in level.distinct) here(i),
    ...known.where((k) => !level.items.any((i) => same(k, here(i)))).take(max(0, minCheckedSteps - level.distinct.length)),
  ];
  // Everything not yet asked in this round comes first, so each item comes back
  // once before any comes back twice.
  var round = [...pool.where((p) => !queue.any((q) => same(q, p)))]..shuffle(random);
  while (queue.length < count) {
    if (round.isEmpty) round = [...pool]..shuffle(random);
    queue.add(round.removeAt(0));
  }

  return [
    for (final p in queue.take(count))
      if (level.items.any((i) => same(p, here(i))) ? level.keyFor(p.item) : itemKey(p.section.id, p.page.id, p.item) case final key)
        FindStep(
          p.item,
          _choicesFor(
            p.item,
            [if (p.section.id == section.id && p.page.id == page.id) level.items, p.page.items, p.section.items],
            random,
            mixedWith: mixedWith[key],
            itemById: itemById,
          ),
          key: key,
        ),
  ];
}

/// A short practice of these items, each saved under its own key: the parent
/// area's Practise together, or the child's own Practise on the map (P1-23). It
/// gives no level stars (LevelScreen.practice).
LevelPlan practicePlan(List<(String, PlacedItem)> items) {
  final first = items.first.$2;
  return LevelPlan(
    id: 'practice',
    number: 0,
    sectionId: first.section.id,
    pageId: first.page.id,
    items: [for (final (_, f) in items) f.item],
    itemKeys: [for (final (key, _) in items) key],
  );
}

BookPage _pageOf(Section section, String pageId) => section.pages.firstWhere((p) => p.id == pageId);

/// The item plus others the child could confuse it with: the one they did mix it up with,
/// if it is in the pools, then those that look like it, then the nearest pool first: the
/// level, then the page, then the rest of the section. Never two with one name: the child
/// is asked for "ba", and every shape of ba would be right.
List<Item> _choicesFor(Item target, List<List<Item>> pools, Random random, {String? mixedWith, Item? Function(String id)? itemById}) {
  final picked = <Item>[target];
  bool fits(Item i) => picked.every((p) => p.text != i.text) && !i.sameName(target);
  final alike = [for (final id in target.alike) ?itemById?.call(id)];
  if (mixedWith != null) {
    final partner = [alike, ...pools].expand((p) => p).where((i) => i.text == mixedWith && fits(i)).firstOrNull;
    if (partner != null) picked.add(partner);
  }
  for (final pool in [alike, ...pools]) {
    for (final c in pool.where(fits).toList()..shuffle(random)) {
      if (picked.length == findChoices) break;
      if (fits(c)) picked.add(c);
    }
  }
  return picked..shuffle(random);
}
