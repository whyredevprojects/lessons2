import 'package:data_models/data_models.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:l10n/l10n.dart';

/// The chapters of a class's notes, for the player's "Now: …" line and topic
/// list, in the language the class is given in.
class ChapterTopicsSource implements LectureTopicsSource {
  ChapterTopicsSource(this._catalog, {required this.loadNotes})
    : _withNotes = {
        for (final c in _catalog.classes)
          if (c.hasNotes) c.id: c,
      };

  final EmunasCatalog _catalog;
  final Map<String, EmunasClass> _withNotes;
  final Future<ClassNotes> Function(String classId) loadNotes;

  @override
  Future<LectureTopics?> topicsFor(String lectureId) async {
    final shiur = _withNotes[lectureId];
    if (shiur == null) return null;
    final chapters = (await loadNotes(lectureId)).chapters;
    if (chapters.isEmpty) return null;
    final reader = _catalog.language(shiur.language);
    return LectureTopics([
      for (final chapter in chapters)
        LectureTopic(title: _text(chapter.title, reader), start: chapter.start),
    ], note: _text(_catalog.aiLabel, reader));
  }

  String _text(LocalizedText text, ContentLanguage reader) {
    final (:value, :language) = text.pick(reader);
    return _catalog.language(language).isRtl ? rtl(value) : value;
  }
}
