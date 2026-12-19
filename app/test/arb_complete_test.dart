// Arabic and English have every text the app shows, with the same blanks
// (tracker P1-13: "No missing keys in ar or en"; a native speaker's reading is
// the other half, IN-08).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String lang) => json.decode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) => {
  for (final k in arb.keys)
    if (!k.startsWith('@')) k,
};

/// The blanks declared for [key] in the English file's metadata.
Set<String> _declared(Map<String, dynamic> en, String key) =>
    ((en['@$key'] as Map<String, dynamic>?)?['placeholders'] as Map<String, dynamic>? ?? const {}).keys.toSet();

/// Whether [message] fills in [blank], as {blank} or as {blank, plural|select ...}.
bool _fills(String message, String blank) => RegExp('\\{$blank[,}]').hasMatch(message);

void main() {
  final en = _arb('en'), ar = _arb('ar');

  test('Arabic and English have the same texts', () {
    expect(_keys(ar).difference(_keys(en)), isEmpty, reason: 'in Arabic only');
    expect(_keys(en).difference(_keys(ar)), isEmpty, reason: 'missing in Arabic');
  });

  test('no text is empty, and each fills in the same blanks in both', () {
    for (final k in _keys(en)) {
      expect((en[k] as String).trim(), isNotEmpty, reason: 'en $k');
      expect((ar[k] as String).trim(), isNotEmpty, reason: 'ar $k');
      for (final blank in _declared(en, k)) {
        expect(_fills(en[k] as String, blank), isTrue, reason: 'en $k uses {$blank}');
        expect(_fills(ar[k] as String, blank), isTrue, reason: 'ar $k uses {$blank}');
      }
    }
  });

  test('the privacy line in the parent area promises no more than the policy: a phone backup may copy progress (D-15)', () {
    expect(en['privacyNote'] as String, contains('backup'));
    expect(ar['privacyNote'] as String, contains('النسخة الاحتياطية'));
    expect(en['privacyNote'] as String, isNot(contains('stays on this phone')));
  });
}
