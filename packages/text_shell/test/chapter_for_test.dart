import 'package:flutter_test/flutter_test.dart';
import 'package:text_shell/text_shell.dart';

void main() {
  group('chapterFor', () {
    test('the followed chapter when the class reads it', () {
      expect(
        chapterFor(['chapter_01', 'chapter_02'], 'chapter_02'),
        'chapter_02',
      );
    });

    test("the class's first chapter when it doesn't read the followed one", () {
      expect(
        chapterFor(['chapter_01', 'chapter_02'], 'chapter_05'),
        'chapter_01',
      );
      expect(chapterFor(['chapter_01', 'chapter_02'], null), 'chapter_01');
    });

    test('null when the class reads no chapter', () {
      expect(chapterFor(const [], 'chapter_01'), isNull);
      expect(chapterFor(const [], null), isNull);
    });
  });
}
