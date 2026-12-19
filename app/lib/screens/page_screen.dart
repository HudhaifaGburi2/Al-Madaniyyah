// The printed pages of one section, to look at and tap (tracker D-07, P0-07).
// Pages turn in book order, right to left, whatever the UI language.
import 'package:material_ui/material_ui.dart';

import '../audio/lesson_audio.dart';
import '../content/model.dart';
import '../design/components/book_page.dart';
import '../design/components/round_buttons.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';

class PageScreen extends StatefulWidget {
  const PageScreen({super.key, required this.section, required this.audio});
  final Section section;
  final LessonAudio audio;

  @override
  State<PageScreen> createState() => _PageScreenState();
}

class _PageScreenState extends State<PageScreen> {
  int _index = 0;
  bool _zoomed = false; // a zoomed page pans under the finger instead of turning

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final pages = widget.section.pages;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(MdSpace.s3, MdSpace.s2, MdSpace.s3, 0),
              child: Row(
                children: [
                  MdCloseButton(label: t.actionClose, onTap: () => Navigator.of(context).pop()),
                  Expanded(
                    child: Text(
                      t.pageLabel(mdDigits(pages[_index].number, md.locale)),
                      style: md.text.heading,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: MdSize.tapKid),
                ],
              ),
            ),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: PageView.builder(
                  physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.all(MdSpace.s5),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: MdSize.contentMaxWidth),
                        child: BookPageView(
                          page: pages[i],
                          image: pages[i].image == null ? null : AssetImage(pages[i].image!),
                          onItemTap: widget.audio.playItem,
                          onZoomChanged: (z) => setState(() => _zoomed = z),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
