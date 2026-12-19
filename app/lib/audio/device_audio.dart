// What the phone actually plays (tracker P1-07, P1-08). Everything comes from
// files bundled with the app: nothing is fetched and nothing is synthesised, so
// the app sends nothing (G-02) and no text-to-speech stands in for anyone (C-13).
//
// - The reciter: the item's clip for the chosen voice (D-10), or the first voice
//   that has one. Never muted (D-12).
// - Prompts: assets/audio/prompts/<language>/<key>.m4a in the app's language
//   only; a missing file is silence, never another language's voice.
// - Effects: assets/audio/effects/<name>.wav with a light vibration; both
//   follow the parent's Sound effects switch.
import 'package:flutter/foundation.dart';

import '../content/model.dart';
import '../progress/progress_store.dart';
import 'lesson_audio.dart';

enum Haptic { light, medium }

/// The player and the vibration motor, behind an interface so the rules above
/// are tested without a phone. [playAsset] completes when the clip ends or is
/// stopped.
abstract interface class AudioBackend {
  Future<bool> hasAsset(String path);
  Future<void> playAsset(String path);
  Future<void> stopAll();
  Future<void> haptic(Haptic kind);
}

class DeviceLessonAudio implements LessonAudio {
  DeviceLessonAudio({required this.backend, required this.settings, required this.languageCode});

  final AudioBackend backend;
  final ValueListenable<AppSettings> settings;

  /// The language the app is shown in now, such as 'ar' or 'en'.
  final String Function() languageCode;

  static String promptPath(String language, String key) => 'assets/audio/prompts/$language/$key.m4a';
  static String effectPath(SoundEffect effect) => 'assets/audio/effects/${effect.name}.wav';

  static const _haptics = {SoundEffect.right: Haptic.light, SoundEffect.tryAgain: Haptic.light, SoundEffect.stars: Haptic.medium};

  @override
  Future<void> playItem(Item item) async {
    final chosen = item.audio[settings.value.voice];
    for (final path in [?chosen, ...item.audio.values]) {
      if (await backend.hasAsset(path)) return backend.playAsset(path);
    }
  }

  @override
  Future<void> playPrompt(String key) async {
    final path = promptPath(languageCode(), key);
    if (await backend.hasAsset(path)) await backend.playAsset(path);
  }

  @override
  Future<void> playEffect(SoundEffect effect) async {
    if (!settings.value.effectsOn) return;
    final haptic = _haptics[effect];
    if (haptic != null) backend.haptic(haptic);
    final path = effectPath(effect);
    if (await backend.hasAsset(path)) await backend.playAsset(path);
  }

  @override
  Future<void> stop() => backend.stopAll();
}
