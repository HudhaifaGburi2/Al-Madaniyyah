import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'audio/device_audio.dart';
import 'audio/just_audio_backend.dart';
import 'audio/lesson_audio.dart';
import 'content/library.dart';
import 'design/components/md_components.dart';
import 'design/fallback_localizations.dart';
import 'design/focus_ring.dart';
import 'design/locales.dart';
import 'design/md_theme.dart';
import 'l10n/app_localizations.dart';
import 'progress/progress_store.dart';
import 'screens/first_run_screen.dart';
import 'screens/map_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLibrary.load(rootBundle); // bundled: lessons work offline
  final progress = await openSavedProgress(getApplicationSupportDirectory); // private to the app
  final audio = DeviceLessonAudio(
    backend: JustAudioBackend(),
    settings: progress.settingsListenable,
    languageCode: () => mdAppLocale(
      chosenTag: progress.settings.localeTag,
      phoneLocales: WidgetsBinding.instance.platformDispatcher.locales,
    ).locale.languageCode,
  );
  runApp(MadaniyyahApp(content: content, progress: progress, audio: audio, onButtonRelease: audio.buttonTap));
}

class MadaniyyahApp extends StatefulWidget {
  const MadaniyyahApp({
    super.key,
    required this.content,
    this.audio = const SilentLessonAudio(),
    this.progress,
    this.initialLocale,
    this.onButtonRelease,
  });

  final ContentLibrary content;
  final LessonAudio audio;
  final ProgressStore? progress;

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
          home: settings.firstRunDone
              ? MapScreen(content: widget.content, progress: _progress, audio: widget.audio)
              : FirstRunScreen(progress: _progress, current: meta, audio: widget.audio),
        );
      },
    );
  }
}
