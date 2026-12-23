// A garden gate in a low mud-brick wall, as the farms of Madinah have: two wooden
// leaves under a pointed arch. The opening scene walks through one, and each bab of
// the book is one on the hill.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../md_theme.dart';
import '../tokens.dart';

/// The book's name on the board over the field's gate. Laid out once, and scaled with
/// the gate, so it stays sharp and never leaves its board while the child walks closer.
const gateSignText = 'القاعدة المدنية';
TextPainter? _signText;
TextPainter _sign() => _signText ??= TextPainter(
  text: const TextSpan(text: gateSignText, style: MdQaidaStyle.gateSign),
  textDirection: TextDirection.rtl,
)..layout();

/// The board over the door of the gate that fills [box]: wood, green with a thin gold line
/// inside. It is drawn after the palms, so no frond crosses the name.
void paintGateSign(Canvas canvas, Rect box) {
  final w = box.width;
  final board = Rect.fromLTWH(box.left - w * .01, box.top + box.height * .165 - w * .25, w * 1.02, w * .25);
  final u = board.height;
  final fill = Paint();
  RRect inset(double d, double r) => RRect.fromRectAndRadius(board.deflate(u * d), Radius.circular(u * r));
  canvas
    ..drawCircle(Offset(board.center.dx, board.top - u * .06), u * .14, fill..color = MdGrove.date)
    ..drawRRect(inset(0, .26), fill..color = MdGrove.wood)
    ..drawRRect(inset(.08, .2), fill..color = MdGrove.signGreen)
    ..drawRRect(
      inset(.14, .15),
      Paint()
        ..color = MdGrove.date
        ..style = PaintingStyle.stroke
        ..strokeWidth = u * .025,
    );
  final text = _sign();
  final room = Rect.fromCenter(center: board.center, width: board.width - u * .7, height: u * .74);
  final scale = math.min(room.width / text.width, room.height / text.height);
  canvas
    ..save()
    ..translate(board.center.dx, board.center.dy)
    ..scale(scale);
  text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
  canvas.restore();
}

/// Draws a gate standing on the middle of [box]'s bottom edge and filling it.
/// [open] is 0 shut to 1 open; [behind] is what shows through it. A gate that is
/// not [ready] is paler.
void paintGate(
  Canvas canvas,
  Rect box, {
  double open = 0,
  Color behind = MdGrove.sky,
  bool ready = true,
  bool wall = false,
  bool sign = false,
}) {
  final w = box.width, h = box.height;
  double x(double f) => box.left + w * f;
  double y(double f) => box.top + h * f;
  Color tone(Color c) => ready ? c : Color.lerp(c, MdGrove.farHill, .55)!;
  final fill = Paint();

  if (wall) {
    final low = Rect.fromLTRB(box.left - w * 4, y(.42), box.right + w * 4, box.bottom);
    canvas
      ..drawRect(low, fill..color = tone(MdGrove.wall))
      ..drawRect(Rect.fromLTWH(low.left, low.top, low.width, h * .035), fill..color = tone(MdGrove.wallEdge));
  }

  Path arch(double left, double right, double top, double shoulder) => Path()
    ..moveTo(x(left), box.bottom)
    ..lineTo(x(left), y(shoulder))
    ..quadraticBezierTo(x(left), y(top + (shoulder - top) * .35), x(.5), y(top))
    ..quadraticBezierTo(x(right), y(top + (shoulder - top) * .35), x(right), y(shoulder))
    ..lineTo(x(right), box.bottom)
    ..close();

  // The surround, with a small finial.
  canvas
    ..drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(x(0), y(.1), x(1), box.bottom),
        topLeft: Radius.circular(w * .1),
        topRight: Radius.circular(w * .1),
      ),
      fill..color = tone(MdGrove.wall),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTRB(x(-.04), y(.07), x(1.04), y(.13)), Radius.circular(w * .03)),
      fill..color = tone(MdGrove.wallEdge),
    )
    ..drawCircle(Offset(x(.5), y(.045)), w * .04, fill..color = ready ? MdGrove.date : tone(MdGrove.wallEdge));

  final doorway = arch(.14, .86, .2, .5);
  canvas
    ..drawPath(doorway, fill..color = behind)
    ..save()
    ..clipPath(open == 0 ? doorway : (Path()..addRect(Rect.fromLTRB(x(-.4), y(0), x(1.4), box.bottom + h * .1))));

  // The leaves swing towards us: each narrows and its free edge grows a little.
  for (final right in const [false, true]) {
    final hinge = right ? x(.86) : x(.14);
    final dir = right ? -1.0 : 1.0;
    final width = w * .36 * (1 - .86 * open) * dir;
    final grow = h * .07 * open;
    canvas.save();
    if (open > 0) {
      // Keep the arch's curve while the leaf turns.
      canvas
        ..translate(hinge, 0)
        ..scale(1 - .86 * open, 1)
        ..translate(-hinge, 0)
        ..clipPath(
          Path.combine(PathOperation.union, doorway, Path()..addRect(Rect.fromLTRB(x(.14), box.bottom - 1, x(.86), box.bottom + grow))),
        );
      canvas
        ..translate(hinge, 0)
        ..scale(1 / (1 - .86 * open), 1)
        ..translate(-hinge, 0);
    }
    final leaf = Path()
      ..moveTo(hinge, y(.18))
      ..lineTo(hinge + width, y(.18))
      ..lineTo(hinge + width, box.bottom + grow)
      ..lineTo(hinge, box.bottom)
      ..close();
    canvas.drawPath(leaf, fill..color = tone(Color.lerp(MdGrove.wood, MdGrove.woodDark, open * .6)!));
    final line = Paint()
      ..color = tone(MdGrove.woodDark)
      ..strokeWidth = w * .012;
    for (final f in const [.25, .5, .75]) {
      canvas.drawLine(Offset(hinge + width * f, y(.18)), Offset(hinge + width * f, box.bottom + grow * f), line);
    }
    final band = Paint()
      ..color = tone(MdGrove.woodLight)
      ..strokeWidth = h * .035;
    for (final f in const [.55, .84]) {
      canvas.drawLine(Offset(hinge, y(f)), Offset(hinge + width, y(f) + grow * f), band);
    }
    canvas
      ..drawLine(Offset(hinge + width, y(.18)), Offset(hinge + width, box.bottom + grow), line..strokeWidth = w * .02)
      ..drawCircle(Offset(hinge + width * .82, y(.69)), w * .026, fill..color = ready ? MdGrove.date : tone(MdGrove.woodLight))
      ..restore();
  }
  canvas.restore();
}

class GatePicture extends StatelessWidget {
  const GatePicture({super.key, required this.size, this.open = 0, this.ready = true});
  final Size size;
  final double open;
  final bool ready;

  @override
  Widget build(BuildContext context) => CustomPaint(size: size, painter: _GatePainter(open, ready));
}

class _GatePainter extends CustomPainter {
  _GatePainter(this.open, this.ready);
  final double open;
  final bool ready;

  @override
  void paint(Canvas canvas, Size size) => paintGate(canvas, Offset.zero & size, open: open, ready: ready);

  @override
  bool shouldRepaint(_GatePainter old) => old.open != open || old.ready != ready;
}
