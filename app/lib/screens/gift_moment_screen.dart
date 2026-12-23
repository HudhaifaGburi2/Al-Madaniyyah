// After every three letters (Hg, 2026-12-23): the child calls a parent, and the two of
// them see what was finished, a fruit the parents may buy, and one healthy habit to
// start together. The fruit then waits in the parent area until they say it was given.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/library.dart';
import '../design/components/md_components.dart';
import '../design/grove/fruit.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/gifts.dart';
import '../progress/progress_store.dart';
import 'gift_card.dart';
import 'gift_words.dart';

class GiftMomentScreen extends StatefulWidget {
  const GiftMomentScreen({super.key, required this.gift, required this.child, required this.content, required this.audio});
  final Gift gift;
  final ChildProfile child;
  final ContentLibrary content;
  final LessonAudio audio;

  static const togetherKey = Key('gift-together');
  static const laterKey = Key('gift-later');
  static const keepKey = Key('gift-keep');
  static const habitKey = Key('gift-habit');

  @override
  State<GiftMomentScreen> createState() => _GiftMomentScreenState();
}

class _GiftMomentScreenState extends State<GiftMomentScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this);
  bool _started = false;
  bool _together = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _grow.duration = MdMotion.of(context, MdMotion.celebrate);
    _grow.duration == Duration.zero ? _grow.value = 1 : _grow.forward();
    widget.audio.playEffect(SoundEffect.stars).then((_) {
      if (mounted && !_together) widget.audio.playPrompt('giftKidCall');
    });
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  void _come() {
    setState(() => _together = true);
    sayHabit(widget.audio, widget.gift.habit);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          key: ValueKey(_together),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _together ? _parent(context) : _kid(context),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _kid(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return [
      Semantics(
        container: true,
        liveRegion: true,
        child: Text(t.giftKidTitle, style: md.text.display, textAlign: TextAlign.center),
      ),
      const SizedBox(height: MdSpace.s5),
      GiftLetters(gift: widget.gift, content: widget.content, size: 72),
      const SizedBox(height: MdSpace.s5),
      Center(
        child: ScaleTransition(
          scale: CurvedAnimation(parent: _grow, curve: MdMotion.enter),
          child: FruitPicture(widget.gift.fruit, size: 220, inBasket: true),
        ),
      ),
      const SizedBox(height: MdSpace.s5),
      Text(t.giftKidCall, style: md.text.title, textAlign: TextAlign.center),
      const SizedBox(height: MdSpace.s5),
      ChunkyButton(key: GiftMomentScreen.togetherKey, label: t.giftTogether, onPressed: _come),
      const SizedBox(height: MdSpace.s3),
      ChunkyButton(
        key: GiftMomentScreen.laterKey,
        label: t.giftLater,
        tone: ChunkyTone.neutral,
        onPressed: () => Navigator.of(context).pop(),
      ),
    ];
  }

  List<Widget> _parent(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    final habit = widget.gift.habit;
    final name = widget.child.nickname;
    Widget card(Widget child) => Container(
      padding: const EdgeInsetsDirectional.all(MdSpace.s5),
      decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.card(Brightness.light)),
      child: child,
    );
    return [
      card(
        Column(
          children: [
            Text(
              t.welcomeOverline,
              style: md.text.caption.copyWith(color: c.brand),
              textAlign: TextAlign.center,
            ),
            Text(name.isEmpty ? t.giftParentTitlePlain : t.giftParentTitle(name), style: md.text.title, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s4),
            FruitPicture(widget.gift.fruit, size: 120),
            const SizedBox(height: MdSpace.s4),
            Text(t.giftParentBody(fruitWord(t, widget.gift.fruit)), style: md.text.body, textAlign: TextAlign.center),
            const SizedBox(height: MdSpace.s2),
            Text(t.fruitCare, style: md.text.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
      const SizedBox(height: MdSpace.s4),
      card(
        InkWell(
          key: GiftMomentScreen.habitKey,
          onTap: () => sayHabit(widget.audio, habit), // hear it again
          child: Column(
            children: [
              Text(
                t.giftHabitTitle,
                style: md.text.caption.copyWith(color: c.brand),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: MdSpace.s3),
              Icon(habitIcon(habit), size: 56, color: c.sky),
              const SizedBox(height: MdSpace.s2),
              Text(habitWord(t, habit), style: md.text.title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
      const SizedBox(height: MdSpace.s5),
      ChunkyButton(key: GiftMomentScreen.keepKey, label: t.giftKeep, onPressed: () => Navigator.of(context).pop()),
    ];
  }
}
