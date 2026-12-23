// The fruits suggested to a family, drawn like the palms: flat shapes, no faces. Each
// is drawn on a square of 100 and scaled.
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../progress/gifts.dart' show Fruit;
import '../tokens.dart';

class FruitPicture extends StatelessWidget {
  const FruitPicture(this.fruit, {super.key, this.size = 64, this.inBasket = false});
  final Fruit fruit;
  final double size;

  /// Several of them in a palm-leaf basket, for the celebration.
  final bool inBasket;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _FruitPainter(fruit, inBasket)),
  );
}

class _FruitPainter extends CustomPainter {
  const _FruitPainter(this.fruit, this.inBasket);
  final Fruit fruit;
  final bool inBasket;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100);
    if (inBasket) {
      for (final (x, y, s, turn) in const [(4.0, 14.0, .46, -.12), (50.0, 14.0, .46, .12), (25.0, 4.0, .5, 0.0)]) {
        canvas
          ..save()
          ..translate(x + 50 * s, y + 50 * s)
          ..rotate(turn)
          ..scale(s)
          ..translate(-50, -50);
        _paintFruit(canvas, fruit);
        canvas.restore();
      }
      _basket(canvas);
    } else {
      _paintFruit(canvas, fruit);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FruitPainter old) => old.fruit != fruit || old.inBasket != inBasket;
}

Paint _fill(Color c) => Paint()..color = c;
Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

void _leaf(Canvas canvas, Offset at, double length, double turn) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..rotate(turn)
    ..drawPath(
      Path()
        ..quadraticBezierTo(length * .5, -length * .45, length, 0)
        ..quadraticBezierTo(length * .5, length * .45, 0, 0),
      _fill(MdGrove.frond),
    )
    ..restore();
}

void _oval(Canvas canvas, Offset c, double w, double h, double turn, Color fill) {
  canvas
    ..save()
    ..translate(c.dx, c.dy)
    ..rotate(turn)
    ..drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), _fill(fill))
    ..drawOval(Rect.fromCenter(center: Offset(-w * .2, -h * .16), width: w * .18, height: h * .4), _fill(MdFruit.shine))
    ..restore();
}

void _paintFruit(Canvas canvas, Fruit fruit) {
  switch (fruit) {
    case Fruit.dates:
      canvas.drawPath(
        Path()
          ..moveTo(50, 6)
          ..quadraticBezierTo(48, 26, 50, 44),
        _line(MdGrove.wood, 4),
      );
      for (final (x, y, turn, light) in const [
        (30.0, 40.0, .35, true),
        (70.0, 40.0, -.35, false),
        (50.0, 44.0, 0.0, true),
        (22.0, 66.0, .25, false),
        (78.0, 66.0, -.25, true),
        (40.0, 72.0, .1, true),
        (61.0, 73.0, -.1, false),
      ]) {
        _oval(canvas, Offset(x, y), 21, 35, turn, light ? MdFruit.dateLight : MdFruit.date);
      }
    case Fruit.banana:
      for (final (dy, c) in const [(0.0, MdFruit.bananaDark), (14.0, MdFruit.banana)]) {
        canvas
          ..drawPath(
            Path()
              ..moveTo(18, 14 + dy)
              ..quadraticBezierTo(18, 74 + dy, 86, 66 + dy)
              ..quadraticBezierTo(92, 60 + dy, 84, 54 + dy)
              ..quadraticBezierTo(42, 54 + dy, 30, 14 + dy)
              ..close(),
            _fill(c),
          )
          ..drawCircle(Offset(86, 60 + dy), 4.5, _fill(MdFruit.tip));
      }
      canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(16, 6, 15, 24), const Radius.circular(4)), _fill(MdFruit.tip));
    case Fruit.apple:
      canvas
        ..drawPath(
          Path()
            ..moveTo(50, 32)
            ..cubicTo(26, 14, 6, 34, 12, 60)
            ..cubicTo(16, 86, 36, 98, 50, 90)
            ..cubicTo(64, 98, 84, 86, 88, 60)
            ..cubicTo(94, 34, 74, 14, 50, 32),
          _fill(MdFruit.red),
        )
        ..drawOval(const Rect.fromLTWH(22, 38, 12, 24), _fill(MdFruit.shine))
        ..drawPath(
          Path()
            ..moveTo(50, 36)
            ..quadraticBezierTo(50, 20, 55, 10),
          _line(MdFruit.tip, 4),
        );
      _leaf(canvas, const Offset(54, 20), 28, -.35);
    case Fruit.orange:
      canvas
        ..drawCircle(const Offset(50, 56), 38, _fill(MdFruit.orange))
        ..drawCircle(const Offset(44, 50), 28, _fill(MdFruit.orangeLight.withValues(alpha: .45)))
        ..drawCircle(const Offset(50, 21), 4, _fill(MdFruit.tip));
      _leaf(canvas, const Offset(50, 20), 32, -.3);
    case Fruit.grapes:
      canvas.drawPath(
        Path()
          ..moveTo(50, 24)
          ..quadraticBezierTo(50, 12, 57, 5),
        _line(MdFruit.tip, 4),
      );
      _leaf(canvas, const Offset(50, 18), 32, pi + .25);
      for (final (row, n) in const [(0, 4), (1, 3), (2, 2), (3, 1)]) {
        for (var i = 0; i < n; i++) {
          final c = Offset(50 + (i - (n - 1) / 2) * 20, 33 + row * 17.0);
          canvas
            ..drawCircle(c, 11.5, _fill((i + row).isEven ? MdFruit.purple : MdFruit.purpleLight))
            ..drawCircle(c - const Offset(3.5, 3.5), 2.8, _fill(MdFruit.shine));
        }
      }
    case Fruit.pomegranate:
      canvas
        ..drawPath(
          Path()
            ..moveTo(38, 26)
            ..lineTo(34, 6)
            ..lineTo(44, 14)
            ..lineTo(50, 4)
            ..lineTo(56, 14)
            ..lineTo(66, 6)
            ..lineTo(62, 26)
            ..close(),
          _fill(MdFruit.seeds),
        )
        ..drawCircle(const Offset(50, 58), 38, _fill(MdFruit.red))
        ..drawOval(const Rect.fromLTWH(22, 36, 12, 24), _fill(MdFruit.shine))
        // An opened side shows the seeds.
        ..drawOval(const Rect.fromLTWH(42, 42, 38, 40), _fill(MdFruit.flesh));
      for (final (x, y) in const [(54.0, 52.0), (66.0, 53.0), (50.0, 63.0), (61.0, 63.0), (72.0, 64.0), (56.0, 74.0), (67.0, 74.0)]) {
        canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 9, height: 10), _fill(MdFruit.seeds));
      }
    case Fruit.figs:
      Path fig(double x, double y, double s) => Path()
        ..moveTo(x, y)
        ..cubicTo(x + 4 * s, y + 22 * s, x + 32 * s, y + 30 * s, x + 28 * s, y + 56 * s)
        ..cubicTo(x + 24 * s, y + 80 * s, x - 24 * s, y + 80 * s, x - 28 * s, y + 56 * s)
        ..cubicTo(x - 32 * s, y + 30 * s, x - 4 * s, y + 22 * s, x, y);
      canvas
        ..drawPath(fig(36, 10, 1.08), _fill(MdFruit.purple))
        ..drawOval(const Rect.fromLTWH(18, 48, 8, 22), _fill(MdFruit.shine))
        ..drawPath(fig(70, 32, .82), _fill(MdFruit.purpleLight))
        ..drawPath(fig(70, 44, .62), _fill(MdFruit.flesh))
        ..drawOval(const Rect.fromLTWH(59, 62, 22, 22), _fill(MdFruit.seeds));
      for (final (x, y) in const [(66.0, 70.0), (74.0, 70.0), (70.0, 76.0)]) {
        canvas.drawCircle(Offset(x, y), 1.8, _fill(MdFruit.flesh));
      }
    case Fruit.watermelon:
      const box = Rect.fromLTWH(6, -22, 88, 100);
      canvas
        ..drawArc(box, 0, pi, true, _fill(MdFruit.rind))
        ..drawArc(box.deflate(7), 0, pi, true, _fill(MdFruit.rindPale))
        ..drawArc(box.deflate(11), 0, pi, true, _fill(MdFruit.melon));
      for (final (x, y, turn) in const [(32.0, 40.0, .3), (50.0, 40.0, 0.0), (68.0, 40.0, -.3), (41.0, 54.0, .15), (59.0, 54.0, -.15)]) {
        canvas
          ..save()
          ..translate(x, y)
          ..rotate(turn)
          ..drawOval(Rect.fromCenter(center: Offset.zero, width: 5, height: 8), _fill(MdFruit.pip))
          ..restore();
      }
  }
}

/// Woven from palm leaves, wider at its rim.
void _basket(Canvas canvas) {
  final body = Path()
    ..moveTo(8, 50)
    ..lineTo(92, 50)
    ..lineTo(80, 96)
    ..quadraticBezierTo(50, 101, 20, 96)
    ..close();
  canvas
    ..drawPath(body, _fill(MdGrove.woodLight))
    ..save()
    ..clipPath(body);
  for (var row = 0; row < 5; row++) {
    for (var i = -1; i < 10; i++) {
      final at = Offset(i * 11.0 + (row.isOdd ? 5.5 : 0), 54 + row * 9.5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(at & const Size(8.5, 6.5), const Radius.circular(2.5)),
        _fill(row.isEven ? MdGrove.path : MdGrove.wallEdge),
      );
    }
  }
  canvas
    ..restore()
    ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(3, 44, 94, 10), const Radius.circular(5)), _fill(MdGrove.wood));
}
