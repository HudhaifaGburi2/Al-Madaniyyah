import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'audio/lesson_audio.dart';
import 'content/library.dart';
import 'design/fallback_localizations.dart';
import 'design/locales.dart';
import 'design/md_theme.dart';
import 'l10n/app_localizations.dart';
import 'progress/progress_store.dart';
import 'screens/map_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await ContentLibrary.load(rootBundle); // bundled: lessons work offline
  final folder = await getApplicationSupportDirectory(); // private to the app, not backed up as a document
  final progress = await ProgressStore.open(FileProgressStorage(File('${folder.path}/progress.json')));
  runApp(MadaniyyahApp(content: content, progress: progress));
}

class MadaniyyahApp extends StatefulWidget {
  const MadaniyyahApp({super.key, required this.content, this.audio = const SilentLessonAudio(), this.progress, this.initialLocale});

  final ContentLibrary content;
  final LessonAudio audio;
  final ProgressStore? progress;

  /// The interface language. Null means the phone's language when it is one of
  /// the 20, otherwise English. Lessons are always Arabic.
  final Locale? initialLocale;

  @override
  State<MadaniyyahApp> createState() => _MadaniyyahAppState();
}

class _MadaniyyahAppState extends State<MadaniyyahApp> {
  late final ProgressStore _progress = widget.progress ?? ProgressStore.memory();
  late final Locale _locale = widget.initialLocale ?? mdLocaleFor(WidgetsBinding.instance.platformDispatcher.locale).locale;

  @override
  Widget build(BuildContext context) {
    final meta = mdLocaleFor(_locale);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (c) => L10n.of(c).appTitle,
      locale: _locale,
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
      themeMode: ThemeMode.light, // kids' screens stay light; the parent area may follow the system
      home: MapScreen(content: widget.content, progress: _progress, audio: widget.audio),
    );
  }
}
