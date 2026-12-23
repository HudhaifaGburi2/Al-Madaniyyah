// A round sticker in the child's sticker book (design system: BadgeSticker).
// Not-yet stickers are dashed outlines with a lock, so the child sees what is next.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../icons.dart';

import '../../l10n/app_localizations.dart';
import '../md_theme.dart';
import '../tokens.dart';
import 'md_components.dart';

/// gold for Qaida milestones, brand for reading milestones, sky for habit milestones.
enum BadgeFamily { qaida, reading, habit }

class BadgeSticker extends StatelessWidget {
  const BadgeSticker({super.key, required this.title, required this.family, required this.earned, this.glyph, this.icon});

  /// From ARB, e.g. "First word".
  final String title;
  final BadgeFamily family;
  final bool earned;

  /// Qaida text in the centre, or else a simple line [icon]. Never a face or character.
  final String? glyph;
  final IconData? icon;

  static const double size = 112, inner = 88;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final t = L10n.of(context);
    final (outer, soft, ink) = switch (family) {
      BadgeFamily.qaida => (c.gold, c.goldSoft, c.goldInk),
      BadgeFamily.reading => (c.brand, c.brandSoft, c.brandStrong),
      BadgeFamily.habit => (c.sky, c.skySoft, c.skyStrong),
    };
    final Widget centre = !earned
        ? Icon(MdIcons.lock, size: 44, color: c.lockedInk)
        : glyph != null
        ? FittedBox(
            fit: BoxFit.scaleDown,
            child: QaidaText(glyph!, size: QaidaSize.sm, color: ink),
          )
        : Icon(icon ?? MdIcons.star, size: 44, color: ink);

    return Semantics(
      label: earned ? title : t.badgeNotYet(title),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: earned ? null : _DashedRing(c.lineStrong),
          child: Container(
            decoration: BoxDecoration(color: earned ? outer : c.surfaceSunken, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Container(
              width: inner,
              height: inner,
              padding: const EdgeInsetsDirectional.all(MdSpace.s2),
              decoration: BoxDecoration(color: earned ? soft : c.surfaceSunken, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: centre,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRing extends CustomPainter {
  _DashedRing(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - 1.5);
    const dashes = 24;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * 2 * math.pi / dashes, math.pi / dashes, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.color != color;
}
