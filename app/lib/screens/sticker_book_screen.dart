// The palm and the sticker book (tracker P1-06). Every sticker is earned by
// practice; ones not yet earned show as a dashed outline, never as a lock to buy.
import 'package:material_ui/material_ui.dart';

import '../design/components/badge_sticker.dart';
import '../design/components/companion_plant.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/rewards.dart';

String stickerTitle(L10n t, Sticker b) => switch (b) {
      Sticker.firstLevel => t.badgeFirstLevel,
      Sticker.firstWorld => t.badgeFirstWorld,
      Sticker.allLetters => t.badgeAllLetters,
      Sticker.threeStarsTen => t.badgeThreeStarsTen,
      Sticker.wholeBook => t.badgeWholeBook,
      Sticker.firstWord => t.badgeFirstWord,
      Sticker.mastered10 => t.badgeMastered10,
      Sticker.mastered50 => t.badgeMastered50,
      Sticker.mixupFixed => t.badgeMixupFixed,
      Sticker.traced10 => t.badgeTraced10,
      Sticker.streak3 => t.badgeStreak3,
      Sticker.streak7 => t.badgeStreak7,
      Sticker.streak30 => t.badgeStreak30,
      Sticker.shieldSaved => t.badgeShieldSaved,
      Sticker.days10 => t.badgeDays10,
    };

IconData stickerIcon(Sticker b) => switch (b) {
      Sticker.firstLevel => Icons.flag_rounded,
      Sticker.firstWorld => Icons.map_rounded,
      Sticker.allLetters => Icons.abc_rounded,
      Sticker.threeStarsTen => Icons.star_rounded,
      Sticker.wholeBook => Icons.menu_book_rounded,
      Sticker.firstWord => Icons.auto_stories_rounded,
      Sticker.mastered10 => Icons.hearing_rounded,
      Sticker.mastered50 => Icons.graphic_eq_rounded,
      Sticker.mixupFixed => Icons.compare_arrows_rounded,
      Sticker.traced10 => Icons.gesture_rounded,
      Sticker.streak3 => Icons.local_fire_department_rounded,
      Sticker.streak7 => Icons.calendar_view_week_rounded,
      Sticker.streak30 => Icons.calendar_month_rounded,
      Sticker.shieldSaved => Icons.shield_rounded,
      Sticker.days10 => Icons.event_available_rounded,
    };

class StickerBookScreen extends StatelessWidget {
  const StickerBookScreen({super.key, required this.facts});
  final RewardFacts facts;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final earned = earnedStickers(facts);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s5, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
                    const SizedBox(width: MdSpace.s2),
                    Expanded(child: Text(t.stickerBook, style: md.text.title)),
                    Text(
                      t.stickerCount(mdDigits(earned.length, md.locale), mdDigits(Sticker.values.length, md.locale)),
                      style: md.text.label,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: MdSpace.s4),
                child: Center(child: CompanionPlant(stage: facts.palmStage, semanticsLabel: t.companionLabel, onTap: () {})),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s4, 0, MdSpace.s4, MdSpace.s7),
              sliver: SliverGrid.extent(
                maxCrossAxisExtent: 150,
                mainAxisSpacing: MdSpace.s4,
                crossAxisSpacing: MdSpace.s3,
                childAspectRatio: .72,
                children: [
                  for (final b in Sticker.values)
                    BadgeSticker(title: stickerTitle(t, b), family: b.family, earned: earned.contains(b), icon: stickerIcon(b)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
