import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';

Lecture _lecture(List<MediaRepresentation> representations) => Lecture(
  id: 'l1',
  title: 'Lecture',
  durationSeconds: 60,
  representations: representations,
);

void main() {
  group('playableMedia', () {
    test('picks the first audio representation, even when not first', () {
      const video = MediaRepresentation(id: 'v', url: 'v.mp4', type: 'video');
      const audio = MediaRepresentation(id: 'a', url: 'a.mp3', type: 'audio');
      const audio2 = MediaRepresentation(id: 'a2', url: 'b.mp3', type: 'audio');
      expect(_lecture([video, audio, audio2]).playableMedia, audio);
    });

    test('falls back to the first representation without audio', () {
      const video = MediaRepresentation(id: 'v', url: 'v.mp4', type: 'video');
      const other = MediaRepresentation(id: 'o', url: 'o.bin', type: 'other');
      expect(_lecture([video, other]).playableMedia, video);
    });

    test('is null without representations', () {
      expect(_lecture([]).playableMedia, isNull);
    });
  });
}
