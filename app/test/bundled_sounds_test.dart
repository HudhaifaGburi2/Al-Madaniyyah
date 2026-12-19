// Every effect the app can play is bundled, and the folders for the spoken
// prompts are part of the app, so dropping recordings in is all it takes
// (tracker P1-07, P1-08).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/device_audio.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each sound effect is in the app bundle', () async {
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    for (final e in SoundEffect.values) {
      expect(assets, contains(DeviceLessonAudio.effectPath(e)));
    }
  });
}
