// The palm grove a child sits in while drawing: hills far off, palms all around that
// sway in the breeze, and dates that fall softly when a drawing is done.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'palm.dart';

class GroveBackdrop extends StatelessWidget {
  const GroveBackdrop({super.key, this.cheering = false, this.cheer = const AlwaysStoppedAnimation(0)});

  /// The palms move more while the child is praised.
  final bool cheering;

  /// 0 to 1 once per drawing: the dates fall.
  final Animation<double> cheer;

  /// Middle of the trunk's foot across the screen, its height on the screen and the
  /// palm's height (all shares of the screen), far to near.
  static const _palms = [
    (x: .2, foot: .42, h: .2, far: true),
    (x: .5, foot: .41, h: .17, far: true),
    (x: .82, foot: .42, h: .21, far: true),
    (x: .0, foot: .55, h: .38, far: false),
    (x: 1.0, foot: .57, h: .4, far: false),
    (x: .06, foot: .97, h: .34, far: false),
    (x: .95, foot: .99, h: .36, far: false),
  ];

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          return ClipRect(
            child: Stack(
              children: [
                const Positioned.fill(child: CustomPaint(painter: _GroundPainter())),
                for (final (i, p) in _palms.indexed)
                  Positioned(
                    left: p.x * w - h * p.h * .45,
                    top: (p.foot - p.h) * h,
                    child: SwayingPalm(
                      height: h * p.h,
                      phase: i * .37 % 1,
                      lean: p.x < .5 ? .5 : -.5,
                      look: p.far ? PalmLook.far : const PalmLook(),
                      liveliness: cheering ? 2.6 : 1.4,
                    ),
                  ),
                Positioned.fill(child: CustomPaint(painter: _FallingDates(cheer))),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    canvas
      ..drawRect(Offset.zero & size, p..color = MdGrove.sky)
      ..drawOval(Rect.fromLTRB(-w * .3, h * .33, w * .7, h * .6), p..color = MdGrove.farHill)
      ..drawOval(Rect.fromLTRB(w * .3, h * .35, w * 1.4, h * .6), p..color = MdGrove.nearHill)
      ..drawRect(Rect.fromLTRB(0, h * .42, w, h), p..color = MdGrove.ground)
      ..drawPath(
        Path()
          ..moveTo(w * .47, h * .42)
          ..quadraticBezierTo(w * .5, h * .7, w * .2, h)
          ..lineTo(w * .8, h)
          ..quadraticBezierTo(w * .6, h * .7, w * .53, h * .42)
          ..close(),
        p..color = MdGrove.path,
      );
  }

  @override
  bool shouldRepaint(_GroundPainter old) => false;
}

class _FallingDates extends CustomPainter {
  _FallingDates(this.fall) : super(repaint: fall);
  final Animation<double> fall;

  @override
  void paint(Canvas canvas, Size size) {
    final t = fall.value;
    if (t <= 0 || t >= 1) return;
    for (var i = 0; i < 18; i++) {
      final start = (i * .618) % 1 * .35;
      final f = ((t - start) / .65).clamp(0.0, 1.0);
      if (f == 0) continue;
      final x = size.width * ((i * .7548 + .04) % 1) + math.sin(f * 5 + i) * 10;
      final y = size.height * (-.03 + 1.06 * f * f);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: 11, height: 15),
        Paint()..color = (i.isEven ? MdGrove.date : MdGrove.trunk).withValues(alpha: 1 - f * f * f),
      );
    }
  }

  @override
  bool shouldRepaint(_FallingDates old) => old.fall != fall;
}
