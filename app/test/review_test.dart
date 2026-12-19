// Smart review on the phone (tracker P1-03): a missed item comes back the next
// day, a known one comes back later and later, and a mastered one fades out.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/progress/days.dart';
import 'package:madaniyyah/progress/review.dart';

void main() {
  const d0 = '2026-12-19';

  test('a miss starts the item again and brings it back tomorrow', () {
    var r = answer(null, firstTry: true, today: d0);
    r = answer(r, firstTry: false, today: addDays(d0, 3));
    expect(r.box, 0);
    expect(r.missed, 1);
    expect(r.lastMiss, addDays(d0, 3));
    expect(r.due, addDays(d0, 4));
  });

  test('right first time moves an item up once a day, however often it is answered that day', () {
    var r = answer(null, firstTry: true, today: d0);
    r = answer(r, firstTry: true, today: d0);
    r = answer(r, firstTry: true, today: d0);
    expect(r.box, 1);
    expect(r.right, 3);
  });

  test('after a miss, the next right answers that day move the item up only once', () {
    var r = answer(null, firstTry: false, today: d0);
    r = answer(r, firstTry: true, today: d0);
    r = answer(r, firstTry: true, today: d0);
    expect(r.box, 1);
  });

  test('known items come back later and later', () {
    var r = answer(null, firstTry: true, today: d0);
    final gaps = <int>[];
    var day = d0;
    for (var i = 0; i < 3; i++) {
      gaps.add(daysBetween(day, r.due!));
      day = r.due!;
      r = answer(r, firstTry: true, today: day);
    }
    expect(gaps, orderedEquals([...gaps]..sort()));
    expect(gaps.toSet(), hasLength(3), reason: 'each gap is longer than the last');
  });

  test('after right answers on 4 different days an item is mastered and fades out of review', () {
    ItemRecord? r;
    var day = d0;
    for (var i = 0; i < masteredBox; i++) {
      r = answer(r, firstTry: true, today: day);
      day = r.due ?? addDays(day, 1);
    }
    expect(isMastered(r!), isTrue);
    expect(dueItems({'a': r}, addDays(d0, 365)), isEmpty);
  });

  test('due items: the most missed first, then the longest waiting; nothing answered right today', () {
    final today = addDays(d0, 5);
    final items = {
      'missed-twice': ItemRecord(box: 0, right: 0, missed: 2, lastSeen: addDays(d0, 4), lastMiss: addDays(d0, 4), due: addDays(d0, 5)),
      'missed-once-early': ItemRecord(box: 0, right: 1, missed: 1, lastSeen: addDays(d0, 1), lastMiss: addDays(d0, 1), due: addDays(d0, 2)),
      'known-due': ItemRecord(box: 2, right: 2, missed: 0, lastSeen: addDays(d0, 2), due: addDays(d0, 5)),
      'not-yet': ItemRecord(box: 2, right: 2, missed: 0, lastSeen: addDays(d0, 4), due: addDays(d0, 7)),
      'mastered': ItemRecord(box: masteredBox, right: 9, missed: 3, lastSeen: d0, due: d0),
    };
    expect(dueItems(items, today), ['missed-twice', 'missed-once-early', 'known-due']);
    expect(dueItems(items, today, limit: 2), ['missed-twice', 'missed-once-early']);
  });

  test('the top 3 missed sounds leave out mastered ones', () {
    final items = {
      'a': ItemRecord(box: 0, right: 0, missed: 5, lastMiss: d0),
      'b': ItemRecord(box: 1, right: 2, missed: 2, lastMiss: d0),
      'c': ItemRecord(box: masteredBox, right: 9, missed: 9, lastMiss: d0),
      'd': ItemRecord(box: 0, right: 0, missed: 1, lastMiss: d0),
      'e': ItemRecord(box: 0, right: 0, missed: 1, lastMiss: addDays(d0, 1)),
      'f': ItemRecord(box: 2, right: 3, missed: 0),
    };
    expect(topMissed(items), ['a', 'b', 'e']);
  });

  test('status for the parent: new, practising or mastered', () {
    expect(statusOf(null), ItemStatus.fresh);
    expect(statusOf(answer(null, firstTry: false, today: d0)), ItemStatus.practise);
    expect(statusOf(ItemRecord(box: masteredBox, right: 4, missed: 0)), ItemStatus.mastered);
  });

  test('records survive a round trip through JSON', () {
    final r = answer(answer(null, firstTry: false, today: d0), firstTry: true, today: addDays(d0, 1)).copyWith(traced: true);
    expect(ItemRecord.fromJson(r.toJson()), r);
  });
}
