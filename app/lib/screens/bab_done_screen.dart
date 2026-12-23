// The end of a bab: the child stands in the grove, the dates fall, and the words are
// the ones said after every drawing.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../audio/lines.dart';
import '../audio/sound_queue.dart';
import '../content/model.dart';
import '../design/components/md_components.dart';
import '../design/grove/breeze.dart';
import '../design/grove/grove_backdrop.dart';
import '../design/icons.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';

class BabDoneScreen extends StatefulWidget {
  const BabDoneScreen({super.key, required this.bab, required this.audio, this.childName = '', this.girl = false});
  final Bab bab;
  final LessonAudio audio;
  final String childName;
  final bool girl;

  @override
  State<BabDoneScreen> createState() => _BabDoneScreenState();
}

class _BabDoneScreenState extends State<BabDoneScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _cheer = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900));
  late final SoundQueue _sound = SoundQueue(widget.audio);

  @override
  void initState() {
    super.initState();
    _cheer.forward();
    _sound.play([
      Sound.effect(SoundEffect.stars),
      Sound.line(SpokenLine(LineKey.praiseDraw, childName: widget.childName, girl: widget.girl)),
    ]);
  }

  @override
  void dispose() {
    _cheer.dispose();
    _sound.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final who = widget.girl ? 'girl' : 'boy';
    return Scaffold(
      backgroundColor: MdGrove.sky,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Breeze(child: GroveBackdrop(cheer: _cheer, cheering: true)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(MdSpace.s6),
                    decoration: BoxDecoration(color: md.colors.surfaceRaised, borderRadius: MdRadius.rXl, boxShadow: MdShadow.large),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const StarRow(earned: 3, size: 56, celebrate: true),
                        const SizedBox(height: MdSpace.s5),
                        Text(t.babDone(widget.bab.nameAr), style: md.text.display, textAlign: TextAlign.center),
                        const SizedBox(height: MdSpace.s3),
                        Text(
                          widget.childName.isEmpty ? t.praiseDraw(who) : t.praiseDrawFor(who, widget.childName),
                          style: md.text.title.copyWith(color: md.colors.brand),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: MdSpace.s6),
                        ChunkyButton(label: t.actionContinue, icon: MdIcons.arrowForward, onPressed: () => Navigator.of(context).pop()),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
