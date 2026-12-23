// The growing palm and the sticker book (tracker P1-06). Both are worked out from
// the child's progress each time, so a badge can never be lost or earned twice,
// and every badge is earned by practice, never bought or given for speed.
import 'dart:math';

import '../content/library.dart';
import '../content/model.dart';
import '../design/components/badge_sticker.dart' show BadgeFamily;
import '../design/components/companion_plant.dart';
import 'progress_store.dart';
import 'review.dart';
import 'streak.dart';

enum Sticker {
  // The Qaida: moving through the book.
  firstLevel(BadgeFamily.qaida),
  firstWorld(BadgeFamily.qaida),
  allLetters(BadgeFamily.qaida),
  threeStarsTen(BadgeFamily.qaida),
  wholeBook(BadgeFamily.qaida),
  // Reading: what the child can read.
  firstWord(BadgeFamily.reading),
  mastered10(BadgeFamily.reading),
  mastered50(BadgeFamily.reading),
  mixupFixed(BadgeFamily.reading),
  traced10(BadgeFamily.reading),
  // Habit: coming back.
  streak3(BadgeFamily.habit),
  streak7(BadgeFamily.habit),
  streak30(BadgeFamily.habit),
  shieldSaved(BadgeFamily.habit),
  days10(BadgeFamily.habit);

  const Sticker(this.family);
  final BadgeFamily family;
}

class RewardFacts {
  const RewardFacts({
    required this.levelsDone,
    required this.worldsDone,
    required this.totalWorlds,
    required this.allLettersDone,
    required this.wordLevelDone,
    required this.threeStarLevels,
    required this.mastered,
    required this.mixupsFixed,
    required this.traced,
    required this.streak,
    required this.daysPractised,
  });

  final int levelsDone, worldsDone, totalWorlds, threeStarLevels, mastered, mixupsFixed, traced, daysPractised;
  final bool allLettersDone, wordLevelDone;
  final Streak streak;

  int get palmStage => palmStageFor(worldsDone: worldsDone, totalWorlds: totalWorlds);
}

RewardFacts rewardFactsFor(ProgressStore store, ContentLibrary content, {required int firstDayOfWeek}) {
  final p = store.active;
  final worlds = [
    for (final s in content.sections)
      if (content.levelsFor(s.id).isNotEmpty) content.levelsFor(s.id),
  ];
  final allLevels = [for (final w in worlds) ...w];
  final letterLevels = allLevels.where((l) => l.items.every((i) => i.kind == ItemKind.letter)).toList();
  return RewardFacts(
    levelsDone: allLevels.where((l) => store.isDone(l.id)).length,
    worldsDone: worlds.where((w) => w.every((l) => store.isDone(l.id))).length,
    // Lessons and babs still to come count too, so the first lesson is not "the whole book".
    totalWorlds: max(worlds.length, content.babs.fold(0, (n, b) => n + max(1, b.lessons.length))),
    allLettersDone: letterLevels.isNotEmpty && letterLevels.every((l) => store.isDone(l.id)),
    wordLevelDone: allLevels.any((l) => store.isDone(l.id) && l.items.any((i) => i.kind == ItemKind.word)),
    threeStarLevels: p.levels.values.where((s) => s == 3).length,
    mastered: p.items.values.where(isMastered).length,
    mixupsFixed: p.items.values.where((r) => r.missed > 0 && isMastered(r)).length,
    traced: p.items.values.where((r) => r.traced).length,
    streak: streakOf(p.days, today: store.today, firstDayOfWeek: firstDayOfWeek),
    daysPractised: p.days.length,
  );
}

Set<Sticker> earnedStickers(RewardFacts f) => {
  for (final b in Sticker.values)
    if (switch (b) {
      Sticker.firstLevel => f.levelsDone >= 1,
      Sticker.firstWorld => f.worldsDone >= 1,
      Sticker.allLetters => f.allLettersDone,
      Sticker.threeStarsTen => f.threeStarLevels >= 10,
      Sticker.wholeBook => f.totalWorlds > 0 && f.worldsDone == f.totalWorlds,
      Sticker.firstWord => f.wordLevelDone,
      Sticker.mastered10 => f.mastered >= 10,
      Sticker.mastered50 => f.mastered >= 50,
      Sticker.mixupFixed => f.mixupsFixed >= 1,
      Sticker.traced10 => f.traced >= 10,
      Sticker.streak3 => f.streak.best >= 3,
      Sticker.streak7 => f.streak.best >= 7,
      Sticker.streak30 => f.streak.best >= 30,
      Sticker.shieldSaved => f.streak.shieldsUsed >= 1,
      Sticker.days10 => f.daysPractised >= 10,
    })
      b,
};

/// The palm's stage: a seed before the first world, full when the book is done,
/// and every finished world moves it on, spread evenly when the book has more
/// worlds than the palm has stages (tracker C-27).
int palmStageFor({required int worldsDone, required int totalWorlds}) {
  if (worldsDone <= 0 || totalWorlds <= 0) return 0;
  const top = CompanionPlant.maxStage;
  if (worldsDone >= totalWorlds) return top;
  return min(top - 1, (worldsDone * top + totalWorlds - 1) ~/ totalWorlds);
}
