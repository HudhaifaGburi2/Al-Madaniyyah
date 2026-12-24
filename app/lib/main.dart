import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'audio/device_audio.dart';
import 'audio/just_audio_backend.dart' if (dart.library.js_interop) 'audio/web_backend.dart';
import 'audio/lesson_audio.dart';
import 'content/library.dart';
import 'design/components/md_components.dart';
import 'design/fallback_localizations.dart';
import 'design/focus_ring.dart';
import 'design/locales.dart';
import 'design/md_theme.dart';
import 'design/tokens.dart';
import 'l10n/app_localizations.dart';
import 'progress/progress_store.dart';
import 'screens/first_run_screen.dart';
import 'screens/map_screen.dart';
import 'screens/opening_screen.dart';
import 'screens/welcome_screen.dart';
import 'tutor/tutor_lines.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLibrary.load(rootBundle); // bundled: lessons work offline
  final progress = await openSavedProgress(getApplicationSupportDirectory); // private to the app
  // tools/web/build.sh: the page for showing the app starts with every lesson open.
  if (const bool.fromEnvironment('DEMO')) progress.updateSettings((s) => s.copyWith(allOpen: true));
  final tutorLines = await TutorLines.load(rootBundle);
  final audio = DeviceLessonAudio(
    tutorLines: tutorLines,
    backend: phoneAudio(),
    settings: progress.settingsListenable,
    girl: () => progress.active.girl == true,
    languageCode: () => mdAppLocale(
      chosenTag: progress.settings.localeTag,
      phoneLocales: WidgetsBinding.instance.platformDispatcher.locales,
    ).locale.languageCode,
  );
  runApp(MadaniyyahApp(content: content, progress: progress, audio: audio, tutorLines: tutorLines, onButtonRelease: audio.buttonTap));
}

class MadaniyyahApp extends StatefulWidget {
  const MadaniyyahApp({
    super.key,
    required this.content,
    this.audio = const SilentLessonAudio(),
    this.progress,
    this.tutorLines,
    this.initialLocale,
    this.onButtonRelease,
  });

  final ContentLibrary content;
  final LessonAudio audio;
  final ProgressStore? progress;

  /// The tutor's sentences; without them there is no family session (tests, previews).
  final TutorLines? tutorLines;

  /// Forces one interface language, ready or not: for tests and previews.
  /// Null means the family's choice, else the phone's language when it is
  /// ready, otherwise English (tracker D-11). Lessons are always Arabic.
  final Locale? initialLocale;

  /// The soft tap every ChunkyButton makes when released; none when null.
  final VoidCallback? onButtonRelease;

  @override
  State<MadaniyyahApp> createState() => _MadaniyyahAppState();
}

class _MadaniyyahAppState extends State<MadaniyyahApp> with WidgetsBindingObserver {
  // Without a saved store (tests, previews) the first run is already done.
  late final ProgressStore _progress = widget.progress ?? ProgressStore.memory(settings: const AppSettings(firstRunDone: true));

  final _navigator = GlobalKey<NavigatorState>();

  /// The child has walked through the gate in this session.
  bool _inside = !OpeningScreen.enabled;
  DateTime? _leftAt;

  /// Away this long, coming back is a new session: the walk and the basmala again.
  static const _newSessionAfter = Duration(minutes: 30);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _leftAt ??= _progress.now;
      return;
    }
    final left = _leftAt;
    _leftAt = null;
    if (left == null || !OpeningScreen.enabled || _progress.now.difference(left) < _newSessionAfter) return;
    _navigator.currentState?.popUntil((r) => r.isFirst); // a level left open has saved its place
    setState(() => _inside = false);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// With no language picked the app follows the phone's, even while it runs.
  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: _progress.settingsListenable,
      builder: (context, settings, _) {
        final forced = widget.initialLocale;
        final meta = forced != null
            ? mdLocaleFor(forced)
            : mdAppLocale(chosenTag: settings.localeTag, phoneLocales: WidgetsBinding.instance.platformDispatcher.locales);
        return MaterialApp(
          navigatorKey: _navigator,
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (c) => L10n.of(c).appTitle,
          locale: forced ?? meta.locale,
          supportedLocales: mdLocales.map((m) => m.locale),
          localizationsDelegates: const [
            ...mdFallbackDelegates, // must come before the Global* delegates
            L10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          theme: buildMdTheme(brightness: Brightness.light, locale: meta),
          darkTheme: buildMdTheme(brightness: Brightness.dark, locale: meta),
          themeMode: ThemeMode.light, // kids' screens stay light
          // The phone's text size is honoured up to 1.5x; layouts wrap above
          // that rather than clip (design system README).
          builder: (context, child) {
            final scaled = MdFocusRingLayer(child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: child!));
            final tap = widget.onButtonRelease;
            return tap == null ? scaled : MdButtonSound(onRelease: tap, child: scaled);
          },
          home: Builder(
            builder: (context) => AnimatedSwitcher(
              duration: MdMotion.of(context, MdMotion.celebrate),
              layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
              child: !settings.firstRunDone
                  ? FirstRunScreen(progress: _progress, current: meta, audio: widget.audio)
                  : WelcomeScreen.enabled && settings.consentDay == null
                  ? WelcomeScreen(progress: _progress, audio: widget.audio)
                  : !_inside
                  ? OpeningScreen(progress: _progress, audio: widget.audio, onEnter: () => setState(() => _inside = true))
                  : MapScreen(content: widget.content, progress: _progress, audio: widget.audio, tutorLines: widget.tutorLines),
            ),
          ),
        );
      },
    );
  }
}
