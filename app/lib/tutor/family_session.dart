// The family session, answered with buttons (Hg, 2026-12-23: buttons now, voice
// later). The fourth step of a letter: the grown-up reads it, the child reads it, then
// they do one thing together. No microphone and no internet. The grown-up says whether
// the reading was right; the tutor never judges it. services/tutor has its own, longer
// session for a live voice (in_family() in replies.py), with the same lines.

enum FamilyAnswer { yes, no, again, stop }

enum FamilyTurn { child, grownUp, together }

/// A line id for TutorLines.say, with its letter when it has one.
typedef TutorTurn = ({String line, String? letter});

class FamilySession {
  FamilySession(this.letter, {this.game = 'draw', bool first = true}) : _current = [(line: first ? 'fam_hello' : 'fam_next', letter: null)];

  /// The letter the child has just learned, by id.
  final String letter;

  /// What the family does together after reading, such as 'teach' for the line fam_teach.
  final String game;

  /// Played with all the letters the child knows here; the others are about [letter].
  static const withAll = {'teach', 'point', 'palm'};

  static const _steps = 3;
  int _done = 0;
  List<TutorTurn> _current;

  /// What the tutor says now, in order.
  List<TutorTurn> get current => _current;

  /// Is a grown-up being asked for?
  bool get asksWhoIsHere => const {'fam_hello', 'fam_next', 'fam_call'}.contains(_current.last.line);

  /// Are all the known letters on the screen, not only [letter]?
  bool get showsAll => _done == _steps - 1 && withAll.contains(game);

  /// Who acts now. The grown-up always presses the answer.
  FamilyTurn get turn => switch (_current.last.line) {
    'fam_child' || 'fam_teach' || 'fam_palm' || 'fam_show' => FamilyTurn.child,
    'fam_grown' || 'fam_point' => FamilyTurn.grownUp,
    _ => FamilyTurn.together,
  };

  /// How far the session has come, from 0 to 1.
  double get progress => finished ? 1 : _done / _steps;

  /// True once the goodbye is being said: show no more answer buttons.
  bool get finished => _current.last.line == 'fam_thank' || _current.last.line == 'fam_later';

  /// Did the family read together?
  bool get readTogether => _done > 0;

  void answer(FamilyAnswer answer) {
    if (finished) return;
    final asked = _current.last;
    final yes = answer == FamilyAnswer.yes;
    _current = switch (answer) {
      FamilyAnswer.stop => [_say('fam_thank')],
      FamilyAnswer.again => [asked],
      _ => switch (asked.line) {
        'fam_hello' || 'fam_next' when !yes => [_say('fam_call')],
        'fam_call' when !yes => [_say('fam_later')],
        'fam_hello' || 'fam_next' || 'fam_call' => [_say('fam_welcome'), _say('fam_grown', letter)],
        'fam_grown' || 'fam_child' when !yes => [_say('fam_again', letter)],
        // Right, or tried twice: go on either way.
        'fam_grown' || 'fam_child' || 'fam_again' => [_say('fam_well_done'), _next()],
        _ when !yes => [_say('fam_wait')],
        _ => _end(),
      },
    };
  }

  TutorTurn _next() => ++_done == 1 ? _say('fam_child', letter) : _say('fam_$game', withAll.contains(game) ? null : letter);

  List<TutorTurn> _end() {
    _done = _steps;
    return [_say('fam_well_done'), _say('fam_thank')];
  }

  static TutorTurn _say(String line, [String? letter]) => (line: line, letter: letter);
}
