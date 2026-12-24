// Every sentence the tutor can say, written in advance from the Qaida and kept in
// services/tutor/tutor/lines.py; assets/tutor/lines.json is made from it. The app
// has no other source of tutor speech, so nothing outside the Qaida can be said.
import 'dart:convert';

import 'package:flutter/services.dart';

/// One line to say: the words to show, and the clips to play in this order.
/// A clip that is not in the app yet is silence, with the words still on screen.
class TutorSpeech {
  const TutorSpeech(this.text, this.clips);
  final String text;
  final List<String> clips;
}

class TutorLines {
  TutorLines.fromJson(String source, {String names = '{}'})
    : _lines = (jsonDecode(source) as Map<String, dynamic>),
      _names = (jsonDecode(names) as Map).cast<String, String>();

  static const asset = 'assets/tutor/lines.json';
  static const clipFolder = 'assets/audio/tutor/';

  /// One of the app's own prompts in the tutor's voice: a man's for a boy, a woman's for a girl.
  static String promptPath(String language, String key, {required bool girl}) =>
      '$clipFolder${girl ? 'f' : 'm'}/prompts/$language/$key.mp3';

  static const namesAsset = 'assets/tutor/names.json';

  static Future<TutorLines> load([AssetBundle? bundle]) async {
    final from = bundle ?? rootBundle;
    return TutorLines.fromJson(await from.loadString(asset), names: await from.loadString(namesAsset));
  }

  final Map<String, dynamic> _lines;

  /// Spelling of a common name -> its recording.
  final Map<String, String> _names;

  /// Throws an [ArgumentError] for a line or letter that does not exist.
  TutorSpeech say(String id, {String? letter, String? name, bool girl = false}) {
    final key = [id, girl ? 'f' : 'm', ?letter].join('.');
    final line = _lines[key] as Map<String, dynamic>?;
    if (line == null) throw ArgumentError('No tutor line $key');
    final called = (name ?? '').trim();
    final nameFile = _names[spelling(called)];
    final clips = [
      for (final c in line['clips'] as List)
        if (!(c as String).contains('{name}'))
          '$clipFolder$c'
        else if (nameFile != null)
          clipFolder + c.replaceFirst('{name}', nameFile),
    ];
    final text = called.isEmpty ? line['text'] as String : (line['named'] as String).replaceFirst('{name}', called);
    return TutorSpeech(text, clips);
  }

  /// One form for the ways a family may type the same name: the same rule as
  /// spelling() in services/tutor/tutor/names.py.
  static String spelling(String name) => name
      .replaceAll(RegExp('[\u0610-\u061a\u064b-\u065f\u0670\u0640]'), '')
      .toLowerCase()
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r"[\s\-']"), '');
}
