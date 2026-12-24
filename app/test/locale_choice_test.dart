// Which language the app shows (tracker D-11, P1-09, P0-20 item 3): the
// family's choice, else the phone's, when that language's text is ready and
// reviewed; otherwise English, laid out left to right.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/locales.dart';

void main() {
  String shown({String? chosen, required List<Locale> phone}) => mdAppLocale(chosenTag: chosen, phoneLocales: phone).tag;

  test('an Arabic or English phone gets its own language', () {
    expect(shown(phone: [const Locale('ar', 'SA')]), 'ar');
    expect(shown(phone: [const Locale('en', 'GB')]), 'en');
  });

  test('a Persian, Uzbek, Kazakh or Kyrgyz phone gets its own language', () {
    expect(shown(phone: [const Locale('fa', 'IR')]), 'fa');
    expect(shown(phone: [const Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Latn', countryCode: 'UZ')]), 'uz');
    expect(shown(phone: [const Locale('kk', 'KZ')]), 'kk');
    expect(shown(phone: [const Locale('ky', 'KG')]), 'ky');
  });

  test('a phone in a language that is not ready yet gets English, left to right', () {
    final m = mdAppLocale(phoneLocales: [const Locale('ur')]);
    expect(m.tag, 'en');
    expect(m.direction, TextDirection.ltr);
  });

  test('the first ready language in the phone\'s list wins', () {
    expect(shown(phone: [const Locale('ur'), const Locale('ar')]), 'ar');
  });

  test('the family\'s choice wins over the phone, but only for a ready language', () {
    expect(shown(chosen: 'ar', phone: [const Locale('en')]), 'ar');
    expect(shown(chosen: 'ur', phone: [const Locale('ar')]), 'ar');
  });

  test('Punjabi in Gurmukhi is never shown in Shahmukhi', () {
    expect(mdLocaleFor(const Locale.fromSubtags(languageCode: 'pa', scriptCode: 'Guru')).tag, 'en');
    expect(mdLocaleFor(const Locale('pa', 'IN')).tag, 'en');
    expect(mdLocaleFor(const Locale.fromSubtags(languageCode: 'pa', scriptCode: 'Arab')).tag, 'pa-Arab');
    expect(mdLocaleFor(const Locale('pa', 'PK')).tag, 'pa-Arab');
  });

  test('the picker offers only ready languages, Arabic first', () {
    expect(mdReadyLocales.map((m) => m.tag), ['ar', 'en', 'fa', 'uz', 'kk', 'ky']);
    expect(mdLocales, hasLength(21), reason: 'the others stay listed for when their text is ready');
  });
}
