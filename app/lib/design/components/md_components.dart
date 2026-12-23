// Core kid components. Each one speaks through [MdSounds]/haptics hooks you wire to your audio layer.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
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
        child: Text(
          text,
          style: style,
          textAlign: TextAlign.center,
          semanticsLabel: semanticsLabel,
          locale: const Locale('ar'),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

enum QaidaSize { xl, lg, md, sm }

enum ChunkyTone { brand, sky, gold, neutral }

/// The main kid button: a solid block with a darker bottom edge that sinks when pressed.
/// The soft tap a ChunkyButton makes when released (design system: ChunkyButton
/// and Motion, sound and haptics). The design layer does not play sound itself:
/// the app puts this above every screen and decides what it plays.
class MdButtonSound extends InheritedWidget {
  const MdButtonSound({super.key, required this.onRelease, required super.child});
  final VoidCallback onRelease;

  static VoidCallback? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<MdButtonSound>()?.onRelease;

  @override
  bool updateShouldNotify(MdButtonSound old) => old.onRelease != onRelease;
}

class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = ChunkyTone.brand,
    this.expand = true,
  });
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
      // Focusable, and Enter or Space presses it, for a keyboard or a switch.
      child: FocusableActionDetector(
        enabled: enabled,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _press()),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _press()),
        },
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: enabled
              ? (_) {
                  setState(() => _down = false);
                  _press();
                }
              : null,
          child: AnimatedContainer(
            duration: MdMotion.of(context, MdMotion.tap),
            constraints: const BoxConstraints(minHeight: MdSize.tapKid + MdSize.pressDepth),
            width: widget.expand ? double.infinity : null,
            margin: EdgeInsets.only(top: MdSize.pressDepth - depth),
            decoration: BoxDecoration(color: enabled ? edge : c.locked, borderRadius: MdRadius.rLg),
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
                    child: Text(
                      widget.label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: md.text.label.copyWith(color: enabled ? onFill : c.lockedInk),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Release: a light vibration, the app's soft tap, then the action.
  void _press() {
    HapticFeedback.lightImpact();
    MdButtonSound.maybeOf(context)?.call();
    widget.onPressed?.call();
  }
}

enum ChoiceState { idle, selected, correct, tryAgain, disabled }

/// "Find it": one Qaida item the child taps among 3 or 4.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.glyph, required this.state, required this.onTap, this.semanticsLabel, this.tryAgainLabel});
  final String glyph;
  final ChoiceState state;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  /// What screen readers hear when this tile turns try-again (ARB
  /// feedbackTryAgain): the tile is then a live region, so a child who cannot
  /// see the coral tile still hears it.
  final String? tryAgainLabel;

  @override
  Widget build(BuildContext context) {
    final c = MdTheme.of(context).colors;
    final side = MdSize.isTablet(MediaQuery.sizeOf(context)) ? MdSize.choiceTileTablet : MdSize.choiceTile;
    final (bg, border, ink, badge) = switch (state) {
      ChoiceState.idle => (c.surfaceRaised, c.lineStrong, c.ink, null),
      ChoiceState.selected => (c.skySoft, c.sky, c.ink, null),
      ChoiceState.correct => (c.brand, c.brandStrong, c.onBrand, Icons.check_rounded),
      ChoiceState.tryAgain => (c.coralSoft, c.coralInk, c.ink, Icons.replay_rounded),
      ChoiceState.disabled => (c.surfaceSunken, c.line, c.inkMuted, null),
    };
    final tryAgain = state == ChoiceState.tryAgain;
    return Semantics(
      container: true,
      button: true,
      selected: state == ChoiceState.selected,
      liveRegion: tryAgain,
      value: tryAgain ? tryAgainLabel : null,
      label: semanticsLabel ?? glyph,
      child: InkWell(
        onTap: state == ChoiceState.disabled ? null : onTap,
        borderRadius: MdRadius.rLg,
        child: AnimatedContainer(
          duration: MdMotion.of(context, MdMotion.quick),
          width: side,
          height: side,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: MdRadius.rLg,
            border: Border.all(color: border, width: 3),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The tile's label says the name; the glyph is not read out bare after it.
              ExcludeSemantics(
                child: QaidaText(glyph, size: QaidaSize.md, color: ink),
              ),
              if (badge != null)
                PositionedDirectional(
                  top: MdSpace.s2,
                  end: MdSpace.s2,
                  child: Icon(badge, color: ink, size: MdSize.iconSm),
                ),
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
/// With [celebrate] the earned stars drop in one by one (StarRating README); under
/// reduced motion they are all there at once.
class StarRow extends StatefulWidget {
  const StarRow({super.key, required this.earned, this.size = 40, this.celebrate = false});
  final int earned;
  final double size;
  final bool celebrate;

  static Key starKey(int i) => ValueKey('star-$i');

  @override
  State<StarRow> createState() => _StarRowState();
}

class _StarRowState extends State<StarRow> with SingleTickerProviderStateMixin {
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: MdMotion.celebrate * widget.earned.clamp(1, 3),
    value: 1,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.celebrate && widget.earned > 0 && !MdMotion.reduced(context)) _drop.forward(from: 0);
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final md = MdTheme.of(context);
    final c = md.colors;
    final t = L10n.of(context);
    final earned = widget.earned;
    return Semantics(
      label: t.starsOfThree(mdDigits(earned, md.locale), mdDigits(3, md.locale)),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final on = i < earned;
            final size = i == 1 ? widget.size * 1.25 : widget.size;
            // Earned: gold with a gold-ink outline. Not earned: surface-sunken with a
            // line-strong outline, never just faded.
            final star = Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.star_rounded, size: size, color: on ? c.gold : c.surfaceSunken),
                Icon(Icons.star_outline_rounded, size: size, color: on ? c.goldInk : c.lineStrong),
              ],
            );
            // Star i drops in during its own slice of the animation, with a bounce.
            final slice = on
                ? CurvedAnimation(
                    parent: _drop,
                    curve: Interval(i / earned, (i + 1) / earned, curve: MdMotion.bounce),
                  )
                : null;
            return Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: MdSpace.s1),
              child: ScaleTransition(key: StarRow.starKey(i), scale: slice ?? const AlwaysStoppedAnimation(1.0), child: star),
            );
          }),
        ),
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
    // Its own node, so the live region announces the message as it appears.
    return Semantics(
      container: true,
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
            Row(
              children: [
                Icon(icon, color: ink, size: MdSize.iconLg),
                const SizedBox(width: MdSpace.s3),
                Expanded(
                  child: Text(message, style: md.text.heading.copyWith(color: ink)),
                ),
              ],
            ),
            const SizedBox(height: MdSpace.s4),
            ChunkyButton(label: actionLabel, onPressed: onAction, tone: tone),
          ],
        ),
      ),
    );
  }
}

/// Grows a little and back, once (the `celebrate` duration), when [active] turns
/// on, or when it first appears already active; never under reduced motion.
/// The map's glowing node pulses once on open; Find it's right tile pulses after
/// two misses.
class PulseOnce extends StatefulWidget {
  const PulseOnce({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<PulseOnce> createState() => _PulseOnceState();
}

class _PulseOnceState extends State<PulseOnce> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: MdMotion.celebrate);
  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.08), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 1.08, end: 1.0), weight: 1),
  ]).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));
  bool _started = false;

  void _pulse() {
    if (!MdMotion.reduced(context)) _c.forward(from: 0);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.active) _pulse();
  }

  @override
  void didUpdateWidget(PulseOnce old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _pulse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _scale, child: widget.child);
}
