// Smart review, on the phone (tracker P1-03). Each item sits in a box: right on
// the first try moves it up one box (once a day), a miss sends it back to the
// start and brings it back tomorrow. Higher boxes come back later; the last box
// is mastered and fades out of review.
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'days.dart';

/// Days until an item comes back, by box.
const reviewGaps = [1, 1, 3, 7, 16];

/// The box at which an item counts as mastered.
const masteredBox = 4;

@immutable
class ItemRecord {
  const ItemRecord({
    required this.box,
    required this.right,
    required this.missed,
    this.lastSeen,
    this.lastMiss,
    this.due,
    this.lastUp,
    this.mixedWith,
    this.traced = false,
  });

  final int box, right, missed;
  final String? lastSeen, lastMiss, due;

  /// The day the item last moved up a box.
  final String? lastUp;

  /// The item the child last picked instead of this one (its Arabic text).
  final String? mixedWith;

  /// The child has traced this letter at least once.
  final bool traced;

  ItemRecord copyWith({bool? traced}) => ItemRecord(
    box: box,
    right: right,
    missed: missed,
    lastSeen: lastSeen,
    lastMiss: lastMiss,
    due: due,
    lastUp: lastUp,
    mixedWith: mixedWith,
    traced: traced ?? this.traced,
  );

  Map<String, Object?> toJson() => {
    'box': box,
    'right': right,
    'missed': missed,
    if (lastSeen != null) 'seen': lastSeen,
    if (lastMiss != null) 'miss': lastMiss,
    if (due != null) 'due': due,
    if (lastUp != null) 'up': lastUp,
    if (mixedWith != null) 'mixedWith': mixedWith,
    if (traced) 'traced': true,
  };

  factory ItemRecord.fromJson(Map<String, dynamic> j) => ItemRecord(
    box: (j['box'] as num).toInt().clamp(0, masteredBox),
    right: (j['right'] as num? ?? 0).toInt(),
    missed: (j['missed'] as num? ?? 0).toInt(),
    lastSeen: j['seen'] as String?,
    lastMiss: j['miss'] as String?,
    due: j['due'] as String?,
    lastUp: j['up'] as String?,
    mixedWith: j['mixedWith'] as String?,
    traced: j['traced'] == true,
  );

  @override
  bool operator ==(Object other) =>
      other is ItemRecord &&
      other.box == box &&
      other.right == right &&
      other.missed == missed &&
      other.lastSeen == lastSeen &&
      other.lastMiss == lastMiss &&
      other.due == due &&
      other.lastUp == lastUp &&
      other.mixedWith == mixedWith &&
      other.traced == traced;

  @override
  int get hashCode => Object.hash(box, right, missed, lastSeen, lastMiss, due, lastUp, mixedWith, traced);
}

/// The record after one checked answer.
ItemRecord answer(ItemRecord? r, {required bool firstTry, required String today, String? mixedWith}) {
  r ??= const ItemRecord(box: 0, right: 0, missed: 0);
  if (!firstTry) {
    return ItemRecord(
      box: 0,
      right: r.right,
      missed: r.missed + 1,
      lastSeen: today,
      lastMiss: today,
      due: addDays(today, 1),
      lastUp: r.lastUp,
      mixedWith: mixedWith ?? r.mixedWith,
      traced: r.traced,
    );
  }
  // Moves up once a day: answering the same item three times in one level is not three days of practice.
  final movedToday = r.lastUp == today;
  final box = movedToday ? r.box : min(r.box + 1, masteredBox);
  return ItemRecord(
    box: box,
    right: r.right + 1,
    missed: r.missed,
    lastSeen: today,
    lastMiss: r.lastMiss,
    due: box >= masteredBox ? null : addDays(today, reviewGaps[box]),
    lastUp: movedToday ? r.lastUp : today,
    mixedWith: r.mixedWith,
    traced: r.traced,
  );
}

bool isMastered(ItemRecord r) => r.box >= masteredBox;

/// Items to bring back today: the most missed first, then the longest waiting.
List<String> dueItems(Map<String, ItemRecord> items, String today, {int? limit}) {
  final due =
      [
        for (final MapEntry(:key, :value) in items.entries)
          if (!isMastered(value) && value.due != null && value.due!.compareTo(today) <= 0) key,
      ]..sort((a, b) {
        final ra = items[a]!, rb = items[b]!;
        final byMissed = rb.missed.compareTo(ra.missed);
        return byMissed != 0 ? byMissed : ra.due!.compareTo(rb.due!);
      });
  return limit == null ? due : due.take(limit).toList();
}

/// The sounds the child keeps missing, for the parent: most misses first, the
/// most recent first on a tie. Mastered items are left out, and so are keys
/// [keep] refuses (items the book no longer has), before the top [count] are taken.
List<String> topMissed(Map<String, ItemRecord> items, {int count = 3, bool Function(String key)? keep}) {
  final missed =
      [
        for (final MapEntry(:key, :value) in items.entries)
          if (value.missed > 0 && !isMastered(value) && (keep == null || keep(key))) key,
      ]..sort((a, b) {
        final ra = items[a]!, rb = items[b]!;
        final byMissed = rb.missed.compareTo(ra.missed);
        return byMissed != 0 ? byMissed : (rb.lastMiss ?? '').compareTo(ra.lastMiss ?? '');
      });
  return missed.take(count).toList();
}

enum ItemStatus { fresh, practise, mastered }

ItemStatus statusOf(ItemRecord? r) => r == null
    ? ItemStatus.fresh
    : isMastered(r)
    ? ItemStatus.mastered
    : ItemStatus.practise;
