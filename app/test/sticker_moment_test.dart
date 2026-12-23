// Earning a sticker (BadgeSticker README): a full-screen moment once, the
// sticker grows in, a chime, then one button, "Put it in my book". Never more
// than one moment per level.
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/badge_sticker.dart';
import 'package:madaniyyah/design/components/round_buttons.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/progress/rewards.dart';
import 'package:madaniyyah/screens/map_screen.dart';
import 'package:madaniyyah/screens/sticker_moment_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/audio.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));
  final t = lookupL10n(const Locale('en'));
  late ProgressStore store;
  late RecordingAudio audio;

  Future<void> launch(WidgetTester tester) async {
    store = ProgressStore.memory(
      clock: () => DateTime(2026, 12, 19, 10),
      settings: const AppSettings(firstRunDone: true, localeTag: 'en'),
    );
    audio = RecordingAudio();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MadaniyyahApp(content: content, progress: store, audio: audio));
    await tester.pumpAndSettle();
  }

  /// Opens a level from the map; [finish] marks it done while it is open, then the child stops.
  Future<void> play(WidgetTester tester, int number, {required bool finish}) async {
    await tester.tap(find.bySemanticsLabel(t.levelLabel('$number')));
    await tester.pumpAndSettle();
    if (finish) store.recordLevel(content.levelsFor('sample-letters')[number - 1].id, 3);
    await tester.tap(find.byType(MdCloseButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t.actionStop));
    await tester.pumpAndSettle();
  }

  testWidgets('a level that earns a sticker ends with its moment, once, and Put it in my book closes it', (tester) async {
    await launch(tester);
    audio.log.clear();
    await play(tester, 1, finish: true);
    expect(find.byType(StickerMomentScreen), findsOneWidget);
    expect(tester.widget<StickerMomentScreen>(find.byType(StickerMomentScreen)).sticker, Sticker.firstLevel);
    expect(find.text(t.stickerNew), findsOneWidget);
    expect(tester.widget<BadgeSticker>(find.byType(BadgeSticker)).earned, isTrue);
    expect(audio.log, contains('effect:stars'), reason: 'a chime');
    expect(audio.log.lastIndexOf('stop'), lessThan(audio.log.lastIndexOf('effect:stars')),
        reason: 'the level leaving must not stop the chime: nothing stops after it plays');

    await tester.tap(find.text(t.actionPutInBook));
    await tester.pumpAndSettle();
    expect(find.byType(StickerMomentScreen), findsNothing);
    expect(find.byType(MapScreen), findsOneWidget);

    await play(tester, 2, finish: false);
    expect(find.byType(StickerMomentScreen), findsNothing, reason: 'nothing new was earned');
  });
}
