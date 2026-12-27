import 'package:chassidus_archive_data/chassidus_archive_data.dart';
import 'package:chassidus_archive_snapshot/chassidus_archive_snapshot.dart';
import 'package:class_notes/class_notes.dart';

import 'catalog_index.dart';
import 'snapshot_files.dart';

/// The bundled notes, as the class notes plugin's.
class ArchiveNotes implements ClassNotesSource {
  ArchiveNotes(this.index, this.load);

  final CatalogIndex index;
  final LoadAsset load;

  /// What the listener's choice of a language for the notes is kept by.
  /// Before one, they open in the interface's.
  static const defaultLanguage = 'en';

  static const languages = {
    'en': NotesLanguage(code: 'en', name: 'English'),
    'he': NotesLanguage(code: 'he', name: 'עברית', isRtl: true),
  };

  @override
  Future<ClassNotes?> notesFor(String lectureId) async {
    final row = index.byId[lectureId];
    final pack = row == null ? null : index.catalog.recordings[row].notesPack;
    if (pack == null) return null;
    final notes = parseNotes(await load(notesAsset(pack)))[lectureId];
    if (notes == null) return null;
    return ClassNotes(
      defaultLanguage: defaultLanguage,
      opensInInterfaceLanguage: true,
      editions: [
        for (final code in languages.keys)
          if (notes.languages.contains(code)) _edition(notes, code),
      ],
    );
  }

  static NotesEdition _edition(RecordingNotes notes, String code) {
    NoteText text(Bilingual t) {
      final (own, other) = code == 'he' ? (t.he, t.en) : (t.en, t.he);
      return own != null
          ? NoteText(own, languages[code]!)
          : NoteText(other ?? '', languages[code == 'he' ? 'en' : 'he']!);
    }

    NoteText? maybe(Bilingual? t) => t == null ? null : text(t);

    NoteSection section(Bilingual title, List<NoteItem> items) =>
        NoteSection(title: text(title), items: items);

    return NotesEdition(
      language: languages[code]!,
      notice: text(notes.notice),
      summary: maybe(notes.summary),
      chapters: [
        for (final part in notes.outline)
          NoteChapter(
            title: text(part.title),
            summary: maybe(part.text),
            start: part.start,
          ),
      ],
      more: [
        if (notes.questions.isNotEmpty)
          section(const Bilingual('Questions', 'שאלות'), [
            for (final q in notes.questions)
              NoteItem(text(q.title), start: q.start),
          ]),
        if (notes.stories.isNotEmpty)
          section(const Bilingual('Stories', 'סיפורים'), [
            for (final s in notes.stories)
              NoteItem(text(s.text!), title: text(s.title), start: s.start),
          ]),
      ],
    );
  }
}
