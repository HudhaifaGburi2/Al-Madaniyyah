import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;

import 'design/components/md_components.dart';
import 'design/fallback_localizations.dart';
import 'design/locales.dart';
import 'design/md_theme.dart';
import 'design/tokens.dart';
import 'l10n/app_localizations.dart';

void main() => runApp(const MadaniyyahApp());

class MadaniyyahApp extends StatefulWidget {
  const MadaniyyahApp({super.key, this.initialLocale});
  final Locale? initialLocale;
  @override
  State<MadaniyyahApp> createState() => _MadaniyyahAppState();
}

class _MadaniyyahAppState extends State<MadaniyyahApp> {
  late Locale _locale = widget.initialLocale ?? const Locale('ar');

  @override
  Widget build(BuildContext context) {
    final meta = mdLocaleFor(_locale);
    return MaterialApp(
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
      themeMode: ThemeMode.light, // kids' screens stay light; parent area may follow the system
      home: _DemoLevel(onLocale: (l) => setState(() => _locale = l)),
    );
  }
}

class _DemoLevel extends StatefulWidget {
  const _DemoLevel({required this.onLocale});
  final ValueChanged<Locale> onLocale;
  @override
  State<_DemoLevel> createState() => _DemoLevelState();
}

class _DemoLevelState extends State<_DemoLevel> {
  int? _picked;
  MicState _mic = MicState.idle;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    const choices = ['بَ', 'تَ', 'ثَ'];
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.translate_rounded),
            onSelected: widget.onLocale,
            itemBuilder: (_) => [
              for (final m in mdLocales)
                PopupMenuItem(value: m.locale, child: Text(m.nativeName, style: TextStyle(fontFamily: m.uiFont))),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
          child: ListView(
            padding: const EdgeInsetsDirectional.all(MdSpace.s5),
            children: [
              Text(t.stepFindIt, style: md.text.title, textAlign: TextAlign.center),
              const SizedBox(height: MdSpace.s5),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: MdSpace.s4,
                runSpacing: MdSpace.s4,
                children: [
                  for (var i = 0; i < choices.length; i++)
                    ChoiceTile(
                      glyph: choices[i],
                      state: _picked == null
                          ? ChoiceState.idle
                          : i == _picked
                              ? (i == 0 ? ChoiceState.correct : ChoiceState.tryAgain)
                              : ChoiceState.idle,
                      onTap: () => setState(() => _picked = i),
                    ),
                ],
              ),
              const SizedBox(height: MdSpace.s6),
              Center(
                child: MicButton(
                  state: _mic,
                  semanticsLabel: t.micHint,
                  onPressed: () => setState(() => _mic = MicState.values[(_mic.index + 1) % MicState.values.length]),
                ),
              ),
              const SizedBox(height: MdSpace.s5),
              const Center(child: StarRow(earned: 2)),
              Text(t.starsEarned(2), textAlign: TextAlign.center, style: md.text.caption),
              Text(mdDigits(t.streakDays(12), md.locale), textAlign: TextAlign.center, style: md.text.caption),
              const SizedBox(height: MdSpace.s5),
              ChunkyButton(label: t.actionContinue, icon: Icons.arrow_forward_rounded, onPressed: () {}),
            ],
          ),
        ),
      ),
    );
  }
}
