import 'package:chassidus_archive_data/chassidus_archive_data.dart';

/// A small invented archive: a speaker with an English and a Yiddish series
/// on two chapters of a sefer, the Rebbe, and a niggun with no language.
ArchiveCatalog sampleCatalog() {
  Subject subject(
    String id,
    String facet,
    String name, [
    Subject? parent,
    int order = 0,
  ]) => Subject(
    id: id,
    facet: facet,
    name: Bilingual(name, null),
    short: Bilingual(name, null),
    parent: parent,
    order: order,
  );
  final alter = subject('rebbe:a', 'rebbe', 'The Alter Rebbe');
  final tanya = subject('work:tanya', 'work', 'Tanya', alter);
  final one = subject('sec:tanya:1', 'section', 'Chapter 1', tanya, 1);
  final two = subject('sec:tanya:2', 'section', 'Chapter 2', tanya, 2);
  final day = subject('cal:03-19', 'calendar', '19 Kislev');

  const teacher = Speaker(
    id: 1,
    name: Bilingual('Reb A', null),
    role: SpeakerRole.teacher,
  );
  const other = Speaker(
    id: 2,
    name: Bilingual('Reb B', null),
    role: SpeakerRole.teacher,
  );
  const rebbe = Speaker(
    id: 3,
    name: Bilingual('The Rebbe', null),
    role: SpeakerRole.rebbe,
  );

  final english = RecordingGroup(id: 's-en', title: 'Tanya in English');
  final yiddish = RecordingGroup(id: 's-yi', title: 'תניא');
  final recordings = <Recording>[];
  Recording add(
    String id,
    Speaker speaker,
    SpokenLanguage? language,
    List<Subject> subjects, [
    RecordingGroup? group,
  ]) {
    final r = Recording(
      index: recordings.length,
      id: id,
      title: id,
      speaker: speaker,
      duration: const Duration(minutes: 10),
      language: language,
      part: null,
      subjects: subjects,
      group: group,
      audioUrl: 'https://audio.example/$id.mp3',
      sourceUrl: 'https://source.example/$id',
      notesPack: null,
    );
    recordings.add(r);
    return r;
  }

  english.recordings = [
    add('en1', teacher, SpokenLanguage.english, [one], english),
    add('en2', teacher, SpokenLanguage.english, [two], english),
  ];
  yiddish.recordings = [
    add('yi1', teacher, SpokenLanguage.yiddish, [one], yiddish),
    add('yi2', teacher, SpokenLanguage.yiddish, [one, two], yiddish),
  ];
  add('he1', other, SpokenLanguage.hebrew, [one]);
  add('farbrengen', rebbe, SpokenLanguage.yiddish, [day]);
  add('niggun', other, null, const []);
  return ArchiveCatalog(
    build: 'test',
    subjects: [alter, tanya, one, two, day],
    speakers: const [teacher, other, rebbe],
    groups: [english, yiddish],
    recordings: recordings,
    movedRecordings: const {'en1-copy': 'en1'},
    movedGroups: const {'s-old': 's-en'},
    sources: const [Source(name: Bilingual('Somewhere', null), url: null)],
  );
}

/// One speaker's classes on one chapter, each of the time he taught it that
/// [rounds] says, in one series or in none.
ArchiveCatalog roundsCatalog(List<int> rounds, {bool oneSeries = false}) {
  const work = Subject(
    id: 'work:s',
    facet: 'work',
    name: Bilingual('Sefer', null),
    short: Bilingual('Sefer', null),
    parent: null,
    order: 0,
  );
  const chapter = Subject(
    id: 'sec:1',
    facet: 'section',
    name: Bilingual('Chapter 1', null),
    short: Bilingual('Chapter 1', null),
    parent: work,
    order: 1,
  );
  const speaker = Speaker(
    id: 1,
    name: Bilingual('Reb A', null),
    role: SpeakerRole.teacher,
  );
  final group = RecordingGroup(id: 's-1', title: 'Chapter 1');
  final taught = {
    for (final n in rounds)
      n: Round(
        id: 'r$n',
        name: Bilingual('Series $n', null),
        about: chapter,
        order: n,
      ),
  };
  final recordings = [
    for (final (i, n) in rounds.indexed)
      Recording(
        index: i,
        id: 'a$i',
        title: 'a$i',
        speaker: speaker,
        duration: null,
        language: null,
        part: null,
        subjects: const [chapter],
        group: oneSeries ? group : null,
        round: taught[n],
        audioUrl: 'https://audio.example/a$i.mp3',
        sourceUrl: null,
        notesPack: null,
      ),
  ];
  group.recordings = oneSeries ? recordings : const [];
  return ArchiveCatalog(
    build: 'test',
    subjects: const [work, chapter],
    speakers: const [speaker],
    groups: [if (oneSeries) group],
    recordings: recordings,
    sources: const [],
  );
}
