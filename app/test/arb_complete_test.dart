// Arabic and English have every text the app shows, with the same blanks
// (tracker P1-13: "No missing keys in ar or en"; a native speaker's reading is
// the other half, IN-08).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/locales.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/tutor/family_session.dart';
import 'package:madaniyyah/tutor/tutor_answers.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = _arb('en'), ar = _arb('ar');

  test('Arabic and English have the same texts', () {
    expect(_keys(ar).difference(_keys(en)), isEmpty, reason: 'in Arabic only');
    expect(_keys(en).difference(_keys(ar)), isEmpty, reason: 'missing in Arabic');
  });

  test('no text is empty, and each fills in the same blanks in both', () {
    for (final k in _keys(en)) {
      if (k == 'familySays') continue; // what the Arabic means: Arabic needs none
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

  final others = mdReadyLanguages.difference({'ar', 'en'});

  for (final lang in others) {
    test('$lang has every text, with the same blanks as English', () {
      final arb = _arb(lang);
      expect(_keys(en).difference(_keys(arb)), isEmpty, reason: 'missing in $lang');
      for (final k in _keys(en)) {
        expect((arb[k] as String).trim(), isNotEmpty, reason: '$lang $k');
        for (final blank in _declared(en, k)) {
          expect(_fills(arb[k] as String, blank), isTrue, reason: '$lang $k uses {$blank}');
        }
      }
    });
  }

  test('every language but Arabic says what each of the tutor\'s family lines means', () {
    final lines = <String>{};
    for (final game in ['teach', 'point', 'palm', 'draw', 'shapes', 'search', 'show']) {
      for (final first in [true, false]) {
        // Every way through a session of up to seven yes or no answers.
        for (var ways = 0; ways < 1 << 7; ways++) {
          final s = FamilySession('ba', game: game, first: first);
          lines.addAll(s.current.map((t) => t.line));
          for (var i = 0; i < 7 && !s.finished; i++) {
            s.answer(ways & (1 << i) == 0 ? FamilyAnswer.yes : FamilyAnswer.no);
            lines.addAll(s.current.map((t) => t.line));
          }
        }
      }
    }
    expect(lines, hasLength(18));
    for (final lang in {...others, 'en'}) {
      final t = lookupL10n(Locale(lang));
      for (final line in lines) {
        expect(t.familySays(line, 'X').trim(), isNotEmpty, reason: '$lang $line');
      }
    }
  });

  test('every letter of the bab, and every answer about teaching, is in every ready language', () async {
    final content = await ContentLibrary.load(rootBundle);
    final answers = await TutorAnswers.load(rootBundle);
    for (final lang in others) {
      for (final section in content.sections) {
        for (final page in section.pages) {
          for (final item in page.items) {
            expect(item.names, contains(lang), reason: '${item.id} in $lang');
          }
        }
      }
      for (final a in answers.suggested) {
        expect(a.question(lang), isNot(a.question('en')), reason: '${a.id} in $lang');
        expect(a.translation(lang), isNot(a.translation('en')), reason: '${a.id} in $lang');
      }
    }
  });
}
