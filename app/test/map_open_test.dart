// A lesson opens with the glowing level and its banner (title and book
// button) both in view, so a child always sees where they are (tracker P0-20
// item 10).
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/content/library.dart';
import 'package:madaniyyah/design/components/letter_tile.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';
import 'package:madaniyyah/main.dart';
import 'package:madaniyyah/progress/progress_store.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/audio.dart';
import 'helpers/content.dart';

void main() {
  late ContentLibrary content;
  setUpAll(() => content = sampleContent());

  for (final (name, size) in const [('phone', Size(1080, 2400)), ('phone landscape', Size(2400, 1080))]) {
    for (final done in [0, 3, 6]) {
      testWidgets('$name, $done levels done: the glowing level and the lesson banner are on screen', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.reset);
        final store = ProgressStore.memory(settings: const AppSettings(firstRunDone: true));
        final levels = content.levelsFor(content.sections.first.id);
        for (final l in levels.take(done)) {
          store.recordLevel(l.id, 3);
        }
        await tester.pumpWidget(MadaniyyahApp(content: content, audio: RecordingAudio(), progress: store, initialLocale: const Locale('en')));
        await tester.pumpAndSettle();
        await openLesson(tester);
        final t = lookupL10n(const Locale('en'));
        final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
        final node = find.byWidgetPredicate((w) => w is LetterTile && w.state == LevelState.current);
        expect(screen.contains(tester.getRect(node).topCenter) && screen.contains(tester.getRect(node).bottomCenter), isTrue,
            reason: 'the glowing level');
        final band = tester.getRect(find.text(t.worldTitle('1')));
        expect(screen.contains(band.topLeft) && screen.contains(band.bottomRight), isTrue, reason: 'the lesson banner, at $band in $screen');
      });
    }
  }
}
