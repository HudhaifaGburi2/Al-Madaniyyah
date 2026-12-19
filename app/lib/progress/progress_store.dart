// The child's progress on this phone. Kept in memory for now; saving it to the
// phone is tracker task P0-16.
import 'package:flutter/foundation.dart';

class ProgressStore extends ChangeNotifier {
  ProgressStore.memory();

  final Map<String, int> _stars = {};

  /// Stars for a finished level, or null if it was never finished.
  int? starsFor(String levelId) => _stars[levelId];

  bool isDone(String levelId) => _stars.containsKey(levelId);

  /// A replay can raise stars but never lower them.
  void recordLevel(String levelId, int stars) {
    final best = _stars[levelId];
    if (best != null && best >= stars) return;
    _stars[levelId] = stars;
    notifyListeners();
  }
}
