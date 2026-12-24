import 'package:class_notes/class_notes.dart';
import 'package:emunas_data/emunas_data.dart' as em;
import 'package:emunas_snapshot/emunas_snapshot.dart';
import 'package:flutter/services.dart';

/// The notes bundled in `emunas_snapshot`, as the class notes plugin's.
class EmunasNotesSource implements ClassNotesSource {
  EmunasNotesSource(this.catalog)
    : _classes = {for (final c in catalog.classes) c.id: c},
      _languages = {
        for (final l in catalog.languages)
          l.code: NotesLanguage(code: l.code, name: l.name, isRtl: l.isRtl),
      };

  final em.EmunasCatalog catalog;
  final Map<String, em.EmunasClass> _classes;
  final Map<String, NotesLanguage> _languages;

  @override
  Future<ClassNotes?> notesFor(String lectureId) async {
    final shiur = _classes[lectureId];
    if (shiur == null || !shiur.hasNotes) return null;
    final data = await rootBundle.load(notesAsset(lectureId));
    final notes = em.parseClassNotes(Uint8List.sublistView(data));
    return ClassNotes(
      defaultLanguage: shiur.language,
      editions: [for (final l in catalog.languages) _edition(notes, l)],
    );
  }

  NotesEdition _edition(em.ClassNotes notes, em.ContentLanguage reader) {
    NoteText text(em.LocalizedText t) {
      final picked = t.pick(reader);
      return NoteText(picked.value, _languages[picked.language]!);
    }

    NoteItem moment(em.NoteMoment m) => NoteItem(text(m.text), start: m.start);

    NoteSection section(Map<String, String> title, List<NoteItem> items) =>
        NoteSection(title: text(em.Localized(title)), items: items);

    final writeup = notes.writeup.byLanguage.isEmpty
        ? null
        : notes.writeup.pick(reader);
    NoteText written(String s) => NoteText(s, _languages[writeup!.language]!);

    return NotesEdition(
      language: _languages[reader.code]!,
      notice: text(catalog.aiLabel),
      summary: text(notes.abstract),
      highlights: [
        section(_keyPoints, [for (final m in notes.keyPoints) moment(m)]),
      ],
      chapters: [
        for (final c in notes.chapters)
          NoteChapter(
            title: text(c.title),
            summary: text(c.summary),
            start: c.start,
            subchapters: [
              for (final s in c.subchapters)
                NoteChapter(
                  title: text(s.title),
                  summary: text(s.summary),
                  start: s.start,
                ),
            ],
          ),
      ],
      writeup: [
        for (final b in writeup?.value ?? const <em.WriteupBlock>[])
          NoteSection(
            title: switch (b.heading) {
              final heading? => written(heading),
              null => text(notes.chapters[b.chapter].title),
            },
            start: notes.chapters[b.chapter].start,
            items: [
              for (final p in b.paragraphs)
                NoteItem(written(p.text), start: p.start),
            ],
          ),
      ],
      more: [
        section(_questions, [
          for (final q in notes.questions)
            NoteItem(text(q.answer), title: text(q.question), start: q.start),
        ]),
        section(_stories, [
          for (final s in notes.stories)
            NoteItem(text(s.text), title: text(s.title), start: s.start),
        ]),
        section(_insights, [for (final m in notes.insights) moment(m)]),
        section(_takeaways, [for (final m in notes.takeaways) moment(m)]),
        section(_sources, [
          for (final s in notes.sources)
            NoteItem(text(s.label), start: s.start),
        ]),
      ],
    );
  }
}

// The websites' wording.
const _keyPoints = {
  'en': 'Key points',
  'yi': 'עיקרי הדברים',
  'he': 'נקודות עיקריות',
};
const _questions = {'en': 'Questions', 'yi': 'קושיות', 'he': 'שאלות'};
const _stories = {'en': 'Stories', 'yi': 'מעשיות', 'he': 'מעשיות'};
const _insights = {'en': 'Insights', 'yi': 'געדאנקען', 'he': 'תובנות'};
const _takeaways = {
  'en': 'Takeaways',
  'yi': 'וואס מ׳זאל ארויסנעמען',
  'he': 'לקחים',
};
const _sources = {'en': 'Sources', 'yi': 'מקורות', 'he': 'מקורות'};
