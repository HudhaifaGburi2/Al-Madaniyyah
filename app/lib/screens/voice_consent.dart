// The one place a parent agrees to the use of the child's voice: from the opening
// page and from the parent area, always behind the parent gate. Until they agree the
// microphone cannot be reached (canUseMicrophone) and the rest of the app works as usual.
import 'package:material_ui/material_ui.dart';

import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';

/// Shows the consent text and saves the answer. True when the parent agreed.
Future<bool> askVoiceConsent(BuildContext context, ProgressStore progress) async {
  final t = L10n.of(context);
  final md = MdTheme.of(context);
  final agreed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true, // the full consent text, on a small phone too
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(MdSpace.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.micConsentTitle, style: md.text.heading),
            const SizedBox(height: MdSpace.s3),
            Text(t.micConsentBody, style: md.text.body),
            const SizedBox(height: MdSpace.s5),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.actionAgree)),
            const SizedBox(height: MdSpace.s2),
            OutlinedButton(onPressed: () => Navigator.pop(context, false), child: Text(t.actionNotNow)),
          ],
        ),
      ),
    ),
  );
  if (agreed == true) {
    progress.updateSettings((s) => s.copyWith(micConsent: true, speakingOn: true, voiceAsked: true));
  } else if (agreed == false) {
    progress.updateSettings((s) => s.copyWith(voiceAsked: true));
  }
  return agreed == true;
}
