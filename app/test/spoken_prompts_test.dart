// Every line the app speaks is a fixed recording per language (tracker P1-08,
// G-07): it must be in the list of spoken prompts, which is also the recording
// script, and exist in Arabic and English with nothing filled in at run time.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/lines.dart';
import 'package:madaniyyah/audio/prompts.dart';

void main() {
  final arbs = {
    for (final lang in ['en', 'ar']) lang: jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>,
  };
  final sources = {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) f.path: f.readAsStringSync(),
  };

  test('every prompt the app plays is on the list, named by a literal key', () {
    final call = RegExp(r'''(?:playPrompt|Sound\.prompt)\(([^)]*)\)''');
    final used = <String>{};
    for (final MapEntry(key: path, value: src) in sources.entries) {
      if (path.contains('lib/audio/')) continue; // the interface and the queue pass keys through
      for (final m in call.allMatches(src)) {
        final arg = m.group(1)!.trim();
        final literal = RegExp(r"^'(\w+)'$").firstMatch(arg);
        expect(literal, isNotNull, reason: '$path: $arg must be a literal prompt key');
        used.add(literal!.group(1)!);
      }
    }
    used.addAll([for (final l in LineKey.values) ?l.fallbackPrompt]); // played when a line has no recording of its own
    expect(used.difference(spokenPrompts), isEmpty, reason: 'played but not on the list');
    expect(spokenPrompts.difference(used).difference(sayItPrompts), isEmpty, reason: 'on the list but never played');
  });

  test('each spoken prompt has Arabic and English text with no placeholders', () {
    for (final key in spokenPrompts) {
      for (final MapEntry(key: lang, value: arb) in arbs.entries) {
        final text = arb[key];
        expect(text, isA<String>(), reason: '$key is missing in $lang');
        expect((text as String).contains('{'), isFalse, reason: '$key in $lang has a placeholder; a recording cannot fill it');
      }
    }
  });

  test('the recording script lists every prompt with its text', () {
    final script = File('../docs/prompt-recording-script.md').readAsStringSync();
    for (final key in spokenPrompts) {
      expect(script, contains('`$key`'));
      expect(script, contains(arbs['ar']![key] as String));
      expect(script, contains(arbs['en']![key] as String));
    }
  });
}
