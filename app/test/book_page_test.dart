// BookPage: the real printed page, where tapping an item plays it.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/design/components/book_page.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/screens/page_screen.dart';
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
        SizedBox(
          width: 300,
          child: BookPageView(page: _page, image: MemoryImage(_png), onItemTap: (i) => tapped.add(i.id)),
        ),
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
    await pumpMd(
      tester,
      SizedBox(
        width: 300,
        child: BookPageView(page: _page, image: MemoryImage(_png), onItemTap: (_) {}),
      ),
    );
    expect(find.bySemanticsLabel('Ba'), findsOneWidget);
    expect(find.bySemanticsLabel('Ta'), findsOneWidget);
  });

  testWidgets('a page with no artwork yet shows its items as text, in book order, to tap', (tester) async {
    final tapped = <String>[];
    const bare = BookPage(
      id: 'p1',
      number: 1,
      items: [
        Item(id: 'ba', text: 'ب', kind: ItemKind.letter),
        Item(id: 'ta', text: 'ت', kind: ItemKind.letter),
      ],
    );
    await pumpMd(
      tester,
      SizedBox(
        width: 300,
        child: BookPageView(page: bare, onItemTap: (i) => tapped.add(i.id)),
      ),
      locale: en,
    );
    final glyphs = tester.widgetList<QaidaText>(find.byType(QaidaText)).map((q) => q.text).toList();
    expect(glyphs, ['ب', 'ت']);
    // Book order is right to left even when the interface is English.
    expect(tester.getCenter(find.text('ب')).dx, greaterThan(tester.getCenter(find.text('ت')).dx));
    await tester.tap(find.text('ت'));
    expect(tapped, ['ta']);
  });

  _zoomTests();

  test('the content format keeps an optional page size', () {
    final p = BookPage.fromJson({
      'id': 'p1',
      'number': 1,
      'size': [595, 842],
      'items': <Object>[],
    });
    expect(p.size, const Size(595, 842));
    expect(BookPage.fromJson({'id': 'p2', 'number': 2, 'items': <Object>[]}).size, isNull);
  });
}

/// Two pages with artwork paths. The files are not bundled, so this also shows the
/// fallback a missing picture gets.
Section _twoPages() {
  BookPage page(int n) => BookPage(
    id: 'p$n',
    number: n,
    image: 'assets/pages/missing-$n.png',
    size: const Size(400, 600),
    items: [
      Item(id: 'a$n', text: 'ب', kind: ItemKind.letter, names: const {'en': 'Ba'}, box: const PageBox(.05, .45, .1, .1)),
    ],
  );
  return Section(
    id: 's',
    order: 1,
    titleAr: 'x',
    sample: true,
    source: const ContentSource(kind: 'sample'),
    pages: [page(1), page(2)],
  );
}

Future<void> _pinch(WidgetTester tester, Offset c, double grow) async {
  final a = await tester.startGesture(c - const Offset(0, 20), pointer: 1);
  final b = await tester.startGesture(c + const Offset(0, 20), pointer: 2);
  for (var i = 1; i <= 20; i++) {
    await a.moveTo(c - Offset(0, 20 + grow * i / 20));
    await b.moveTo(c + Offset(0, 20 + grow * i / 20));
    await tester.pump(const Duration(milliseconds: 16));
  }
  await a.up();
  await b.up();
  await tester.pumpAndSettle();
}

void _zoomTests() {
  testWidgets('a zoomed page pans with one finger instead of turning, and turns again once zoomed out', (tester) async {
    final t = lookupL10n(en);
    await pumpMd(tester, PageScreen(section: _twoPages(), audio: const SilentLessonAudio()));
    final viewer = find.byType(InteractiveViewer).first;
    final c = tester.getCenter(viewer);
    Matrix4 m() => tester.widget<Transform>(find.descendant(of: viewer, matching: find.byType(Transform)).first).transform;

    await _pinch(tester, c, 40);
    expect(m().entry(0, 0), greaterThan(1.2), reason: 'pinched in');
    final before = m().getTranslation().x;
    await tester.dragFrom(c, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(find.text(t.pageLabel('1')), findsOneWidget, reason: 'still on page 1');
    expect(m().getTranslation().x, isNot(before), reason: 'the zoomed page moved under the finger');

    await _pinch(tester, c, -18); // fingers together: back to the whole page
    expect(m().entry(0, 0), lessThan(1.01));
    await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text(t.pageLabel('2')), findsOneWidget, reason: 'zoomed out, the page turns again');
  });

  testWidgets('a page whose picture is missing shows a sunken page, not a blank card', (tester) async {
    await pumpMd(tester, PageScreen(section: _twoPages(), audio: const SilentLessonAudio()));
    expect(find.byKey(BookPageView.missingImageKey), findsOneWidget);
  });
}
