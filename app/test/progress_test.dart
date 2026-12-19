// Progress is saved on the phone, so stars survive closing the app (tracker P0-16).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/progress/progress_store.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('md-progress'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('stars survive closing and reopening the app', () async {
    final file = File('${dir.path}/progress.json');
    final first = await ProgressStore.open(FileProgressStorage(file));
    first.recordLevel('letters-1', 2);
    first.recordLevel('letters-2', 3);
    await first.saved;

    final again = await ProgressStore.open(FileProgressStorage(file));
    expect(again.starsFor('letters-1'), 2);
    expect(again.starsFor('letters-2'), 3);
    expect(again.isDone('letters-3'), isFalse);
  });

  test('a first launch with no file starts with nothing done', () async {
    final store = await ProgressStore.open(FileProgressStorage(File('${dir.path}/none.json')));
    expect(store.starsFor('letters-1'), isNull);
  });

  test('a damaged file starts fresh instead of crashing, and keeps a copy', () async {
    final file = File('${dir.path}/progress.json')..writeAsStringSync('{not json');
    final store = await ProgressStore.open(FileProgressStorage(file));
    expect(store.starsFor('letters-1'), isNull);
    expect(File('${dir.path}/progress.json.damaged').readAsStringSync(), '{not json');
    store.recordLevel('letters-1', 1);
    await store.saved;
    expect((await ProgressStore.open(FileProgressStorage(file))).starsFor('letters-1'), 1);
  });

  test('saving leaves no half-written file behind', () async {
    final file = File('${dir.path}/progress.json');
    final store = await ProgressStore.open(FileProgressStorage(file));
    store.recordLevel('letters-1', 3);
    await store.saved;
    expect(dir.listSync().map((f) => f.uri.pathSegments.last), ['progress.json']);
  });
}
