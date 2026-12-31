import 'dart:convert';

import 'package:chassidus_archive/src/archive_content.dart';
import 'package:chassidus_archive/src/archive_search.dart';
import 'package:chassidus_archive/src/catalog_index.dart';
import 'package:class_search/class_search.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:l10n/l10n.dart';

import 'support/sample_archive.dart';

void main() {
  final index = CatalogIndex(sampleCatalog());
  ArchiveSearch search({Set<String> hidden = const {}}) => ArchiveSearch(
    ArchiveContent(index, PagesSeen(), words: englishWords, hidden: hidden),
    names: CatalogNames(index),
    meaning: MeaningSearch(
      Uri.parse('https://search.example'),
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'hits': [
              for (final id in ['yi1', 'not-here-yet', 'en1-copy'])
                {
                  'id': id,
                  's': 60,
                  'title': ['Part of $id', null],
                },
            ],
          }),
          200,
        ),
      ),
    ),
  );
  List<String> ids(FoundClasses found) => [
    for (var i = 0; i < found.length; i++) found.at(i).id,
  ];

  test('names are searched as plain words', () {
    const plain = {
      '': '',
      ' ״ - ': '',
      'Tanya, Ch. 12': ' tanya ch 12',
      "The Rebbe's  Ma'amar": ' the rebbes maamar',
      'ד״ה בְּרֵאשִׁית ה׳תשי"א': ' דה בראשית התשיא',
      'פרק־א (ב)': ' פרק א ב',
      'Café – ½ Ünï': ' café ½ ünï',
      '🎵 ניגון': ' ניגון',
    };
    for (final MapEntry(key: text, :value) in plain.entries) {
      expect(plainText(text), value, reason: text);
    }
  });

  test('counts every class of the catalog, whatever is hidden', () {
    final all = index.catalog.recordings.length;
    expect(search().covered, (inside: 0, all: all));
    expect(search(hidden: {'yi'}).covered.all, all);
  });

  test('finds speakers, sefarim and series by the beginnings of words', () {
    expect(
      [for (final p in search().pages('tan')) (p.target, p.count)],
      [
        (const UserTarget.navigationTag('work:tanya'), 5),
        (const UserTarget.series('s-en'), 2),
      ],
    );
    // "The Alter Rebbe" has both words too.
    expect(search().pages('REB a').first.title, 'Reb A');
    expect(search().pages('anya'), isEmpty);
    // A chapter says nothing by itself.
    expect(search().pages('chapter 1'), isEmpty);
    expect(
      search().pages('תַּנְיָא').single.target,
      const UserTarget.series('s-yi'),
    );
  });

  test('finds classes by title, with the teacher to narrow by', () {
    expect(ids(search().classes('en')), ['en1', 'en2']);
    expect(ids(search().classes('en1 reb')), ['en1']);
    expect(ids(search().classes('reb')), isEmpty);
    expect(ids(search().classes('"')), isEmpty);
  });

  test('leaves out the hidden languages, everywhere', () async {
    final s = search(hidden: {'yi'});
    expect(s.pages('תניא').single.count, 2);
    expect(ids(s.classes('yi')), isEmpty);
    expect([for (final m in await s.moments('x')) m.lecture.id], ['en1']);
  });

  test('gives the places the server finds, of the classes it has', () async {
    final found = await search().moments('joy');
    expect(
      [for (final m in found) (m.lecture.id, m.at.inSeconds, m.title)],
      [('yi1', 60, 'Part of yi1'), ('en1', 60, 'Part of en1-copy')],
    );
  });

  test('an answer names every source, and plays the classes it has, and so '
      'does one that was saved', () async {
    final written = {
      'id': 3,
      'at': 0,
      'paragraphs': [
        ['Joy', 1, 2],
      ],
      'sources': [
        for (final (i, id) in ['yi1', 'not-here-yet'].indexed)
          {
            'n': i + 1,
            'id': id,
            's': 60,
            'title': ['Part of $id', null],
          },
      ],
    };
    final answers = ArchiveAnswers(
      ArchiveContent(index, PagesSeen(), words: englishWords, hidden: {'yi'}),
      MeaningAnswers(
        Uri.parse('https://search.example'),
        token: 't',
        client: MockClient(
          (r) async => http.Response(
            jsonEncode(
              r.url.path == '/v1/saved'
                  ? {
                      'saved': [
                        {...written, 'q': 'joy', 'reported': false},
                      ],
                    }
                  : written,
            ),
            200,
          ),
        ),
      ),
      openSignIn: (_) {},
    );
    final saved = (await answers.saved()).single;
    expect((saved.id, saved.question), (3, 'joy'));
    for (final answer in [await answers.ask('joy'), saved.answer]) {
      expect(answer.saved?.id, 3);
      expect(
        [for (final s in answer.sources) (s.title, s.moment?.lecture.id)],
        [('Part of yi1', 'yi1'), ('Part of not-here-yet', null)],
      );
    }
  });
}
