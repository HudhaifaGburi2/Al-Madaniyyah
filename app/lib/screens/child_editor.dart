// Adding or changing a child: a nickname, boy or girl, and a picture. Used by the
// parents' welcome and the parent area (tracker P1-11).
import 'package:material_ui/material_ui.dart';

import '../design/components/profile_avatar.dart';
import '../design/locales.dart';
import '../design/md_theme.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../progress/progress_store.dart';

/// The nickname, or the child's place in the family until there is one.
String childName(L10n t, MdLocale m, ProgressStore p, ChildProfile c) =>
    c.nickname.isNotEmpty ? c.nickname : t.unnamedChild(mdDigits(p.profiles.indexOf(c) + 1, m));

/// Adds a child. The app starts with one child nobody has named yet; the first one a
/// parent adds is that one, so no empty child is left behind.
Future<void> addChild(BuildContext context, ProgressStore progress) {
  final first = progress.profiles.first;
  final unnamed = progress.profiles.length == 1 && first.nickname.isEmpty && first.levels.isEmpty && first.items.isEmpty;
  return _showEditor(context, _ChildEditor(progress: progress, child: unnamed ? first : null, adding: true));
}

Future<void> editChild(BuildContext context, ProgressStore progress, ChildProfile child) =>
    _showEditor(context, _ChildEditor(progress: progress, child: child));

Future<void> _showEditor(BuildContext context, Widget editor) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: MdTheme.of(context).colors.surfaceRaised,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(MdRadius.xl))),
  builder: (_) => editor,
);

class _ChildEditor extends StatefulWidget {
  const _ChildEditor({required this.progress, required this.child, this.adding = false});
  final ProgressStore progress;
  final ChildProfile? child;

  /// [child] is the unnamed first one, being added.
  final bool adding;

  @override
  State<_ChildEditor> createState() => _ChildEditorState();
}

class _ChildEditorState extends State<_ChildEditor> {
  late final _name = TextEditingController(text: widget.child?.nickname ?? '');
  late bool? _girl = widget.child?.girl;
  late int _avatar = widget.child?.avatar ?? widget.progress.profiles.length % avatarCount;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final child = widget.child;
    if (child == null) {
      widget.progress.addProfile(nickname: _name.text, avatar: _avatar, girl: _girl);
    } else {
      widget.progress.editProfile(child.id, nickname: _name.text, avatar: _avatar, girl: _girl);
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final child = widget.child!;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.deleteChildQuestion(childName(t, md.locale, widget.progress, child)), style: md.text.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.actionCancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: md.colors.danger),
            child: Text(t.actionDelete),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    // The last child is cleared rather than removed, so the app always has someone to play.
    if (widget.progress.profiles.length == 1) {
      widget.progress.resetProfile(child.id);
    } else {
      widget.progress.removeProfile(child.id);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final md = MdTheme.of(context);
    final c = md.colors;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(MdSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.child == null || widget.adding ? t.addChild : t.editChild(childName(t, md.locale, widget.progress, widget.child!)),
                style: md.text.heading,
              ),
              const SizedBox(height: MdSpace.s4),
              TextField(
                controller: _name,
                maxLength: maxNicknameLength,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: t.nicknameLabel, helperText: t.nicknameHint),
              ),
              const SizedBox(height: MdSpace.s4),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                emptySelectionAllowed: true,
                segments: [
                  ButtonSegment(value: false, label: Text(t.childBoy)),
                  ButtonSegment(value: true, label: Text(t.childGirl)),
                ],
                selected: {?_girl},
                onSelectionChanged: (v) => setState(() => _girl = v.firstOrNull),
              ),
              const SizedBox(height: MdSpace.s4),
              Text(t.avatarLabel, style: md.text.label),
              const SizedBox(height: MdSpace.s2),
              Wrap(
                spacing: MdSpace.s2,
                runSpacing: MdSpace.s2,
                children: [
                  for (var i = 0; i < avatarCount; i++)
                    Semantics(
                      selected: i == _avatar,
                      button: true,
                      child: InkWell(
                        key: ProfileAvatar.choiceKey(i),
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _avatar = i),
                        child: Container(
                          padding: const EdgeInsetsDirectional.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: i == _avatar ? c.brandStrong : Colors.transparent, width: 3),
                          ),
                          child: ProfileAvatar(index: i, semanticsLabel: t.avatarName('$i')),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: MdSpace.s5),
              FilledButton(onPressed: _save, child: Text(t.actionSave)),
              if (widget.child != null && !widget.adding) ...[
                const SizedBox(height: MdSpace.s2),
                TextButton(
                  onPressed: _delete,
                  style: TextButton.styleFrom(foregroundColor: c.danger, minimumSize: const Size(MdSize.tapParent, MdSize.tapParent)),
                  child: Text(t.actionDelete),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
