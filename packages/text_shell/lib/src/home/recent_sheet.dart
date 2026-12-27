import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import 'home_widgets.dart';

/// What was read or listened to lately, over the page it was opened from.
/// Pure, like its rows: data in, taps out.
class RecentSheet extends StatelessWidget {
  const RecentSheet({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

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
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 8),
            children: children,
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
    final about = _about([book], at);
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
                    align: TextAlign.left,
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
        Text(_about([chapterName, book, if (finished) 'Finished'], at)),
        if (progress case final heard?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: LinearProgressIndicator(
              value: heard,
              semanticsLabel: 'Heard',
            ),
          ),
      ],
    ),
    onTap: onTap,
  );
}

String _about(List<String?> parts, DateTime? at) =>
    [...parts.nonNulls, if (at != null) relativeTime(at)].join(' · ');
