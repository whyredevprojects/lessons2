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
      target: fields[0] as UserTarget,
      title: fields[1] as String,
      savedAt: fields[2] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.target)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.savedAt);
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
      target: fields[0] as UserTarget,
      title: fields[1] as String,
      playedAt: fields[2] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, RecentItem obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.target)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.playedAt);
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
