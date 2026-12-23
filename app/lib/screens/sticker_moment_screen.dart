// The moment a sticker is earned (BadgeSticker README): full screen, once. The
// sticker grows in, a chime plays, and one button puts it in the book. Its
// spoken title waits for recordings (C-26); the words are on screen.
import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';

import '../audio/lesson_audio.dart';
import '../design/components/badge_sticker.dart';
import '../design/components/md_components.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/rewards.dart';
import 'sticker_book_screen.dart';

class StickerMomentScreen extends StatefulWidget {
  const StickerMomentScreen({super.key, required this.sticker, required this.audio});
  final Sticker sticker;
  final LessonAudio audio;

  @override
  State<StickerMomentScreen> createState() => _StickerMomentScreenState();
}

class _StickerMomentScreenState extends State<StickerMomentScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this);
  late final Animation<double> _scale = CurvedAnimation(parent: _grow, curve: MdMotion.enter);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _grow.duration = MdMotion.of(context, MdMotion.celebrate);
    _grow.duration == Duration.zero ? _grow.value = 1 : _grow.forward();
    widget.audio.playEffect(SoundEffect.stars);
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final title = stickerTitle(t, widget.sticker);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(MdSpace.s5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(t.stickerNew, style: md.text.title, textAlign: TextAlign.center),
                  ),
                  const SizedBox(height: MdSpace.s6),
                  ScaleTransition(
                    scale: _scale,
                    child: Transform.scale(
                      scale: 1.5,
                      child: BadgeSticker(title: title, family: widget.sticker.family, earned: true, icon: stickerIcon(widget.sticker)),
                    ),
                  ),
                  const SizedBox(height: MdSpace.s7),
                  ChunkyButton(label: t.actionPutInBook, icon: MdIcons.check, onPressed: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
