import 'dart:convert';

import 'package:class_search/class_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late http.Request sent;
  MeaningAnswers answers(int status, Object body, {String? token}) =>
      MeaningAnswers(
        Uri.parse('https://search.example'),
        token: token,
        client: MockClient((r) async {
          sent = r;
          return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
        }),
      );
  Matcher refused(AnswerRefusal why) =>
      throwsA(isA<AnswerRefused>().having((e) => e.why, 'why', why));

  test('asks with the token, and reads the answer', () async {
    final a = await answers(200, {
      'paragraphs': [
        ['שמחה מביאה', 1, '.'],
      ],
      'sources': [
        {
          'n': 1,
          'id': 'yt:1',
          's': 61.5,
          'title': ['Joy', null],
        },
      ],
      'key': 'k1',
      'left': {'day': 4, 'month': 29},
    }, token: 'abc').ask('what is joy');
    expect(sent.headers['authorization'], 'Bearer abc');
    expect(jsonDecode(sent.body), {'q': 'what is joy'});
    expect(a.paragraphs, [
      [
        (text: 'שמחה מביאה', source: null),
        (text: '', source: 1),
        (text: '.', source: null),
      ],
    ]);
    expect(a.key, 'k1');
    expect(a.sources.single.number, 1);
    expect(a.sources.single.part.at, const Duration(milliseconds: 61500));
  });

  test('makes a saved answer public, and takes it down', () async {
    final link = await answers(200, {
      'link': 'https://x.example/a/b',
    }, token: 'abc').share(3);
    expect(link, Uri.parse('https://x.example/a/b'));
    expect((sent.method, sent.url.path), ('POST', '/v1/shared'));
    expect(jsonDecode(sent.body), {'id': 3});
    expect(sent.headers['authorization'], 'Bearer abc');
    expect(await answers(200, {'ok': true}, token: 'abc').unshare(3), isTrue);
    expect((sent.method, sent.url.query), ('DELETE', 'id=3'));
    // Also a server that doesn't know of it yet.
    expect(await answers(404, {'error': 'not_found'}).share(3), isNull);
    expect(await answers(503, {'error': 'failed'}).unshare(3), isFalse);
  });

  test('reports an answer', () async {
    final ok = await answers(200, {'ok': true}, token: 'abc').report('q', 'k1');
    expect(ok, isTrue);
    expect(sent.url.path, '/v1/reports');
    expect(sent.headers['authorization'], 'Bearer abc');
    expect(jsonDecode(sent.body), {'q': 'q', 'key': 'k1'});
    expect(await answers(503, {'error': 'off'}).report('q', 'k1'), isFalse);
  });

  test('has what the account asked before, and deletes it', () async {
    final list = await answers(200, {
      'saved': [
        {
          'id': 7,
          'at': 1798477200000,
          'q': 'what is joy',
          'reported': true,
          'key': 'k1',
          'paragraphs': [
            ['Joy', 1],
          ],
          'sources': [
            {
              'n': 1,
              'id': 'yt:1',
              's': 5,
              'title': ['Joy', null],
            },
          ],
        },
      ],
    }, token: 'abc').saved();
    expect(sent.url.path, '/v1/saved');
    expect(sent.headers['authorization'], 'Bearer abc');
    final (:question, :reported, :answer) = list.single;
    expect((question, reported, answer.key), ('what is joy', true, 'k1'));
    expect(answer.saved!.id, 7);
    expect(answer.saved!.at.millisecondsSinceEpoch, 1798477200000);

    expect(await answers(200, {'ok': true}).deleteSaved(7), isTrue);
    expect((sent.method, sent.url.query), ('DELETE', 'id=7'));
    expect(await answers(200, {'ok': true}).deleteSaved(null), isTrue);
    expect(sent.url.query, 'all=1');
    expect(await answers(503, {'error': 'x'}).deleteSaved(7), isFalse);
    expect(await answers(503, {'error': 'x'}, token: 'abc').saved(), isEmpty);
  });

  test('a question is the same in other capitals, signs and points', () {
    SavedAnswer of(String q) => SavedAnswer(
      id: 1,
      at: DateTime(2026),
      question: q,
      answer: const ClassAnswer(paragraphs: [], sources: []),
    );
    expect(of('What is joy?').answers(' "what is  JOY" '), isTrue);
    expect(of('מהי שמחה').answers('מַהִי שִׂמְחָה?'), isTrue);
    expect(of('what is joy').answers('what is joy for'), isFalse);
  });

  test('says how answers stand', () async {
    final out = (await answers(200, {'why': 'day', 'signed_in': false}).now())!;
    expect(sent.headers, isNot(contains('authorization')));
    expect((out.signedIn, out.why), (false, AnswerRefusal.day));
    final left = (await answers(200, {
      'why': null,
      'signed_in': true,
      'left': {'day': 3, 'month': 9},
    }).now())!;
    expect((left.signedIn, left.why, left.leftToday), (true, null, 3));
    expect(await answers(503, {'error': 'off'}).now(), isNull);
  });

  test('says why there is no answer', () async {
    Future<Object> ask(int status, Object body) =>
        answers(status, body).ask('what is joy');
    await expectLater(
      ask(429, {'error': 'user_day'}),
      refused(AnswerRefusal.userDay),
    );
    await expectLater(
      ask(401, {'error': 'signin'}),
      refused(AnswerRefusal.signIn),
    );
    await expectLater(ask(503, {'error': '?'}), refused(AnswerRefusal.failed));
    await expectLater(ask(502, 'not a map'), refused(AnswerRefusal.failed));
  });

  test('answers are back at midnight or on the first, in UTC', () {
    final now = DateTime.utc(2026, 12, 31, 23);
    expect(AnswerRefusal.day.back(now), DateTime.utc(2027));
    expect(AnswerRefusal.userMonth.back(now), DateTime.utc(2027));
    expect(AnswerRefusal.failed.back(now), isNull);
  });
}
