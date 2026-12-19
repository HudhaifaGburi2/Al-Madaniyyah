// BookPage: the real printed page, where tapping an item plays it.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/book_page.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/fonts.dart';

/// A 1x1 transparent PNG: stands in for page artwork. No real or fake book art in tests.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, //
  0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00, 0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

const _ba = Item(id: 'ba', text: 'ب', kind: ItemKind.letter, names: {'en': 'Ba'}, box: PageBox(.6, .1, .2, .1));
const _ta = Item(id: 'ta', text: 'ت', kind: ItemKind.letter, names: {'en': 'Ta'}, box: PageBox(.2, .1, .2, .1));
const _page = BookPage(id: 'p1', number: 1, items: [_ba, _ta], image: 'assets/pages/p1.png', size: Size(400, 600));

void main() {
  setUpAll(loadMdFonts);

  for (final locale in [en, ar]) {
    testWidgets('tapping an item on the page plays it, at the same place in every language ($locale)', (tester) async {
      final tapped = <String>[];
      await pumpMd(
        tester,
        SizedBox(width: 300, child: BookPageView(page: _page, image: MemoryImage(_png), onItemTap: (i) => tapped.add(i.id))),
        locale: locale,
      );
      final pageRect = tester.getRect(find.byType(BookPageView));
      expect(pageRect.width / pageRect.height, closeTo(400 / 600, .01));
      await tester.tapAt(pageRect.topLeft + Offset(.7 * pageRect.width, .15 * pageRect.height));
      await tester.tapAt(pageRect.topLeft + Offset(.3 * pageRect.width, .15 * pageRect.height));
      await tester.tapAt(pageRect.topLeft + Offset(.5 * pageRect.width, .8 * pageRect.height));
      expect(tapped, ['ba', 'ta']);
    });
  }

  testWidgets('each item on the page is a button named for screen readers', (tester) async {
    await pumpMd(tester, SizedBox(width: 300, child: BookPageView(page: _page, image: MemoryImage(_png), onItemTap: (_) {})));
    expect(find.bySemanticsLabel('Ba'), findsOneWidget);
    expect(find.bySemanticsLabel('Ta'), findsOneWidget);
  });

  testWidgets('a page with no artwork yet shows its items as text, in book order, to tap', (tester) async {
    final tapped = <String>[];
    const bare = BookPage(id: 'p1', number: 1, items: [
      Item(id: 'ba', text: 'ب', kind: ItemKind.letter),
      Item(id: 'ta', text: 'ت', kind: ItemKind.letter),
    ]);
    await pumpMd(tester, SizedBox(width: 300, child: BookPageView(page: bare, onItemTap: (i) => tapped.add(i.id))), locale: en);
    final glyphs = tester.widgetList<QaidaText>(find.byType(QaidaText)).map((q) => q.text).toList();
    expect(glyphs, ['ب', 'ت']);
    // Book order is right to left even when the interface is English.
    expect(tester.getCenter(find.text('ب')).dx, greaterThan(tester.getCenter(find.text('ت')).dx));
    await tester.tap(find.text('ت'));
    expect(tapped, ['ta']);
  });

  test('the content format keeps an optional page size', () {
    final p = BookPage.fromJson({'id': 'p1', 'number': 1, 'size': [595, 842], 'items': <Object>[]});
    expect(p.size, const Size(595, 842));
    expect(BookPage.fromJson({'id': 'p2', 'number': 2, 'items': <Object>[]}).size, isNull);
  });
}
