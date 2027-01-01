import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show ListRow;

import 'answer_source.dart';
import 'share_answer.dart';

/// What the listener asked before, under the empty search box. A question is
/// opened by being searched again.
class History extends StatelessWidget {
  const History({
    required this.saved,
    required this.all,
    required this.onAll,
    required this.onOpen,
    required this.delete,
    required this.onDeleted,
    required this.share,
    required this.onLink,
    super.key,
  });

  final List<SavedAnswer> saved;

  /// Whether all are shown, and not the last few.
  final bool all;
  final VoidCallback onAll;
  final ValueChanged<SavedAnswer> onOpen;

  /// Deletes one on the server, or with null all; false when that failed.
  final Future<bool> Function(int? id) delete;
  final ValueChanged<int?> onDeleted;

  /// Makes one public; null when that failed.
  final Future<Uri?> Function(int id) share;
  final void Function(int id, Uri? link) onLink;

  Future<void> _delete(BuildContext context, SavedAnswer? one) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteDialog(
        one,
        () => delete(one?.id),
        links: (one == null ? saved : [one]).any((x) => x.answer.link != null),
      ),
    );
    if (!(done ?? false) || !context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(context.l10n.historyDeleted)));
    onDeleted(one?.id);
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);
    const few = 3;
    final shown = all ? saved : saved.take(few).toList();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Semantics(
              header: true,
              child: Text(
                words.historyTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              [
                words.historyKept,
                if (saved.any((x) => x.answer.link != null))
                  words.historyPublicKept,
              ].join(' '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final one in shown)
            ListRow(
              key: ValueKey(one.id),
              last: one == shown.last,
              child: ListTile(
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 16,
                  end: 4,
                ),
                title: Text(
                  directed(one.question),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  joinIsolated([
                    dates.formatShortMonthDay(one.at),
                    if (one.answer.link != null) words.answerPublicTag,
                  ]),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (one.answer.paragraphs.isNotEmpty && !one.reported)
                      ShareAnswer.row(
                        question: one.question,
                        link: one.answer.link,
                        share: () => share(one.id),
                        onLink: (link) => onLink(one.id, link),
                      ),
                    IconButton(
                      tooltip: words.historyDelete(isolated(one.question)),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _delete(context, one),
                    ),
                  ],
                ),
                onTap: () => onOpen(one),
              ),
            ),
          if (shown.length < saved.length || saved.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: shown.length < saved.length
                  ? TextButton(
                      onPressed: onAll,
                      child: Text(words.historyAll(saved.length)),
                    )
                  : TextButton(
                      onPressed: () => _delete(context, null),
                      child: Text(words.deleteAll),
                    ),
            ),
        ],
      ),
    );
  }
}

/// Gives true once it is deleted, and stays open while it isn't.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog(this.one, this.delete, {required this.links});

  /// Null for all.
  final SavedAnswer? one;
  final Future<bool> Function() delete;

  /// Whether there are public pages that go with it.
  final bool links;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    final ok = await widget.delete();
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      title: Text(
        widget.one == null
            ? words.historyDeleteAllQuestion
            : words.historyDeleteQuestion,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (widget.one case final one?)
            Text(
              directed(one.question),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          Text(words.historyDeleteDetail),
          if (widget.links) Text(words.historyDeleteLinks),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                words.historyDeleteFailed,
                style: TextStyle(color: colors.error),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(words.cancel),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.error),
          onPressed: _busy ? null : _delete,
          child: Text(words.delete),
        ),
      ],
    );
  }
}
