// Lines said about one letter or to one child, such as "Where is Alif?" and
// "Draw Alif, Yusuf". A plain prompt (prompts.dart) is one fixed recording; a line
// is looked for in this order, and the first that exists is played:
//
// 1. in Arabic, the tutor's own clips, with the child's name when it was recorded
//    (lib/tutor/tutor_lines.dart);
// 2. a recording for this letter: assets/audio/lines/<language>/<key>_<item id>.m4a;
// 3. one recording for every letter: assets/audio/lines/<language>/<key>.m4a;
// 4. the older fixed prompt for the same moment, if there is one.
//
// With none of them it is silence, and the words are on the screen. The basmala is
// the sheikh's own recording, always Arabic: assets/audio/lines/ar/basmala.m4a (or .mp3).
import 'package:flutter/foundation.dart';

import '../content/model.dart';
import '../tutor/tutor_lines.dart';

enum LineKey {
  basmala(null),
  findLetter('stepFindIt'),
  sameLetter('stepListen'),
  drawLetter('stepTraceIt'),
  praiseDraw('feedbackRight');

  const LineKey(this.fallbackPrompt);
  final String? fallbackPrompt;
}

@immutable
class SpokenLine {
  const SpokenLine(this.key, {this.item, this.childName = '', this.girl = false});
  final LineKey key;
  final Item? item;

  /// The nickname typed at the gate; empty when there is none.
  final String childName;
  final bool girl;

  @override
  String toString() => [key.name, ?item?.id, if (childName.isNotEmpty) childName].join(':');
}

/// The words shown while [LineKey.basmala] is heard, in the Mushaf's spelling.
const basmalaText = 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ';

extension TutorSpeechFor on TutorLines {
  /// The tutor's own words for [line], or null when it has none.
  TutorSpeech? speechFor(SpokenLine line) {
    final id = switch (line.key) {
      LineKey.basmala => null,
      LineKey.findLetter => 'find',
      LineKey.sameLetter => 'same_letter',
      LineKey.drawLetter => 'draw',
      LineKey.praiseDraw => 'praise',
    };
    return id == null ? null : say(id, letter: line.item?.letter, name: line.childName, girl: line.girl);
  }
}
