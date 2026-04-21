// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_adapters.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class DownloadedLectureAdapter extends TypeAdapter<DownloadedLecture> {
  @override
  final typeId = 10;

  @override
  DownloadedLecture read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DownloadedLecture(
      lectureId: fields[0] as String,
      title: fields[1] as String,
      filePath: fields[2] as String,
      downloadedAt: fields[3] as DateTime,
      taskId: fields[4] as String?,
      progress: (fields[5] as num?)?.toDouble(),
    );
  }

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

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadedLectureAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
