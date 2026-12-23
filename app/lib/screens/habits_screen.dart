// The child's healthy habits: the first is there from the start and each fruit brings a
// new one. A tap says it aloud and marks it done today; a second tap takes that back.
// Nothing is counted against a child who did not do one.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../design/components/round_buttons.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/gifts.dart';
import '../progress/progress_store.dart';
import 'gift_words.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key, required this.progress, required this.audio});
  final ProgressStore progress;
  final LessonAudio audio;

  static Key habitKey(Habit h) => Key('habit-${h.name}');

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  @override
  void initState() {
    super.initState();
    widget.audio.playPrompt('habitsAsk');
  }

  void _tap(Habit habit, bool done) {
    widget.progress.toggleHabit(habit);
    if (!done) sayHabit(widget.audio, habit);
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
            child: ListenableBuilder(
              listenable: widget.progress,
              builder: (context, _) {
                final child = widget.progress.active;
                final known = habitsAfter(child.gifts.length);
                return ListView(
                  padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                  children: [
                    Row(
                      children: [
                        MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
                        const SizedBox(width: MdSpace.s2),
                        Expanded(child: Text(t.habitsTitle, style: md.text.title)),
                      ],
                    ),
                    const SizedBox(height: MdSpace.s4),
                    Text(t.habitsAsk, style: md.text.bodyKid),
                    const SizedBox(height: MdSpace.s4),
                    for (final habit in known)
                      if (child.habits[habit]?.contains(widget.progress.today) ?? false case final done)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: MdSpace.s3),
                          child: Semantics(
                            button: true,
                            label: done ? t.habitDoneToday(habitWord(t, habit)) : habitWord(t, habit),
                            excludeSemantics: true,
                            child: Material(
                              color: done ? c.brandSoft : c.surfaceRaised,
                              borderRadius: MdRadius.rLg,
                              child: InkWell(
                                key: HabitsScreen.habitKey(habit),
                                borderRadius: MdRadius.rLg,
                                onTap: () => _tap(habit, done),
                                child: Container(
                                  constraints: const BoxConstraints(minHeight: 88),
                                  padding: const EdgeInsetsDirectional.all(MdSpace.s4),
                                  decoration: BoxDecoration(
                                    borderRadius: MdRadius.rLg,
                                    border: Border.all(color: done ? c.brand : c.line, width: 2),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(habitIcon(habit), size: MdSize.iconLg, color: done ? c.brand : c.sky),
                                      const SizedBox(width: MdSpace.s4),
                                      Expanded(child: Text(habitWord(t, habit), style: md.text.bodyKid)),
                                      const SizedBox(width: MdSpace.s2),
                                      Icon(
                                        done ? MdIcons.checkCircle : MdIcons.circle,
                                        size: MdSize.iconMd,
                                        color: done ? c.brand : c.lineStrong,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    if (known.length < Habit.values.length && widget.progress.settings.giftsOn)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: MdSpace.s2),
                        child: Text(t.habitsMore, style: md.text.caption, textAlign: TextAlign.center),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
