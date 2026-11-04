import 'package:app_core/src/playback/resume_point.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  PlaybackPositionItem saved(int position, {int duration = 0}) =>
      PlaybackPositionItem(
        lectureId: 'a',
        position: Duration(seconds: position),
        duration: Duration(seconds: duration),
        updatedAt: DateTime(2026),
      );

  test('nothing saved starts from the beginning', () {
    expect(resumePoint(null), isNull);
  });

  test('a position at zero starts from the beginning', () {
    expect(resumePoint(saved(0, duration: 100)), isNull);
  });

  test('a position mid-class resumes there', () {
    expect(resumePoint(saved(42, duration: 100)), const Duration(seconds: 42));
  });

  test('a position within the slack of the end starts over', () {
    expect(resumePoint(saved(99, duration: 100)), isNull);
    expect(
      resumePoint(
        PlaybackPositionItem(
          lectureId: 'a',
          position: const Duration(milliseconds: 98001),
          duration: const Duration(seconds: 100),
          updatedAt: DateTime(2026),
        ),
      ),
      isNull,
    );
  });

  test('exactly the slack before the end still resumes', () {
    expect(resumePoint(saved(98, duration: 100)), const Duration(seconds: 98));
  });

  test('an unknown duration (zero) always resumes a positive position', () {
    expect(resumePoint(saved(5000)), const Duration(seconds: 5000));
  });

  test('a custom slack is honoured', () {
    final item = saved(90, duration: 100);
    expect(resumePoint(item), const Duration(seconds: 90));
    expect(resumePoint(item, slack: const Duration(seconds: 15)), isNull);
  });

  test('a position past a known duration starts over', () {
    expect(resumePoint(saved(120, duration: 100)), isNull);
  });
}
