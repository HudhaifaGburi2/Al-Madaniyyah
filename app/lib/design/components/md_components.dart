// Core kid components. Each one speaks through [MdSounds]/haptics hooks you wire to your audio layer.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../locales.dart';
import '../md_theme.dart';
import '../tokens.dart';

/// Lesson content: always Arabic and RTL, in the Qaida font, whatever the UI language.
class QaidaText extends StatelessWidget {
  const QaidaText(this.text, {super.key, this.size = QaidaSize.lg, this.color, this.semanticsLabel});
  final String text;
  final QaidaSize size;
  final Color? color;
  final String? semanticsLabel; // e.g. the letter's name in the UI language

  @override
  Widget build(BuildContext context) {
    final c = color ?? MdTheme.of(context).colors.ink;
    final style = switch (size) {
      QaidaSize.xl => MdQaidaStyle.glyphXl(c),
      QaidaSize.lg => MdQaidaStyle.glyphLg(c),
      QaidaSize.md => MdQaidaStyle.glyphMd(c),
      QaidaSize.sm => MdQaidaStyle.glyphSm(c),
    };
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Transform.translate(
        offset: Offset(0, -MdQaidaStyle.inkLift(text) * style.fontSize!),
        child: Text(text, style: style, textAlign: TextAlign.center, semanticsLabel: semanticsLabel,
            locale: const Locale('ar'), textScaler: TextScaler.noScaling),
      ),
    );
  }
}

enum QaidaSize { xl, lg, md, sm }

enum ChunkyTone { brand, sky, gold, neutral }

/// The main kid button: a solid block with a darker bottom edge that sinks when pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({super.key, required this.label, required this.onPressed, this.icon, this.tone = ChunkyTone.brand, this.expand = true});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ChunkyTone tone;
  final bool expand;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final (fill, edge, onFill) = switch (widget.tone) {
      ChunkyTone.brand => (c.brand, c.brandStrong, c.onBrand),
      ChunkyTone.sky => (c.sky, c.skyStrong, c.onSky),
      ChunkyTone.gold => (c.gold, c.goldInk, c.onGold),
      ChunkyTone.neutral => (c.surfaceRaised, c.lineStrong, c.ink),
    };
    final enabled = widget.onPressed != null;
    final depth = _down ? 0.0 : MdSize.pressDepth;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled
            ? (_) {
                setState(() => _down = false);
                HapticFeedback.lightImpact();
                widget.onPressed!();
              }
            : null,
        child: AnimatedContainer(
          duration: MdMotion.of(context, MdMotion.tap),
          constraints: const BoxConstraints(minHeight: MdSize.tapKid + MdSize.pressDepth),
          width: widget.expand ? double.infinity : null,
          margin: EdgeInsets.only(top: MdSize.pressDepth - depth),
          decoration: BoxDecoration(
            color: enabled ? edge : c.locked,
            borderRadius: MdRadius.rLg,
          ),
          padding: EdgeInsets.only(bottom: depth),
          child: Container(
            constraints: const BoxConstraints(minHeight: MdSize.tapKid),
            padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s5, vertical: MdSpace.s3),
            decoration: BoxDecoration(color: enabled ? fill : c.locked, borderRadius: MdRadius.rLg),
            child: Row(
              mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: MdSize.iconMd, color: enabled ? onFill : c.lockedInk),
                  const SizedBox(width: MdSpace.s3),
                ],
                Flexible(
                  child: Text(widget.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: md.text.label.copyWith(color: enabled ? onFill : c.lockedInk)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum ChoiceState { idle, selected, correct, tryAgain, disabled }

/// "Find it": one Qaida item the child taps among 3 or 4.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.glyph, required this.state, required this.onTap, this.semanticsLabel});
  final String glyph;
  final ChoiceState state;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final (bg, border, ink, badge) = switch (state) {
      ChoiceState.idle => (c.surfaceRaised, c.lineStrong, c.ink, null),
      ChoiceState.selected => (c.skySoft, c.sky, c.ink, null),
      ChoiceState.correct => (c.brand, c.brandStrong, c.onBrand, Icons.check_rounded),
      ChoiceState.tryAgain => (c.coralSoft, c.coralInk, c.ink, Icons.replay_rounded),
      ChoiceState.disabled => (c.surfaceSunken, c.line, c.inkMuted, null),
    };
    return Semantics(
      button: true,
      selected: state == ChoiceState.selected,
      label: semanticsLabel ?? glyph,
      child: InkWell(
        onTap: state == ChoiceState.disabled ? null : onTap,
        borderRadius: MdRadius.rLg,
        child: AnimatedContainer(
          duration: MdMotion.of(context, MdMotion.quick),
          width: MdSize.choiceTile,
          height: MdSize.choiceTile,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: MdRadius.rLg,
            border: Border.all(color: border, width: 3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              QaidaText(glyph, size: QaidaSize.md, color: ink),
              if (badge != null)
                PositionedDirectional(top: MdSpace.s2, end: MdSpace.s2, child: Icon(badge, color: ink, size: MdSize.iconSm)),
            ],
          ),
        ),
      ),
    );
  }
}

enum MicState { idle, listening, checking, right, tryAgain, couldntHear, offline }

/// "Say it": the big round microphone. The caller drives [state] from the recorder and the AI ear.
class MicButton extends StatelessWidget {
  const MicButton({super.key, required this.state, required this.onPressed, required this.semanticsLabel});
  final MicState state;
  final VoidCallback? onPressed;
  final String semanticsLabel; // from ARB, e.g. "Press and say it"

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final (fill, ring, icon, iconColor) = switch (state) {
      MicState.idle => (c.sky, c.skySoft, Icons.mic_rounded, c.onSky),
      MicState.listening => (c.coral, c.coralSoft, Icons.graphic_eq_rounded, c.onCoral),
      MicState.checking => (c.surfaceRaised, c.skySoft, Icons.hourglass_top_rounded, c.sky),
      MicState.right => (c.brand, c.brandSoft, Icons.check_rounded, c.onBrand),
      MicState.tryAgain => (c.coralSoft, c.coralSoft, Icons.replay_rounded, c.coralInk),
      MicState.couldntHear => (c.surfaceRaised, c.goldSoft, Icons.hearing_rounded, c.goldInk),
      MicState.offline => (c.locked, c.surfaceSunken, Icons.cloud_off_rounded, c.lockedInk),
    };
    return Semantics(
      button: true,
      liveRegion: true,
      label: semanticsLabel,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedContainer(
          duration: MdMotion.of(context, MdMotion.standard),
          curve: MdMotion.enter,
          width: MdSize.micButton + 32,
          height: MdSize.micButton + 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
          child: Container(
            width: MdSize.micButton,
            height: MdSize.micButton,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(color: state == MicState.tryAgain ? c.coralInk : fill, width: 3),
            ),
            child: Icon(icon, size: 56, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// 0 to 3 stars for a finished level. Stars are earned for accuracy, never speed.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.earned, this.size = 40});
  final int earned;
  final double size;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    return Semantics(
      label: '${mdDigits(earned, md.locale)} / ${mdDigits(3, md.locale)}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final on = i < earned;
          return Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s1),
            child: Icon(on ? Icons.star_rounded : Icons.star_outline_rounded,
                size: i == 1 ? size * 1.25 : size, color: on ? md.colors.gold : md.colors.lineStrong),
          );
        }),
      ),
    );
  }
}

enum FeedbackKind { right, tryAgain, couldntHear }

/// The banner that slides up after a check. Always paired with a sound and a spoken line.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({super.key, required this.kind, required this.message, required this.actionLabel, required this.onAction});
  final FeedbackKind kind;
  final String message, actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final (bg, ink, icon, tone) = switch (kind) {
      FeedbackKind.right => (c.brandSoft, c.brandStrong, Icons.check_circle_rounded, ChunkyTone.brand),
      FeedbackKind.tryAgain => (c.coralSoft, c.coralInk, Icons.replay_circle_filled_rounded, ChunkyTone.sky),
      FeedbackKind.couldntHear => (c.goldSoft, c.goldInk, Icons.hearing_rounded, ChunkyTone.sky),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s5, MdSpace.s5, MdSpace.s5, MdSpace.s6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(MdRadius.xl)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: ink, size: MdSize.iconLg),
              const SizedBox(width: MdSpace.s3),
              Expanded(child: Text(message, style: md.text.heading.copyWith(color: ink))),
            ]),
            const SizedBox(height: MdSpace.s4),
            ChunkyButton(label: actionLabel, onPressed: onAction, tone: tone),
          ],
        ),
      ),
    );
  }
}
