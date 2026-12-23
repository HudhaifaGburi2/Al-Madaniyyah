// Round icon buttons used across kid screens.
import 'package:material_ui/material_ui.dart';

import '../icons.dart';

import '../md_theme.dart';
import '../tokens.dart';

/// A solid round 64px button. Sky by default: sky means sound and listening.
class MdRoundButton extends StatelessWidget {
  const MdRoundButton({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;

  /// Spoken by screen readers; from ARB.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      // Focusable, and Enter or Space presses it, for a keyboard or a switch.
      child: FocusableActionDetector(
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => onTap()),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => onTap()),
        },
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: MdSize.tapKid,
            height: MdSize.tapKid,
            decoration: BoxDecoration(color: c.sky, shape: BoxShape.circle),
            child: Icon(icon, size: MdSize.iconMd, color: c.onSky),
          ),
        ),
      ),
    );
  }
}

/// The quiet close button at the start edge of a screen: a 48px ring inside a
/// 64px tap area, so it is easy to hit but does not invite tapping.
class MdCloseButton extends StatelessWidget {
  const MdCloseButton({super.key, required this.label, required this.onTap});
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
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: MdSize.tapKid,
          child: Center(
            child: Container(
              width: MdSize.tapParent,
              height: MdSize.tapParent,
              decoration: BoxDecoration(
                color: c.surfaceRaised,
                shape: BoxShape.circle,
                border: Border.all(color: c.lineStrong, width: 2),
              ),
              child: Icon(MdIcons.close, size: MdSize.iconSm, color: c.ink),
            ),
          ),
        ),
      ),
    );
  }
}
