import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'my_playlist.dart';
import 'playlist.dart';

/// "English and Hebrew".
String languagesNamed(AppLocalizations words, List<String> codes) {
  final names = [for (final c in codes) words.languageName(c)];
  return names.isEmpty ? '' : names.reduce((a, b) => words.twoLanguages(a, b));
}

/// "8 parts", "30 min", to be joined with what else a line says: joined twice,
/// Hebrew would come out in the wrong order.
List<String> playlistSize(AppLocalizations words, Playlist p) => [
  words.playlistParts(p.parts.length),
  formatLength(words, p.seconds),
];

/// When it can be again after [why], in words: [PlaylistRefusal.back].
String? backWhen(BuildContext context, PlaylistRefusal why) {
  final at = why.back(DateTime.now())?.toLocal();
  if (at == null) return null;
  final dates = MaterialLocalizations.of(context);
  final hour = dates.formatTimeOfDay(
    TimeOfDay.fromDateTime(at),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '${dates.formatMediumDate(at)}, $hour';
}

/// What to say of a refusal; null for being signed out, which has a button.
String? refusalSaid(BuildContext context, PlaylistRefusal why) {
  final words = context.l10n;
  if (backWhen(context, why) case final back?) {
    return why.isTheirs
        ? words.playlistYoursUsedUp(back)
        : words.playlistBudgetUsedUp(back);
  }
  return switch (why) {
    PlaylistRefusal.signIn => null,
    PlaylistRefusal.short || PlaylistRefusal.topic => words.playlistRefused,
    PlaylistRefusal.help => words.playlistHelp,
    _ => words.playlistFailed,
  };
}

class PlaylistNote extends StatelessWidget {
  const PlaylistNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// A page of the tab: [children] under one another, no wider than can be read.
class PlaylistsSurface extends StatelessWidget {
  const PlaylistsSurface({required this.children, super.key});

  final List<Widget> children;

  static const maxWidth = 720.0;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    child: LayoutBuilder(
      builder: (context, box) => ListView(
        padding: EdgeInsets.symmetric(
          vertical: 12,
          horizontal: box.maxWidth > maxWidth
              ? (box.maxWidth - maxWidth) / 2
              : 0,
        ),
        children: children,
      ),
    ),
  );
}

class PlaylistHeading extends StatelessWidget {
  const PlaylistHeading(this.text, {this.large = false, super.key});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, large ? 4 : 20, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: large ? styles.headlineSmall : styles.titleMedium,
        ),
      ),
    );
  }
}

/// "12 classes", "9 hr" of a listener's own; see [playlistSize].
List<String> myPlaylistSize(AppLocalizations words, MyPlaylist p) {
  final parts = p.items.where((i) => i.isPart).length;
  return [
    if (parts < p.items.length || p.items.isEmpty)
      words.classCount(p.items.length - parts),
    if (parts > 0) words.playlistParts(parts),
    if (p.items.isNotEmpty) formatLength(words, p.seconds),
  ];
}

/// Asks what to call a playlist; null when the listener thought better of it.
Future<String?> askPlaylistName(
  BuildContext context, {
  required String title,
  required String action,
  String name = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(title: title, action: action, name: name),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({
    required this.title,
    required this.action,
    required this.name,
  });

  final String title;
  final String action;
  final String name;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() {
    final name = _name.text.trim();
    if (name.isNotEmpty) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text(widget.title),
    content: TextField(
      controller: _name,
      autofocus: true,
      decoration: InputDecoration(labelText: context.l10n.goalName),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(onPressed: _done, child: Text(widget.action)),
    ],
  );
}
