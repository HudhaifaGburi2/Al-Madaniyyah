// In phone landscape every step's main button is on screen without scrolling
// (tracker P0-20 item 11): a child who cannot read does not know to scroll.
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/letter_card.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() async => content = await ContentLibrary.load(rootBundle));

  for (final locale in const [en, ar]) {
    for (final scale in [1.0, 1.5]) {
      testWidgets('landscape phone, text ${scale}x: Listen\'s Continue is on screen (${locale.languageCode})', (tester) async {
        tester.view.physicalSize = const Size(2400, 1080);
        tester.view.devicePixelRatio = 2.75;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final section = content.sections.first;
        await tester.pumpWidget(
          mdApp(
            LevelScreen(
              level: content.levelsFor(section.id).first,
              section: section,
              content: content,
              progress: ProgressStore.memory(),
              audio: RecordingAudio(),
              random: Random(1),
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();
        final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
        final button = tester.getRect(find.byType(ChunkyButton));
        expect(screen.contains(button.bottomCenter - const Offset(0, 1)), isTrue, reason: 'Continue at $button, screen $screen');
        final card = tester.getRect(find.byType(LetterCard));
        expect(screen.contains(card.topCenter) && screen.contains(card.bottomCenter - const Offset(0, 1)), isTrue, reason: 'card at $card');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
