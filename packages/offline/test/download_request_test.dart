import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

DownloadedLecture _record({
  required bool isAuto,
  String? taskId,
  String? audioVersion,
}) => DownloadedLecture(
  lectureId: 'l1',
  title: 'Class',
  filePath: taskId == null ? '/l1.mp3' : '',
  downloadedAt: DateTime(2026),
  taskId: taskId,
  isAuto: isAuto,
  audioVersion: audioVersion,
);

void main() {
  test('no record: both kinds of call start a download', () {
    expect(
      downloadActionFor(null, auto: false, audioVersion: null),
      DownloadAction.create,
    );
    expect(
      downloadActionFor(null, auto: true, audioVersion: null),
      DownloadAction.create,
    );
  });

  test("the user's Download makes an automatic download theirs", () {
    expect(
      downloadActionFor(_record(isAuto: true), auto: false, audioVersion: null),
      DownloadAction.promote,
    );
    expect(
      downloadActionFor(
        _record(isAuto: true, taskId: 't'),
        auto: false,
        audioVersion: null,
      ),
      DownloadAction.promote,
    );
  });

  test('an automatic call over an automatic download marks it used', () {
    expect(
      downloadActionFor(_record(isAuto: true), auto: true, audioVersion: null),
      DownloadAction.touch,
    );
  });

  test("the user's own downloads are left alone by either call", () {
    expect(
      downloadActionFor(
        _record(isAuto: false),
        auto: false,
        audioVersion: null,
      ),
      DownloadAction.none,
    );
    expect(
      downloadActionFor(_record(isAuto: false), auto: true, audioVersion: null),
      DownloadAction.none,
    );
  });

  test('an automatic download in another audio version starts again; the '
      "user's stays as saved", () {
    for (final auto in [true, false]) {
      expect(
        downloadActionFor(
          _record(isAuto: true),
          auto: auto,
          audioVersion: 'clean',
        ),
        DownloadAction.replace,
      );
      expect(
        downloadActionFor(
          _record(isAuto: true, audioVersion: 'clean'),
          auto: auto,
          audioVersion: null,
        ),
        DownloadAction.replace,
      );
      expect(
        downloadActionFor(
          _record(isAuto: false),
          auto: auto,
          audioVersion: 'clean',
        ),
        DownloadAction.none,
      );
    }
  });
}
