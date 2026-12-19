// The short steps inside one level: Listen and Find it for each item, Trace it for
// letters that have strokes, then a review round of Find it so a level always has
// at least 4 checked steps and one miss still earns 2 stars (tracker C-20).
// Say it joins once the AI ear passes its gate (tracker G-09, C-12).
import 'dart:math';

import '../content/model.dart';
import '../content/strokes.dart';
import 'levels.dart';

const findChoices = 3;

sealed class LessonStep {
  const LessonStep(this.item);
  final Item item;

  /// Steps that check the child's answer count toward stars.
  bool get isChecked => false;
}

class ListenStep extends LessonStep {
  const ListenStep(super.item);
}

class FindStep extends LessonStep {
  const FindStep(super.item, this.choices);

  /// The item and others to pick from, already shuffled.
  final List<Item> choices;

  @override
  bool get isChecked => true;
}

class TraceStep extends LessonStep {
  const TraceStep(super.item, this.strokes);
  final LetterStrokes strokes;
}

List<LessonStep> buildSteps(LevelPlan level, Section section, Map<String, LetterStrokes> strokes, Random random) {
  final steps = <LessonStep>[];
  for (final item in level.items) {
    steps
      ..add(ListenStep(item))
      ..add(FindStep(item, _choicesFor(item, level, section, random)));
  }
  for (final item in level.items) {
    final s = item.kind == ItemKind.letter ? strokes[item.text] : null;
    if (s != null) steps.add(TraceStep(item, s));
  }
  // Review: every item once more in a new order, and round again until there are
  // at least [minCheckedSteps] checked steps in all.
  final n = level.items.length;
  final reviews = max(minCheckedSteps - n, n);
  var round = <Item>[];
  for (var r = 0; r < reviews; r++) {
    if (round.isEmpty) round = [...level.items]..shuffle(random);
    final item = round.removeAt(0);
    steps.add(FindStep(item, _choicesFor(item, level, section, random)));
  }
  return steps;
}

/// With 4 checked steps one miss is 75%, which the stars rule counts as 2.
const minCheckedSteps = 4;

/// The item plus others the child could confuse it with: first from this level,
/// then from the same page, then from the rest of the section.
List<Item> _choicesFor(Item target, LevelPlan level, Section section, Random random) {
  final page = section.pages.firstWhere((p) => p.id == level.pageId);
  final picked = <Item>[target];
  for (final pool in [level.items, page.items, section.items]) {
    final candidates = pool.where((i) => picked.every((p) => p.text != i.text)).toList()..shuffle(random);
    for (final c in candidates) {
      if (picked.length == findChoices) break;
      picked.add(c);
    }
  }
  return picked..shuffle(random);
}
