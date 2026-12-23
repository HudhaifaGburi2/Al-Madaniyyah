// The phone's player for DeviceLessonAudio: one just_audio player (MIT licence;
// plays bundled files only and sends nothing) for voices and effects, so two of
// them can never sound at once, and a second one only for a button's 50ms tap.
// A clip that cannot be played is silence, never a crash in a level.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import 'device_audio.dart';
import 'lesson_audio.dart';

AudioBackend phoneAudio() => JustAudioBackend();

class JustAudioBackend implements AudioBackend {
  final AudioPlayer _player = AudioPlayer();
  final AudioPlayer _taps = AudioPlayer();

  /// Loads a sound before the first one is asked for, so that one is not late.
  JustAudioBackend() {
    _ready(_player);
    _ready(_taps);
  }

  Future<void> _ready(AudioPlayer player) async {
    try {
      await player.setAsset(DeviceLessonAudio.effectPath(SoundEffect.tap));
    } on Exception catch (e) {
      debugPrint('No sound yet: $e'); // or a first sound came sooner
    }
  }

  Set<String>? _assets;

  /// Bumped by every play and stop, so a clip that was cut off does not pause
  /// the clip that replaced it.
  int _turn = 0;

  @override
  Future<bool> hasAsset(String path) async {
    final assets = _assets ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    return assets.contains(path);
  }

  @override
  Future<void> playAsset(String path) => _play(path, () => _player.setAsset(path));

  @override
  Future<void> playFile(String path) => _play(path, () => _player.setFilePath(path));

  Future<void> _play(String path, Future<Duration?> Function() load) async {
    final turn = ++_turn;
    try {
      await load();
      if (turn != _turn) return;
      await _player.play(); // completes when the clip ends or is stopped
      // A clip that ended on its own leaves the player "playing"; pause it so the
      // next play() starts the next clip instead of returning at once.
      if (turn == _turn) await _player.pause();
    } on PlayerInterruptedException {
      // Another clip or a stop came first: nothing to do.
    } on Exception catch (e) {
      debugPrint('Could not play $path: $e');
    }
  }

  @override
  Future<void> playOver(String path) async {
    try {
      await _taps.setAsset(path);
      await _taps.seek(Duration.zero);
      await _taps.play();
      await _taps.pause();
    } on PlayerInterruptedException {
      // A newer tap came first.
    } on Exception catch (e) {
      debugPrint('Could not play $path: $e');
    }
  }

  /// Pauses rather than stops: stop() gives the phone's decoder back, and the next
  /// letter would wait while a new one starts.
  @override
  Future<void> stopAll() async {
    _turn++;
    await _player.pause();
  }

  @override
  Future<void> haptic(Haptic kind) => switch (kind) {
    Haptic.light => HapticFeedback.lightImpact(),
    Haptic.medium => HapticFeedback.mediumImpact(),
  };
}
