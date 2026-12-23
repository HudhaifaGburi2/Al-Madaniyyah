// Checks behind test/guardrails_test.dart. Each returns the places that break
// a rule, so a failing test names the file and line to fix.
import 'dart:convert';
import 'dart:io';

const _optOut = '// guardrail-ok:';

/// Dart files under lib/, keyed by path. Generated translations are skipped;
/// lib/design (where tokens are defined) is skipped unless [includeDesign].
Map<String, String> appSources({bool includeDesign = false}) => {
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') &&
            !f.path.startsWith('lib/l10n/') &&
            (includeDesign || !f.path.startsWith('lib/design/')))
          f.path: f.readAsStringSync(),
    };

/// Ads, purchases, analytics, tracking, crash-reporting and other telemetry
/// SDKs, and runtime font download.
final _forbidden = RegExp(
  r'(^|_)(ads?|admob|ad_?mob|in_app_purchase|purchases|billing|revenue_?cat|iap|analytics|tracking|'
  r'appsflyer|adjust|branch|mixpanel|amplitude|segment|facebook|meta_sdk|unity_ads|applovin|ironsource|'
  r'crashlytics|sentry|bugsnag|datadog|newrelic|new_relic|instabug|appcenter|app_center|posthog|smartlook|'
  r'uxcam|appmetrica|clarity|hotjar|heap|flurry|kochava|singular|embrace|raygun|rollbar|logrocket|'
  r'dynatrace|appdynamics|onesignal|google_fonts)(_|$)',
);

List<String> forbiddenPackages(String pubspec) {
  final found = <String>[];
  var inDeps = false;
  for (final line in const LineSplitter().convert(pubspec)) {
    if (RegExp(r'^\S').hasMatch(line)) {
      inDeps = RegExp(r'^(dependencies|dev_dependencies|dependency_overrides):').hasMatch(line);
      continue;
    }
    final m = RegExp(r'^  ([a-z0-9_]+):').firstMatch(line);
    if (inDeps && m != null && _forbidden.hasMatch(m[1]!)) found.add(m[1]!);
  }
  return found;
}

/// The same check over every package in pubspec.lock, including the ones the
/// app's own packages pull in.
List<String> forbiddenLockedPackages(String lock) {
  final found = <String>[];
  var inPackages = false;
  for (final line in const LineSplitter().convert(lock)) {
    if (RegExp(r'^\S').hasMatch(line)) {
      inPackages = line.startsWith('packages:');
      continue;
    }
    final m = RegExp(r'^  ([a-z0-9_]+):$').firstMatch(line);
    if (inPackages && m != null && _forbidden.hasMatch(m[1]!)) found.add(m[1]!);
  }
  return found;
}

List<String> _scan(Map<String, String> sources, List<RegExp> patterns) {
  final hits = <String>[];
  for (final MapEntry(key: path, value: src) in sources.entries) {
    final lines = const LineSplitter().convert(src);
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.contains(_optOut)) continue;
      if (patterns.any((p) => p.hasMatch(line))) hits.add('$path:${i + 1}');
    }
  }
  return hits;
}

List<String> literalColours(Map<String, String> sources) => _scan(sources, [
      RegExp(r'\bColor\(0x'),
      RegExp(r'\bColor\.fromA?RGBO?\('),
      RegExp(r'\bColors\.(?!transparent\b)[a-z]'),
    ]);

List<String> literalFontSizes(Map<String, String> sources) => _scan(sources, [RegExp(r'\bfontSize:\s*[0-9]')]);

List<String> leftRightLayout(Map<String, String> sources) => _scan(sources, [
      RegExp(r'EdgeInsets\.only\([^)]*\b(left|right):'),
      RegExp(r'EdgeInsets\.fromLTRB\('),
      RegExp(r'\bAlignment\.(top|center|bottom)(Left|Right)\b'),
      RegExp(r'\bTextAlign\.(left|right)\b'),
      RegExp(r'\bPositioned\([^)]*\b(left|right):'),
      RegExp(r'BorderRadius\.only\([^)]*\b(top|bottom)(Left|Right):'),
    ]);

final _emoji = RegExp(r'[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}]', unicode: true);

List<String> emojiInArb(Map<String, String> arbFiles) {
  final hits = <String>[];
  for (final MapEntry(key: path, value: src) in arbFiles.entries) {
    final map = json.decode(src) as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in map.entries) {
      if (!key.startsWith('@') && value is String && _emoji.hasMatch(value)) hits.add('$path: $key');
    }
  }
  return hits;
}
