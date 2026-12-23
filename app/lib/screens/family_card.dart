// The way into a family session: from the hill, besides the fourth step of each letter.
import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../lesson/levels.dart';
import 'play.dart';

class FamilyCard extends StatelessWidget {
  const FamilyCard({super.key, required this.play, required this.level, required this.onTap});
  final Play play;

  /// The letter the family reads.
  final LevelPlan level;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    final letter = level.letter!.nameFor(Localizations.localeOf(context));
    return Material(
      color: c.brandSoft,
      shape: RoundedRectangleBorder(
        borderRadius: MdRadius.rLg,
        side: BorderSide(color: c.brand, width: 2),
      ),
      child: InkWell(
        borderRadius: MdRadius.rLg,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s4, vertical: MdSpace.s2),
          child: Row(
            children: [
              CircleAvatar(
                radius: MdSpace.s5,
                backgroundColor: c.brand,
                child: Icon(MdIcons.people, color: c.onBrand),
              ),
              const SizedBox(width: MdSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.familySession, style: md.text.heading.copyWith(color: c.brand)),
                    Text(t.familyInvite(letter), style: md.text.caption.copyWith(color: c.ink)),
                  ],
                ),
              ),
              Icon(MdIcons.chevronForward, color: c.brand),
            ],
          ),
        ),
      ),
    );
  }
}
