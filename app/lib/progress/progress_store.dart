// The child's progress, saved on this phone so it survives closing the app
// (tracker P0-16). Nothing leaves the phone. Stars only; one child for now
// (profiles come with the parent area, P1-11).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

const _formatVersion = 1;

/// Where progress is kept between launches.
abstract interface class ProgressStorage {
  Future<String?> read();
  Future<void> write(String data);

  /// Keeps a copy of data that could not be read, so it is never silently lost.
  Future<void> keepDamaged(String data);
}

/// A JSON file in the app's private folder. Writes go to a temporary file first
/// and then replace the old one, so a crash never leaves half a file.
class FileProgressStorage implements ProgressStorage {
  FileProgressStorage(this.file);
  final File file;

  @override
  Future<String?> read() async => await file.exists() ? file.readAsString() : null;

  @override
  Future<void> write(String data) async {
    await file.parent.create(recursive: true);
    final tmp = File('${file.path}.tmp');
    await tmp.writeAsString(data, flush: true);
    await tmp.rename(file.path);
  }

  @override
  Future<void> keepDamaged(String data) => File('${file.path}.damaged').writeAsString(data, flush: true);
}

class ProgressStore extends ChangeNotifier {
  /// Progress that is not saved: for tests and previews.
  ProgressStore.memory() : _storage = null;

  ProgressStore._(this._storage, Map<String, int> stars) {
    _stars.addAll(stars);
  }

  /// Loads saved progress. A missing file means a first launch; a damaged one
  /// is kept aside and the child starts fresh rather than the app failing.
  static Future<ProgressStore> open(ProgressStorage storage) async {
    final raw = await storage.read();
    if (raw == null) return ProgressStore._(storage, const {});
    try {
      final j = json.decode(raw) as Map<String, dynamic>;
      if (j['format'] != _formatVersion) throw FormatException('progress format ${j['format']}');
      final levels = (j['levels'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt().clamp(1, 3)));
      return ProgressStore._(storage, levels);
    } catch (_) {
      await storage.keepDamaged(raw);
      return ProgressStore._(storage, const {});
    }
  }

  final ProgressStorage? _storage;
  final Map<String, int> _stars = {};
  Future<void> _saving = Future.value();

  /// Completes when every change so far is written.
  Future<void> get saved => _saving;

  /// Stars for a finished level, or null if it was never finished.
  int? starsFor(String levelId) => _stars[levelId];

  bool isDone(String levelId) => _stars.containsKey(levelId);

  /// A replay can raise stars but never lower them.
  void recordLevel(String levelId, int stars) {
    final best = _stars[levelId];
    if (best != null && best >= stars) return;
    _stars[levelId] = stars;
    notifyListeners();
    _save();
  }

  void _save() {
    final storage = _storage;
    if (storage == null) return;
    final data = json.encode({'format': _formatVersion, 'levels': _stars});
    // One write at a time, in order.
    _saving = _saving.then((_) => storage.write(data)).catchError((Object e) {
      debugPrint('Could not save progress: $e');
    });
  }
}
