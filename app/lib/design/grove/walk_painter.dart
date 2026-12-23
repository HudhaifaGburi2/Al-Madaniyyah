// The walk to the gate, seen through the child's own eyes: a path between rows of
// palms, with the gate at its end coming closer step by step.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'gate.dart';
import 'palm.dart';

class WalkPainter extends CustomPainter {
  WalkPainter({required this.walk, required this.gate, required this.breeze}) : super(repaint: Listenable.merge([walk, gate, breeze]));

  /// 0 at the start of the path, 1 in front of the gate.
  final Animation<double> walk;

  /// 0 shut, 1 open and walked through.
  final Animation<double> gate;
  final Animation<double> breeze;

  // The world, in palm-heights: the gate stands at [_gateZ], the eye walks to [_stopZ].
  static const _gateZ = 9.0, _stopZ = 7.55, _rows = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final through = Curves.easeIn.transform(((gate.value - .45) / .55).clamp(0, 1));
    final eye = _stopZ * Curves.easeInOutSine.transform(walk.value) + through * (_gateZ - _stopZ - .2);
    // Each step lifts the view a little; standing still, it rests.
    final moving = math.sin(math.pi * walk.value);
    final bob = moving * math.sin(walk.value * 2 * math.pi * 7) * h * .006;
    final horizon = h * .5 + bob;
    final unit = math.min(w * 1.15, h * .62); // the size of 1 palm-height at distance 1
    double scaleAt(double z) => unit / (z - eye);
    Offset at(double x, double z) {
      final s = scaleAt(z);
      return Offset(w / 2 + x * s, horizon + .42 * s);
    }

    final p = Paint();
    canvas.drawRect(Offset.zero & size, p..color = MdGrove.sky);
    // Far hills, one of them the hill of gates.
    final near = eye / _gateZ;
    canvas
      ..drawPath(_hump(w * .2, horizon, w * (.62 + .1 * near), h * (.1 + .02 * near)), p..color = MdGrove.farHill)
      ..drawPath(_hump(w * .72, horizon, w * (.8 + .1 * near), h * (.15 + .03 * near)), p..color = MdGrove.nearHill)
      ..drawRect(Rect.fromLTRB(0, horizon, w, h), p..color = MdGrove.ground);

    // The path, straight to the gate.
    final farZ = _gateZ;
    const nearD = .16;
    final a = at(-.2, farZ), b = at(.2, farZ), c = at(.2, eye + nearD), d = at(-.2, eye + nearD);
    canvas.drawPath(Path()..addPolygon([a, b, c, d], true), p..color = MdGrove.path);
    // Small stones along its edges, which show the walking.
    for (var z = .3; z < farZ; z += .3) {
      if (z - eye < nearD) continue;
      for (final side in const [-1.0, 1.0]) {
        final s = scaleAt(z);
        canvas.drawOval(
          Rect.fromCenter(center: at(side * (.23 + .02 * math.sin(z * 9)), z), width: .055 * s, height: .022 * s),
          p..color = MdGrove.wallEdge,
        );
      }
    }

    final gateScale = scaleAt(_gateZ), gateFoot = at(0, _gateZ);
    final gateBox = Rect.fromLTWH(gateFoot.dx - .42 * gateScale, gateFoot.dy - 1.02 * gateScale, .84 * gateScale, 1.02 * gateScale);

    // Far to near, so nearer things cover farther ones.
    final things = <(double, void Function())>[
      for (var r = 0; r < _rows; r++)
        for (final side in const [-1.0, 1.0])
          if (.9 + r * .92 + (side > 0 ? .3 : 0) case final z)
            (
              z,
              () {
                final o = at(side * (.52 + .1 * math.sin(r * 2.3 + side)), z);
                final size = scaleAt(z) * (1.0 + .12 * math.sin(r * 1.7 + side));
                paintPalm(
                  canvas,
                  o,
                  size,
                  sway: breezeSway(breeze.value, (r * .37 + side * .2) % 1),
                  lean: -side * .6,
                  look: z - eye > 7 ? PalmLook.far : const PalmLook(),
                );
              },
            ),
      (
        _gateZ,
        () {
          paintGate(canvas, gateBox, open: Curves.easeInOut.transform((gate.value / .6).clamp(0, 1)), wall: true);
        },
      ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    for (final (z, draw) in things) {
      if (z - eye > .24) draw();
    }
    if (_gateZ - eye > .24) paintGateSign(canvas, gateBox);
  }

  static Path _hump(double cx, double base, double width, double height) => Path()
    ..moveTo(cx - width / 2, base)
    ..cubicTo(cx - width * .28, base - height * 1.3, cx + width * .28, base - height * 1.3, cx + width / 2, base)
    ..close();

  @override
  bool shouldRepaint(WalkPainter old) => old.walk != walk || old.gate != gate || old.breeze != breeze;
}
