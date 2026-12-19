// Proves text renders in the bundled fonts. Flutter's test font draws every glyph
// as the same square, so a narrow glyph and a wide glyph measure the same width
// unless the real font is loaded.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/design/md_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fonts.dart';

double _width(String s, TextStyle style) {
  final p = TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  return p.width;
}

void main() {
  setUpAll(loadMdFonts);

  const ink = Color(0xFF000000);

  testWidgets('lesson text uses a Quran font: alif is much narrower than ba', (tester) async {
    final style = MdQaidaStyle.glyphMd(ink);
    expect(_width('ا', style), lessThan(_width('ب', style) * 0.6));
  });

  testWidgets('Arabic-script interface text uses Noto Naskh Arabic', (tester) async {
    final style = MdTextStyles.forLocale(mdLocaleFor(const Locale('ar')), ink, ink).body;
    expect(_width('ا', style), lessThan(_width('ب', style) * 0.6));
  });

  testWidgets('Latin interface text uses Noto Sans', (tester) async {
    final style = MdTextStyles.forLocale(mdLocaleFor(const Locale('en')), ink, ink).body;
    expect(_width('i', style), lessThan(_width('W', style) * 0.5));
  });

  testWidgets('Bengali interface text uses Noto Sans Bengali', (tester) async {
    final style = MdTextStyles.forLocale(mdLocaleFor(const Locale('bn')), ink, ink).body;
    expect(_width('।', style), lessThan(_width('ক', style) * 0.6));
  });
}
