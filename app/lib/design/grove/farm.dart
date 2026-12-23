// The child's farm: every letter finished is a palm planted, with the letter on a small
// board at its foot. A letter not finished yet is a hole dug and waiting, never a lock.
import 'package:material_ui/material_ui.dart';

import '../components/md_components.dart';
import '../icons.dart';
import '../md_theme.dart';
import '../tokens.dart';
import 'breeze.dart';
import 'palm.dart';

/// One place in the farm, [width] wide.
class FarmSpot extends StatelessWidget {
  const FarmSpot({
    super.key,
    required this.width,
    required this.glyph,
    this.family = false,
    required this.planted,
    required this.semanticsLabel,
    this.phase = 0,
    this.sways = false,
    this.growing = false,
  });
  final double width;

  /// The letter as the lesson shows it.
  final String glyph;

  /// The family sat together over this letter: a small mark beside the board.
  final bool family;
  final bool planted;
  final String semanticsLabel;
  final double phase;

  /// Only some palms of a farm move: a phone would draw 28 swaying ones slowly.
  final bool sways;

  /// Comes up out of the ground as it appears.
  final bool growing;

  double get _tree => width * 1.05;
  static double heightFor(double width) => width * 1.6;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final palm = sways
        ? SwayingPalm(height: _tree, phase: phase, lean: phase - .5)
        : CustomPaint(size: Size(_tree * .9, _tree), painter: _StillPalm(phase));
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: heightFor(width),
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: _tree - width * .09,
              child: CustomPaint(
                size: Size(width * .74, width * .2),
                painter: _Earth(dug: !planted),
              ),
            ),
            if (planted)
              Positioned(
                top: 0,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: growing && !MdMotion.reduced(context) ? 0 : 1, end: 1),
                  duration: MdMotion.of(context, MdMotion.celebrate * 2),
                  curve: Curves.easeOutBack,
                  builder: (context, s, child) => Transform.scale(scale: s, alignment: Alignment.bottomCenter, child: child),
                  child: palm,
                ),
              ),
            Positioned(
              bottom: 0,
              child: Container(
                width: width * .56,
                height: width * .42,
                decoration: BoxDecoration(
                  color: planted ? md.colors.surfaceRaised : md.colors.surfaceRaised.withValues(alpha: .45),
                  borderRadius: MdRadius.rSm,
                  border: Border.all(color: planted ? MdGrove.wood : MdGrove.woodLight.withValues(alpha: .5), width: 2),
                ),
                // The Mushaf font leaves much room above and below a letter.
                child: FittedBox(
                  fit: BoxFit.none,
                  child: Transform.scale(
                    scale: width / 130,
                    child: QaidaText(glyph, size: QaidaSize.sm, color: planted ? null : md.colors.inkMuted),
                  ),
                ),
              ),
            ),
            if (family)
              PositionedDirectional(
                bottom: width * .28,
                end: width * .08,
                child: Container(
                  padding: EdgeInsets.all(width * .04),
                  decoration: BoxDecoration(color: md.colors.brand, shape: BoxShape.circle),
                  child: Icon(MdIcons.people, size: width * .16, color: md.colors.onBrand),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StillPalm extends CustomPainter {
  const _StillPalm(this.phase);
  final double phase;

  @override
  void paint(Canvas canvas, Size size) =>
      paintPalm(canvas, Offset(size.width / 2, size.height), size.height, sway: breezeSway(0, phase), lean: phase - .5);

  @override
  bool shouldRepaint(_StillPalm old) => old.phase != phase;
}

/// Turned earth around a palm, or a hole dug for one.
class _Earth extends CustomPainter {
  const _Earth({required this.dug});
  final bool dug;

  @override
  void paint(Canvas canvas, Size size) {
    final o = Offset.zero & size;
    canvas
      ..drawOval(o, Paint()..color = MdGrove.wallEdge)
      ..drawOval(o.deflate(size.height * .2), Paint()..color = dug ? MdGrove.woodDark.withValues(alpha: .55) : MdGrove.woodLight);
  }

  @override
  bool shouldRepaint(_Earth old) => old.dug != dug;
}

/// The field a farm stands in: sky and far hills over a low mud wall, then the ground.
class FarmField extends StatelessWidget {
  const FarmField({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Breeze(
    child: CustomPaint(painter: const _FieldPainter(), child: child),
  );
}

class _FieldPainter extends CustomPainter {
  const _FieldPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const top = 88.0;
    final p = Paint();
    canvas
      ..drawRect(Offset.zero & size, p..color = MdGrove.sky)
      ..drawOval(Rect.fromLTRB(-w * .2, 18, w * .6, top + 60), p..color = MdGrove.farHill)
      ..drawOval(Rect.fromLTRB(w * .35, 28, w * 1.3, top + 60), p..color = MdGrove.nearHill)
      ..drawRect(Rect.fromLTRB(0, top - 26, w, top), p..color = MdGrove.wall)
      ..drawRect(Rect.fromLTRB(0, top - 28, w, top - 23), p..color = MdGrove.wallEdge)
      ..drawRect(Rect.fromLTRB(0, top, w, size.height), p..color = MdGrove.ground);
  }

  @override
  bool shouldRepaint(_FieldPainter old) => false;
}
