import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/audio/lesson_audio.dart';
import 'package:madaniyyah/audio/lines.dart';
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
  Future<bool> hasClip(String path) async => true;

  @override
  Future<void> playClips(List<String> paths) async => log.add('clips:${paths.map((p) => p.split('/').last).join('+')}');

  @override
  Future<void> playLine(SpokenLine line) async => log.add('line:$line');

  @override
  Future<void> playEffect(SoundEffect effect) async {
    effects.add(effect);
    log.add('effect:${effect.name}');
  }

  @override
  Future<void> stop() async => log.add('stop');
}

/// Like a real player: each sound keeps playing until the test finishes it with
/// [finish] or the app calls [stop]. Starting a sound while another is still
/// playing is recorded in [overlaps], which should stay empty.
class PlayingAudio implements LessonAudio {
  final log = <String>[];
  final overlaps = <String>[];
  String? _playing;
  Completer<void>? _done;

  bool get isPlaying => _playing != null;

  /// The text of the last item the reciter said.
  String get lastItem => log.lastWhere((e) => e.startsWith('item:')).substring(5);

  Future<void> _start(String what) {
    if (_playing != null) overlaps.add('$what over $_playing');
    log.add(what);
    _playing = what;
    final done = _done = Completer<void>();
    return done.future;
  }

  void _end() {
    final done = _done;
    _playing = null;
    _done = null;
    done?.complete();
  }

  /// The sound playing now reaches its end.
  void finish() => _end();

  /// Lets every sound in the queue play to its end.
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 20 && isPlaying; i++) {
      finish();
      await tester.pump();
    }
  }

  @override
  Future<void> playItem(Item item) => _start('item:${item.text}');

  @override
  Future<void> playPrompt(String key) => _start('prompt:$key');

  @override
  Future<bool> hasClip(String path) async => true;

  @override
  Future<void> playClips(List<String> paths) => _start('clips:$paths');

  @override
  Future<void> playLine(SpokenLine line) => _start('line:$line');

  @override
  Future<void> playEffect(SoundEffect effect) => _start('effect:${effect.name}');

  @override
  Future<void> stop() async {
    log.add('stop');
    _end();
  }
}
