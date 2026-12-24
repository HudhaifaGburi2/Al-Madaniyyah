// This week's practice days, opened by tapping the StreakChip (tracker P1-05).
// The week starts on the locale's first day. Played days are gold, a day kept by
// the shield shows the shield; nothing marks a missed day as a failure.
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';

import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/days.dart';
import '../progress/streak.dart';

Future<void> showWeekSheet(BuildContext context, Streak streak) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: MdTheme.of(context).colors.surfaceRaised,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
  builder: (_) => WeekStrip(streak: streak),
);

class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.streak});
  final Streak streak;

  static Key dayKey(String day) => Key('week-$day');

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    final narrow = MaterialLocalizations.of(context).narrowWeekdays; // from Sunday
    final tag = Localizations.localeOf(context).toLanguageTag();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(MdSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.weekTitle, style: md.text.heading, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s2),
            Text(mdDigits(t.streakTitle(streak.count), md.locale), style: md.text.body, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final d in streak.week)
                  Builder(
                    builder: (context) {
                      final date = dayDate(d.day);
                      final name = DateFormat.EEEE(tag).format(date);
                      final label = d.practised
                          ? t.streakDayPlayed(name)
                          : d.shielded
                          ? t.streakDayShielded(name)
                          : d.isToday
                          ? t.streakDayToday(name)
                          : t.streakDayNotPlayed(name);
                      return Semantics(
                        key: dayKey(d.day),
                        label: label,
                        excludeSemantics: true,
                        child: Column(
                          children: [
                            Text(narrow[date.weekday % 7], style: md.text.caption),
                            const SizedBox(height: MdSpace.s1),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: d.practised
                                    ? c.goldSoft
                                    : d.shielded
                                    ? c.skySoft
                                    : c.surfaceSunken,
                                border: d.isToday ? Border.all(color: c.brandStrong, width: 3) : null,
                              ),
                              child: d.practised
                                  ? Icon(MdIcons.flame, color: c.gold, size: 24)
                                  : d.shielded
                                  ? Icon(MdIcons.shield, color: c.sky, size: 22)
                                  : null,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: MdSpace.s4),
            Text(streak.shieldReady ? t.streakShieldReady : t.streakShieldUsed, style: md.text.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
