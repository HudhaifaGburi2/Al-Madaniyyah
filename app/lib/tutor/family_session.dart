// The family session, answered with buttons (Hg, 2026-12-23: buttons now, voice
// later). No microphone and no internet. The grown-up says whether the reading was
// right; the tutor never judges it. The same rules as in_family() in
// services/tutor/tutor/replies.py.

enum FamilyAnswer { yes, no, again, stop }

/// A line id for TutorLines.say, with its letter when it has one.
typedef TutorTurn = ({String line, String? letter});

class FamilySession {
  FamilySession(List<String> letters) : letters = List.unmodifiable(letters.toSet().take(5)), assert(letters.isNotEmpty);

  /// The letters to read together, by id: the ones the child has just learned, a row
  /// of the book's page. Page 15's longest row has five.
  final List<String> letters;

  int _reading = 0;
  List<TutorTurn> _current = const [(line: 'fam_hello', letter: null)];

  /// What the tutor says now, in order.
  List<TutorTurn> get current => _current;

  /// True once the goodbye is being said: show no more answer buttons.
  bool get finished => _current.last.line == 'fam_bye' || _current.last.line == 'fam_later';

  /// Did the family get as far as reading together?
  bool get readTogether => _reading > 0;

  void answer(FamilyAnswer answer) {
    if (finished) return;
    final asked = _current.last;
    final yes = answer == FamilyAnswer.yes;
    _current = switch (answer) {
      FamilyAnswer.stop => [_say('fam_bye')],
      FamilyAnswer.again => [asked],
      _ => switch (asked.line) {
        'fam_hello' when !yes => [_say('fam_call')],
        'fam_call' when !yes => [_say('fam_later')],
        'fam_hello' || 'fam_call' => [_say('fam_welcome'), _say('fam_read', letters.first)],
        'fam_read' when !yes => [_say('fam_again', asked.letter)],
        // Right, or tried twice: go on either way.
        'fam_read' || 'fam_again' => [_say('fam_well_done'), _next()],
        _ when !yes => [_say('fam_wait')],
        _ => [_say('fam_bye')],
      },
    };
  }

  TutorTurn _next() => ++_reading < letters.length ? _say('fam_read', letters[_reading]) : _say('fam_draw', letters.last);

  static TutorTurn _say(String line, [String? letter]) => (line: line, letter: letter);
}
