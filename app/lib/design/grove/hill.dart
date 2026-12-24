// The hill of gates: a rise like the ربوة, high but not steep, climbed by one winding
// path past a gate for each bab (the book's own staircase picture, page 10). It is
// drawn row by row, so a long hill costs no more than what is on the screen.
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

@immutable
class HillShape {
  const HillShape({required this.gates, required this.rowHeight, required this.topHeight, required this.gateFoot, required this.width});
  final int gates;
  final double rowHeight;

  /// The sky and the open land above the last gate.
  final double topHeight;

  /// From the top of a row down to its gate's foot.
  final double gateFoot;
  final double width;

  /// Where the sky meets the open land behind the hill.
  double get horizon => topHeight * .34;

  double get height => topHeight + gates * rowHeight;

  /// 0 at the first gate, 1 at the last.
  double _up(num gate) => gates < 2 ? 0 : gate / (gates - 1);

  /// Where a gate stands across the hill, -1 to 1. It does not mirror in RTL, and
  /// swings less as the hill narrows.
  double alignment(int gate) => const [0.0, .62, 0.0, -.62][gate % 4] * (1 - .35 * _up(gate));

  double rowTop(int gate) => topHeight + (gates - 1 - gate) * rowHeight;

  Offset foot(int gate, double gateWidth) => Offset(width / 2 + alignment(gate) * (width - gateWidth) / 2, rowTop(gate) + gateFoot);
}

/// Paints the part of the hill from [top] down; one per row of the list.
class HillPainter extends CustomPainter {
  const HillPainter({required this.shape, required this.top, required this.gateWidth});
  final HillShape shape;
  final double top, gateWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = shape.width;
    canvas
      ..clipRect(Offset.zero & size, doAntiAlias: false) // no hairline between rows
      ..translate(0, -top)
      ..drawRect(Rect.fromLTWH(0, top, w, size.height), Paint()..color = MdGrove.sky)
      // The open land behind the hill, under two far hills.
      ..drawOval(Rect.fromLTRB(-w * .25, shape.horizon - 26, w * .6, shape.horizon + 40), Paint()..color = MdGrove.farHill)
      ..drawOval(Rect.fromLTRB(w * .4, shape.horizon - 18, w * 1.3, shape.horizon + 40), Paint()..color = MdGrove.farHill)
      ..drawRect(Rect.fromLTRB(0, shape.horizon, w, shape.height), Paint()..color = MdGrove.nearHill);
    // One terrace for each gate, far (high) to near (low).
    for (var g = shape.gates - 1; g >= 0; g--) {
      final up = shape._up(g);
      final half = w * (.95 - .37 * up);
      final crest = shape.rowTop(g) + shape.gateFoot - 34;
      final mid = w / 2;
      final dome = Path()
        ..moveTo(mid - half, crest + 120)
        ..cubicTo(mid - half * .55, crest - 30, mid + half * .55, crest - 30, mid + half, crest + 120)
        ..lineTo(mid + half + 60, shape.height)
        ..lineTo(mid - half - 60, shape.height)
        ..close();
      final color = Color.lerp(MdGrove.ground, MdGrove.farHill, .12 + .8 * up)!;
      canvas.drawPath(dome, Paint()..color = g.isEven ? color : Color.lerp(color, MdGrove.sky, .22)!);
    }
    // The path, from the foot of the hill through every gate.
    for (final edge in const [true, false]) {
      var from = Offset(w / 2, shape.height + 20);
      for (var g = 0; g < shape.gates; g++) {
        final to = shape.foot(g, gateWidth);
        final wide = 44 - 18 * shape._up(g);
        final mid = (from.dy + to.dy) / 2;
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..cubicTo(from.dx, mid, to.dx, mid, to.dx, to.dy),
          Paint()
            ..color = edge ? MdGrove.wallEdge : MdGrove.path
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = edge ? wide + 5 : wide,
        );
        from = to;
      }
    }
  }

  @override
  bool shouldRepaint(HillPainter old) =>
      old.top != top || old.gateWidth != gateWidth || old.shape.width != shape.width || old.shape.height != shape.height;
}
