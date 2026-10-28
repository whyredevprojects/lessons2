import 'dart:io';

import 'package:app_services/app_services.dart';
import 'package:app_services/hive/hive_adapters.dart';
import 'package:data_models/data_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';

/// Writes [PlaybackPositionItem]s the way builds before `duration` became
/// required could: with no value for field 2.
class _LegacyNullDurationAdapter extends TypeAdapter<PlaybackPositionItem> {
  @override
  final typeId = 2;

  @override
  PlaybackPositionItem read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, PlaybackPositionItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.lectureId)
      ..writeByte(1)
      ..write(obj.position)
      ..writeByte(2)
      ..write(null)
      ..writeByte(3)
      ..write(obj.updatedAt);
  }
}

/// Writes a record the current adapter can't decode (no position).
class _UnreadableAdapter extends _LegacyNullDurationAdapter {
  @override
  void write(BinaryWriter writer, PlaybackPositionItem obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.lectureId);
  }
}

final _item = PlaybackPositionItem(
  lectureId: 'lec1',
  position: const Duration(seconds: 42),
  duration: const Duration(minutes: 10),
  updatedAt: DateTime(2026),
);

Future<void> _writeWith(TypeAdapter<PlaybackPositionItem> adapter) async {
  Hive.registerAdapter(adapter, override: true);
  final box = await Hive.openBox<PlaybackPositionItem>('playback_positions');
  await box.put(_item.lectureId, _item);
  await box.close();
  Hive.registerAdapter(PlaybackPositionItemAdapter(), override: true);
}

void main() {
  late Directory tmpDir;

  setUpAll(() async {
    // initWithPath registers the generated adapters only once per process;
    // do that first so the tests can override typeId 2 afterwards.
    final dir = await Directory.systemTemp.createTemp('legacy_pos_setup');
    await LocalUserStateDataSource.initWithPath(dir.path);
    await Hive.close();
    await dir.delete(recursive: true);
  });

  setUp(() async {
    tmpDir = await Directory.systemTemp.createTemp('legacy_pos_test');
    Hive.init(tmpDir.path);
  });

  tearDown(() async {
    await Hive.close();
    await tmpDir.delete(recursive: true);
  });

  test('a record saved with a null duration reads back as zero', () async {
    await _writeWith(_LegacyNullDurationAdapter());

    final source = await LocalUserStateDataSource.initWithPath(tmpDir.path);
    final result = await source.getPlaybackPosition('lec1');
    expect(result, isNotNull);
    expect(result!.position, const Duration(seconds: 42));
    expect(result.duration, Duration.zero);
  });

  test('an unreadable box is reset instead of failing init', () async {
    await _writeWith(_UnreadableAdapter());

    final source = await LocalUserStateDataSource.initWithPath(tmpDir.path);
    expect(await source.getPlaybackPosition('lec1'), isNull);

    await source.savePlaybackPosition(
      'lec2',
      const Duration(seconds: 5),
      duration: const Duration(minutes: 1),
    );
    expect(
      (await source.getPlaybackPosition('lec2'))!.position,
      const Duration(seconds: 5),
    );
  });
}
