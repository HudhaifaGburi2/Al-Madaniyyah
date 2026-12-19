// The child's companion: a date palm in a pot that grows one stage per finished
// world (design system: CompanionPlant). Flat vector shapes from the tokens, no
// face. It never asks for anything, never sulks and never shrinks. It does not
// sway at rest: the design system's general motion rule is "no looping background
// animation" (tracker C-18). It grows in once when a stage is new.
import 'package:material_ui/material_ui.dart';

import '../md_theme.dart';
import '../tokens.dart';

class CompanionPlant extends StatelessWidget {
  const CompanionPlant({super.key, required this.stage, required this.semanticsLabel, required this.onTap, this.justGrew = false});

  /// 0 seed, 1 sprout, 2 young palm, 3 tall palm, 4 bears dates.
  final int stage;
  final String semanticsLabel;

  /// The screen plays a gentle rustle and a line of encouragement.
  final VoidCallback onTap;

  /// Plays the grow moment once: the palm rises out of its pot.
  final bool justGrew;

  static const growKey = Key('companion-grow');

  static const maxStage = 4;
  static int clampStage(int s) => s.clamp(0, maxStage);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: TweenAnimationBuilder<double>(
          // Under reduced motion the duration is zero and the new stage simply appears.
          tween: Tween(begin: justGrew && !MdMotion.reduced(context) ? .8 : 1, end: 1),
          duration: MdMotion.of(context, MdMotion.celebrate),
          curve: MdMotion.enter,
          builder: (context, scale, palm) => Transform.scale(key: growKey, scale: scale, alignment: Alignment.bottomCenter, child: palm),
          child: CustomPaint(size: const Size(120, 150), painter: _PalmPainter(clampStage(stage), MdTheme.of(context).colors)),
        ),
      ),
    );
  }
}

class _PalmPainter extends CustomPainter {
  _PalmPainter(this.stage, this.c);
  final int stage;
  final MdColorTokens c;

  /// A leaf: from [o], two relative cubic curves (12 numbers), closed. Drawn on a 120 x 150 grid.
  static Path _leaf(Offset o, List<double> d) => Path()
    ..moveTo(o.dx, o.dy)
    ..relativeCubicTo(d[0], d[1], d[2], d[3], d[4], d[5])
    ..relativeCubicTo(d[6], d[7], d[8], d[9], d[10], d[11])
    ..close();

  static const List<List<double>> _sprout = [
    [-2.0, -18, -14, -26, -24, -26, 6, 8, 14, 18, 24, 26],
    [2.0, -20, 14, -30, 26, -30, -6, 10, -14, 22, -26, 30],
  ];
  static const List<List<double>> _youngOuter = [
    [-10.0, -16, -30, -18, -40, -12, 14, 0, 28, 6, 40, 12],
    [10.0, -16, 30, -18, 40, -12, -14, 0, -28, 6, -40, 12],
  ];
  static const List<List<double>> _youngInner = [
    [-4.0, -18, -16, -26, -26, -28, 10, 8, 18, 18, 26, 28],
    [4.0, -18, 16, -26, 26, -28, -10, 8, -18, 18, -26, 28],
  ];
  static const List<List<double>> _tallOuter = [
    [-12.0, -16, -34, -16, -44, -8, 16, -2, 30, 2, 44, 8],
    [12.0, -16, 34, -16, 44, -8, -16, -2, -30, 2, -44, 8],
    [-14.0, -6, -30, 2, -36, 14, 12, -8, 24, -12, 36, -14],
    [14.0, -6, 30, 2, 36, 14, -12, -8, -24, -12, -36, -14],
  ];
  static const List<List<double>> _tallInner = [
    [-4.0, -18, -14, -26, -24, -30, 8, 8, 16, 18, 24, 30],
    [4.0, -18, 14, -26, 24, -30, -8, 8, -16, 18, -24, 30],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 120, size.height / 150);
    Paint fill(Color color) => Paint()..color = color;
    void leaves(Offset o, List<List<double>> all, Color color) {
      for (final d in all) {
        canvas.drawPath(_leaf(o, d), fill(color));
      }
    }

    canvas.drawOval(Rect.fromCenter(center: const Offset(60, 140), width: 100, height: 16), fill(c.surfaceSunken));
    canvas.drawPath(
      Path()
        ..moveTo(34, 104)
        ..lineTo(86, 104)
        ..lineTo(80, 140)
        ..lineTo(40, 140)
        ..close(),
      fill(c.coral),
    );
    canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 100, 52, 8), const Radius.circular(4)), fill(c.coralInk));

    switch (stage) {
      case 0:
        canvas.drawCircle(const Offset(60, 96), 5, fill(c.goldInk));
      case 1:
        leaves(const Offset(60, 100), _sprout, c.brand);
      case 2:
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(56, 62, 8, 40), const Radius.circular(4)), fill(c.goldInk));
        leaves(const Offset(60, 64), _youngOuter, c.brand);
        leaves(const Offset(60, 64), _youngInner, c.brandStrong);
      default:
        canvas.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(56, 40, 8, 62), const Radius.circular(4)), fill(c.goldInk));
        leaves(const Offset(60, 42), _tallOuter, c.brand);
        leaves(const Offset(60, 42), _tallInner, c.brandStrong);
        if (stage >= 4) {
          for (final d in const [Offset(54, 50), Offset(62, 52), Offset(58, 57)]) {
            canvas.drawCircle(d, 4, fill(c.gold));
          }
        }
    }
  }

  @override
  bool shouldRepaint(_PalmPainter old) => old.stage != stage || old.c != c;
}
