// The tracker's guardrails as tests (tracker.yml: G-01, G-04, G-05, G-06, G-12, G-14).
// Each check is first shown to catch a broken example, then run on the real app.
// A line may opt out with a trailing `// guardrail-ok: <reason>` comment.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'helpers/guardrails.dart';

void main() {
  group('G-01 G-12 G-14: no ads, purchases, tracking or runtime fonts', () {
    test('the check catches a forbidden package', () {
      const bad =
          'name: x\ndependencies:\n  flutter:\n    sdk: flutter\n  google_mobile_ads: ^5.0.0\n'
          'dev_dependencies:\n  google_fonts: ^6.0.0\n';
      expect(forbiddenPackages(bad), ['google_mobile_ads', 'google_fonts']);
    });
    test('the app has none', () {
      expect(forbiddenPackages(File('pubspec.yaml').readAsStringSync()), isEmpty);
    });
    test('the check also catches crash reporters and other telemetry', () {
      const bad =
          'name: x\ndependencies:\n  firebase_crashlytics: ^4.0.0\n  sentry_flutter: ^8.0.0\n  bugsnag_flutter: ^3.0.0\n'
          '  datadog_flutter_plugin: ^2.0.0\n  posthog_flutter: ^4.0.0\n';
      expect(forbiddenPackages(bad), [
        'firebase_crashlytics',
        'sentry_flutter',
        'bugsnag_flutter',
        'datadog_flutter_plugin',
        'posthog_flutter',
      ]);
    });
    test('the check reads every package the app pulls in, not only the ones it names (pubspec.lock)', () {
      const bad =
          'packages:\n  args:\n    dependency: transitive\n  sentry:\n    dependency: transitive\n    version: "8.0.0"\n'
          'sdks:\n  dart: ">=3.0.0"\n';
      expect(forbiddenLockedPackages(bad), ['sentry']);
    });
    test('nothing the app pulls in is one of them', () {
      expect(forbiddenLockedPackages(File('pubspec.lock').readAsStringSync()), isEmpty);
    });
  });

  group('G-04: colours come from tokens', () {
    test('the check catches a literal colour in a screen', () {
      expect(literalColours({'lib/screens/a.dart': 'final c = Color(0xFF123456);'}), ['lib/screens/a.dart:1']);
    });
    test('the app has none, lib/design included; only tokens.dart defines them', () {
      expect(literalColours(appSources(includeDesign: true)..remove('lib/design/tokens.dart')), isEmpty);
    });
  });

  group('G-04: type sizes come from the scale', () {
    test('the check catches a literal font size', () {
      expect(literalFontSizes({'lib/a.dart': 'style.copyWith(fontSize: 15)\nstyle.copyWith(fontSize: md.text.caption.fontSize)'}), [
        'lib/a.dart:1',
      ]);
    });
    test('the app has none; only md_theme.dart sets sizes', () {
      expect(literalFontSizes(appSources(includeDesign: true)..remove('lib/design/md_theme.dart')), isEmpty);
    });
  });

  group('G-05: start and end, never left and right', () {
    test('the check catches left/right layout', () {
      const src =
          'EdgeInsets.only(left: 8)\nAlignment.centerRight\nTextAlign.left\nEdgeInsets.fromLTRB(1, 2, 3, 4)\n'
          'Positioned(left: 4, child: x)\nEdgeInsets.only(top: 6)\nPositioned(left: 0) // guardrail-ok: page coordinates\n';
      expect(leftRightLayout({'lib/a.dart': src}), ['lib/a.dart:1', 'lib/a.dart:2', 'lib/a.dart:3', 'lib/a.dart:4', 'lib/a.dart:5']);
    });
    test('the app has none', () {
      expect(leftRightLayout(appSources(includeDesign: true)), isEmpty);
    });
  });

  group('G-06: no emoji in interface text', () {
    test('the check catches an emoji', () {
      expect(emojiInArb({'app_en.arb': '{"a": "Well done \u{1F31F}", "b": "Find it"}'}), ['app_en.arb: a']);
    });
    test('the translation files have none', () {
      final files = {
        for (final f in Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb')))
          f.path: f.readAsStringSync(),
      };
      expect(files, isNotEmpty);
      expect(emojiInArb(files), isEmpty);
    });
  });
}
