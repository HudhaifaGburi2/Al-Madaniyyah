import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/main.dart';

void main() {
  for (final m in mdLocales) {
    testWidgets('${m.tag} loads and lays out ${m.direction.name}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MadaniyyahApp(initialLocale: m.locale));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final dir = Directionality.of(tester.element(find.byType(Scaffold)));
      expect(dir, m.direction);
    });
  }

  test('digits', () {
    final fa = mdLocaleFor(const Locale('fa'));
    expect(mdDigits(12, fa), '۱۲');
    expect(mdDigits(12, mdLocaleFor(const Locale('en'))), '12');
    expect(mdLocaleFor(const Locale('pa')).isRtl, isTrue);
  });
}
