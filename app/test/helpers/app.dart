// Pumps a widget inside the app's theme, translations and text direction.
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/fallback_localizations.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/design/md_theme.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

const ar = Locale('ar'), en = Locale('en');

Widget mdHarness(Widget child, {Locale locale = en, Brightness brightness = Brightness.light}) =>
    mdApp(Scaffold(body: Center(child: child)), locale: locale, brightness: brightness);

/// The app's MaterialApp around a whole screen.
Widget mdApp(Widget home, {Locale locale = en, Brightness brightness = Brightness.light}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: mdLocales.map((m) => m.locale),
      localizationsDelegates: const [
        ...mdFallbackDelegates,
        L10n.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      theme: buildMdTheme(brightness: brightness, locale: mdLocaleFor(locale)),
      home: home,
    );

Future<void> pumpMd(WidgetTester tester, Widget child, {Locale locale = en, Brightness brightness = Brightness.light, bool settle = true}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(mdHarness(child, locale: locale, brightness: brightness));
  if (settle) await tester.pumpAndSettle();
}
