import 'package:app_shell/lecture_page_plugin.dart';
import 'package:app_shell/app_shell.dart'
    show interfaceLanguageProvider, interfaceWordsProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import 'class_notes_source.dart';
import 'model.dart';
import 'notes_follow.dart';
import 'notes_language_store.dart';
import 'notes_slivers.dart';

/// Shows the notes [source] has on a class, in up to four tabs of its page:
/// Summary, Chapters, Write-up and More. A class without notes gets none.
///
/// Create it once (it holds its providers), not in a build method.
class ClassNotesPlugin extends LecturePagePlugin {
  ClassNotesPlugin({required this.source, required this.languages});

  final ClassNotesSource source;
  final NotesLanguageStore languages;

  late final _notes = FutureProvider.autoDispose.family<ClassNotes?, String>(
    (ref, lectureId) => source.notesFor(lectureId),
  );

  /// The language picked, by the notes' default language.
  late final _language =
      NotifierProvider.family<_PickedLanguage, String?, String>(
        (defaultLanguage) => _PickedLanguage(languages, defaultLanguage),
      );

  /// The language the listener picked for the notes whose own is
  /// [defaultLanguage], by code; null while they haven't. For what else an
  /// app shows of the same notes.
  ProviderListenable<String?> pickedLanguage(String defaultLanguage) =>
      _language(defaultLanguage);

  /// Picks [code] for the notes whose own language is [defaultLanguage].
  void pickLanguage(WidgetRef ref, String defaultLanguage, String code) =>
      ref.read(_language(defaultLanguage).notifier).pick(code);

  /// Following the class, for an open class page: its state, and each tab's
  /// way back to where the class is.
  late final _follow = Provider.autoDispose
      .family<
        ({
          NotesFollowing following,
          Map<NotesTabContent, ValueNotifier<NotesWayBack?>> wayBack,
        }),
        String
      >((ref, lectureId) {
        final wayBack = {
          for (final c in NotesTabContent.values)
            c: ValueNotifier<NotesWayBack?>(null),
        };
        ref.onDispose(() {
          for (final n in wayBack.values) {
            n.dispose();
          }
        });
        return (following: NotesFollowing(), wayBack: wayBack);
      });

  @override
  List<LectureTab> tabs(WidgetRef ref, LecturePageScope scope) {
    final notes = ref.watch(_notes(scope.lecture.id)).value;
    if (notes == null) return const [];
    final picked = _language(notes.defaultLanguage);
    final edition = notes.edition(
      ref.watch(picked) ??
          (notes.opensInInterfaceLanguage
              ? ref.watch(interfaceLanguageProvider).code
              : null),
    );
    if (edition == null) return const [];
    final (:following, :wayBack) = ref.watch(_follow(scope.lecture.id));

    final words = ref.watch(interfaceWordsProvider);
    LectureTab tab(String id, String label, NotesTabContent content) =>
        LectureTab(
          id: 'class_notes_$id',
          label: label,
          slivers: (_) => [
            NotesTabSliver(
              edition: edition,
              languages: [for (final e in notes.editions) e.language],
              onLanguage: (l) => ref.read(picked.notifier).pick(l.code),
              onPlay: (at) {
                // A tap on a note puts the listener back with the class.
                if (!content.follows) following.resume();
                scope.playFrom(at);
              },
              position: scope.position,
              following: following,
              wayBack: wayBack[content]!,
              content: content,
            ),
          ],
          floating: content.follows
              ? (_) => NotesChip(wayBack[content]!)
              : null,
        );

    bool any(List<NoteSection> sections) =>
        sections.any((s) => s.items.isNotEmpty);

    return [
      if (edition.summary != null || any(edition.highlights))
        tab('summary', words.summary, NotesTabContent.summary),
      if (edition.chapters.isNotEmpty)
        tab('chapters', words.notesChapters, NotesTabContent.chapters),
      if (any(edition.writeup))
        tab('writeup', words.writeup, NotesTabContent.writeup),
      if (any(edition.more)) tab('more', words.more, NotesTabContent.more),
    ];
  }
}

class _PickedLanguage extends Notifier<String?> {
  _PickedLanguage(this._store, this._defaultLanguage);

  final NotesLanguageStore _store;
  final String _defaultLanguage;

  @override
  String? build() => _store.read(_defaultLanguage);

  void pick(String code) {
    state = code;
    _store.write(_defaultLanguage, code);
  }
}
