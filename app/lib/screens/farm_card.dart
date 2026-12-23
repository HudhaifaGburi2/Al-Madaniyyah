// The way into a bab's farm: a strip of it, with the newest palms and how many stand.
import 'package:material_ui/material_ui.dart';

import '../content/model.dart';
import '../design/components/green_banner.dart';
import '../design/grove/breeze.dart';
import '../design/grove/palm.dart';
import '../design/icons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import 'play.dart';

class FarmCard extends StatelessWidget {
  const FarmCard({super.key, required this.bab, required this.play});
  final Bab bab;
  final Play play;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final (done, total) = play.palmsOf(bab);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: MdRadius.rLg, boxShadow: MdShadow.card(Theme.of(context).brightness)),
      child: Material(
        color: MdGrove.sky,
        borderRadius: MdRadius.rLg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => play.openFarm(context, bab),
          child: Column(
            children: [
              // On a phone held sideways the lessons need the room.
              if (MediaQuery.sizeOf(context).height >= 500)
                SizedBox(
                  height: 96,
                  child: Breeze(
                    child: Stack(
                      children: [
                        const Align(
                          alignment: Alignment.bottomCenter,
                          child: ColoredBox(
                            color: MdGrove.ground,
                            child: SizedBox(height: 26, width: double.infinity),
                          ),
                        ),
                        // Full only when the whole farm is: the strip fills as the farm does.
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < 6; i++)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                                child: (done == 0 ? -1 : (done - 1) * 6 ~/ total) >= i
                                    ? ExcludeSemantics(
                                        child: SwayingPalm(height: i.isEven ? 76 : 66, phase: i * .37 % 1, lean: i.isEven ? .3 : -.3),
                                      )
                                    : const SizedBox(
                                        width: 40,
                                        height: 10,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(color: MdGrove.wallEdge, borderRadius: MdRadius.rSm),
                                        ),
                                      ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              Container(
                color: md.colors.surfaceRaised,
                padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.farmTitle, style: md.text.heading),
                          const SizedBox(height: MdSpace.s2),
                          MdProgressBar(value: total == 0 ? 0 : done / total),
                          const SizedBox(height: MdSpace.s1),
                          Text(
                            done == 0 ? t.farmEmpty : t.farmCount(mdDigits(done, md.locale), mdDigits(total, md.locale)),
                            style: md.text.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: MdSpace.s2),
                    Icon(MdIcons.chevronForward, color: md.colors.inkMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The square button with a palm, beside "Next" on the hill.
class FarmButton extends StatelessWidget {
  const FarmButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: L10n.of(context).farmTitle,
    excludeSemantics: true,
    child: Material(
      color: MdGrove.nearHill,
      borderRadius: MdRadius.rMd,
      child: InkWell(
        borderRadius: MdRadius.rMd,
        onTap: onTap,
        child: const SizedBox(
          width: MdSize.tapKid,
          height: MdSize.tapKid,
          child: Center(child: SwayingPalm(height: 56)),
        ),
      ),
    ),
  );
}

/// Opens the child's healthy habits, beside the farm.
class HabitsButton extends StatelessWidget {
  const HabitsButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    return Semantics(
      button: true,
      label: L10n.of(context).habitsTitle,
      excludeSemantics: true,
      child: Material(
        color: c.goldSoft,
        borderRadius: MdRadius.rMd,
        child: InkWell(
          borderRadius: MdRadius.rMd,
          onTap: onTap,
          child: SizedBox.square(
            dimension: MdSize.tapKid,
            child: Icon(MdIcons.nutrition, size: MdSize.iconMd, color: c.goldInk),
          ),
        ),
      ),
    );
  }
}
