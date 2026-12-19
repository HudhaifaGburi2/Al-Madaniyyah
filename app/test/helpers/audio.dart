import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/model.dart';

/// Remembers what the app asked to play, so tests can check the child hears it,
/// and in what order (nothing should play over anything else).
class RecordingAudio implements LessonAudio {
  final items = <String>[];
  final prompts = <String>[];
  final effects = <SoundEffect>[];

  /// Everything in order: 'item:بَ', 'prompt:stepListen', 'effect:right', 'stop'.
  final log = <String>[];

  @override
  Future<void> playItem(Item item) async {
    items.add(item.text);
    log.add('item:${item.text}');
  }

  @override
  Future<void> playPrompt(String key) async {
    prompts.add(key);
    log.add('prompt:$key');
  }

  @override
  Future<void> playEffect(SoundEffect effect) async {
    effects.add(effect);
    log.add('effect:${effect.name}');
  }

  @override
  Future<void> stop() async => log.add('stop');
}
