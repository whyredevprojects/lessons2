import 'package:class_notes/src/notes_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

({Duration? start, bool heading}) _row(int? seconds, {bool heading = false}) =>
    (
      start: seconds == null ? null : Duration(seconds: seconds),
      heading: heading,
    );

void main() {
  test('the last row started, by time', () {
    final timeline = NotesTimeline([
      _row(10, heading: true),
      _row(10),
      _row(10),
      _row(null),
      // Out of order.
      _row(60),
      _row(30),
    ]);
    int? at(int seconds) => timeline.at(Duration(seconds: seconds));
    expect(timeline.at(null), isNull);
    expect(at(9), isNull);
    // The paragraph rather than its title, the first of two.
    expect(at(10), 1);
    expect(at(29), 1);
    expect(at(45), 5);
    expect(at(60), 4);
    expect(at(9999), 4);
  });
}
