// The daily streak with one shield a week (tracker P1-05). A missed day uses the
// week's shield; a lost streak simply starts again at 1. The week starts on the
// locale's first day.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/progress/days.dart';
import 'package:madaniyyah/progress/streak.dart';

void main() {
  // 2026-12-19 is a Saturday.
  const sat = '2026-12-19';
  const sunday = 0, monday = 1, saturday = 6;
  Set<String> days(List<int> offsets) => {for (final o in offsets) addDays(sat, o)};

  test('three days in a row, today included, is a streak of 3', () {
    final s = streakOf(days([-2, -1, 0]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 3);
    expect(s.practisedToday, isTrue);
  });

  test('today is not over: practising yesterday keeps the streak alive', () {
    final s = streakOf(days([-2, -1]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 2);
    expect(s.practisedToday, isFalse);
  });

  test('one missed day uses the shield and the streak goes on', () {
    // Mon 14, Tue 15, (Wed 16 missed), Thu 17, Fri 18, Sat 19.
    final s = streakOf(days([-5, -4, -2, -1, 0]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 5);
    expect(s.shieldReady, isFalse, reason: 'this week\'s shield is used');
    expect(s.week.where((d) => d.shielded).map((d) => d.day), [addDays(sat, -3)]);
  });

  test('a second missed day in the same week ends the streak', () {
    final s = streakOf(days([-5, -3, -1, 0]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 2);
  });

  test('two missed days in a row end the streak, and it starts again at 1', () {
    final s = streakOf(days([-6, -5, -4, 0]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 1);
    expect(s.best, 3);
  });

  test('yesterday missed but today not yet played: the shield holds the streak for now', () {
    final s = streakOf(days([-3, -2]), today: sat, firstDayOfWeek: monday);
    expect(s.count, 2);
  });

  test('with no practice at all there is no streak and the shield is ready', () {
    final s = streakOf(const {}, today: sat, firstDayOfWeek: monday);
    expect(s.count, 0);
    expect(s.shieldReady, isTrue);
    expect(s.best, 0);
  });

  test('the shield is one per week, and the week starts on the locale\'s first day', () {
    // Missed Sat 12 and Sun 13 is two missed days in a row: no shield helps.
    // Missed Sun 13 only, with Sat 12 and Mon 14 played:
    final practised = days([-7, -5, -4, -3, -2, -1, 0]);
    // Monday-first: Sun 13 is in the week of Mon 7, and this week's shield is still ready.
    final mon = streakOf(practised, today: sat, firstDayOfWeek: monday);
    expect(mon.count, 7);
    expect(mon.shieldReady, isTrue);
    // Sunday-first: Sun 13 starts this week, so this week's shield is used.
    final sun = streakOf(practised, today: sat, firstDayOfWeek: sunday);
    expect(sun.count, 7);
    expect(sun.shieldReady, isFalse);
  });

  test('the week strip shows this week from the locale\'s first day, marking played and shielded days', () {
    final practised = days([-5, -4, -2, -1, 0]);
    final mon = streakOf(practised, today: sat, firstDayOfWeek: monday).week;
    expect(mon.map((d) => d.day).first, addDays(sat, -5));
    expect(mon, hasLength(7));
    expect(mon.map((d) => d.practised), [true, true, false, true, true, true, false]);
    expect(mon.map((d) => d.shielded), [false, false, true, false, false, false, false]);
    expect(mon.where((d) => d.isToday).single.day, sat);
    expect(mon.last.isFuture, isTrue);

    final satFirst = streakOf(practised, today: sat, firstDayOfWeek: saturday).week;
    expect(satFirst.first.day, sat);
  });
}
