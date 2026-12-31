import 'dart:convert';
import 'dart:io';

import 'package:class_search/class_search.dart';
import 'package:data_models/data_models.dart';
import 'package:emunas/src/emunas_content_data_source.dart';
import 'package:emunas/src/emunas_search.dart';
import 'package:emunas/src/moment_search.dart';
import 'package:emunas_data/emunas_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:l10n/l10n.dart';

import 'support/package_root.dart';
import 'support/sample_catalog.dart';

/// Without the invisible direction marks.
String plain(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

void main() {
  late http.Request sent;
  var answer = http.Response('', 500);
  EmunasSearch search(EmunasCatalog catalog, {Set<String> hidden = const {}}) =>
      EmunasSearch(
        EmunasContentDataSource(catalog, words: englishWords, hidden: hidden),
        names: CatalogNames(catalog),
        server: MomentSearch(
          Uri.parse('https://search.example'),
          client: MockClient((request) async {
            sent = request;
            return answer;
          }),
        ),
      );
  List<String> ids(FoundClasses found) => [
    for (var i = 0; i < found.length; i++) found.at(i).id,
  ];

  test('classes by title, then by what is beside it, then by the folder', () {
    final s = search(
      sampleCatalog([
        sampleGroup('Noach', [
          sampleClass('a', title: 'The Ark', heading: 'Teivah'),
          sampleClass('b', title: 'Teivah of prayer', years: [5744]),
          sampleClass('c', title: 'Rainbow', perek: 'י״ב'),
        ]),
      ]),
    );
    expect(ids(s.classes('teivah')), ['b', 'a']);
    expect(ids(s.classes('5744')), ['b']);
    expect(ids(s.classes('תשמ"ד')), ['b']);
    expect(ids(s.classes('פרק יב')), ['c']);
    expect(ids(s.classes('noach ark')), ['a']);
    // The folder's name alone finds its page, not all there is in it.
    expect(ids(s.classes('noach')), isEmpty);
    expect(s.pages('noa').single.count, 3);
    expect(ids(s.classes('"')), isEmpty);
    expect(s.pages(' '), isEmpty);
  });

  group('inside the classes', () {
    http.Response found(List<(String, num)> places) => http.Response.bytes(
      utf8.encode(
        jsonEncode({
          'rev': 'r',
          'results': [
            for (final (shiur, t) in places)
              {
                'shiurId': shiur,
                't': t,
                'title': {'en': 'At $t', 'yi': 'ביי $t', 'he': null},
              },
          ],
        }),
      ),
      200,
    );
    final catalog = EmunasCatalog(
      buildId: 'test',
      dataSha: null,
      languages: sampleCatalog([]).languages,
      aiLabel: const Localized({'en': 'Made by AI'}),
      areas: [
        sampleCatalog([
          sampleGroup('Noach', [sampleClass('a')]),
        ]).areas.single,
        sampleCatalog(area: 'yi', [
          sampleGroup('Purim', [
            sampleGroup('seudah', kind: EmunasGroupKind.parts, [
              for (final n in [1, 2])
                sampleClass(
                  'seudah-part-$n',
                  shiurId: 'seudah',
                  language: 'yi',
                  part: (number: n, of: 2),
                ),
            ]),
          ]),
        ]).areas.single,
      ],
    );

    test('gives the places of the classes the app has', () async {
      // Each part is ten minutes, and the server counts them as one.
      answer = found([
        ('a', 61.5),
        ('newer', 5),
        ('seudah', 599),
        ('seudah', 600),
        ('seudah', 1300),
      ]);
      expect(
        [
          for (final m in (await search(
            catalog,
          ).moments('what is joy?')).moments)
            (m.lecture.id, m.at.inMilliseconds, m.title),
        ],
        [
          ('a', 61500, 'At 61.5'),
          ('seudah-part-1', 599000, 'At 599'),
          ('seudah-part-2', 0, 'At 600'),
          ('seudah-part-2', 700000, 'At 1300'),
        ],
      );
      expect(sent.url.path, '/api/search');
      expect(sent.url.queryParameters, {
        'q': 'what is joy?',
        'kind': 'section,question,story',
        'limit': '50',
      });
    });

    test('asks for the languages that are shown, and shows no other', () async {
      answer = found([('a', 1), ('seudah', 1)]);
      final moments = (await search(catalog, hidden: {'yi'}).moments('joy'))
          .moments;
      expect(sent.url.queryParameters['audio'], 'en');
      expect(moments.single.lecture.id, 'a');
    });

    test('nothing to look for finds nothing; a failure is thrown', () async {
      answer = http.Response('{"error":"bad_request","param":"q"}', 400);
      expect((await search(catalog).moments('??')).moments, isEmpty);
      answer = http.Response('{"error":"rate_limited"}', 429);
      expect(search(catalog).moments('joy'), throwsException);
    });
  });

  group('the whole catalog', () {
    late final catalog = parseCatalog(
      File.fromUri(
        packageRoot('emunas_snapshot').resolve('data/v1/catalog.json.gzip'),
      ).readAsBytesSync(),
    );

    test('a folder of both languages is one page, a series two', () {
      final s = search(catalog);
      final noach = s.pages('Noach').single;
      expect(noach.count, 11);
      expect(s.pages('נח').first.target, noach.target);
      expect(
        [for (final p in s.pages('tanya')) plain(p.title)],
        ['Tanya · English', 'Tanya · Yiddish'],
      );
      // The exact name first.
      expect(plain(s.pages('purim').first.title), 'Purim');
    });

    test('a hidden language is left out', () {
      final s = search(catalog, hidden: {'yi'});
      expect(s.pages('noach').single.count, 2);
      expect(s.pages('sukkos'), isEmpty);
      final yiddish = {
        for (final a in catalog.areas)
          if (a.id == 'yi')
            for (final c in a.classes) c.id,
      };
      expect(ids(s.classes('purim')).where(yiddish.contains), isEmpty);
      expect(ids(search(catalog).classes('purim')).any(yiddish.contains), true);
    });

    test('every page and class that can be found opens', () async {
      for (final hidden in [
        <String>{},
        {'en'},
        {'yi'},
      ]) {
        final names = CatalogNames(catalog);
        final content = EmunasContentDataSource(
          catalog,
          words: englishWords,
          hidden: hidden,
        );
        for (final letter
            in 'abcdefghijklmnopqrstuvwxyzאבגדהוזחטיכלמנסעפצקרשת'.split('')) {
          for (final group in names.pages(letter, hidden: hidden)) {
            final page = content.pageOf(group);
            expect(page.count, greaterThan(0));
            switch (page.target) {
              case NavigationTagUserTarget(:final id):
                await content.getNavigationTag(id);
              case SeriesUserTarget(:final id):
                await content.getSeries(id);
              case final other:
                fail('$other');
            }
          }
          for (final c in names.classes(letter, hidden: hidden)) {
            expect(content.lectureOf(c).id, c.id);
          }
        }
      }
    });
  });
}
