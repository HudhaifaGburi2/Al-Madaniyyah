// First run: the language picker, then the map (tracker P1-09). The phone's
// language is chosen when it is ready; switching applies at once.
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/language_picker.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));

  Future<void> launch(WidgetTester tester, ProgressStore store, List<Locale> phone) async {
    tester.platformDispatcher.localesTestValue = phone;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store));
    await tester.pumpAndSettle();
  }

  testWidgets('a new phone shows the picker with the ready languages, the phone\'s one chosen', (tester) async {
    final store = ProgressStore.memory();
    await launch(tester, store, [const Locale('ar', 'EG')]);
    expect(find.byType(MapScreen), findsNothing);
    final picker = tester.widget<LanguagePicker>(find.byType(LanguagePicker));
    expect(picker.locales.map((m) => m.tag), ['ar', 'en']);
    expect(picker.selected.languageCode, 'ar');
    expect(find.text('اختر اللغة'), findsOneWidget);
  });

  testWidgets('picking a language switches the app at once, and Start opens the map', (tester) async {
    final store = ProgressStore.memory();
    await launch(tester, store, [const Locale('en', 'US')]);
    expect(find.text('Choose a language'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('اختر اللغة'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LanguagePicker))), TextDirection.rtl);

    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(find.byType(MapScreen), findsOneWidget);
    expect(store.settings.firstRunDone, isTrue);
    expect(store.settings.localeTag, 'ar');
  });

  testWidgets('Start without picking keeps following the phone, and the app changes when the phone does', (tester) async {
    final store = ProgressStore.memory();
    await launch(tester, store, [const Locale('en', 'US')]);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(store.settings.firstRunDone, isTrue);
    expect(store.settings.localeTag, isNull, reason: 'nothing was picked: the phone decides');
    tester.platformDispatcher.localesTestValue = [const Locale('ar', 'EG')];
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.rtl);
  });

  testWidgets('after the first run the app opens on the map in the chosen language', (tester) async {
    final store = ProgressStore.memory(settings: const AppSettings(firstRunDone: true, localeTag: 'ar'));
    await launch(tester, store, [const Locale('en')]);
    expect(find.byType(MapScreen), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.rtl);
  });

  testWidgets('a phone in a language that is not ready yet gets English, left to right', (tester) async {
    final store = ProgressStore.memory();
    await launch(tester, store, [const Locale('ur', 'PK')]);
    expect(find.text('Choose a language'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(LanguagePicker))), TextDirection.ltr);
  });
}
