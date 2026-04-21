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
