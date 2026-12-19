// The Listen step: one Qaida item shown huge on a raised card, with a sky play
// button to hear the reciter again (design system: LetterCard).
import 'package:material_ui/material_ui.dart';

import '../md_theme.dart';
import '../tokens.dart';
import 'md_components.dart';

class LetterCard extends StatelessWidget {
  const LetterCard({
    super.key,
    required this.glyph,
    required this.playLabel,
    required this.onPlay,
    this.semanticsLabel,
    this.forms = const [],
    this.size = QaidaSize.xl,
    this.playCount = 0,
  });

  final String glyph;

  /// The item's name in the UI language, for screen readers.
  final String? semanticsLabel;

  /// Start, middle and end forms, for the joined-letters world.
  final List<String> forms;

  /// [QaidaSize.xl] for one letter, [QaidaSize.lg] for syllables.
  final QaidaSize size;

  /// Spoken label of the play button, from ARB.
  final String playLabel;
  final VoidCallback onPlay;

  /// Bump this each time the recording plays: the glyph grows from 0.92 to 1.
  final int playCount;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 320),
      padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s5, MdSpace.s4, MdSpace.s5, MdSpace.s5),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: MdRadius.rXl,
        boxShadow: MdShadow.card(Theme.of(context).brightness),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(playCount),
            tween: Tween(begin: playCount == 0 ? 1 : .92, end: 1),
            duration: MdMotion.of(context, MdMotion.standard),
            curve: MdMotion.enter,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: QaidaText(glyph, size: size, semanticsLabel: semanticsLabel),
          ),
          if (forms.isNotEmpty)
            Directionality(
              textDirection: TextDirection.rtl,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final f in forms)
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s2),
                      child: QaidaText(f, size: QaidaSize.sm, color: c.inkMuted),
                    ),
                ],
              ),
            ),
          const SizedBox(height: MdSpace.s2),
          PlayButton(label: playLabel, onTap: onPlay),
        ],
      ),
    );
  }
}

/// The round sky button that plays the reciter again. Sky means sound and listening.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: MdSize.tapKid,
          height: MdSize.tapKid,
          decoration: BoxDecoration(color: c.sky, shape: BoxShape.circle),
          child: Icon(Icons.volume_up_rounded, size: MdSize.iconMd, color: c.onSky),
        ),
      ),
    );
  }
}
