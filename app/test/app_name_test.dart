// The app's name under its icon and the languages the phone is told about match
// the app's own text (tracker P0-20 item 8).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/locales.dart';

String _arb(String lang) => (jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map)['appTitle'] as String;

void main() {
  test('Android shows the app title in English, and in Arabic on Arabic phones', () {
    expect(File('android/app/src/main/AndroidManifest.xml').readAsStringSync(), contains('android:label="@string/app_name"'));
    expect(File('android/app/src/main/res/values/strings.xml').readAsStringSync(), contains('<string name="app_name">${_arb('en')}</string>'));
    expect(File('android/app/src/main/res/values-ar/strings.xml').readAsStringSync(), contains('<string name="app_name">${_arb('ar')}</string>'));
  });

  test('Android has a folder for every ready language, so a phone with several opens in its first', () {
    for (final lang in mdReadyLanguages.difference({'en'})) {
      expect(File('android/app/src/main/res/values-$lang/strings.xml').readAsStringSync(), contains('<string name="app_name">${_arb(lang)}</string>'));
    }
  });

  test('the iPhone is told the app speaks every ready language, and shows the English title', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final langs = RegExp(r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>', dotAll: true).firstMatch(plist);
    expect(langs, isNotNull);
    final declared = RegExp(r'<string>([\w-]+)</string>').allMatches(langs!.group(1)!).map((m) => m.group(1)).toSet();
    expect(declared, containsAll(mdReadyLanguages));
    expect(plist, contains('<key>CFBundleDisplayName</key>\n\t<string>${_arb('en')}</string>'));
  });
}
