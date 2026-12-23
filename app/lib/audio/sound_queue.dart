// Sounds in a level play one after another, never two at once (tracker P0-20
// item 5, D-12: nothing covers the reciter). Each new sequence first stops what
// is playing, and a sequence that was cut off plays nothing more, even though
// its sound's future completes when the player stops.
import '../content/model.dart';
import 'lesson_audio.dart';
import 'lines.dart';

/// One sound to play: the reciter saying an item, a spoken prompt, or an effect.
class Sound {
  const Sound._(this._playOn, this._name);
  Sound.item(Item item) : this._((a) => a.playItem(item), 'item:${item.text}');
  Sound.prompt(String key) : this._((a) => a.playPrompt(key), 'prompt:$key');
  Sound.line(SpokenLine line) : this._((a) => a.playLine(line), 'line:$line');
  Sound.clips(List<String> paths) : this._((a) => a.playClips(paths), 'clips:${paths.join('+')}');
  Sound.effect(SoundEffect effect) : this._((a) => a.playEffect(effect), 'effect:${effect.name}');

  final Future<void> Function(LessonAudio audio) _playOn;
  final String _name;

  @override
  String toString() => _name;
}

class SoundQueue {
  SoundQueue(this.audio);
  final LessonAudio audio;
  int _turn = 0;

  /// Stops whatever is playing, then plays [sounds] in order. A later [play] or
  /// [stop] cancels the sounds not yet started.
  Future<void> play(List<Sound> sounds) async {
    final turn = ++_turn;
    await audio.stop();
    for (final s in sounds) {
      if (turn != _turn) return;
      await s._playOn(audio);
    }
  }

  /// Stops whatever is playing and cancels the rest of its sequence.
  Future<void> stop() {
    _turn++;
    return audio.stop();
  }
}
