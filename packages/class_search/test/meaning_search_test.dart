import 'dart:convert';

import 'package:class_search/class_search.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('sends the question alone, and reads the places', () async {
    late http.Request sent;
    final search = MeaningSearch(
      Uri.parse('https://search.example'),
      client: MockClient((r) async {
        sent = r;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'meant': {'q': 'joy in Parshas Shemos'},
              'hits': [
                {
                  'id': 'yt:1',
                  'i': 3,
                  's': 61.5,
                  'title': ['Joy', 'שמחה'],
                  'score': 0.8,
                },
                {
                  'id': 'b',
                  'i': 0,
                  's': 0,
                  'title': [null, 'תשובה'],
                  'score': 0.7,
                },
              ],
            }),
          ),
          200,
        );
      }),
    );
    final (:parts, :searchedFor) = await search.near('מה זה שמחה & joy');
    expect(searchedFor, 'joy in Parshas Shemos');
    expect(parts, [
      (
        id: 'yt:1',
        at: const Duration(milliseconds: 61500),
        en: 'Joy',
        he: 'שמחה',
      ),
      (id: 'b', at: Duration.zero, en: null, he: 'תשובה'),
    ]);
    expect(sent.url.path, '/v1/search');
    expect(sent.url.queryParameters, {'q': 'מה זה שמחה & joy'});
  });

  test('an error of the server is an error', () {
    final search = MeaningSearch(
      Uri.parse('https://search.example'),
      client: MockClient((_) async => http.Response('{"error":"off"}', 503)),
    );
    expect(search.near('joy'), throwsA(isA<http.ClientException>()));
  });
}
