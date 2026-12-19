// Qaida letters must sit in the middle of their box. Amiri Quran reserves a tall
// space above letters for stacked marks, so at the Qaida line height a bare letter
// otherwise paints at the bottom of its box and spills out of it.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

/// Rows (as fractions of the box height) where the glyph's ink starts and ends.
Future<(double, double)> inkRows(WidgetTester tester, String glyph, {QaidaSize size = QaidaSize.md}) async {
  final key = GlobalKey();
  await pumpMd(
    tester,
    RepaintBoundary(
      key: key,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: QaidaText(glyph, size: size, color: const Color(0xFF000000)),
      ),
    ),
  );
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (image, data) = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    return (image, await image.toByteData(format: ui.ImageByteFormat.rawRgba));
  }))!;
  int? top, bottom;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final i = (y * image.width + x) * 4;
      // Dark and opaque: a box of fractional width leaves a see-through last column.
      if (data!.getUint8(i) < 128 && data.getUint8(i + 3) > 200) {
        top ??= y;
        bottom = y;
        break;
      }
    }
  }
  return (top! / image.height, (bottom! + 1) / image.height);
}

void main() {
  setUpAll(loadMdFonts);

  // Bare letters, each kind of mark, and words. Without the lift a bare ب measured
  // 0.82 and ran off the bottom. Left out: words with marks both above and below
  // (كِتَابٌ), whose ink (1.71em) is taller than the 1.6em Qaida line box itself.
  for (final glyph in ['ب', 'ت', 'ا', 'بَ', 'بُ', 'بِ', 'بٌ', 'شَّ', 'كَتَبَ', 'بَابٌ']) {
    testWidgets('$glyph paints in the middle of its box, not at the bottom', (tester) async {
      final (top, bottom) = await inkRows(tester, glyph);
      expect(bottom, lessThan(1), reason: 'the ink must not run off the bottom of the box');
      expect(top, greaterThan(0), reason: 'nor off the top');
      expect((top + bottom) / 2, closeTo(.5, .15));
    });
  }

  testWidgets('small Qaida text uses the 1.7 line height from the tokens, and stays centred', (tester) async {
    await pumpMd(tester, const QaidaText('ب', size: QaidaSize.sm));
    expect(tester.getSize(find.byType(QaidaText)).height, 40 * 1.7);
    for (final glyph in ['ب', 'بَ', 'بِ', 'كَتَبَ']) {
      final (top, bottom) = await inkRows(tester, glyph, size: QaidaSize.sm);
      expect(top, greaterThan(0), reason: glyph);
      expect(bottom, lessThan(1), reason: glyph);
      expect((top + bottom) / 2, closeTo(.5, .15), reason: glyph);
    }
  });
}
