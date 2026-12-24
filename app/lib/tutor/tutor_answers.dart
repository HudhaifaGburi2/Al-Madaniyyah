// What the tutor can answer a grown-up: texts from the book, bundled with the app
// (written in services/tutor/tutor/answers.py). The AI on our server only picks which
// one fits a question. The app shows only texts it holds, so whatever the server or
// the AI sends back, nothing outside the Qaida can appear.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

class TutorAnswer {
  TutorAnswer._(Map<String, dynamic> json)
    : id = json['id'] as String,
      page = json['page'] as int?,
      suggested = json['suggest'] as bool,
      _ask = (json['ask'] as Map).cast<String, String>(),
      _text = (json['text'] as Map).cast<String, String>();

  final String id;

  /// The page of the book it is copied from; null when the app says it, not the book.
  final int? page;

  /// Shown as a ready question, which needs no internet.
  final bool suggested;
  final Map<String, String> _ask, _text;

  String question(String language) => _ask[language] ?? _ask['en']!;

  /// The book's own words.
  String get arabic => _text['ar']!;

  /// Our translation, for a grown-up who does not read Arabic; English when there is none.
  String translation(String language) => _text[language] ?? _text['en']!;
}

class TutorAnswers {
  TutorAnswers.fromJson(String source)
    : _byId = {
        for (final x in jsonDecode(source) as List) (x as Map<String, dynamic>)['id'] as String: TutorAnswer._(x),
      };

  static const asset = 'assets/tutor/answers.json';

  static Future<TutorAnswers> load([AssetBundle? bundle]) async =>
      TutorAnswers.fromJson(await (bundle ?? rootBundle).loadString(asset));

  final Map<String, TutorAnswer> _byId;
  TutorAnswer? operator [](String id) => _byId[id];
  List<TutorAnswer> get suggested => [
    for (final a in _byId.values)
      if (a.suggested) a,
  ];
}

/// The tutor cannot be reached: no internet, no server, or its daily limit is used up.
class TutorAway implements Exception {
  const TutorAway();
}

/// Asks which text answers a question: its id, "outside" or "unclear".
typedef AskTutor = Future<String> Function(String question);

/// Set when the app is built: --dart-define=TUTOR_URL=https://...
/// Without it only the ready questions work.
const tutorUrl = String.fromEnvironment('TUTOR_URL');

/// Test builds only, --dart-define=TUTOR_TEST=true: "Ask the tutor" has a field for
/// the server's address, used until the app is closed. Never set it for a release.
const tutorTest = bool.fromEnvironment('TUTOR_TEST');
String testTutorUrl = tutorUrl;

/// What a tester typed, as an address: "tutor.example.com/" is https://tutor.example.com
String tutorAddress(String typed) {
  final t = typed.trim();
  return t.isEmpty || t.contains('://') ? t : 'https://$t';
}

Future<String> askTestTutorServer(String question) =>
    askTutorServer(question, url: tutorAddress(testTutorUrl), plainHttp: true);

/// Sends the question's text and nothing else.
Future<String> askTutorServer(String question, {String url = tutorUrl, bool plainHttp = false}) async {
  final base = Uri.tryParse(url);
  // A released app sends the question over https only. A test build may use http, for a
  // server that has no domain yet.
  final allowed = base?.scheme == 'https' || (plainHttp && base?.scheme == 'http');
  if (base == null || !allowed) throw const TutorAway();
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    return await () async {
      final request = await client.postUrl(base.resolve('/v1/parent/ask'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'question': question}));
      final response = await request.close();
      final body = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) throw const TutorAway();
      return (jsonDecode(body) as Map<String, dynamic>)['answer'] as String;
    }().timeout(const Duration(seconds: 12));
  } on Object {
    throw const TutorAway();
  } finally {
    client.close(force: true);
  }
}
