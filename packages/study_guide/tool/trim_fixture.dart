// Rebuilds the test fixtures from the sections repo's study exports:
//
//   dart run tool/trim_fixture.dart <path to data/dist>
//
// test/fixtures/index.json is the beta export's index as it is
// (dist/study-beta/v1/study/index.json), and test/fixtures/public_index.json
// the public edition's (dist/v1/study/index.json);
// test/fixtures/chapter_09.json is markel-advanced's chapter 9 trimmed to the
// passages and blocks the tests use (every field as exported), so the tests
// follow the export's real shape rather than a hand-written one.
import 'dart:convert';
import 'dart:io';

/// The passages kept, by their first line, with how many of their blocks.
const _kept = {
  '5ep26cuz': 1, // the opening question, class 058 from 7.5 s
  '7l6qoalr': 2,
  'jgxhg273': 2, // an explanation and a mashal
  'q3unnzaj': 3, // the end of class 058 (an aside) and 059's recap
  'exdxq6m6': 2, // a teacher's question
};

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('usage: dart run tool/trim_fixture.dart <data/dist dir>');
    exit(64);
  }
  final dist = args.single;
  final beta = '$dist/study-beta/v1';
  File('test/fixtures/index.json')
      .writeAsStringSync(File('$beta/study/index.json').readAsStringSync());
  File('test/fixtures/public_index.json')
      .writeAsStringSync(File('$dist/v1/study/index.json').readAsStringSync());

  final chapter = jsonDecode(
    File('$beta/study/markel-advanced/chapter_09.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final sections = <Object?>[];
  for (final s in chapter['sections']! as List) {
    final section = s as Map<String, Object?>;
    final passages = <Object?>[];
    for (final p in section['passages']! as List) {
      final passage = Map<String, Object?>.of(p as Map<String, Object?>);
      final blocks = _kept[(passage['lines']! as List).first];
      if (blocks == null) continue;
      passage['blocks'] = (passage['blocks']! as List).take(blocks).toList();
      passages.add(passage);
    }
    if (passages.isNotEmpty) sections.add({...section, 'passages': passages});
  }
  const encoder = JsonEncoder.withIndent('  ');
  File('test/fixtures/chapter_09.json').writeAsStringSync(
    '${encoder.convert({...chapter, 'sections': sections})}\n',
  );
}
