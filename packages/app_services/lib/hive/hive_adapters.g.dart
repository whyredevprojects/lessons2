// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_adapters.dart';

// **************************************************************************
// AdaptersGenerator
// **************************************************************************

class FavoriteItemAdapter extends TypeAdapter<FavoriteItem> {
  @override
  final typeId = 0;

  @override
  FavoriteItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteItem(
      targetKey: fields[6] as String,
      title: fields[4] as String,
      savedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.savedAt)
      ..writeByte(6)
      ..write(obj.targetKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RecentItemAdapter extends TypeAdapter<RecentItem> {
  @override
  final typeId = 1;

  @override
  RecentItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecentItem(
      targetKey: fields[6] as String,
      title: fields[4] as String,
      playedAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RecentItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.playedAt)
      ..writeByte(6)
      ..write(obj.targetKey);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PlaybackPositionItemAdapter extends TypeAdapter<PlaybackPositionItem> {
  @override
  final typeId = 2;

  @override
  PlaybackPositionItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlaybackPositionItem(
      lectureId: fields[0] as String,
      position: fields[1] as Duration,
      duration: fields[2] == null ? Duration.zero : fields[2] as Duration,
      updatedAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, PlaybackPositionItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.lectureId)
      ..writeByte(1)
      ..write(obj.position)
      ..writeByte(2)
      ..write(obj.duration)
      ..writeByte(3)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaybackPositionItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CompletionItemAdapter extends TypeAdapter<CompletionItem> {
  @override
  final typeId = 5;

  @override
  CompletionItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CompletionItem(
      lectureId: fields[0] as String,
      completedAt: fields[1] as DateTime,
      durationSeconds: fields[2] == null ? 0 : (fields[2] as num).toInt(),
    );
  }

  @override
  void write(BinaryWriter writer, CompletionItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.lectureId)
      ..writeByte(1)
      ..write(obj.completedAt)
      ..writeByte(2)
      ..write(obj.durationSeconds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompletionItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final typeId = 6;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      startDestination: fields[0] == null ? 'home' : fields[0] as String,
      autoplayNext: fields[1] == null ? true : fields[1] as bool,
      autoDownload: fields[2] == null ? false : fields[2] as bool,
      autoDownloadLookAhead: fields[3] == null ? 2 : (fields[3] as num).toInt(),
      autoDownloadMaxKept: fields[4] == null ? 10 : (fields[4] as num).toInt(),
      autoDownloadWifiOnly: fields[5] == null ? true : fields[5] as bool,
      appearance: fields[6] == null ? 'system' : fields[6] as String,
      language: fields[9] == null ? 'system' : fields[9] as String,
      areaId: fields[7] as String?,
      audioVersion: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.startDestination)
      ..writeByte(1)
      ..write(obj.autoplayNext)
      ..writeByte(2)
      ..write(obj.autoDownload)
      ..writeByte(3)
      ..write(obj.autoDownloadLookAhead)
      ..writeByte(4)
      ..write(obj.autoDownloadMaxKept)
      ..writeByte(5)
      ..write(obj.autoDownloadWifiOnly)
      ..writeByte(6)
      ..write(obj.appearance)
      ..writeByte(7)
      ..write(obj.areaId)
      ..writeByte(8)
      ..write(obj.audioVersion)
      ..writeByte(9)
      ..write(obj.language);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
