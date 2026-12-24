// Everything the app keeps, saved on this phone so it survives closing the app
// (tracker P0-16): up to 4 child profiles, each with stars, item history and
// practice days, and the family's settings. The app never sends it anywhere;
// the phone's own backup may copy it (tracker D-15). Nicknames only: no real
// names, photos or anything else about the child (G-12).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'days.dart';
import 'gifts.dart';
import 'review.dart';

const _formatVersion = 2;

/// A family has at most this many child profiles (tracker P1-11).
const maxProfiles = 4;
const maxNicknameLength = 12;

/// How many different avatars a profile can pick from.
const avatarCount = 8;

/// How long the parent area stays open after the gate is passed.
const parentGateWindow = Duration(minutes: 5);

/// The microphone is reachable only after a grown-up agreed in the parent area
/// and turned speaking checks on (tracker G-11, P1-12).
bool canUseMicrophone(AppSettings s) => s.micConsent && s.speakingOn;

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

  /// Moves the file aside as progress.json.damaged, or .damaged.2 and on: an
  /// earlier rescue copy is never replaced.
  @override
  Future<void> keepDamaged() async {
    if (!await file.exists()) return;
    var target = File('${file.path}.damaged');
    for (var n = 2; await target.exists(); n++) {
      target = File('${file.path}.damaged.$n');
    }
    await file.rename(target.path);
  }
}

/// The family's choices, set in the parent area.
@immutable
class AppSettings {
  const AppSettings({
    this.localeTag,
    this.effectsOn = true,
    this.speakingOn = false,
    this.micConsent = false,
    this.dailyLimitMinutes = 0,
    this.voice,
    this.firstRunDone = false,
    this.allOpen = false,
    this.consentDay,
    this.giftsOn = true,
  });

  /// The interface language picked by the family; null follows the phone.
  final String? localeTag;

  /// Sound effects and haptics. The reciter is never muted.
  final bool effectsOn;

  /// Say it, the speaking check. Needs [micConsent].
  final bool speakingOn;
  final bool micConsent;

  /// 0 means no limit; otherwise 10, 15 or 20 minutes a day.
  final int dailyLimitMinutes;

  /// The chosen reciter; null is the default voice (tracker D-10).
  final String? voice;
  /// Saved by versions that asked for the language first. No longer read: the app opens
  /// in the phone's language (tracker D-28).
  final bool firstRunDone;

  /// A grown-up opened every lesson, so none waits for the one before it.
  final bool allOpen;

  /// The day a parent agreed to their children using the app, as 'YYYY-MM-DD'; null
  /// until they do, and again when they take it back.
  final String? consentDay;

  /// Suggest a fruit to the parents after every [stepsPerGift] letters.
  final bool giftsOn;

  AppSettings copyWith({
    String? localeTag,
    bool? effectsOn,
    bool? speakingOn,
    bool? micConsent,
    int? dailyLimitMinutes,
    String? voice,
    bool? firstRunDone,
    bool? allOpen,
    String? consentDay,
    bool? giftsOn,
    bool followPhone = false,
    bool withdrawConsent = false,
  }) => AppSettings(
    // followPhone clears the family's choice: the phone's language decides again.
    localeTag: followPhone ? null : localeTag ?? this.localeTag,
    effectsOn: effectsOn ?? this.effectsOn,
    speakingOn: speakingOn ?? this.speakingOn,
    micConsent: micConsent ?? this.micConsent,
    dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
    voice: voice ?? this.voice,
    firstRunDone: firstRunDone ?? this.firstRunDone,
    allOpen: allOpen ?? this.allOpen,
    consentDay: withdrawConsent ? null : consentDay ?? this.consentDay,
    giftsOn: giftsOn ?? this.giftsOn,
  );

  Map<String, Object?> toJson() => {
    if (localeTag != null) 'locale': localeTag,
    'effects': effectsOn,
    'speaking': speakingOn,
    'micConsent': micConsent,
    'dailyLimit': dailyLimitMinutes,
    if (voice != null) 'voice': voice,
    'firstRunDone': firstRunDone,
    'allOpen': allOpen,
    if (consentDay != null) 'consent': consentDay,
    'gifts': giftsOn,
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    localeTag: j['locale'] as String?,
    effectsOn: j['effects'] as bool? ?? true,
    speakingOn: j['speaking'] as bool? ?? false,
    micConsent: j['micConsent'] as bool? ?? false,
    dailyLimitMinutes: dailyLimitChoices.contains(j['dailyLimit']) ? j['dailyLimit'] as int : 0,
    voice: j['voice'] as String?,
    firstRunDone: j['firstRunDone'] as bool? ?? false,
    allOpen: j['allOpen'] as bool? ?? false,
    consentDay: j['consent'] as String?,
    giftsOn: j['gifts'] as bool? ?? true,
  );
}

/// Off, or minutes a day (the plan: 10, 15 or 20).
const dailyLimitChoices = [0, 10, 15, 20];

/// One child. Their progress is keyed by content ids (tracker C-21): levels by
/// level id, items by `section/page/item`.
/// Where a child stopped inside a level, kept for [ProgressStore.resumeWindow]
/// so the level picks up at the same step (LessonProgress README). [seed]
/// rebuilds the same steps and choices; [missed] holds item ids missed before the
/// review round; [due] and [known] are the progress keys planned for it.
@immutable
class LevelResume {
  const LevelResume({
    required this.seed,
    required this.index,
    required this.firstTryRight,
    required this.missed,
    required this.due,
    required this.known,
  });

  final int seed, index, firstTryRight;
  final List<String> missed, due, known;

  Map<String, Object?> toJson() => {'seed': seed, 'index': index, 'right': firstTryRight, 'missed': missed, 'due': due, 'known': known};

  factory LevelResume.fromJson(Map<String, dynamic> j) {
    List<String> strings(String k) => [for (final v in j[k] as List? ?? const []) v as String];
    return LevelResume(
      seed: (j['seed'] as num).toInt(),
      index: (j['index'] as num).toInt(),
      firstTryRight: (j['right'] as num? ?? 0).toInt(),
      missed: strings('missed'),
      due: strings('due'),
      known: strings('known'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LevelResume &&
      other.seed == seed &&
      other.index == index &&
      other.firstTryRight == firstTryRight &&
      listEquals(other.missed, missed) &&
      listEquals(other.due, due) &&
      listEquals(other.known, known);

  @override
  int get hashCode => Object.hash(seed, index, firstTryRight, Object.hashAll(missed), Object.hashAll(due), Object.hashAll(known));
}

/// Who can sit with the child in a family session.
enum FamilyMember {
  mother,
  father,
  grandmother,
  grandfather,
  relative,
  sibling;

  /// A session needs one of the grown-ups.
  bool get grownUp => this != sibling;
}

class ChildProfile {
  ChildProfile._(this.id, this.nickname, this.avatar);

  final String id;
  String nickname;
  int avatar;

  /// Arabic speaks to a girl and a boy differently (ارسمي, ارسم). Null when not said.
  bool? girl;
  final Map<String, int> levels = {};
  final Map<String, ItemRecord> items = {};

  /// Days on which the child finished a level, as 'YYYY-MM-DD'.
  final Set<String> days = {};

  /// Levels whose family session was held, by id.
  final Set<String> families = {};

  /// Fruits earned, oldest first (gifts.dart).
  final List<Gift> gifts = [];

  /// The days each healthy habit was done, as 'YYYY-MM-DD'. Only recent days are kept.
  final Map<Habit, Set<String>> habits = {};

  /// Rows gone over again, by the id of their first level.
  final Set<String> reviews = {};

  /// Who sat with the child in those sessions, by the same id. Kinds of relative only,
  /// never names, and only on this phone.
  final Map<String, Set<FamilyMember>> company = {};

  /// Seconds played per day, for the daily time limit. Only recent days are kept.
  final Map<String, int> playSeconds = {};

  /// Levels stopped part-way, by level id, with when they were stopped.
  final Map<String, ({LevelResume level, DateTime savedAt})> resume = {};

  Map<String, Object?> toJson() => {
    'id': id,
    'nickname': nickname,
    'avatar': avatar,
    if (girl != null) 'girl': girl,
    'levels': levels,
    'items': {for (final MapEntry(:key, :value) in items.entries) key: value.toJson()},
    'days': (days.toList()..sort()),
    if (families.isNotEmpty) 'families': families.toList(),
    if (gifts.isNotEmpty) 'gifts': [for (final g in gifts) g.toJson()],
    if (habits.isNotEmpty) 'habits': {for (final MapEntry(:key, :value) in habits.entries) key.name: (value.toList()..sort())},
    if (reviews.isNotEmpty) 'reviews': reviews.toList(),
    if (company.isNotEmpty)
      'company': {
        for (final MapEntry(:key, :value) in company.entries) key: [for (final m in value) m.name],
      },
    'play': playSeconds,
    'resume': {
      for (final MapEntry(:key, :value) in resume.entries) key: {...value.level.toJson(), 'at': value.savedAt.toIso8601String()},
    },
  };

  factory ChildProfile.fromJson(Map<String, dynamic> j) {
    final p = ChildProfile._(j['id'] as String, _cleanNickname(j['nickname'] as String? ?? ''), _cleanAvatar(j['avatar']))
      ..girl = j['girl'] as bool?;
    p.levels.addAll(_levels(j['levels']));
    p.items.addAll({
      for (final MapEntry(:key, :value) in (j['items'] as Map<String, dynamic>? ?? const {}).entries)
        key: ItemRecord.fromJson(value as Map<String, dynamic>),
    });
    p.reviews.addAll([for (final r in j['reviews'] as List? ?? const []) r as String]);
    p.families.addAll([for (final f in j['families'] as List? ?? const []) f as String]);
    for (final MapEntry(:key, :value) in (j['company'] as Map<String, dynamic>? ?? const {}).entries) {
      p.company[key] = {
        for (final m in FamilyMember.values)
          if ((value as List).contains(m.name)) m,
      };
    }
    p.days.addAll([for (final d in j['days'] as List? ?? const []) d as String]);
    p.gifts.addAll([for (final g in j['gifts'] as List? ?? const []) Gift.fromJson(g as Map<String, dynamic>)]);
    for (final MapEntry(:key, :value) in (j['habits'] as Map<String, dynamic>? ?? const {}).entries) {
      final habit = Habit.values.asNameMap()[key];
      if (habit != null) p.habits[habit] = {for (final d in value as List) d as String};
    }
    p.playSeconds.addAll({
      for (final MapEntry(:key, :value) in (j['play'] as Map<String, dynamic>? ?? const {}).entries) key: (value as num).toInt(),
    });
    for (final MapEntry(:key, :value) in (j['resume'] as Map<String, dynamic>? ?? const {}).entries) {
      final r = value as Map<String, dynamic>;
      final at = DateTime.tryParse(r['at'] as String? ?? '');
      if (at != null) p.resume[key] = (level: LevelResume.fromJson(r), savedAt: at);
    }
    return p;
  }
}

Map<String, int> _levels(Object? j) => (j as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(k, (v as num).toInt().clamp(1, 3)));

String _cleanNickname(String s) {
  final t = s.trim();
  return t.length > maxNicknameLength ? t.substring(0, maxNicknameLength) : t;
}

int _cleanAvatar(Object? a) => a is num ? a.toInt().clamp(0, avatarCount - 1) : 0;

class ProgressStore extends ChangeNotifier {
  /// Progress that is not saved: for tests and previews.
  ProgressStore.memory({DateTime Function()? clock, AppSettings settings = const AppSettings()})
    : _storage = null,
      _clock = clock ?? DateTime.now {
    _settings = settings;
    _profiles.add(ChildProfile._('p1', '', 0));
    _active = _profiles.first;
  }

  ProgressStore._(this._storage, this._clock, List<ChildProfile> profiles, String? activeId, AppSettings settings) {
    _settings = settings;
    _profiles.addAll(profiles.isEmpty ? [ChildProfile._('p1', '', 0)] : profiles);
    _active = _profiles.firstWhere((p) => p.id == activeId, orElse: () => _profiles.first);
  }

  /// Loads saved progress. A missing file means a first launch; a damaged one,
  /// or one from a newer version of the app, is kept aside and the child starts
  /// fresh rather than the app failing.
  static Future<ProgressStore> open(ProgressStorage storage, {DateTime Function()? clock}) async {
    final now = clock ?? DateTime.now;
    try {
      final raw = await storage.read(); // inside the try: bytes that are not UTF-8 throw here
      if (raw == null) return ProgressStore._(storage, now, const [], null, const AppSettings());
      final j = json.decode(raw) as Map<String, dynamic>;
      switch (j['format']) {
        case 1: // stars only, from before profiles: they become the first child's
          final p = ChildProfile._('p1', '', 0)..levels.addAll(_levels(j['levels']));
          return ProgressStore._(storage, now, [p], null, const AppSettings(firstRunDone: true));
        case _formatVersion:
          // Each child is read on its own: a damaged record drops only that child.
          final profiles = <ChildProfile>[];
          var damaged = false;
          for (final p in j['profiles'] as List) {
            try {
              profiles.add(ChildProfile.fromJson(p as Map<String, dynamic>));
            } catch (e) {
              damaged = true;
              debugPrint('One child\'s progress could not be read and is left out: $e');
            }
          }
          AppSettings settings;
          try {
            settings = AppSettings.fromJson(j['settings'] as Map<String, dynamic>? ?? const {});
          } catch (e) {
            damaged = true;
            settings = AppSettings(firstRunDone: profiles.isNotEmpty);
          }
          if (!damaged) return ProgressStore._(storage, now, profiles.take(maxProfiles).toList(), j['active'] as String?, settings);
          // Keep the whole file as a rescue copy, then save what could be read at
          // once, so the next start finds it. If no copy could be made, the file is
          // left as it is until the next change: it is the only copy of what was lost.
          var rescued = true;
          try {
            await storage.keepDamaged();
          } catch (e) {
            rescued = false;
            debugPrint('Could not keep the damaged progress aside: $e');
          }
          final store = ProgressStore._(storage, now, profiles.take(maxProfiles).toList(), j['active'] as String?, settings);
          if (rescued) store._save();
          return store;
        default:
          throw FormatException('progress format ${j['format']}');
      }
    } catch (e) {
      debugPrint('Progress could not be read, starting fresh: $e');
      try {
        await storage.keepDamaged();
      } catch (e) {
        debugPrint('Could not keep the damaged progress aside: $e');
      }
      return ProgressStore._(storage, now, const [], null, const AppSettings());
    }
  }

  final ProgressStorage? _storage;
  final DateTime Function() _clock;
  final List<ChildProfile> _profiles = [];
  late ChildProfile _active;
  AppSettings _settings = const AppSettings();
  Future<void> _saving = Future.value();

  /// Completes when every change so far is written.
  Future<void> get saved => _saving;

  DateTime get now => _clock();
  String get today => dayKey(_clock());

  // Settings -----------------------------------------------------------------

  AppSettings get settings => _settings;

  /// Tells only about settings changes, so the whole app rebuilds for a new
  /// language but not for every answer.
  late final ValueNotifier<AppSettings> settingsListenable = ValueNotifier(_settings);

  void updateSettings(AppSettings Function(AppSettings) change) {
    _settings = change(_settings);
    settingsListenable.value = _settings;
    _changed();
  }

  // The parent gate --------------------------------------------------------

  DateTime? _gateOpenUntil;

  /// Once passed, the gate stays open for [parentGateWindow] (tracker P1-10), but
  /// leaving the parent area shuts it (C-44), so in practice it is asked on every
  /// visit. Not saved: closing the app closes it.
  bool get parentGateOpen => _gateOpenUntil != null && _clock().isBefore(_gateOpenUntil!);

  void parentGatePassed() => _gateOpenUntil = _clock().add(parentGateWindow);

  /// Closes the gate before its time, when the phone is handed to the child.
  void closeParentGate() => _gateOpenUntil = null;

  // Profiles -----------------------------------------------------------------

  List<ChildProfile> get profiles => List.unmodifiable(_profiles);
  ChildProfile get active => _active;
  bool get canAddProfile => _profiles.length < maxProfiles;

  ChildProfile addProfile({required String nickname, required int avatar, bool? girl}) {
    if (!canAddProfile) throw StateError('A family has at most $maxProfiles profiles');
    var n = _profiles.length + 1;
    while (_profiles.any((p) => p.id == 'p$n')) {
      n++;
    }
    final p = ChildProfile._('p$n', _cleanNickname(nickname), _cleanAvatar(avatar))..girl = girl;
    _profiles.add(p);
    _changed();
    return p;
  }

  void editProfile(String id, {String? nickname, int? avatar, bool? girl}) {
    final p = _profiles.firstWhere((p) => p.id == id);
    if (nickname != null) p.nickname = _cleanNickname(nickname);
    if (avatar != null) p.avatar = _cleanAvatar(avatar);
    if (girl != null) p.girl = girl;
    _changed();
  }

  /// Deletes a child's profile and all its progress. The last one stays.
  void removeProfile(String id) {
    if (_profiles.length == 1) throw StateError('The last profile cannot be removed');
    _profiles.removeWhere((p) => p.id == id);
    if (_active.id == id) _active = _profiles.first;
    _changed();
  }

  /// Clears a child's nickname, picture and all their progress, keeping the profile.
  void resetProfile(String id) {
    final p = _profiles.firstWhere((p) => p.id == id);
    p
      ..nickname = ''
      ..avatar = 0
      ..levels.clear()
      ..items.clear()
      ..families.clear()
      ..company.clear()
      ..reviews.clear()
      ..days.clear()
      ..gifts.clear()
      ..habits.clear()
      ..playSeconds.clear()
      ..resume.clear();
    _changed();
  }

  void switchTo(String id) {
    _active = _profiles.firstWhere((p) => p.id == id);
    _changed();
  }

  // The active child's progress ------------------------------------------------

  /// Stars for a finished level, or null if it was never finished.
  int? starsFor(String levelId) => _active.levels[levelId];

  bool isDone(String levelId) => _active.levels.containsKey(levelId);

  /// A replay can raise stars but never lower them. Finishing a level is what
  /// makes today a practice day for the streak.
  void recordLevel(String levelId, int stars) {
    final best = _active.levels[levelId];
    if (best == null || stars > best) _active.levels[levelId] = stars;
    if (best == null && _settings.giftsOn && _active.levels.length % stepsPerGift == 0) _earnGift();
    _active.days.add(today);
    _changed();
  }

  /// One checked answer for an item, keyed `section/page/item`. [mixedWith] is
  /// the Arabic text the child picked instead, when they missed.
  void recordAnswer(String itemKey, {required bool firstTry, String? mixedWith}) {
    _active.items[itemKey] = answer(_active.items[itemKey], firstTry: firstTry, today: today, mixedWith: mixedWith);
    _changed();
  }

  void recordTrace(String itemKey) {
    final r = _active.items[itemKey] ?? const ItemRecord(box: 0, right: 0, missed: 0);
    _active.items[itemKey] = r.copyWith(traced: true);
    _changed();
  }

  void _earnGift() {
    final n = (_active.gifts.lastOrNull?.number ?? 0) + 1;
    final steps = _active.levels.keys.toList();
    _active.gifts.add(Gift(number: n, fruit: fruitOf(n), steps: steps.sublist(steps.length - stepsPerGift), earned: today));
  }

  /// A grown-up picked another fruit, or says the child has had it.
  void updateGift(String childId, int number, {Fruit? fruit, bool given = false}) {
    final gifts = _profiles.firstWhere((p) => p.id == childId).gifts;
    final i = gifts.indexWhere((g) => g.number == number);
    if (i < 0) return;
    gifts[i] = gifts[i].copyWith(fruit: fruit, given: given ? today : null);
    _changed();
  }

  /// The fruits no grown-up has said were given yet, for every child.
  List<(ChildProfile, Gift)> get waitingGifts => [
    for (final p in _profiles)
      for (final g in p.gifts)
        if (g.given == null) (p, g),
  ];

  /// The child did a habit today, or taps it again to take that back.
  void toggleHabit(Habit habit) {
    final days = _active.habits[habit] ??= {};
    if (!days.remove(today)) days.add(today);
    _changed();
  }

  void recordFamily(String levelId, Set<FamilyMember> company) {
    _active.families.add(levelId);
    (_active.company[levelId] ??= {}).addAll(company);
    _changed();
  }

  void recordReview(String rowId) {
    if (_active.reviews.add(rowId)) _changed();
  }

  /// How long a level stopped part-way is kept.
  static const resumeWindow = Duration(hours: 24);

  /// [notify] false saves without telling listeners: for a screen saving as it
  /// is disposed, when nothing may be rebuilt.
  void saveResume(String levelId, LevelResume r, {bool notify = true}) {
    _active.resume[levelId] = (level: r, savedAt: now);
    notify ? _changed() : _save();
  }

  /// Where the active child stopped in [levelId], if within [resumeWindow].
  LevelResume? resumeFor(String levelId) {
    final r = _active.resume[levelId];
    if (r == null) return null;
    if (now.difference(r.savedAt) < resumeWindow) return r.level;
    _active.resume.remove(levelId);
    _save();
    return null;
  }

  void clearResume(String levelId) {
    if (_active.resume.remove(levelId) != null) _changed();
  }

  void addPlayTime(Duration d, {bool notify = true}) {
    _active.playSeconds.update(today, (s) => s + d.inSeconds, ifAbsent: () => d.inSeconds);
    notify ? _changed() : _save();
  }

  Duration get playedToday => Duration(seconds: _active.playSeconds[today] ?? 0);

  // Saving -------------------------------------------------------------------

  void _changed() {
    notifyListeners();
    _save();
  }

  void _save() {
    final storage = _storage;
    if (storage == null) return;
    final cutoff = addDays(today, -14);
    for (final p in _profiles) {
      p.playSeconds.removeWhere((day, _) => day.compareTo(cutoff) < 0);
      for (final days in p.habits.values) {
        days.removeWhere((day) => day.compareTo(cutoff) < 0);
      }
      // Where a level stopped is kept a day, even for a level never opened again.
      p.resume.removeWhere((_, r) => now.difference(r.savedAt) >= resumeWindow);
    }
    final data = json.encode({
      'format': _formatVersion,
      'active': _active.id,
      'settings': _settings.toJson(),
      'profiles': [for (final p in _profiles) p.toJson()],
    });
    // One write at a time, in order.
    _saving = _saving.then((_) => storage.write(data)).catchError((Object e) {
      debugPrint('Could not save progress: $e');
    });
  }
}

/// Opens the saved progress in the app's private [folder]. Start-up never fails
/// because of it: if the folder cannot be found the child plays on, unsaved.
Future<ProgressStore> openSavedProgress(Future<Directory> Function() folder, {DateTime Function()? clock}) async {
  try {
    final dir = await folder();
    return await ProgressStore.open(FileProgressStorage(File('${dir.path}/progress.json')), clock: clock);
  } catch (e) {
    debugPrint('Progress will not be saved this time: $e');
    return ProgressStore.memory(clock: clock);
  }
}
