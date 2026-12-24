// What the phone plays (tracker P1-07, P1-08, D-10, D-12): the reciter is never
// muted, effects and their vibration follow the parent's switch, prompts play in
// the app's language only, and a missing file is silence, never an error or
// another language.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/device_audio.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/content/model.dart';
import 'package:madaniyyah/progress/progress_store.dart';

class FakeBackend implements AudioBackend {
  FakeBackend(this.assets);
  final Set<String> assets;
  final played = <String>[];
  final over = <String>[];
  final haptics = <Haptic>[];
  int stops = 0;

  @override
  Future<bool> hasAsset(String path) async => assets.contains(path);

  @override
  Future<void> playAsset(String path) async => played.add(path);

  @override
  Future<void> playFile(String path) async => played.add('file:$path');

  @override
  Future<void> playOver(String path) async => over.add(path);

  @override
  Future<void> stopAll() async => stops++;

  @override
  Future<void> haptic(Haptic kind) async => haptics.add(kind);
}

void main() {
  const ba = Item(
    id: 'ba',
    text: 'ب',
    kind: ItemKind.letter,
    audio: {'r1': 'assets/audio/letters/r1/ba.m4a', 'r2': 'assets/audio/letters/r2/ba.m4a'},
  );
  late FakeBackend backend;
  late ValueNotifier<AppSettings> settings;
  var language = 'ar';
  var girl = false;
  DeviceLessonAudio audio() => DeviceLessonAudio(backend: backend, settings: settings, languageCode: () => language, girl: () => girl);

  setUp(() {
    backend = FakeBackend({
      ...ba.audio.values,
      for (final e in SoundEffect.values) 'assets/audio/effects/${e.name}.wav',
      'assets/audio/prompts/ar/stepListen.m4a',
    });
    settings = ValueNotifier(const AppSettings());
    language = 'ar';
    girl = false;
  });

  test('the reciter plays the chosen voice, or the first one when none is chosen', () async {
    await audio().playItem(ba);
    settings.value = settings.value.copyWith(voice: 'r2');
    await audio().playItem(ba);
    expect(backend.played, ['assets/audio/letters/r1/ba.m4a', 'assets/audio/letters/r2/ba.m4a']);
  });

  test('a chosen voice that has no clip for this item falls back to one that does', () async {
    settings.value = settings.value.copyWith(voice: 'r3');
    await audio().playItem(ba);
    expect(backend.played, ['assets/audio/letters/r1/ba.m4a']);
  });

  test('the reciter is never muted by the effects switch', () async {
    settings.value = settings.value.copyWith(effectsOn: false);
    await audio().playItem(ba);
    expect(backend.played, hasLength(1));
  });

  test('an item without recordings, or whose file is missing, is silence', () async {
    await audio().playItem(const Item(id: 'ta', text: 'ت', kind: ItemKind.letter));
    await audio().playItem(const Item(id: 'tha', text: 'ث', kind: ItemKind.letter, audio: {'r1': 'assets/audio/letters/r1/tha.m4a'}));
    expect(backend.played, isEmpty);
  });

  test('effects play with their vibration, and both stop when the parent turns effects off', () async {
    await audio().playEffect(SoundEffect.right);
    expect(backend.played, ['assets/audio/effects/right.wav']);
    expect(backend.haptics, [Haptic.medium]);
    settings.value = settings.value.copyWith(effectsOn: false);
    await audio().playEffect(SoundEffect.stars);
    expect(backend.played, hasLength(1));
    expect(backend.haptics, hasLength(1));
  });

  test('vibration follows the design system: medium on right and on stars, none on try again', () async {
    for (final e in [SoundEffect.right, SoundEffect.tryAgain, SoundEffect.stars]) {
      await audio().playEffect(e);
    }
    expect(backend.haptics, [Haptic.medium, Haptic.medium]);
  });

  test('a button\'s soft tap plays on its own channel, so it never cuts the reciter, and follows the switch', () async {
    await audio().buttonTap();
    expect(backend.over, ['assets/audio/effects/tap.wav']);
    expect(backend.played, isEmpty);
    expect(backend.stops, 0);
    expect(backend.haptics, isEmpty, reason: 'the button gives its own light vibration');
    settings.value = settings.value.copyWith(effectsOn: false);
    await audio().buttonTap();
    expect(backend.over, hasLength(1));
  });

  test('a prompt plays in the app\'s language; an English screen never hears the Arabic one', () async {
    await audio().playPrompt('stepListen');
    expect(backend.played, ['assets/audio/prompts/ar/stepListen.m4a']);
    language = 'en';
    await audio().playPrompt('stepListen');
    await audio().playPrompt('stepFindIt');
    expect(backend.played, hasLength(1), reason: 'no English file yet: silence, not the Arabic one');
  });

  test('a language whose recording is missing hears the English voice, with its own words on screen (P2-06)', () async {
    backend.assets.add('assets/audio/prompts/en/stepFindIt.m4a');
    language = 'ar';
    await audio().playPrompt('stepFindIt');
    language = 'ur';
    await audio().playPrompt('stepFindIt');
    await audio().playPrompt('levelDone');
    expect(backend.played, [
      'assets/audio/prompts/en/stepFindIt.m4a',
      'assets/audio/prompts/en/stepFindIt.m4a',
    ], reason: 'no English file for levelDone either: silence');
  });

  test('a prompt is in the voice for this child: a man\'s for a boy, a woman\'s for a girl', () async {
    backend.assets.addAll([for (final who in ['m', 'f']) 'assets/audio/tutor/$who/prompts/ar/stepListen.mp3']);
    await audio().playPrompt('stepListen');
    girl = true;
    await audio().playPrompt('stepListen');
    expect(backend.played, ['assets/audio/tutor/m/prompts/ar/stepListen.mp3', 'assets/audio/tutor/f/prompts/ar/stepListen.mp3']);
  });

  test('stop stops the player', () async {
    await audio().stop();
    expect(backend.stops, 1);
  });
}
