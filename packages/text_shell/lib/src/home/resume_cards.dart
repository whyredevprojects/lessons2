import 'package:app_core/app_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../data/reading_history.dart';
import '../data/text_settings.dart';
import '../providers/recent_providers.dart';
import '../providers/text_playback.dart';
import '../providers/text_providers.dart';
import '../router/text_routes.dart';
import '../text/chapter_lines.dart';
import 'home_providers.dart';
import 'home_widgets.dart';
import 'recent_sheet.dart';

/// The top of the text's home, or of a part of it: "continue where you left
/// off", and the class being listened to or listened to last; nothing when
/// neither applies. Beside each, "More" opens the latest ones.
///
/// [keys] are the chapters it is about, in order: all of
/// `chapterKeysProvider`'s, or those of the part named [within], whose page
/// has less room and gets the cards without the words of the text.
class TextResumeCards extends ConsumerWidget {
  const TextResumeCards({super.key, required this.keys, this.within});

  final List<String> keys;
  final String? within;

  /// From here on the two cards stand side by side.
  static const _wide = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = context.l10n;
    final here = keys.toSet();
    final name = ref.watch(chapterNameProvider);
    final book = ref.watch(chapterBookProvider);
    String nameOf(String key) => name(key, keys.indexOf(key));
    String? bookOf(String key) => within == null ? book(key) : null;

    final read = [
      for (final r in ref.watch(recentlyReadProvider))
        if (here.contains(r.place.chapterKey)) r,
    ];
    final everywhere =
        ref.watch(recentlyListenedProvider).value ?? const <ListenedClass>[];
    final listened = [
      for (final c in everywhere)
        if (here.contains(c.chapterKey)) c,
    ];
    final loaded = ref.watch(playbackProvider.select((s) => s.currentLecture));
    final isPlaying = ref.watch(playbackProvider.select((s) => s.isPlaying));
    final loadedIn = _chapterOfLoaded(ref, everywhere);
    // The last one left in the middle; when there is none, the last one.
    final last =
        listened.where((c) => !c.finished).firstOrNull ?? listened.firstOrNull;

    final (String, Widget)? listening;
    if (loaded != null && loadedIn != null && here.contains(loadedIn)) {
      listening = (
        loaded.id,
        ListeningCard(
          lectureTitle: loaded.title,
          chapterName: nameOf(loadedIn),
          book: bookOf(loadedIn),
          status: isPlaying ? words.nowListening : words.nowPaused,
          isPlaying: isPlaying,
          onTap: () => _resume(context, ref, loadedIn, loaded.id),
        ),
      );
    } else if (last != null) {
      listening = (
        last.id,
        ListeningCard(
          lectureTitle: last.title,
          chapterName: nameOf(last.chapterKey),
          book: bookOf(last.chapterKey),
          status: last.finished ? words.finishedClass : words.continueListening,
          onTap: () => _resume(context, ref, last.chapterKey, last.id),
        ),
      );
    } else {
      listening = null;
    }

    final cards = [
      if (read.firstOrNull case final last?)
        _WithMore(
          more: read.length < 2
              ? null
              : () => _openSheet(context, ref, _Recents.read),
          moreLabel: words.moreOf(_titleOf(words, _Recents.read)),
          child: _ContinueCard(
            place: last.place,
            name: nameOf(last.place.chapterKey),
            book: bookOf(last.place.chapterKey),
            showText: within == null,
            onOpen: (place) => _open(context, place),
          ),
        ),
      if (listening case (final id, final card))
        _WithMore(
          more: listened.every((c) => c.id == id)
              ? null
              : () => _openSheet(context, ref, _Recents.listened),
          moreLabel: words.moreOf(_titleOf(words, _Recents.listened)),
          child: card,
        ),
    ];
    if (cards.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= _wide && cards.length > 1
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final card in cards) Expanded(child: card)],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: cards,
              ),
      ),
    );
  }

  /// The chapter of the class in the player: the one it is followed in, else
  /// (played from elsewhere, or restored) the one it stopped in.
  String? _chapterOfLoaded(WidgetRef ref, List<ListenedClass> listened) {
    final id = ref.watch(playbackProvider.select((s) => s.currentLecture?.id));
    final playing = ref.watch(playingChapterProvider);
    if (playing == ref.watch(followedChapterProvider)) return playing;
    return listened.where((c) => c.id == id).firstOrNull?.chapterKey ?? playing;
  }

  /// "recently read", "recently read in Tanya".
  String _titleOf(AppLocalizations words, _Recents what) =>
      switch ((what, within)) {
        (_Recents.read, null) => words.recentlyRead,
        (_Recents.listened, null) => words.recentlyListened,
        (_Recents.read, final part?) => words.recentlyReadIn(directed(part)),
        (_Recents.listened, final part?) => words.recentlyListenedIn(
          directed(part),
        ),
      };

  void _open(BuildContext context, ReadingPlace place) {
    final location = TextRoutes.chapter(place.chapterKey, lineId: place.lineId);
    // Over a part's page, so that Back comes back to it; the home is under
    // every chapter anyway.
    if (within == null) {
      context.go(location);
    } else {
      context.push(location);
    }
  }

  Future<void> _resume(
    BuildContext context,
    WidgetRef ref,
    String chapterKey,
    String lectureId,
  ) async {
    final place = await ref
        .read(textPlaybackProvider)
        .resumeClass(chapterKey, lectureId);
    if (place != null && context.mounted) _open(context, place);
  }

  void _openSheet(BuildContext context, WidgetRef ref, _Recents what) {
    // How far each class got isn't watched, so it is read again here.
    if (what == _Recents.listened) ref.invalidate(recentlyListenedProvider);
    final title = _titleOf(context.l10n, what);
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheet) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheet).height * 0.8,
        ),
        child: RecentSheet(
          title: title[0].toUpperCase() + title.substring(1),
          // The page can be gone from under the sheet (Back in a browser).
          child: _RecentRows(
            keys: keys,
            withBook: within == null,
            what: what,
            onRead: (place) {
              Navigator.of(sheet).pop();
              if (context.mounted) _open(context, place);
            },
            onListened: (c) {
              Navigator.of(sheet).pop();
              if (context.mounted) _resume(context, ref, c.chapterKey, c.id);
            },
          ),
        ),
      ),
    );
  }
}

enum _Recents { read, listened }

/// A card and, beside it, the way to [more] like it. Beside and not in it: a
/// button within a button is hard to hit and to read out.
class _WithMore extends StatelessWidget {
  const _WithMore({
    required this.more,
    required this.moreLabel,
    required this.child,
  });

  final VoidCallback? more;
  final String moreLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: child),
      if (more != null)
        TextButton(
          onPressed: more,
          child: Text(context.l10n.more, semanticsLabel: moreLabel),
        ),
    ],
  );
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({
    required this.place,
    required this.name,
    required this.book,
    required this.showText,
    required this.onOpen,
  });

  final ReadingPlace place;
  final String name;
  final String? book;
  final bool showText;
  final ValueChanged<ReadingPlace> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ReadingPlace(:chapterKey, :lineId) = place;
    final contents = ref.watch(chapterContentsProvider(chapterKey)).value;
    final lines = ref.watch(chapterLinesProvider(chapterKey)).value;
    final text = lineId == null ? null : lines?[lineId];
    return ContinueReadingCard(
      chapterName: name,
      book: book,
      section: lineId == null ? null : contents?.entryAt(lineId),
      snippet: text == null || !showText
          ? null
          : readableSnippet(text, maxChars: 160),
      onTap: () => onOpen(_known(place, lines)),
    );
  }
}

/// [place], or its chapter's start when the chapter no longer has the line
/// (an edit removed it), rather than a missing anchor.
ReadingPlace _known(ReadingPlace place, Map<String, String>? lines) =>
    lines == null || lines.containsKey(place.lineId)
    ? place
    : ReadingPlace(place.chapterKey);

/// The rows of the sheet: the latest chapters read, or classes listened to.
class _RecentRows extends ConsumerWidget {
  const _RecentRows({
    required this.keys,
    required this.withBook,
    required this.what,
    required this.onRead,
    required this.onListened,
  });

  final List<String> keys;

  /// Whether the rows say which book they are of.
  final bool withBook;
  final _Recents what;
  final ValueChanged<ReadingPlace> onRead;
  final ValueChanged<ListenedClass> onListened;

  static const _most = 10;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final here = keys.toSet();
    final name = ref.watch(chapterNameProvider);
    final book = ref.watch(chapterBookProvider);
    String nameOf(String key) => name(key, keys.indexOf(key));
    String? bookOf(String key) => withBook ? book(key) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: switch (what) {
        _Recents.read => [
          for (final ReadChapter(:place, :at)
              in ref
                  .watch(recentlyReadProvider)
                  .where((r) => here.contains(r.place.chapterKey))
                  .take(_most))
            _readRow(ref, place, at, nameOf, bookOf),
        ],
        _Recents.listened => [
          for (final c
              in (ref.watch(recentlyListenedProvider).value ??
                      const <ListenedClass>[])
                  .where((c) => here.contains(c.chapterKey))
                  .take(_most))
            RecentClassTile(
              title: c.title,
              chapterName: nameOf(c.chapterKey),
              book: bookOf(c.chapterKey),
              at: c.at,
              progress: c.progress,
              finished: c.finished,
              onTap: () => onListened(c),
            ),
        ],
      },
    );
  }

  Widget _readRow(
    WidgetRef ref,
    ReadingPlace place,
    DateTime? at,
    String Function(String) nameOf,
    String? Function(String) bookOf,
  ) {
    final key = place.chapterKey;
    final lines = ref.watch(chapterLinesProvider(key)).value;
    // Opened without a line, it is known by how it starts.
    final text = lines?[place.lineId] ?? lines?.values.firstOrNull;
    return RecentChapterTile(
      name: nameOf(key),
      snippet: text == null ? null : readableSnippet(text, maxChars: 80),
      book: bookOf(key),
      at: at,
      onTap: () => onRead(_known(place, lines)),
    );
  }
}
