// The app honours the phone's text size up to 1.5x, and the main screens wrap
// rather than overflow at that size (design system README, tracker P0-20 item 9).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:madaniyyah/screens/parent_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/audio.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('a phone at 3x text gets 1.5x, and map, level and parent area fit (${locale.languageCode})', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      tester.platformDispatcher.textScaleFactorTestValue = 3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final progress = ProgressStore.memory(settings: const AppSettings(firstRunDone: true));
      await tester.pumpWidget(MadaniyyahApp(content: content, audio: RecordingAudio(), progress: progress, initialLocale: locale));
      await tester.pumpAndSettle();

      final scaler = MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first));
      expect(scaler.scale(10), 15);

      // A level, from the glowing node, then out again with the stop question.
      final t = lookupL10n(locale);
      await tester.tap(find.bySemanticsLabel(t.levelLabel('1')));
      await tester.pumpAndSettle();
      expect(find.byType(LevelScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(t.actionStop));
      await tester.pumpAndSettle();

      // The parent area, already unlocked.
      progress.parentGatePassed();
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      openParentArea(nav.context, progress: progress, content: content, audio: RecordingAudio());
      await tester.pumpAndSettle();
      expect(find.byType(ParentScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
