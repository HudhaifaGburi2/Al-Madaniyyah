// First run (tracker P1-09): the language picker, then the map. Only languages
// whose text is ready are offered (tracker D-11); a choice applies at once.
import 'package:material_ui/material_ui.dart';

import '../design/icons.dart';

import '../audio/lesson_audio.dart';
import '../design/components/language_picker.dart';
import '../design/components/md_components.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';

class FirstRunScreen extends StatefulWidget {
  const FirstRunScreen({super.key, required this.progress, required this.current, required this.audio});
  final ProgressStore progress;

  /// The language the app is showing now.
  final MdLocale current;
  final LessonAudio audio;

  @override
  State<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends State<FirstRunScreen> {
  @override
  void initState() {
    super.initState();
    widget.audio.playPrompt('chooseLanguage');
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(MdSpace.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.chooseLanguage, style: md.text.display, textAlign: TextAlign.center),
                  const SizedBox(height: MdSpace.s5),
                  Expanded(
                    child: LanguagePicker(
                      locales: mdReadyLocales,
                      selected: widget.current.locale,
                      onSelected: (l) => widget.progress.updateSettings((s) => s.copyWith(localeTag: mdLocaleFor(l).tag)),
                    ),
                  ),
                  const SizedBox(height: MdSpace.s5),
                  ChunkyButton(
                    label: t.actionStart,
                    icon: MdIcons.arrowForward,
                    // Nothing picked means the phone's language, and it follows the phone after.
                    onPressed: () => widget.progress.updateSettings((s) => s.copyWith(firstRunDone: true)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
