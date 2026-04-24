import 'package:flutter_test/flutter_test.dart';
import 'package:shaar_hayichud/shaar_hayichud.dart';

void main() {
  group('DataTxtParser', () {
    test('parses synthetic input — basic counts and structure', () {
      const input = '''
# Top Section A
## Sub Part 1
> base/path/a

- Named Lecture
001.mp3

### Chapter 1
002.mp3
003.mp3
###

- Loose After Close
004.mp3

## Sub Part 2
> base/path/b

### Chapter 2
005.mp3
###

##

- Direct under top
006.mp3

# Top Section B
> top/b/path

### Intro
007.mp3
008.mp3
''';

      final parsed = DataTxtParser().parse(input.split('\n'));

      // Two top-level sections → 2 nav tags at root, 2 top-level items
      final topTags = parsed.navTags.values.where((t) => t.parentRefs.isEmpty);
      expect(topTags.length, 2, reason: 'two # sections');
      expect(parsed.topLevelItems.length, 2);
      expect(parsed.topLevelItems[0].title, 'Top Section A');
      expect(parsed.topLevelItems[1].title, 'Top Section B');

      // Sub-tags: Sub Part 1, Sub Part 2 under Top Section A
      final subTags =
          parsed.navTags.values.where((t) => t.parentRefs.isNotEmpty);
      expect(subTags.length, 2, reason: 'two ## sections');

      // Series: Chapter 1, Chapter 2, Intro
      expect(parsed.series.length, 3);

      // Lectures: 001 (loose under Sub Part 1), 002+003 (in Chapter 1),
      //           004 (loose after ###), 005 (in Chapter 2),
      //           006 (loose under top), 007+008 (in Intro)
      expect(parsed.lectures.length, 8);
    });

    test('lecture in series has no navigationTags', () {
      const input = '''
# Alpha
## Beta
> cdn/path

### Chapter 1
001.mp3
''';
      final parsed = DataTxtParser().parse(input.split('\n'));
      expect(parsed.series.length, 1);
      final series = parsed.series.values.first;
      expect(series.lectureRefs.length, 1);
      final lec = parsed.lectures[series.lectureRefs.first]!;
      expect(lec.navigationTags, isEmpty);
    });

    test('loose lecture is tagged to current sub-tag', () {
      const input = '''
# Alpha
## Beta
> cdn/path

- Custom Title
001.mp3
''';
      final parsed = DataTxtParser().parse(input.split('\n'));
      expect(parsed.lectures.length, 1);
      final lec = parsed.lectures.values.first;
      expect(lec.title, 'Custom Title');
      expect(lec.navigationTags.length, 1);
      final subTag = parsed.navTags.values.firstWhere(
        (t) => t.parentRefs.isNotEmpty,
      );
      expect(lec.navigationTags.first.parentId, subTag.id);
    });

    test('URL is composed with encoded path segments', () {
      const input = '''
# Alpha
> path with spaces/sub dir

### Chapter 1
my file.mp3
''';
      final parsed = DataTxtParser(urlBase: 'https://cdn.example.com').parse(
        input.split('\n'),
      );
      final lec = parsed.lectures.values.first;
      final url = lec.representations.first.url;
      expect(url, contains('path%20with%20spaces%2Fsub%20dir'));
      expect(url, contains('my%20file.mp3'));
    });

    test('duplicate mp3 lines produce separate lectures', () {
      const input = '''
# Alpha
> cdn/path

### Chapter 1
001.mp3
001.mp3
''';
      final parsed = DataTxtParser().parse(input.split('\n'));
      expect(parsed.lectures.length, 2);
    });

    test('### terminator closes series, next mp3 goes to sub-tag', () {
      const input = '''
# Alpha
## Beta
> cdn/path

### Chapter 1
001.mp3
###

- After Close
002.mp3
''';
      final parsed = DataTxtParser().parse(input.split('\n'));
      expect(parsed.series.length, 1);
      final series = parsed.series.values.first;
      expect(series.lectureRefs.length, 1);

      final looseLec = parsed.lectures.values.firstWhere(
        (l) => l.navigationTags.isNotEmpty,
      );
      expect(looseLec.title, 'After Close');
    });

    test('real data.txt shape — known top-level sections', () {
      // Inline a representative slice covering both # sections.
      const slice = '''
# Rabbi Markel Advanced Series
## Part 1: Chapters 10-15
> Markel Advanced Compact Seminar/Advanced  part 1 ch 10-15 compact

- Introduction
001 Intro.mp3

### Chapter 10
002 Tape016-Side1-Ch10.mp3

# Rabbi Benyamin Walters Original Class
> Walters original 1 compact
### Introduction
01 - Introduction-1.mp3
''';
      final parsed = DataTxtParser().parse(slice.split('\n'));
      final topTitles = parsed.topLevelItems.map((t) => t.title).toList();
      expect(topTitles, contains('Rabbi Markel Advanced Series'));
      expect(topTitles, contains('Rabbi Benyamin Walters Original Class'));
    });
  });
}
