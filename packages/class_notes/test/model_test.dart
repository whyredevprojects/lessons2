import 'dart:io';

import 'package:class_notes/class_notes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

const _en = NotesLanguage(code: 'en', name: 'English');
const _he = NotesLanguage(code: 'he', name: 'עברית', isRtl: true);

void main() {
  test('edition: the language asked for, else the default, else any', () {
    const notes = ClassNotes(
      defaultLanguage: 'he',
      editions: [
        NotesEdition(language: _en),
        NotesEdition(language: _he),
      ],
    );
    expect(notes.edition('en')?.language, _en);
    expect(notes.edition(null)?.language, _he);
    expect(notes.edition('yi')?.language, _he);
    const other = ClassNotes(
      defaultLanguage: 'yi',
      editions: [NotesEdition(language: _en)],
    );
    expect(other.edition(null)?.language, _en);
    expect(
      const ClassNotes(defaultLanguage: 'en', editions: []).edition('en'),
      isNull,
    );
  });

  test('the language choice is saved, per default language', () async {
    final dir = await Directory.systemTemp.createTemp('class_notes');
    addTearDown(() => dir.delete(recursive: true));
    Hive.init(dir.path);
    await (await HiveNotesLanguageStore.open()).write('yi', 'he');
    await Hive.close();
    final store = await HiveNotesLanguageStore.open();
    expect(store.read('yi'), 'he');
    expect(store.read('en'), isNull);
    await Hive.close();
  });
}
