// Days in a row, with the weekly streak shield (design system: StreakChip).
// Cool grey before today's practice, warm gold after. A lost streak is never shamed.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../locales.dart';
import '../md_theme.dart';
import '../tokens.dart';

class StreakChip extends StatelessWidget {
  const StreakChip({super.key, required this.days, required this.shieldAvailable, required this.practisedToday, this.onTap});

  final int days;
  final bool shieldAvailable, practisedToday;

  /// Opens this week's days (tracker P1-05).
  final VoidCallback? onTap;

  static const chipKey = Key('streak-chip');

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final ink = practisedToday ? c.goldInk : c.inkMuted;
    return Semantics(
      button: onTap != null,
      onTap: onTap,
      label: t.streakDays(days),
      value: shieldAvailable ? t.streakShieldReady : null,
      excludeSemantics: true,
      // Focusable, and Enter or Space opens it, for a keyboard or a switch.
      child: FocusableActionDetector(
        enabled: onTap != null,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap?.call()),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onTap?.call()),
        },
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            key: chipKey,
            constraints: const BoxConstraints(minHeight: MdSize.tapParent),
            padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s4, MdSpace.s2),
            decoration: BoxDecoration(
              color: practisedToday ? c.goldSoft : c.surfaceSunken,
              borderRadius: BorderRadius.circular(MdRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, size: 28, color: practisedToday ? c.gold : c.inkMuted),
                const SizedBox(width: MdSpace.s2),
                Text(
                  mdDigits(days, md.locale),
                  style: md.text.number.copyWith(fontSize: md.text.heading.fontSize, height: 1, color: ink),
                ),
                if (shieldAvailable)
                  Container(
                    margin: const EdgeInsetsDirectional.only(start: 6),
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    decoration: BoxDecoration(
                      border: BorderDirectional(start: BorderSide(color: c.gold, width: 2)),
                    ),
                    child: Icon(Icons.shield_rounded, size: 22, color: c.sky),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
