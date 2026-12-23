// Everything the child hears goes through here: the reciter, spoken prompts and
// sound effects. The silent version stands in until the reciters' recordings are
// matched to items (tracker P0-13, C-13); no text-to-speech or outside clips.
import '../content/model.dart';
import 'lines.dart';

enum SoundEffect { tap, right, tryAgain, stars }

abstract interface class LessonAudio {
  /// The reciter saying one Qaida item.
  Future<void> playItem(Item item);

  /// A spoken instruction or feedback line in the UI language, by ARB key.
  Future<void> playPrompt(String key);

  /// A line about one letter or to one child; see lines.dart.
  Future<void> playLine(SpokenLine line);

  /// Clips of one spoken sentence, in order; one that is not in the app yet is skipped.
  Future<void> playClips(List<String> paths);

  /// Is this clip in the app? The tutor's sentences are recorded later than the screens.
  Future<bool> hasClip(String path);

  /// A short effect. A parent setting may mute effects, never the reciter.
  Future<void> playEffect(SoundEffect effect);

  /// Stops whatever is playing, so nothing plays over the next sound.
  Future<void> stop();
}

class SilentLessonAudio implements LessonAudio {
  const SilentLessonAudio();

  @override
  Future<void> playItem(Item item) async {}

  @override
  Future<void> playPrompt(String key) async {}

  @override
  Future<void> playLine(SpokenLine line) async {}

  @override
  Future<void> playClips(List<String> paths) async {}

  @override
  Future<bool> hasClip(String path) async => false;

  @override
  Future<void> playEffect(SoundEffect effect) async {}

  @override
  Future<void> stop() async {}
}
