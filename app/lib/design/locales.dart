// The launch languages. Adding a language = one entry here + app_<code>.arb
// + its voice prompts. No other code changes.
import 'package:flutter/widgets.dart';

import 'tokens.dart';

enum MdScript { arabic, latin, cyrillic, bengali }

enum MdDigits { western, arabicIndic, persian, bengali }

@immutable
class MdLocale {
  const MdLocale({
    required this.locale,
    required this.nativeName,
    required this.englishName,
    required this.direction,
    required this.script,
    this.digits = MdDigits.western,
    this.materialFallback,
  });

  final Locale locale;
  final String nativeName, englishName;
  final TextDirection direction;
  final MdScript script;
  final MdDigits digits;

  /// Flutter ships no Material/Cupertino strings for this locale,
  /// so system widgets borrow this locale's strings. Our own text still comes from the ARB file.
  final Locale? materialFallback;

  bool get isRtl => direction == TextDirection.rtl;

  /// Languages whose every letter is in Cairo (checked against the font files).
  static const _cairo = {'ar', 'en', 'ur', 'fa', 'tr', 'fr', 'id', 'ms', 'sw', 'so', 'uz'};
  static const _tajawal = {'ar', 'en', 'id', 'ms', 'sw', 'so'};

  String get uiFont => _cairo.contains(locale.languageCode)
      ? MdFonts.cairo
      : switch (script) {
          MdScript.arabic => MdFonts.arabic,
          MdScript.bengali => MdFonts.bengali,
          _ => MdFonts.sans,
        };

  String get captionFont => _tajawal.contains(locale.languageCode) ? MdFonts.tajawal : uiFont;

  /// Arabic-script UI text needs more line height for dots and harakat.
  double get lineHeightScale => script == MdScript.arabic ? 1.25 : 1.0;

  String get tag => locale.toLanguageTag();
}

const _rtl = TextDirection.rtl, _ltr = TextDirection.ltr;

/// Order shown in the language picker: Arabic and English first, then by number of learners.
const mdLocales = <MdLocale>[
  MdLocale(locale: Locale('ar'), nativeName: 'العربية', englishName: 'Arabic', direction: _rtl, script: MdScript.arabic),
  MdLocale(locale: Locale('en'), nativeName: 'English', englishName: 'English', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale('ur'),
    nativeName: 'اردو',
    englishName: 'Urdu',
    direction: _rtl,
    script: MdScript.arabic,
    digits: MdDigits.persian,
  ),
  MdLocale(locale: Locale('id'), nativeName: 'Bahasa Indonesia', englishName: 'Indonesian', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale('bn'),
    nativeName: 'বাংলা',
    englishName: 'Bengali',
    direction: _ltr,
    script: MdScript.bengali,
    digits: MdDigits.bengali,
  ),
  MdLocale(locale: Locale('tr'), nativeName: 'Türkçe', englishName: 'Turkish', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale('fa'),
    nativeName: 'فارسی',
    englishName: 'Persian',
    direction: _rtl,
    script: MdScript.arabic,
    digits: MdDigits.persian,
  ),
  MdLocale(locale: Locale('ms'), nativeName: 'Bahasa Melayu', englishName: 'Malay', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale('ha'),
    nativeName: 'Hausa',
    englishName: 'Hausa',
    direction: _ltr,
    script: MdScript.latin,
    materialFallback: Locale('en'),
  ),
  MdLocale(locale: Locale('sw'), nativeName: 'Kiswahili', englishName: 'Swahili', direction: _ltr, script: MdScript.latin),
  MdLocale(locale: Locale('fr'), nativeName: 'Français', englishName: 'French', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale('ps'),
    nativeName: 'پښتو',
    englishName: 'Pashto',
    direction: _rtl,
    script: MdScript.arabic,
    digits: MdDigits.persian,
  ),
  MdLocale(locale: Locale('uz'), nativeName: 'Oʻzbekcha', englishName: 'Uzbek', direction: _ltr, script: MdScript.latin),
  MdLocale(
    locale: Locale.fromSubtags(languageCode: 'pa', scriptCode: 'Arab'),
    nativeName: 'پنجابی',
    englishName: 'Punjabi (Shahmukhi)',
    direction: _rtl,
    script: MdScript.arabic,
    digits: MdDigits.persian,
    materialFallback: Locale('ur'),
  ),
  MdLocale(
    locale: Locale('so'),
    nativeName: 'Soomaali',
    englishName: 'Somali',
    direction: _ltr,
    script: MdScript.latin,
    materialFallback: Locale('en'),
  ),
  MdLocale(locale: Locale('az'), nativeName: 'Azərbaycanca', englishName: 'Azerbaijani', direction: _ltr, script: MdScript.latin),
  MdLocale(locale: Locale('kk'), nativeName: 'Қазақ тілі', englishName: 'Kazakh', direction: _ltr, script: MdScript.cyrillic),
  MdLocale(locale: Locale('ky'), nativeName: 'Кыргызча', englishName: 'Kyrgyz', direction: _ltr, script: MdScript.cyrillic),
  MdLocale(
    locale: Locale('ckb'),
    nativeName: 'کوردیی ناوەندی',
    englishName: 'Kurdish (Sorani)',
    direction: _rtl,
    script: MdScript.arabic,
    digits: MdDigits.arabicIndic,
    materialFallback: Locale('ar'),
  ),
  MdLocale(
    locale: Locale('sd'),
    nativeName: 'سنڌي',
    englishName: 'Sindhi',
    direction: _rtl,
    script: MdScript.arabic,
    materialFallback: Locale('ur'),
  ),
  MdLocale(locale: Locale('ru'), nativeName: 'Русский', englishName: 'Russian', direction: _ltr, script: MdScript.cyrillic),
];

MdLocale mdLocaleFor(Locale l) => _match(l) ?? mdLocales[1]; // English

MdLocale? _match(Locale l) {
  for (final m in mdLocales) {
    if (m.locale.languageCode == l.languageCode && (m.locale.scriptCode == null || m.locale.scriptCode == l.scriptCode)) {
      return m;
    }
  }
  // Punjabi with no script named: only Pakistan writes it in Shahmukhi, the one we ship.
  // Gurmukhi (India) gets English, never another script.
  if (l.languageCode == 'pa' && l.scriptCode == null && l.countryCode == 'PK') {
    return mdLocales.firstWhere((m) => m.locale.languageCode == 'pa');
  }
  return null;
}

/// Languages whose text is complete. Hg asked for the last four before a native speaker
/// has read them (tracker D-27); that reading is still owed before a release (IN-08).
/// The others stay listed in [mdLocales] and show English until they are translated.
const mdReadyLanguages = {'ar', 'en', 'fa', 'uz', 'kk', 'ky'};

bool mdIsReady(MdLocale m) => mdReadyLanguages.contains(m.tag);

/// The languages a family can pick today, Arabic first.
List<MdLocale> get mdReadyLocales => [
  for (final m in mdLocales)
    if (mdIsReady(m)) m,
];

/// The language the app shows: the family's choice, else the first of the
/// phone's languages, when that language is ready; otherwise English.
MdLocale mdAppLocale({String? chosenTag, required List<Locale> phoneLocales}) {
  final candidates = [
    if (chosenTag != null)
      Locale.fromSubtags(languageCode: chosenTag.split('-').first, scriptCode: chosenTag.contains('-') ? chosenTag.split('-')[1] : null),
    ...phoneLocales,
  ];
  for (final l in candidates) {
    final m = _match(l);
    if (m != null && mdIsReady(m)) return m;
  }
  return mdLocales[1]; // English
}

const _digitSets = {MdDigits.arabicIndic: '٠١٢٣٤٥٦٧٨٩', MdDigits.persian: '۰۱۲۳۴۵۶۷۸۹', MdDigits.bengali: '০১২৩৪৫৬৭৮৯'};

/// Writes 0-9 in the locale's own digits (stars, streak days, level numbers).
String mdDigits(Object value, MdLocale l) {
  final s = value.toString();
  final set = _digitSets[l.digits];
  if (set == null) return s;
  return s.replaceAllMapped(RegExp('[0-9]'), (m) => set[int.parse(m[0]!)]);
}
