import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:offline/hive/hive_adapters.dart';
import 'package:offline/offline.dart';

/// Writes [DownloadedLecture]s the way builds before `fileUri` did: fields
/// 0–5 only.
class _LegacyAdapter extends TypeAdapter<DownloadedLecture> {
  @override
  final typeId = 10;

  @override
  DownloadedLecture read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, DownloadedLecture obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.lectureId)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.downloadedAt)
      ..writeByte(4)
      ..write(obj.taskId)
      ..writeByte(5)
      ..write(obj.progress);
  }
}

void main() {
  late Directory tmpDir;

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('legacy_download_test');
    Hive.init(tmpDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmpDir.delete(recursive: true);
  });

  test(
    'a record from an older build reads with the new fields unset',
    () async {
      final legacy = DownloadedLecture(
        lectureId: 'lec1',
        title: 'Class 1',
        filePath: '/docs/lectures/lec1.mp3',
        downloadedAt: DateTime(2026),
      );
      Hive.registerAdapter(_LegacyAdapter(), override: true);
      var box = await Hive.openBox<DownloadedLecture>('offline_downloads');
      await box.put(legacy.lectureId, legacy);
      await box.close();

      Hive.registerAdapter(DownloadedLectureAdapter(), override: true);
      box = await Hive.openBox<DownloadedLecture>('offline_downloads');
      final read = box.get('lec1')!;
      expect(read, legacy);
      expect(read.fileUri, isNull);
      expect(read.folderUri, isNull);
      // Every download before automatic ones was the user's.
      expect(read.isAuto, isFalse);
      expect(read.lastUsedAt, isNull);
      // Before audio versions, every file was the original.
      expect(read.audioVersion, isNull);
    },
  );
}
