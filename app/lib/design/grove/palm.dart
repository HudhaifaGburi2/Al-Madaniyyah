// A date palm in light, flat strokes. Every palm in the app is drawn here: beside
// the path, on the hill, and around the pad a child draws on.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'breeze.dart';

@immutable
class PalmLook {
  const PalmLook({
    this.trunk = MdGrove.trunk,
    this.mark = MdGrove.trunkMark,
    this.leaf = MdGrove.frond,
    this.leafLight = MdGrove.frondLight,
    this.dates = true,
  });

  /// A palm far away: paler, no details.
  static const far = PalmLook(
    trunk: MdGrove.frondFar,
    mark: MdGrove.frondFar,
    leaf: MdGrove.frondFar,
    leafLight: MdGrove.frondFar,
    dates: false,
  );

  final Color trunk, mark, leaf, leafLight;
  final bool dates;
}

/// How far a palm leans at [time] (0 to 1, looping), from -1 to 1. Each palm has its
/// own [phase], so the grove moves like a grove and not like one tree.
double breezeSway(double time, double phase) =>
    .7 * math.sin(2 * math.pi * (2 * time + phase)) + .3 * math.sin(2 * math.pi * (5 * time + phase * 1.7));

/// One frond, 1 unit long, growing to the right from (0, 0) and bending down under
/// its own weight: a thin rib with leaflets on both sides.
final Path _frond = () {
  Offset rib(double t) => Offset(t * (1 - .1 * t), -.34 * t * (1 - t) * 2 + .34 * t * t);
  final p = Path()..moveTo(0, -.012);
  for (var i = 1; i <= 12; i++) {
    final o = rib(i / 12);
    p.lineTo(o.dx, o.dy - .012 * (1 - i / 12));
  }
  for (var i = 12; i >= 0; i--) {
    final o = rib(i / 12);
    p.lineTo(o.dx, o.dy + .012 * (1 - i / 12));
  }
  p.close();
  const n = 15;
  for (var i = 2; i <= n; i++) {
    final t = i / n;
    final o = rib(t), q = rib(math.max(0, t - .05));
    final dir = (o - q).direction;
    final len = .27 * math.sin(math.pi * (.2 + .72 * t)) + .04;
    for (final side in const [-1.0, 1.0]) {
      final a = dir + side * (1.02 - .5 * t);
      final tip = o + Offset(math.cos(a), math.sin(a) + .22) * len;
      p
        ..moveTo(q.dx, q.dy)
        ..quadraticBezierTo((q.dx + tip.dx) / 2 + .015, (q.dy + tip.dy) / 2 - .02 * side, tip.dx, tip.dy)
        ..lineTo(o.dx, o.dy)
        ..close();
    }
  }
  return p;
}();

/// Angles of the right-hand fronds, back to front; the left side mirrors them.
const _back = [-1.25, -.62, -.05];
const _front = [-.95, -.32, .3];

/// Draws a palm of [height] standing on [base]. [sway] is -1 to 1.
void paintPalm(Canvas canvas, Offset base, double height, {double sway = 0, double lean = 0, PalmLook look = const PalmLook()}) {
  final trunkH = height * .62;
  final crown = Offset(base.dx + height * (.07 * lean + .012 * sway), base.dy - trunkH);
  final foot = height * .042, neck = height * .026;
  final bend = Offset(base.dx + height * .02 * lean, base.dy - trunkH * .5);
  final trunk = Path()
    ..moveTo(base.dx - foot * 1.25, base.dy)
    ..quadraticBezierTo(bend.dx - neck * 1.2, bend.dy, crown.dx - neck, crown.dy)
    ..lineTo(crown.dx + neck, crown.dy)
    ..quadraticBezierTo(bend.dx + neck * 1.2, bend.dy, base.dx + foot * 1.25, base.dy)
    ..close();
  canvas.drawPath(trunk, Paint()..color = look.trunk);
  if (look.mark != look.trunk) {
    final mark = Paint()
      ..color = look.mark
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, height * .007);
    for (var i = 1; i < 9; i++) {
      final t = i / 9, u = 1 - t;
      final c = Offset(u * u * base.dx + 2 * u * t * bend.dx + t * t * crown.dx, u * u * base.dy + 2 * u * t * bend.dy + t * t * crown.dy);
      final w = foot * (1 - t) + neck * t * .8;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - w * .8, c.dy - w * .3)
          ..quadraticBezierTo(c.dx, c.dy + w * .5, c.dx + w * .8, c.dy - w * .3),
        mark,
      );
    }
  }

  void fronds(List<double> angles, Color color, double length) {
    final paint = Paint()..color = color;
    for (final (i, a) in angles.indexed) {
      for (final side in const [1.0, -1.0]) {
        final l = length * (1 - .06 * ((i + (side > 0 ? 0 : 1)) % 2));
        canvas
          ..save()
          ..translate(crown.dx, crown.dy)
          ..scale(side * l, l)
          // The wind lifts one side a little and presses the other.
          ..rotate(a + side * sway * (.03 + .012 * i))
          ..drawPath(_frond, paint)
          ..restore();
      }
    }
  }

  fronds(_back, look.leaf, height * .43);
  if (look.dates) {
    final stem = Paint()
      ..color = look.mark
      ..strokeWidth = height * .008
      ..strokeCap = StrokeCap.round;
    for (final side in const [-1.0, 1.0]) {
      final top = crown + Offset(side * height * .02, height * .01);
      final end = crown + Offset(side * height * .055 + sway * height * .006, height * .085);
      canvas.drawLine(top, end, stem);
      for (final (dx, dy) in const [(-.012, -.018), (.012, -.016), (-.018, .004), (.004, .002), (.02, .006), (-.006, .024), (.012, .024)]) {
        canvas.drawCircle(end + Offset(dx, dy) * height, height * .0125, Paint()..color = MdGrove.date);
      }
    }
  }
  fronds(_front, look.leafLight, height * .37);
}

/// A palm that sways with the [Breeze] above it. It is scenery: screen readers skip it.
class SwayingPalm extends StatelessWidget {
  const SwayingPalm({super.key, required this.height, this.phase = 0, this.lean = 0, this.look = const PalmLook(), this.liveliness = 1});
  final double height, phase, lean;
  final PalmLook look;

  /// 1 in the usual breeze; more when the grove cheers.
  final double liveliness;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: Size(height * .9, height), painter: _PalmPainter(Breeze.of(context), this)),
  );
}

class _PalmPainter extends CustomPainter {
  _PalmPainter(this.time, this.palm) : super(repaint: time);
  final Animation<double> time;
  final SwayingPalm palm;

  @override
  void paint(Canvas canvas, Size size) => paintPalm(
    canvas,
    Offset(size.width / 2, size.height),
    size.height,
    sway: breezeSway(time.value, palm.phase) * palm.liveliness,
    lean: palm.lean,
    look: palm.look,
  );

  @override
  bool shouldRepaint(_PalmPainter old) =>
      old.time != time ||
      old.palm.look != palm.look ||
      old.palm.phase != palm.phase ||
      old.palm.lean != palm.lean ||
      old.palm.liveliness != palm.liveliness;
}
