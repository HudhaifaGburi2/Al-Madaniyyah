import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/model.dart';

/// Remembers what the app asked to play, so tests can check the child hears it.
class RecordingAudio implements LessonAudio {
  final items = <String>[];
  final prompts = <String>[];
  final effects = <SoundEffect>[];

  @override
  Future<void> playItem(Item item) async => items.add(item.text);

  @override
  Future<void> playPrompt(String key) async => prompts.add(key);

  @override
  Future<void> playEffect(SoundEffect effect) async => effects.add(effect);
}
