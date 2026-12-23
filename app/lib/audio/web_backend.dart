// The player for the page that shows the app in a browser (tools/web/build.sh). It keeps
// one <audio> element for voices and one for taps: a browser on an iPhone lets an element
// speak on its own only after it has once played for a tap, and just_audio makes a new
// element after every stop.
import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import 'device_audio.dart';

AudioBackend phoneAudio() => WebAudioBackend();

class WebAudioBackend implements AudioBackend {
  WebAudioBackend() {
    for (final event in const ['ended', 'error']) {
      _voice.addEventListener(event, ((web.Event _) => _finish()).toJS);
    }
    // The first tap anywhere, without a sound, gives the voice leave to speak later.
    web.document.addEventListener(
      'pointerup',
      ((web.Event _) {
        if (_playing != null) return;
        _voice.src = _silence;
        _voice.play().toDart.ignore();
      }).toJS,
      web.AddEventListenerOptions(once: true, capture: true),
    );
  }

  /// A WAV file with no samples but one.
  static const _silence = 'data:audio/wav;base64,UklGRiYAAABXQVZFZm10IBAAAAABAAEAQB8AAIA+AAACABAAZGF0YQIAAAAAAA==';

  final web.HTMLAudioElement _voice = web.HTMLAudioElement();
  final web.HTMLAudioElement _taps = web.HTMLAudioElement();
  Set<String>? _assets;

  /// Completes when the clip playing now ends or is stopped.
  Completer<void>? _playing;

  void _finish() {
    final done = _playing;
    _playing = null;
    done?.complete();
  }

  String _url(String path) => ui_web.assetManager.getAssetUrl(path);

  @override
  Future<bool> hasAsset(String path) async {
    final assets = _assets ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().toSet();
    return assets.contains(path);
  }

  @override
  Future<void> playAsset(String path) async {
    _finish();
    final done = _playing = Completer<void>();
    _voice.src = _url(path);
    try {
      await _voice.play().toDart;
    } catch (_) {
      // Not allowed to play yet, or cut off by the next clip: silence, never a crash.
      if (!done.isCompleted && _playing == done) _finish();
    }
    return done.future;
  }

  /// Nothing is saved in the browser, so there are no files to play.
  @override
  Future<void> playFile(String path) async {}

  @override
  Future<void> playOver(String path) async {
    _taps.src = _url(path);
    try {
      await _taps.play().toDart;
    } catch (_) {
      // A newer tap came first.
    }
  }

  @override
  Future<void> stopAll() async {
    _voice.pause();
    _finish();
  }

  @override
  Future<void> haptic(Haptic kind) async {}
}
