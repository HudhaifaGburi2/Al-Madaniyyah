// One letter of a lesson, or a few when a level holds several: done with its stars,
// glowing when it is next, or waiting (design system: LetterTile).
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../md_theme.dart';
import '../tokens.dart';
import 'md_components.dart';

/// [open] is a level that a grown-up opened before its turn.
enum LevelState { done, current, open, locked }

class LetterTile extends StatelessWidget {
  const LetterTile({
    super.key,
    required this.glyphs,
    required this.state,
    required this.semanticsLabel,
    required this.onTap,
    this.stars = 0,
    this.family = false,
    this.spread = false,
  });

  final List<String> glyphs;
  final LevelState state;

  /// The glyphs share the tile's whole width, as a letter's shapes do in the book's table.
  final bool spread;

  /// 0 to 3, shown on done tiles only.
  final int stars;

  /// The family sat together over this letter.
  final bool family;
  final String semanticsLabel;

  /// Called for locked tiles too, so the screen can say "Finish the glowing one first".
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final brightness = Theme.of(context).brightness;
    final locked = state == LevelState.locked;
    Widget glyph(String g) => Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s2),
      child: QaidaText(g, size: QaidaSize.md, color: locked ? c.lockedInk : c.ink),
    );
    return Semantics(
      button: true,
      enabled: !locked,
      label: semanticsLabel,
      excludeSemantics: true,
      child: FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap()),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onTap()),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: double.infinity,
            height: MdSize.letterTile,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s1, vertical: MdSpace.s2),
            decoration: BoxDecoration(
              color: locked ? c.surfaceSunken : c.surfaceRaised,
              borderRadius: MdRadius.rLg,
              border: Border.all(
                color: switch (state) {
                  LevelState.current => c.gold,
                  LevelState.done => c.brand,
                  LevelState.open || LevelState.locked => c.line,
                },
                width: state == LevelState.current ? 3 : 1.5,
              ),
              boxShadow: switch (state) {
                LevelState.current => MdShadow.glow(brightness),
                LevelState.done || LevelState.open => MdShadow.card(brightness),
                LevelState.locked => null,
              },
            ),
            child: Column(
              children: [
                Expanded(
                  child: spread
                      ? Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            for (final g in glyphs)
                              Expanded(
                                child: FittedBox(fit: BoxFit.scaleDown, child: glyph(g)),
                              ),
                          ],
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            textDirection: TextDirection.rtl,
                            children: [for (final g in glyphs) glyph(g)],
                          ),
                        ),
                ),
                SizedBox(
                  height: 18,
                  child: FittedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: switch (state) {
                        LevelState.done => [
                          for (var i = 0; i < 3; i++)
                            Icon(i < stars ? MdIcons.star : MdIcons.starOutline, size: 18, color: i < stars ? c.gold : c.lineStrong),
                          if (family) Icon(MdIcons.people, size: 18, color: c.brand),
                        ],
                        LevelState.current || LevelState.open => [Icon(MdIcons.play, size: 18, color: c.brand)],
                        LevelState.locked => [Icon(MdIcons.lock, size: 16, color: c.lockedInk)],
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
