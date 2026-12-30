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

  test('reports an answer', () async {
    final ok = await answers(200, {'ok': true}, token: 'abc').report('q', 'k1');
    expect(ok, isTrue);
    expect(sent.url.path, '/v1/reports');
    expect(sent.headers['authorization'], 'Bearer abc');
    expect(jsonDecode(sent.body), {'q': 'q', 'key': 'k1'});
    expect(await answers(503, {'error': 'off'}).report('q', 'k1'), isFalse);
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
