import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'home_widgets.dart';

/// What was read or listened to lately, over the page it was opened from.
/// Pure, like its rows: data in, taps out.
class RecentSheet extends StatelessWidget {
  const RecentSheet({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 8),
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// A chapter read: its name, the words at the place, the book and when.
class RecentChapterTile extends StatelessWidget {
  const RecentChapterTile({
    super.key,
    required this.name,
    this.snippet,
    this.book,
    this.at,
    required this.onTap,
  });

  final String name;
  final String? snippet;
  final String? book;
  final DateTime? at;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final about = _about(context.l10n, [book], at);
    final snippet = this.snippet;
    return ListTile(
      leading: const Icon(Icons.menu_book_outlined),
      title: Text(name),
      subtitle: snippet == null && about.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (snippet != null)
                  HebrewText(
                    snippet,
                    align: startSide(context),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                if (about.isNotEmpty) Text(about),
              ],
            ),
      onTap: onTap,
    );
  }
}

/// A class listened to: its title, the chapter it is up to, when, and how
/// much of it was heard.
class RecentClassTile extends StatelessWidget {
  const RecentClassTile({
    super.key,
    required this.title,
    required this.chapterName,
    this.book,
    required this.at,
    this.progress,
    this.finished = false,
    required this.onTap,
  });

  final String title;
  final String chapterName;
  final String? book;
  final DateTime at;
  final double? progress;
  final bool finished;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.headphones_outlined),
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _about(context.l10n, [
            chapterName,
            book,
            if (finished) context.l10n.finishedClass,
          ], at),
        ),
        if (progress case final heard?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            // Said, or the whole row would be read out as a progress bar.
            child: Semantics(
              label: context.l10n.percentHeard((heard * 100).round()),
              excludeSemantics: true,
              child: LinearProgressIndicator(value: heard),
            ),
          ),
      ],
    ),
    onTap: onTap,
  );
}

/// Each name kept from reordering what stands beside it: a Hebrew one would
/// draw the digits of the time into itself.
String _about(AppLocalizations words, List<String?> names, DateTime? at) => [
  for (final name in names.nonNulls) isolated(name),
  if (at != null) relativeTime(words, at),
].join(' · ');
