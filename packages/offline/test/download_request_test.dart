import 'package:flutter_test/flutter_test.dart';
import 'package:offline/offline.dart';

DownloadedLecture _record({required bool isAuto, String? taskId}) =>
    DownloadedLecture(
      lectureId: 'l1',
      title: 'Class',
      filePath: taskId == null ? '/l1.mp3' : '',
      downloadedAt: DateTime(2026),
      taskId: taskId,
      isAuto: isAuto,
    );

void main() {
  test('no record: both kinds of call start a download', () {
    expect(downloadActionFor(null, auto: false), DownloadAction.create);
    expect(downloadActionFor(null, auto: true), DownloadAction.create);
  });

  test("the user's Download makes an automatic download theirs", () {
    expect(
      downloadActionFor(_record(isAuto: true), auto: false),
      DownloadAction.promote,
    );
    expect(
      downloadActionFor(_record(isAuto: true, taskId: 't'), auto: false),
      DownloadAction.promote,
    );
  });

  test('an automatic call over an automatic download marks it used', () {
    expect(
      downloadActionFor(_record(isAuto: true), auto: true),
      DownloadAction.touch,
    );
  });

  test("the user's own downloads are left alone by either call", () {
    expect(
      downloadActionFor(_record(isAuto: false), auto: false),
      DownloadAction.none,
    );
    expect(
      downloadActionFor(_record(isAuto: false), auto: true),
      DownloadAction.none,
    );
  });
}
