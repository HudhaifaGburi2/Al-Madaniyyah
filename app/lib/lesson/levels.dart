// A section's pages become numbered levels: each page is split into levels of
// at most [maxItemsPerLevel] items, as even as possible, in book order.
// A level is known by its content (section, page and item ids), not by its
// place, so stars earned on some letters never pass to others after a content
// update (tracker C-21).
import 'package:flutter/foundation.dart';

import '../content/model.dart';

/// About 15 steps, near the plan's 5-minute levels (tracker C-19).
const maxItemsPerLevel = 4;

@immutable
class LevelPlan {
  const LevelPlan({
    required this.id,
    required this.number,
    required this.sectionId,
    required this.pageId,
    required this.items,
    this.itemKeys,
  });

  /// Where progress is kept: `section/page/item+item+…`.
  final String id;
  final String sectionId, pageId;

  /// 1-based number within the section, shown on the map node.
  final int number;
  final List<Item> items;

  /// Progress keys parallel to [items], for a level mixed from several pages
  /// (Practise together). Null means every item is on [pageId].
  final List<String>? itemKeys;

  /// The items to teach: a shape the book prints twice in a row is taught once.
  List<Item> get distinct {
    final seen = <String>{};
    return [
      for (final i in items)
        if (seen.add(i.text)) i,
    ];
  }

  /// The letter this level is about, when every item is a shape of one letter.
  Item? get letter => !isReview && items.every((i) => i.letter == items.first.letter) ? items.first : null;

  /// Letters brought back for practice, not a new one.
  bool get isReview => itemKeys != null;

  /// Where an item of this level saves its progress: `section/page/item`.
  String keyFor(Item item) {
    final keys = itemKeys;
    final i = items.indexOf(item);
    return keys != null && i >= 0 ? keys[i] : '$sectionId/$pageId/${item.id}';
  }
}

List<LevelPlan> buildLevels(Section section) {
  final most = section.itemsPerLevel ?? maxItemsPerLevel;
  final levels = <LevelPlan>[];
  for (final page in section.pages) {
    final n = page.items.length;
    if (n == 0) continue;
    final groups = page.levelSizes?.length ?? (n + most - 1) ~/ most;
    var start = 0;
    for (var g = 0; g < groups; g++) {
      final size = page.levelSizes?[g] ?? n ~/ groups + (g < n % groups ? 1 : 0);
      final items = page.items.sublist(start, start + size);
      levels.add(
        LevelPlan(
          id: '${section.id}/${page.id}/${items.map((i) => i.id).join('+')}',
          number: levels.length + 1,
          sectionId: section.id,
          pageId: page.id,
          items: items,
        ),
      );
      start += size;
    }
  }
  return levels;
}

/// Levels in the book page's own rows, when each is one item with a place on the page;
/// otherwise null.
List<List<LevelPlan>>? pageRows(List<LevelPlan> levels) {
  if (!levels.every((l) => l.items.length == 1 && l.items.single.box != null)) return null;
  final rows = <List<LevelPlan>>[];
  for (final l in levels) {
    final last = rows.lastOrNull?.last;
    last != null && last.pageId == l.pageId && last.items.single.box!.top == l.items.single.box!.top ? rows.last.add(l) : rows.add([l]);
  }
  return rows;
}

/// What is gone over again in one review: a row of the page's letters or, where each level
/// is one letter's row of shapes, up to [TeachingMethod.reviewEvery] of those rows from one page.
List<List<LevelPlan>> reviewGroups(Section section, List<LevelPlan> levels) {
  if (!section.method.family) return const [];
  final rows = pageRows(levels);
  if (rows != null) return rows;
  if (!levels.every((l) => l.letter != null)) return const [];
  final groups = <List<LevelPlan>>[];
  for (final page in section.pages) {
    final here = levels.where((l) => l.pageId == page.id).toList();
    final n = (here.length / section.method.reviewEvery).ceil();
    for (var g = 0, start = 0; g < n; g++) {
      final size = here.length ~/ n + (g < here.length % n ? 1 : 0);
      groups.add(here.sublist(start, start += size));
    }
  }
  return groups;
}
