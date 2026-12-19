// Pictures of the key screens in Arabic and English, so the look can be checked
// against the design system's previews (tracker P1-15). Rendered on Linux only:
// other systems draw text a few pixels differently.
// Update with: flutter test --update-goldens test/goldens_test.dart
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/letter_card.dart';
import 'package:madaniyyah/design/components/md_components.dart';
import 'package:madaniyyah/design/components/trace_pad.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:madaniyyah/screens/level_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app.dart';
import 'helpers/audio.dart';
import 'helpers/fonts.dart';

late ContentLibrary content;
final skip = !Platform.isLinux;

Future<void> phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(392, 873);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> pumpLevel(WidgetTester tester, Locale locale) async {
  await phone(tester);
  final section = content.sections.single;
  await tester.pumpWidget(mdApp(
    LevelScreen(
      level: content.levelsFor(section.id).first,
      section: section,
      content: content,
      progress: ProgressStore.memory(),
      audio: RecordingAudio(),
      random: Random(7),
    ),
    locale: locale,
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadMdFonts();
    content = await ContentLibrary.load(rootBundle);
  });

  for (final locale in const [en, ar]) {
    final t = lookupL10n(locale);

    testWidgets('map ($locale)', skip: skip, (tester) async {
      await phone(tester);
      final progress = ProgressStore.memory()
        ..recordLevel('letters-1', 3)
        ..recordLevel('letters-2', 2);
      await tester.pumpWidget(MadaniyyahApp(content: content, progress: progress, audio: RecordingAudio(), initialLocale: locale));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/map_${locale.languageCode}.png'));
    });

    testWidgets('listen ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/listen_${locale.languageCode}.png'));
    });

    testWidgets('find it, after one miss ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      await tester.tap(find.text(t.actionContinue));
      await tester.pumpAndSettle();
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph != 'ا').first);
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/find_miss_${locale.languageCode}.png'));
      await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == 'ا'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/find_right_${locale.languageCode}.png'));
    });

    testWidgets('trace it, then the stars ($locale)', skip: skip, (tester) async {
      await pumpLevel(tester, locale);
      String? heard;
      for (var guard = 0; guard < 12 && find.byType(TracePad).evaluate().isEmpty; guard++) {
        if (find.byType(LetterCard).evaluate().isNotEmpty) {
          heard = tester.widget<LetterCard>(find.byType(LetterCard)).glyph;
        } else {
          await tester.tap(find.byWidgetPredicate((w) => w is ChoiceTile && w.glyph == heard));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text(t.actionContinue));
        await tester.pumpAndSettle();
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/trace_${locale.languageCode}.png'));
    });
  }
}
