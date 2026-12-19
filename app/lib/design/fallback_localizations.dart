// Flutter has no Material and/or Cupertino strings for ckb, sd, ha, so, ps, pa-Arab, and its
// widgets layer only treats ar/fa/he/ps/ur as right-to-left. These delegates fix both.
// List them BEFORE the Global* delegates: Flutter uses the first delegate that supports a locale.
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'locales.dart';

/// The locale whose system strings to borrow, or null when Flutter's own delegate is fine.
Locale? _fallbackFor(Locale l, LocalizationsDelegate<dynamic> global) {
  final m = mdLocaleFor(l);
  if (m.locale.languageCode != l.languageCode) return null; // not one of ours
  if (m.materialFallback != null) return m.materialFallback;
  if (global.isSupported(l)) return null;
  return m.isRtl ? const Locale('ar') : const Locale('en'); // e.g. Cupertino has no Pashto
}

class _MdMaterialFallback extends LocalizationsDelegate<MaterialLocalizations> {
  const _MdMaterialFallback();
  @override
  bool isSupported(Locale l) => _fallbackFor(l, GlobalMaterialLocalizations.delegate) != null;
  @override
  Future<MaterialLocalizations> load(Locale l) =>
      GlobalMaterialLocalizations.delegate.load(_fallbackFor(l, GlobalMaterialLocalizations.delegate)!);
  @override
  bool shouldReload(_) => false;
}

class _MdCupertinoFallback extends LocalizationsDelegate<CupertinoLocalizations> {
  const _MdCupertinoFallback();
  @override
  bool isSupported(Locale l) => _fallbackFor(l, GlobalCupertinoLocalizations.delegate) != null;
  @override
  Future<CupertinoLocalizations> load(Locale l) =>
      GlobalCupertinoLocalizations.delegate.load(_fallbackFor(l, GlobalCupertinoLocalizations.delegate)!);
  @override
  bool shouldReload(_) => false;
}

/// Gives the right text direction for every launch locale, from [mdLocales].
class _MdWidgetsDirection extends LocalizationsDelegate<WidgetsLocalizations> {
  const _MdWidgetsDirection();
  @override
  bool isSupported(Locale l) => mdLocaleFor(l).locale.languageCode == l.languageCode;
  @override
  Future<WidgetsLocalizations> load(Locale l) => GlobalWidgetsLocalizations.delegate
      .load(mdLocaleFor(l).isRtl ? const Locale('ar') : const Locale('en'));
  @override
  bool shouldReload(_) => false;
}

const mdFallbackDelegates = <LocalizationsDelegate<dynamic>>[
  _MdWidgetsDirection(),
  _MdMaterialFallback(),
  _MdCupertinoFallback(),
];
