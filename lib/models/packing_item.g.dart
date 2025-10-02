// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'packing_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PackingListAdapter extends TypeAdapter<PackingList> {
  @override
  final int typeId = 3;

  @override
  PackingList read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PackingList(
      id: fields[0] as String,
      title: fields[1] as String,
      destination: fields[2] as String,
      season: fields[3] as String,
      duration: fields[4] as int,
      tripType: fields[5] as String,
      items: (fields[6] as List).cast<PackingItem>(),
      createdAt: fields[7] as DateTime,
      updatedAt: fields[8] as DateTime,
      weatherInfo: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PackingList obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.destination)
      ..writeByte(3)
      ..write(obj.season)
      ..writeByte(4)
      ..write(obj.duration)
      ..writeByte(5)
      ..write(obj.tripType)
      ..writeByte(6)
      ..write(obj.items)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.weatherInfo);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackingListAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PackingItemAdapter extends TypeAdapter<PackingItem> {
  @override
  final int typeId = 4;

  @override
  PackingItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PackingItem(
      id: fields[0] as String,
      name: fields[1] as String,
      category: fields[2] as String,
      quantity: fields[3] as int,
      isPacked: fields[4] as bool,
      isEssential: fields[5] as bool,
      notes: fields[6] as String?,
      icon: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PackingItem obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.isPacked)
      ..writeByte(5)
      ..write(obj.isEssential)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.icon);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PackingItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
