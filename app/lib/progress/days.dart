// Calendar days as 'YYYY-MM-DD' strings in the phone's local time. Day maths
// runs in UTC so a change to or from summer time never skips or repeats a day.

String dayKey(DateTime t) => _key(DateTime.utc(t.year, t.month, t.day));

DateTime dayDate(String day) {
  final p = day.split('-');
  return DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String addDays(String day, int n) => _key(dayDate(day).add(Duration(days: n)));

int daysBetween(String from, String to) => dayDate(to).difference(dayDate(from)).inDays;

/// The first day of the week that holds [day]. [firstDayOfWeek] counts from
/// Sunday = 0, as MaterialLocalizations.firstDayOfWeekIndex does.
String weekStart(String day, int firstDayOfWeek) {
  final weekday = dayDate(day).weekday % 7; // Sunday = 0
  return addDays(day, -((weekday - firstDayOfWeek) % 7));
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
