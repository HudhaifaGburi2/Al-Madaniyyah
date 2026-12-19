// The child's progress, saved on this phone so it survives closing the app
// (tracker P0-16). The app never sends it anywhere; the phone's own backup may
// copy it (tracker C-23). Stars only; one child for now (profiles come with the
// parent area, P1-11).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

const _formatVersion = 1;

/// Where progress is kept between launches.
abstract interface class ProgressStorage {
  Future<String?> read();
  Future<void> write(String data);

  /// Moves data that could not be read aside, so it is never silently lost.
  Future<void> keepDamaged();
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
  Future<void> keepDamaged() async {
    if (await file.exists()) await file.rename('${file.path}.damaged');
  }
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
    try {
      final raw = await storage.read(); // inside the try: bytes that are not UTF-8 throw here
      if (raw == null) return ProgressStore._(storage, const {});
      final j = json.decode(raw) as Map<String, dynamic>;
      if (j['format'] != _formatVersion) throw FormatException('progress format ${j['format']}');
      final levels = (j['levels'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toInt().clamp(1, 3)));
      return ProgressStore._(storage, levels);
    } catch (e) {
      debugPrint('Progress could not be read, starting fresh: $e');
      try {
        await storage.keepDamaged();
      } catch (e) {
        debugPrint('Could not keep the damaged progress aside: $e');
      }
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


/// Opens the saved progress in the app's private [folder]. Start-up never fails
/// because of it: if the folder cannot be found the child plays on, unsaved.
Future<ProgressStore> openSavedProgress(Future<Directory> Function() folder) async {
  try {
    final dir = await folder();
    return await ProgressStore.open(FileProgressStorage(File('${dir.path}/progress.json')));
  } catch (e) {
    debugPrint('Progress will not be saved this time: $e');
    return ProgressStore.memory();
  }
}
