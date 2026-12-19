// A section's pages become numbered levels: each page is split into levels of
// at most [maxItemsPerLevel] items, as even as possible, in book order.
import 'package:flutter/foundation.dart';

import '../content/model.dart';

const maxItemsPerLevel = 3;

@immutable
class LevelPlan {
  const LevelPlan({required this.id, required this.number, required this.sectionId, required this.pageId, required this.items});
  final String id, sectionId, pageId;

  /// 1-based number within the section, shown on the map node.
  final int number;
  final List<Item> items;
}

List<LevelPlan> buildLevels(Section section) {
  final levels = <LevelPlan>[];
  for (final page in section.pages) {
    final n = page.items.length;
    if (n == 0) continue;
    final groups = (n + maxItemsPerLevel - 1) ~/ maxItemsPerLevel;
    var start = 0;
    for (var g = 0; g < groups; g++) {
      final size = n ~/ groups + (g < n % groups ? 1 : 0);
      final number = levels.length + 1;
      levels.add(LevelPlan(
        id: '${section.id}-$number',
        number: number,
        sectionId: section.id,
        pageId: page.id,
        items: page.items.sublist(start, start + size),
      ));
      start += size;
    }
  }
  return levels;
}
