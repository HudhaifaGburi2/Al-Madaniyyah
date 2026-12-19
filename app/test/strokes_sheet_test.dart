// The contact sheet a teacher uses to check the Trace it strokes (tracker P0-14):
// each letter in the Qaida font, with its strokes as numbered arrows and its dots
// as numbered badges, and beside it the real TracePad as the child sees it.
// Skipped unless STROKES_SHEET names the picture to write, so the normal test run
// stays fast:
//   STROKES_SHEET=../docs/strokes-contact-sheet.png flutter test test/strokes_sheet_test.dart
//
// TracePad itself draws no letter, only the dotted guide. The strokes follow the
// letter as the Listen card draws it, QaidaText xl (168px) centred in a 280px pad,
// so a letter drawn under the guide must use a font size of 0.6 of the pad side.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/strokes.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

const pad = 280.0;
const gap = 16.0;
const small = 120.0; // the real TracePad, drawn at 280 and shown smaller
const below = 8 + small;
const columns = 7;

/// Letters whose writing order varies between teachers, and what to look at.
const toConfirm = {
  'ث': 'order of the 3 dots',
  'ج': 'head left to right, then back',
  'ح': 'head left to right, then back',
  'خ': 'head left to right, then back',
  'ش': 'order of the 3 dots',
  'ص': 'loop, then the tooth, then the bowl',
  'ض': 'loop, then the tooth, then the bowl',
  'ط': 'body first, then the upright',
  'ظ': 'body first, then the upright',
  'ع': 'head, out to the right and back',
  'غ': 'head, out to the right and back',
  'ف': 'head loop clockwise',
  'ق': 'head loop clockwise',
  'ك': 'body, then the small mark',
  'م': 'head loop anticlockwise',
  'ه': 'from the top, down the left side',
  'و': 'head loop clockwise',
};

void main() {
  final out = Platform.environment['STROKES_SHEET'];

  testWidgets('contact sheet of the Trace it strokes', skip: out == null, (tester) async {
    await loadMdFonts();
    final strokes = LetterStrokes.parseFile(File('assets/content/strokes.json').readAsStringSync());
    final sample = json.decode(File('assets/content/sample-letters.json').readAsStringSync()) as Map<String, dynamic>;
    final items = [
      for (final page in sample['pages'] as List)
        for (final item in (page as Map<String, dynamic>)['items'] as List)
          if ((item as Map<String, dynamic>)['kind'] == 'letter') item,
    ];

    final rows = (items.length / columns).ceil();
    const header = 96.0;
    final size = Size(columns * (pad + gap) + gap, header + rows * (pad + below + gap) + gap);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      mdApp(
        RepaintBoundary(
          key: key,
          child: Material(
            color: const Color(0xFFFFFFFF),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(gap),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: header - gap,
                    child: Text(
                      'Trace it strokes: draft drawn by Claude, for a teacher to check (tracker P0-14). '
                      'Letters run right to left from the top right.\n'
                      'Large: the letter in Amiri Quran as the Listen card draws it, scaled to the 280px pad, with the strokes as '
                      'numbered arrows in writing order (a bar marks each end) and the dots as green badges, tapped last, in order.\n'
                      'Small: the real TracePad, what the child sees: a dotted guide and a blue start dot, no letter. '
                      '"Check" names what teachers may teach differently.',
                      style: TextStyle(fontFamily: 'NotoSans', fontSize: 17, height: 1.45, color: Color(0xFF2A2420)),
                    ),
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final item in items)
                          _Cell(
                            letter: item['text'] as String,
                            name: (item['names'] as Map<String, dynamic>)['en'] as String,
                            strokes: strokes[item['text']],
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1.5);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(out!).writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}

class _Cell extends StatelessWidget {
  const _Cell({required this.letter, required this.name, required this.strokes});
  final String letter, name;
  final LetterStrokes? strokes;

  @override
  Widget build(BuildContext context) {
    final s = strokes;
    final check = toConfirm[letter];
    return SizedBox(
      width: pad,
      height: pad + below,
      child: Column(
        children: [
          SizedBox.square(
            dimension: pad,
            child: DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xFFF3EBDC), borderRadius: BorderRadius.circular(24)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
                    child: QaidaText(letter, size: QaidaSize.xl, color: const Color(0x6B2A2420)),
                  ),
                  if (s != null) CustomPaint(painter: _OrderPainter(s)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: small,
                  child: s == null
                      ? null
                      : FittedBox(
                          child: SizedBox.square(
                            dimension: pad,
                            child: TracePad(letter: s, semanticsLabel: letter, onComplete: () {}),
                          ),
                        ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s == null
                        ? '$name: NO STROKES'
                        : '$name\n${s.strokes.length} stroke${s.strokes.length == 1 ? '' : 's'}, '
                              '${s.dots.length} dot${s.dots.length == 1 ? '' : 's'}${check == null ? '' : '\nCheck: $check'}',
                    style: TextStyle(
                      fontFamily: 'NotoSans',
                      fontSize: 15,
                      height: 1.35,
                      color: check == null ? const Color(0xFF2A2420) : const Color(0xFF9A3412),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Strokes as coloured arrows numbered at their start, dots as numbered rings.
class _OrderPainter extends CustomPainter {
  _OrderPainter(this.letter);
  final LetterStrokes letter;

  static const _strokeColours = [Color(0xFFD62828), Color(0xFF6D28D9), Color(0xFF0F766E)];
  static const _dotColour = Color(0xFF047857);

  /// A numbered badge: white with a coloured ring for strokes, filled for dots.
  void _label(Canvas canvas, Offset at, String text, Color colour, {bool filled = false}) {
    canvas.drawCircle(at, 11, Paint()..color = filled ? colour : const Color(0xFFFFFFFF));
    canvas.drawCircle(
      at,
      11,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'NotoSans',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: filled ? const Color(0xFFFFFFFF) : colour,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < letter.strokes.length; i++) {
      final colour = _strokeColours[i % _strokeColours.length];
      final pts = [for (final p in letter.strokes[i]) Offset(p.dx * size.width, p.dy * size.height)];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round,
      );
      // An arrowhead every 22px along the stroke, pointing the way the finger moves.
      final metric = path.computeMetrics().first;
      for (var d = 16.0; d < metric.length - 4; d += 22) {
        final t = metric.getTangentForOffset(d)!;
        final dir = t.vector;
        final back = t.position - dir * 7;
        final side = Offset(-dir.dy, dir.dx) * 4.5;
        canvas.drawPath(
          Path()
            ..moveTo(t.position.dx + dir.dx * 2, t.position.dy + dir.dy * 2)
            ..lineTo(back.dx + side.dx, back.dy + side.dy)
            ..lineTo(back.dx - side.dx, back.dy - side.dy)
            ..close(),
          Paint()..color = colour,
        );
      }
      // End: a short bar across the stroke.
      final end = metric.getTangentForOffset(metric.length)!;
      final across = Offset(-end.vector.dy, end.vector.dx) * 6;
      canvas.drawLine(
        end.position - across,
        end.position + across,
        Paint()
          ..color = colour
          ..strokeWidth = 2.5,
      );
      // The number sits behind the start and to its right (the side a stroke comes from,
      // and away from the dots, which lie to the left of most starts), so the start stays visible.
      final dir0 = metric.getTangentForOffset(0)!.vector;
      var perp = Offset(-dir0.dy, dir0.dx);
      if (perp.dx < -0.01 || (perp.dx.abs() <= 0.01 && perp.dy > 0)) perp = -perp;
      final away = -dir0 * 14 + perp * 10;
      canvas.drawLine(
        pts.first,
        pts.first + away,
        Paint()
          ..color = colour
          ..strokeWidth = 1.5,
      );
      canvas.drawCircle(pts.first, 3.5, Paint()..color = colour);
      _label(canvas, pts.first + away * (1 + 11 / math.max(1, away.distance)), '${i + 1}', colour);
    }
    final dots = [for (final d in letter.dots) Offset(d.dx * size.width, d.dy * size.height)];
    final centre = dots.isEmpty ? Offset.zero : dots.reduce((a, b) => a + b) / dots.length.toDouble();
    for (var i = 0; i < dots.length; i++) {
      final d = dots[i];
      canvas.drawCircle(d, 4, Paint()..color = _dotColour);
      // Each number sits out from its dot, away from the other dots and from the
      // letter's body (above for dots above the middle, below for dots below).
      final spread = (d - centre) * 2.5;
      final at = d + spread + Offset(0, d.dy < size.height / 2 ? -26 : 26);
      canvas.drawLine(
        d,
        at,
        Paint()
          ..color = _dotColour
          ..strokeWidth = 1.2,
      );
      _label(canvas, at, '${i + 1}', _dotColour, filled: true);
    }
  }

  @override
  bool shouldRepaint(_OrderPainter old) => old.letter != letter;
}
