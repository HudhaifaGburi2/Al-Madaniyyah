// The daily streak with a weekly shield (tracker P1-05). Worked out again from
// the practice days each time, so nothing about it can get out of step.
//
// Rules: a day counts when the child finishes a level. Today is not over, so a
// streak that reached yesterday is still alive. One missed day between two
// played days (or between a played day and today) uses that week's shield, once
// a week. Any other gap ends the streak; the next played day starts it at 1,
// with no message about what was lost.
import 'package:flutter/foundation.dart';

import 'days.dart';

@immutable
class StreakDay {
  const StreakDay({required this.day, required this.practised, required this.shielded, required this.isToday, required this.isFuture});
  final String day;
  final bool practised, shielded, isToday, isFuture;
}

@immutable
class Streak {
  const Streak({
    required this.count,
    required this.best,
    required this.practisedToday,
    required this.shieldReady,
    required this.week,
    required this.shieldsUsed,
  });

  /// Played days in the current streak (shielded days hold it, they do not add to it).
  final int count;
  final int best;
  final bool practisedToday;

  /// This week's shield is still unused.
  final bool shieldReady;

  /// The 7 days of this week, from the locale's first day.
  final List<StreakDay> week;

  /// How many times a shield has saved the streak, ever.
  final int shieldsUsed;
}

Streak streakOf(Set<String> practised, {required String today, required int firstDayOfWeek}) {
  final shielded = <String>{};
  final usedWeeks = <String>{};
  var count = 0, best = 0;
  final sorted = practised.where((d) => d.compareTo(today) <= 0).toList()..sort();
  if (sorted.isNotEmpty) {
    for (var day = sorted.first; day.compareTo(today) <= 0; day = addDays(day, 1)) {
      if (practised.contains(day)) {
        count++;
        if (count > best) best = count;
        continue;
      }
      if (day == today) break; // not over yet
      final next = addDays(day, 1);
      final week = weekStart(day, firstDayOfWeek);
      final bridges = practised.contains(addDays(day, -1)) && (practised.contains(next) || next == today);
      if (count > 0 && bridges && !usedWeeks.contains(week)) {
        usedWeeks.add(week);
        shielded.add(day);
      } else {
        count = 0;
      }
    }
  }
  final start = weekStart(today, firstDayOfWeek);
  return Streak(
    count: count,
    best: best,
    practisedToday: practised.contains(today),
    shieldReady: !usedWeeks.contains(start),
    shieldsUsed: shielded.length,
    week: [
      for (var i = 0; i < 7; i++)
        StreakDay(
          day: addDays(start, i),
          practised: practised.contains(addDays(start, i)),
          shielded: shielded.contains(addDays(start, i)),
          isToday: addDays(start, i) == today,
          isFuture: addDays(start, i).compareTo(today) > 0,
        ),
    ],
  );
}
