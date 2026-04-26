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
      breadcrumbs: fields[7] == null
          ? []
          : (fields[7] as List).cast<BreadcrumbRef>(),
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.savedAt)
      ..writeByte(6)
      ..write(obj.targetKey)
      ..writeByte(7)
      ..write(obj.breadcrumbs);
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
      breadcrumbs: fields[7] == null
          ? []
          : (fields[7] as List).cast<BreadcrumbRef>(),
    );
  }

  @override
  void write(BinaryWriter writer, RecentItem obj) {
    writer
      ..writeByte(4)
      ..writeByte(4)
      ..write(obj.title)
      ..writeByte(5)
      ..write(obj.playedAt)
      ..writeByte(6)
      ..write(obj.targetKey)
      ..writeByte(7)
      ..write(obj.breadcrumbs);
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
      duration: fields[2] as Duration?,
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

class BreadcrumbRefAdapter extends TypeAdapter<BreadcrumbRef> {
  @override
  final typeId = 3;

  @override
  BreadcrumbRef read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BreadcrumbRef(
      type: fields[0] as BreadcrumbRefType,
      id: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, BreadcrumbRef obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.id);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BreadcrumbRefAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BreadcrumbRefTypeAdapter extends TypeAdapter<BreadcrumbRefType> {
  @override
  final typeId = 4;

  @override
  BreadcrumbRefType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return BreadcrumbRefType.navigationTag;
      case 1:
        return BreadcrumbRefType.metaTag;
      case 2:
        return BreadcrumbRefType.series;
      default:
        return BreadcrumbRefType.navigationTag;
    }
  }

  @override
  void write(BinaryWriter writer, BreadcrumbRefType obj) {
    switch (obj) {
      case BreadcrumbRefType.navigationTag:
        writer.writeByte(0);
      case BreadcrumbRefType.metaTag:
        writer.writeByte(1);
      case BreadcrumbRefType.series:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BreadcrumbRefTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
