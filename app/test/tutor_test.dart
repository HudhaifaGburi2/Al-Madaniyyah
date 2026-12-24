import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/tutor/family_session.dart';
import 'package:madaniyyah/tutor/tutor_lines.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TutorLines lines;
  setUpAll(() async => lines = await TutorLines.load(rootBundle));

  test('the tutor calls a boy and a girl by name, in the right form', () {
    expect(lines.say('draw', letter: 'alif', name: 'محمد').text, 'ارْسُمْ حَرْفَ الْأَلِفِ، يَا محمد.');
    expect(lines.say('draw', letter: 'alif', name: 'سارة', girl: true).text, 'ارْسُمِي حَرْفَ الْأَلِفِ، يَا سارة.');
    expect(lines.say('praise', name: 'مُحَمَّد').clips, [
      'assets/audio/tutor/m/praise.1.mp3',
      'assets/audio/tutor/m/names/muhammad.mp3',
      'assets/audio/tutor/m/praise.2.mp3',
    ]);
    expect(lines.say('praise', name: 'سارة', girl: true).clips, [
      'assets/audio/tutor/f/praise.1.mp3',
      'assets/audio/tutor/f/names/sara.mp3',
      'assets/audio/tutor/f/praise.2.mp3',
    ], reason: "a woman's voice for a girl, a man's for a boy");
  });

  test('a name is found however it is typed, and a rare one is only shown', () {
    for (final typed in ['محمد', 'Mohammed', 'مُحَمَّد']) {
      expect(lines.say('praise', name: typed).clips[1], 'assets/audio/tutor/m/names/muhammad.mp3');
    }
    expect(lines.say('praise', name: 'عبد الله').clips[1], contains('/abdullah.mp3'));
    final rare = lines.say('praise', name: 'قطربل');
    expect(rare.text, contains('قطربل'));
    expect(rare.clips, hasLength(2));
  });

  test('without a name the line still reads well', () {
    final s = lines.say('praise');
    expect(s.text, 'بَارَكَ اللَّهُ فِيكَ، أَحْسَنْتَ!');
    expect(s.clips, hasLength(2));
  });

  test('a line or letter that is not in the Qaida does not exist', () {
    expect(() => lines.say('story'), throwsArgumentError);
    expect(() => lines.say('draw', letter: 'x'), throwsArgumentError);
  });

  test('a whole family session: the grown-up reads, the child reads, then one thing together', () {
    final s = FamilySession('ba');
    final heard = <String>[];
    void hear() => heard.add(s.current.map((t) => [t.line, ?t.letter].join(':')).join(' '));
    hear();
    for (final a in 'no yes no no again yes no yes'.split(' ')) {
      s.answer(FamilyAnswer.values.byName(a));
      hear();
    }
    expect(heard, [
      'fam_hello', 'fam_call', 'fam_welcome fam_grown:ba', 'fam_again:ba', 'fam_well_done fam_child:ba',
      'fam_child:ba', 'fam_well_done fam_draw:ba', 'fam_wait', 'fam_well_done fam_thank', //
    ]);
    expect(s.finished, isTrue);
    expect(s.readTogether, isTrue);
  });

  test('every game a lesson names has its words', () {
    for (final game in TeachingMethod.knownFamilyGames) {
      for (final letter in ['ba', 'hamza', 'hamza-mamduda', 'alif-maqsura']) {
        final s = FamilySession(letter, game: game, first: false);
        while (!s.finished) {
          for (final turn in s.current) {
            lines.say(turn.line, letter: turn.letter);
            lines.say(turn.line, letter: turn.letter, name: 'سارة', girl: true);
          }
          s.answer(FamilyAnswer.yes);
        }
      }
    }
  });

  test('every path ends, and every line on it exists', () {
    void walk(List<FamilyAnswer> path) {
      final s = FamilySession('hamza');
      path.forEach(s.answer);
      for (final t in s.current) {
        lines.say(t.line, letter: t.letter, name: 'سارة', girl: true);
      }
      if (s.finished || path.length == 7) return;
      for (final a in FamilyAnswer.values) {
        walk([...path, a]);
      }
    }

    walk([]);
    final alone = FamilySession('ba')..answer(FamilyAnswer.no)..answer(FamilyAnswer.no);
    expect(alone.finished, isTrue);
    expect(alone.readTogether, isFalse);
  });
}
