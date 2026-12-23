// Everything the app keeps on the phone, in one versioned file: child profiles
// with their stars, item history and practice days, and the family's settings.
// Format 1 (stars only) opens into the first profile (tracker P0-16, P1-11).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/progress/progress_store.dart';

void main() {
  late Directory dir;
  late File file;
  var now = DateTime(2026, 12, 19, 10);
  DateTime clock() => now;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('md-state');
    file = File('${dir.path}/progress.json');
    now = DateTime(2026, 12, 19, 10);
  });
  final opened = <ProgressStore>[];
  tearDown(() async {
    for (final s in opened) {
      await s.saved; // let pending saves finish before the folder goes
    }
    opened.clear();
    dir.deleteSync(recursive: true);
  });

  Future<ProgressStore> reopen() async {
    final s = await ProgressStore.open(FileProgressStorage(file), clock: clock);
    opened.add(s);
    return s;
  }

  test('a format 1 file opens with its stars under the first profile, and first run is not shown again', () async {
    file.writeAsStringSync(
      json.encode({
        'format': 1,
        'levels': {'sample-letters/p1/alif+ba': 3, 'sample-letters/p1/ta': 2},
      }),
    );
    final store = await reopen();
    expect(store.profiles, hasLength(1));
    expect(store.starsFor('sample-letters/p1/alif+ba'), 3);
    expect(store.starsFor('sample-letters/p1/ta'), 2);
    expect(store.settings.firstRunDone, isTrue);
    expect(File('${file.path}.damaged').existsSync(), isFalse);
  });

  test('a new phone starts with one profile, default settings and the first run still to come', () async {
    final store = await reopen();
    expect(store.profiles, hasLength(1));
    expect(store.settings.firstRunDone, isFalse);
    expect(store.settings.effectsOn, isTrue);
    expect(store.settings.speakingOn, isFalse);
    expect(store.settings.micConsent, isFalse);
    expect(store.settings.dailyLimitMinutes, 0);
  });

  test('profiles, stars, item history, days and settings survive closing the app', () async {
    final store = await reopen();
    final second = store.addProfile(nickname: 'Noor', avatar: 3);
    store.switchTo(second.id);
    store.recordLevel('s/p/a', 2);
    store.recordAnswer('s/p/a', firstTry: false);
    store.updateSettings((s) => s.copyWith(localeTag: 'ar', effectsOn: false, dailyLimitMinutes: 15, firstRunDone: true));
    await store.saved;

    final again = await reopen();
    expect(again.profiles.map((p) => p.nickname), [isEmpty, 'Noor']);
    expect(again.active.id, second.id);
    expect(again.starsFor('s/p/a'), 2);
    expect(again.active.items['s/p/a']!.missed, 1);
    expect(again.active.days, {'2026-12-19'});
    expect(again.settings.localeTag, 'ar');
    expect(again.settings.effectsOn, isFalse);
    expect(again.settings.dailyLimitMinutes, 15);
  });

  test('each child keeps their own stars', () async {
    final store = await reopen();
    final first = store.active.id;
    store.recordLevel('s/p/a', 3);
    final other = store.addProfile(nickname: 'Sami', avatar: 1);
    store.switchTo(other.id);
    expect(store.isDone('s/p/a'), isFalse);
    store.switchTo(first);
    expect(store.starsFor('s/p/a'), 3);
  });

  test('a family has at most 4 profiles, and the last one cannot be removed', () async {
    final store = await reopen();
    for (var i = 0; i < 3; i++) {
      store.addProfile(nickname: 'Child $i', avatar: i);
    }
    expect(store.canAddProfile, isFalse);
    expect(() => store.addProfile(nickname: 'Fifth', avatar: 0), throwsStateError);
    for (final p in [...store.profiles].skip(1)) {
      store.removeProfile(p.id);
    }
    expect(store.profiles, hasLength(1));
    expect(() => store.removeProfile(store.active.id), throwsStateError);
  });

  test('removing the active profile switches to another one and forgets its progress', () async {
    final store = await reopen();
    final keep = store.active.id;
    final gone = store.addProfile(nickname: 'Gone', avatar: 2);
    store.switchTo(gone.id);
    store.recordLevel('s/p/a', 3);
    store.removeProfile(gone.id);
    expect(store.active.id, keep);
    await store.saved;
    expect(file.readAsStringSync(), isNot(contains('Gone')));
  });

  test('nicknames are trimmed and kept short', () async {
    final store = await reopen();
    final p = store.addProfile(nickname: '   A very long nickname indeed   ', avatar: 0);
    expect(p.nickname, 'A very long ');
    expect(p.nickname.length, maxNicknameLength);
  });

  test('a file from a newer app version is kept aside, not overwritten', () async {
    file.writeAsStringSync(json.encode({'format': 99, 'anything': true}));
    final store = await reopen();
    expect(store.profiles, hasLength(1));
    expect(File('${file.path}.damaged').readAsStringSync(), contains('"format":99'));
  });

  test('an older file that chose to donate still opens, and the next save drops that choice (D-16)', () async {
    file.writeAsStringSync(
      json.encode({
        'format': 2,
        'profiles': [
          {
            'id': 'p1',
            'nickname': 'Sara',
            'avatar': 0,
            'levels': {'s/p/a': 2},
          },
        ],
        'active': 'p1',
        'settings': {'firstRunDone': true, 'mic': true, 'donate': true},
      }),
    );
    final store = await reopen();
    expect(store.starsFor('s/p/a'), 2);
    expect(store.settings.firstRunDone, isTrue);
    store.recordLevel('s/p/b', 3);
    await store.saved;
    final saved = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
    expect((saved['settings'] as Map<String, dynamic>).containsKey('donate'), isFalse);
    expect(dir.listSync().whereType<File>().where((f) => f.path.contains('.damaged')), isEmpty, reason: 'not damaged, just older');
  });

  test('a second damaged file never replaces the first rescue copy', () async {
    file.writeAsStringSync('first damage');
    await reopen();
    file.writeAsStringSync('second damage');
    await reopen();
    final copies = dir.listSync().whereType<File>().where((f) => f.path.contains('.damaged')).map((f) => f.readAsStringSync());
    expect(copies, containsAll(['first damage', 'second damage']));
  });

  test('one child\'s damaged record sets aside only that child: the others stay, and the file is kept as a rescue copy', () async {
    final store = await reopen();
    store.recordLevel('s/p/a', 3);
    store.updateSettings((s) => s.copyWith(speakingOn: true));
    final noor = store.addProfile(nickname: 'Noor', avatar: 3);
    store.switchTo(noor.id);
    store.recordLevel('s/p/a', 2);
    await store.saved;
    final saved = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
    ((saved['profiles'] as List)[1] as Map<String, dynamic>)['levels'] = 'not a map'; // one bad field in Noor's record
    final damaged = json.encode(saved);
    file.writeAsStringSync(damaged);

    final again = await reopen();
    expect(again.profiles.map((p) => p.nickname), [isNot('Noor')], reason: 'only the damaged child is dropped');
    expect(again.starsFor('s/p/a'), 3, reason: 'the first child keeps their stars');
    expect(again.settings.speakingOn, isTrue, reason: 'the family\'s settings are kept');
    final copies = dir.listSync().whereType<File>().where((f) => f.path.contains('.damaged')).map((f) => f.readAsStringSync());
    expect(copies, [damaged], reason: 'the whole file is kept, so Noor can be recovered by hand');
    await again.saved;
    expect(json.decode(file.readAsStringSync())['profiles'], hasLength(1), reason: 'the good part is saved at once');
  });

  test('damaged settings keep the children, and the settings start again', () async {
    final store = await reopen();
    store.recordLevel('s/p/a', 3);
    await store.saved;
    final saved = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
    saved['settings'] = 'not a map';
    file.writeAsStringSync(json.encode(saved));

    final again = await reopen();
    expect(again.starsFor('s/p/a'), 3);
    expect(again.settings.firstRunDone, isTrue, reason: 'a family with children has been through the first run');
    expect(again.settings.dailyLimitMinutes, const AppSettings().dailyLimitMinutes);
    expect(dir.listSync().whereType<File>().where((f) => f.path.contains('.damaged')), hasLength(1));
  });

  test('when the rescue copy cannot be made, the damaged file is not overwritten at once', () async {
    final good = {
      'id': 'p1',
      'nickname': 'Sara',
      'avatar': 0,
      'levels': {'s/p/a': 3},
    };
    final damaged = json.encode({
      'format': 2,
      'profiles': [
        good,
        {'id': 'p2', 'nickname': 'Noor', 'avatar': 1, 'levels': 'not a map'},
      ],
      'settings': {'firstRunDone': true},
    });
    final storage = _NoRescueStorage(damaged);
    final store = await ProgressStore.open(storage, clock: clock);
    await store.saved;
    expect(store.starsFor('s/p/a'), 3);
    expect(storage.writes, isEmpty, reason: 'the only copy of Noor\'s record is still the file');
  });

  test('play time adds up per day and starts again the next day', () async {
    final store = await reopen();
    store.addPlayTime(const Duration(minutes: 6));
    store.addPlayTime(const Duration(minutes: 5));
    expect(store.playedToday, const Duration(minutes: 11));
    now = DateTime(2026, 12, 20, 9);
    expect(store.playedToday, Duration.zero);
  });

  test('saves stay in order: the last change is the one on disk', () async {
    final store = await reopen();
    for (var s = 1; s <= 3; s++) {
      store.recordLevel('s/p/l$s', s);
    }
    store.updateSettings((s) => s.copyWith(dailyLimitMinutes: 10));
    store.updateSettings((s) => s.copyWith(dailyLimitMinutes: 20));
    await store.saved;
    final again = await reopen();
    expect(again.settings.dailyLimitMinutes, 20);
    expect([for (var s = 1; s <= 3; s++) again.starsFor('s/p/l$s')], [1, 2, 3]);
  });

  test('a save that cannot be written in full leaves the last good save whole', () async {
    final store = await reopen();
    store.recordLevel('s/p/l1', 3);
    await store.saved;
    final good = file.readAsStringSync();
    // The next save cannot finish (here its scratch file cannot be made, as when
    // the phone dies mid-write): the file on disk must be the old one, untouched.
    Directory('${file.path}.tmp').createSync();
    store.recordLevel('s/p/l2', 2);
    await store.saved;
    expect(file.readAsStringSync(), good);
    expect((await reopen()).starsFor('s/p/l1'), 3);
  });

  test('where a level stopped is kept a day: a level never opened again does not stay in the file', () async {
    final store = await reopen();
    store.saveResume('s/p/l1', const LevelResume(seed: 1, index: 2, firstTryRight: 1, missed: [], due: [], known: []));
    await store.saved;
    expect(file.readAsStringSync(), contains('s/p/l1'));
    now = now.add(const Duration(hours: 25));
    store.recordLevel('s/p/l2', 3); // any later save
    await store.saved;
    final saved = json.decode(file.readAsStringSync()) as Map<String, dynamic>;
    expect(((saved['profiles'] as List).single as Map<String, dynamic>)['resume'], isEmpty);
  });
}

/// Storage whose rescue copy always fails, as on a full or read-only disk.
class _NoRescueStorage implements ProgressStorage {
  _NoRescueStorage(this.data);
  final String data;
  final List<String> writes = [];

  @override
  Future<String?> read() async => data;

  @override
  Future<void> write(String data) async => writes.add(data);

  @override
  Future<void> keepDamaged() async => throw const FileSystemException('no room');
}
