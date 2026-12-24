// What the phone actually plays (tracker P1-07, P1-08). Everything comes from
// files bundled with the app: nothing is fetched and nothing is synthesised, so
// the app sends nothing (G-02) and no text-to-speech stands in for anyone (C-13).
//
// - The reciter: the item's clip for the chosen voice (D-10), or the first voice
//   that has one. Never muted (D-12).
// - Prompts: in the tutor's voice for this child, a man's for a boy and a woman's for
//   a girl (assets/audio/tutor/<m or f>/prompts/<language>/<key>.mp3), or else the plain
//   assets/audio/prompts/<language>/<key>.m4a, in the app's language.
//   When that recording is missing, the English voice says it, while the
//   screen shows the words in the app's language (tracker P2-06); when English
//   is missing too, it is silence. No other language stands in.
// - Effects: assets/audio/effects/<name>.wav with the design system's
//   vibration (medium on right and stars, none on try again); both follow the
//   parent's Sound effects switch.
// - A button's soft tap: on its own channel, so it never cuts the reciter or a
//   prompt and a stop between steps never cuts it.
import 'package:flutter/foundation.dart';

import '../content/model.dart';
import '../progress/progress_store.dart';
import '../tutor/tutor_lines.dart';
import 'lesson_audio.dart';
import 'lines.dart';

enum Haptic { light, medium }

/// The player and the vibration motor, behind an interface so the rules above
/// are tested without a phone. [playAsset] completes when the clip ends or is
/// stopped.
abstract interface class AudioBackend {
  Future<bool> hasAsset(String path);
  Future<void> playAsset(String path);

  /// A clip saved on the phone, such as a line with the child's name.
  Future<void> playFile(String path);

  /// A very short sound on a channel of its own: it stops nothing and
  /// [stopAll] does not stop it.
  Future<void> playOver(String path);

  /// Stops what [playAsset] is playing.
  Future<void> stopAll();
  Future<void> haptic(Haptic kind);
}

class DeviceLessonAudio implements LessonAudio {
  DeviceLessonAudio({required this.backend, required this.settings, required this.languageCode, this.tutorLines, this.girl});

  final AudioBackend backend;
  final ValueListenable<AppSettings> settings;

  /// The language the app is shown in now, such as 'ar' or 'en'.
  final String Function() languageCode;

  /// The tutor's sentences and their clips (Arabic); null leaves the plain recordings.
  final TutorLines? tutorLines;

  /// Whether a girl is learning now, for the voice that speaks to her.
  final bool Function()? girl;

  static String promptPath(String language, String key) => 'assets/audio/prompts/$language/$key.m4a';
  static String effectPath(SoundEffect effect) => 'assets/audio/effects/${effect.name}.wav';

  static const _haptics = {SoundEffect.right: Haptic.medium, SoundEffect.stars: Haptic.medium};

  @override
  Future<void> playItem(Item item) async {
    final chosen = item.audio[settings.value.voice];
    for (final path in [?chosen, ...item.audio.values]) {
      if (await backend.hasAsset(path)) return backend.playAsset(path);
    }
  }

  @override
  Future<void> playPrompt(String key) async {
    for (final language in {languageCode(), 'en'}) {
      for (final path in [TutorLines.promptPath(language, key, girl: girl?.call() ?? false), promptPath(language, key)]) {
        if (await backend.hasAsset(path)) return backend.playAsset(path);
      }
    }
  }

  @override
  Future<void> playLine(SpokenLine line) async {
    final language = line.key == LineKey.basmala ? 'ar' : languageCode();
    final speech = language == 'ar' ? tutorLines?.speechFor(line) : null;
    if (speech != null && await hasClip(speech.clips.first)) return playClips(speech.clips);
    final item = line.item;
    for (final name in [if (item != null) '${line.key.name}_${item.letter}', line.key.name]) {
      for (final type in const ['m4a', 'mp3']) {
        final path = 'assets/audio/lines/$language/$name.$type';
        if (await hasClip(path)) return backend.playAsset(path);
      }
    }
    final prompt = line.key.fallbackPrompt;
    if (prompt != null) await playPrompt(prompt);
  }

  @override
  Future<bool> hasClip(String path) => backend.hasAsset(path);

  /// Counts the stops, so a sentence cut short does not go on with its next clip.
  int _stops = 0;

  @override
  Future<void> playClips(List<String> paths) async {
    final turn = _stops;
    for (final path in paths) {
      if (turn != _stops) return;
      if (await hasClip(path) && turn == _stops) await backend.playAsset(path);
    }
  }

  /// The soft tap of a released ChunkyButton (wired through MdButtonSound). The
  /// button gives its own light vibration.
  Future<void> buttonTap() async {
    if (!settings.value.effectsOn) return;
    final path = effectPath(SoundEffect.tap);
    if (await backend.hasAsset(path)) await backend.playOver(path);
  }

  @override
  Future<void> playEffect(SoundEffect effect) async {
    if (effect == SoundEffect.tap) return buttonTap();
    if (!settings.value.effectsOn) return;
    final haptic = _haptics[effect];
    if (haptic != null) backend.haptic(haptic);
    final path = effectPath(effect);
    if (await backend.hasAsset(path)) await backend.playAsset(path);
  }

  @override
  Future<void> stop() {
    _stops++;
    return backend.stopAll();
  }
}
