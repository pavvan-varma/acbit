// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 1;

  @override
  Habit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Habit(
      id: fields[0] as String,
      title: fields[1] as String,
      type: fields[2] as HabitType,
      daysToUnlock: fields[3] as int,
      isBackground: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.daysToUnlock)
      ..writeByte(4)
      ..write(obj.isBackground);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitTypeAdapter extends TypeAdapter<HabitType> {
  @override
  final int typeId = 0;

  @override
  HabitType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return HabitType.wakeup;
      case 1:
        return HabitType.exercise;
      case 2:
        return HabitType.eat;
      case 3:
        return HabitType.sleep;
      case 4:
        return HabitType.dream;
      case 5:
        return HabitType.water;
      default:
        return HabitType.wakeup;
    }
  }

  @override
  void write(BinaryWriter writer, HabitType obj) {
    switch (obj) {
      case HabitType.wakeup:
        writer.writeByte(0);
        break;
      case HabitType.exercise:
        writer.writeByte(1);
        break;
      case HabitType.eat:
        writer.writeByte(2);
        break;
      case HabitType.sleep:
        writer.writeByte(3);
        break;
      case HabitType.dream:
        writer.writeByte(4);
        break;
      case HabitType.water:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
