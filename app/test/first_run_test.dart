// The first opening (Hg, 2026-12-24): the app takes the phone's language by itself and
// asks nothing first. A parent can change it on the first page and in the parents' area.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/language_picker.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/welcome_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/content.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() => content = sampleContent());

  Future<void> launch(WidgetTester tester, ProgressStore store, List<Locale> phone, {bool welcome = false}) async {
    WelcomeScreen.enabled = welcome;
    addTearDown(() => WelcomeScreen.enabled = false);
    tester.platformDispatcher.localesTestValue = phone;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store));
    await tester.pumpAndSettle();
  }

  for (final (phone, title, direction) in const [
    (Locale('ar', 'EG'), 'أهلًا بكم في المدنية', TextDirection.rtl),
    (Locale('fa', 'IR'), 'به المدنية خوش آمدید', TextDirection.rtl),
    (Locale('uz', 'UZ'), 'Al-Madaniyyah ilovasiga xush kelibsiz', TextDirection.ltr),
    (Locale('kk', 'KZ'), 'Al-Madaniyyah қолданбасына қош келдіңіз', TextDirection.ltr),
    (Locale('ky', 'KG'), 'Al-Madaniyyah колдонмосуна кош келиңиз', TextDirection.ltr),
    (Locale('ur', 'PK'), 'Welcome to Al-Madaniyyah', TextDirection.ltr), // not translated yet: English
  ]) {
    testWidgets('a new ${phone.languageCode} phone opens on the parents\' page with no language question', (tester) async {
      final store = ProgressStore.memory();
      await launch(tester, store, [phone], welcome: true);
      expect(find.byType(LanguagePicker), findsNothing);
      expect(find.text(title), findsOneWidget);
      expect(Directionality.of(tester.element(find.text(title))), direction);
      expect(store.settings.localeTag, isNull, reason: 'nothing was picked: the phone decides');
    });
  }

  testWidgets('a parent can pick another language on the first page, and it is kept', (tester) async {
    final store = ProgressStore.memory();
    await launch(tester, store, [const Locale('en', 'US')], welcome: true);
    await tester.tap(find.byKey(WelcomeScreen.languageKey));
    await tester.pumpAndSettle();
    final picker = tester.widget<LanguagePicker>(find.byType(LanguagePicker));
    expect(picker.locales.map((m) => m.tag), ['ar', 'en', 'fa', 'uz', 'kk', 'ky']);
    expect(picker.selected.languageCode, 'en');
    await tester.tap(find.text('Кыргызча'));
    await tester.pumpAndSettle();
    expect(find.byType(LanguagePicker), findsNothing);
    expect(find.text('Al-Madaniyyah колдонмосуна кош келиңиз'), findsOneWidget);
    expect(store.settings.localeTag, 'ky');
  });

  testWidgets('with nothing picked the app changes when the phone does', (tester) async {
    await launch(tester, ProgressStore.memory(), [const Locale('en', 'US')]);
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.ltr);
    tester.platformDispatcher.localesTestValue = [const Locale('fa', 'IR')];
    await tester.pumpAndSettle();
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.rtl);
  });

  testWidgets('a language chosen before stays, whatever the phone\'s is', (tester) async {
    await launch(tester, ProgressStore.memory(settings: const AppSettings(firstRunDone: true, localeTag: 'ar')), [const Locale('kk')]);
    expect(Directionality.of(tester.element(find.byType(MapScreen))), TextDirection.rtl);
  });
}
