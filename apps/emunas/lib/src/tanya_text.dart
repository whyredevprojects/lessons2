import 'package:app_shell/app_shell.dart'
    show interfaceWordsProvider, playbackProvider;
import 'package:app_shell/lecture_page_plugin.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:seforim_offline/seforim_offline.dart';
import 'package:shaar_hayichud_data/shaar_hayichud_data.dart' as text;
import 'package:text_shell/text_shell.dart';
import 'package:text_shell/text_shell_plugin.dart';

import 'tanya_chapters.dart';

/// The Tanya bundled in `seforim_offline`, for the text reader.
class TanyaTextSource implements TextSource {
  TanyaTextSource(this._library);

  final SeforimLibrary _library;

  late final Future<Book> _book = _library.book(Sefer.tanya);
  late final Future<Part> _chapters = _part('part-i-likkutei-amarim');

  /// The lines printed small: the author's notes (הגהה).
  final _notes = <String>{};

  bool isNote(String lineId) => _notes.contains(lineId);

  Future<Part> _part(String id) async => _library.part((await _book).part(id));

  @override
  Future<List<String>> chapterKeys() async => TanyaChapters.keys;

  @override
  Future<text.Chapter> chapter(String key) async {
    final Section section;
    if (key == TanyaChapters.foreword) {
      section = (await _part('part-i-likkutei-amarim-compilers-foreword'))
          .sections
          .single;
    } else {
      final number = TanyaChapters.number(key);
      if (number == null) {
        throw ContentNotFoundException(kind: 'chapter', id: key);
      }
      section = (await _chapters).section(number);
    }
    _notes.addAll([
      for (final l in section.lines)
        // A note is a line of its own, small from end to end.
        if (l.small case [(start: 0, :final end)] when end == l.text.length)
          l.id,
    ]);
    return [
      text.TextNode(
        children: [
          for (final l in section.lines) text.TextLine(id: l.id, text: l.text),
        ],
      ),
    ];
  }

  /// None here: their order depends on the listener's language, so `TanyaAlignments`
  /// overrides the provider that asks for them.
  @override
  Future<text.ChapterAlignments?> chapterAlignments(String key) async => null;
}

/// Paragraphs, the notes smaller as in print, and the edition's credit,
/// which its license (CC BY-NC) asks for.
class TanyaLayout extends TextLayout {
  const TanyaLayout(this.source);

  final TanyaTextSource source;

  @override
  String get id => 'tanya';

  @override
  Widget buildText(BuildContext context, ReaderTextScope scope) {
    final theme = Theme.of(context);
    final small = scope.textStyle.copyWith(fontSize: scope.fontSize * 0.82);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in chapterParagraphs(scope.chapter))
          for (final line in group.lines)
            Padding(
              padding: EdgeInsets.only(top: scope.fontSize * 0.45),
              child: scope.line(
                line,
                style: source.isNote(line.id) ? small : null,
              ),
            ),
        Padding(
          padding: const EdgeInsets.only(top: 32),
          child: Text(
            '${context.l10n.pick(en: 'Text', he: 'הטקסט')}: '
            '${ltr(tanyaCredit)}',
            textAlign: TextAlign.center,
            textDirection: context.l10n.isHebrew
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

const tanyaCredit = 'Kehot Publication Society, from Sefaria (CC BY-NC)';

/// The button on a Tanya class that opens the chapter it learns.
class TanyaTextPlugin extends LecturePagePlugin {
  TanyaTextPlugin(EmunasCatalog catalog)
    : _chapters = tanyaChapters(catalog),
      _series = {
        for (final (area: _, :series) in tanyaSeries(catalog))
          for (final c in series.classes) c.id: series.id,
      };

  final Map<String, String> _chapters;
  final Map<String, String> _series;

  static String _open(String key, AppLocalizations words) {
    final chapter = TanyaChapters.name(key, words);
    return words.pick(en: 'Open $chapter', he: 'פתיחת $chapter');
  }

  @override
  List<LectureLink> links(WidgetRef ref, LecturePageScope scope) => [
    if (_chapters[scope.lecture.id] case final key?)
      LectureLink(
        label: _open(key, ref.watch(interfaceWordsProvider)),
        icon: Icons.menu_book_outlined,
        location: TextRoutes.chapter(key),
        // The text plays and marks the lines of the class in the player:
        // this one, unless the listener is hearing something.
        onOpen: () {
          if (ref.read(playbackProvider).isPlaying) return;
          // Its language, too, over one picked in the reader before.
          ref
              .read(textSettingsProvider.notifier)
              .setPreferredSeries(_series[scope.lecture.id]);
          ref.read(textPlaybackProvider).selectClass(key, scope.lecture.id);
        },
      ),
  ];
}
