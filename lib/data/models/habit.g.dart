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
      iconCodePoint: fields[5] as int?,
      scheduledHour: fields[6] as int?,
      scheduledMinute: fields[7] as int?,
      clarifier: fields[8] as String?,
      reminderType:
          fields[9] == null ? ReminderType.exact : fields[9] as ReminderType,
      intervalMinutes: fields[10] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.daysToUnlock)
      ..writeByte(4)
      ..write(obj.isBackground)
      ..writeByte(5)
      ..write(obj.iconCodePoint)
      ..writeByte(6)
      ..write(obj.scheduledHour)
      ..writeByte(7)
      ..write(obj.scheduledMinute)
      ..writeByte(8)
      ..write(obj.clarifier)
      ..writeByte(9)
      ..write(obj.reminderType)
      ..writeByte(10)
      ..write(obj.intervalMinutes);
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

class ReminderTypeAdapter extends TypeAdapter<ReminderType> {
  @override
  final int typeId = 4;

  @override
  ReminderType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderType.exact;
      case 1:
        return ReminderType.interval;
      default:
        return ReminderType.exact;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderType obj) {
    switch (obj) {
      case ReminderType.exact:
        writer.writeByte(0);
        break;
      case ReminderType.interval:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class HabitTypeAdapter extends TypeAdapter<HabitType> {
  @override
  final int typeId = 0;

  @override
  HabitType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 1:
        return HabitType.sleep;
      case 4:
        return HabitType.water;
      case 6:
        return HabitType.dreamWork;
      case 8:
        return HabitType.dailyPriority;
      case 10:
        return HabitType.readLearn;
      case 11:
        return HabitType.deepWork;
      case 15:
        return HabitType.giveBack;
      case 16:
        return HabitType.adaptAdjust;
      case 18:
        return HabitType.boldAction;
      case 19:
        return HabitType.emotionalCheck;
      case 20:
        return HabitType.reflection;
      case 14:
        return HabitType.moneyCheck;
      default:
        return HabitType.sleep;
    }
  }

  @override
  void write(BinaryWriter writer, HabitType obj) {
    switch (obj) {
      case HabitType.sleep:
        writer.writeByte(1);
        break;
      case HabitType.water:
        writer.writeByte(4);
        break;
      case HabitType.dreamWork:
        writer.writeByte(6);
        break;
      case HabitType.dailyPriority:
        writer.writeByte(8);
        break;
      case HabitType.readLearn:
        writer.writeByte(10);
        break;
      case HabitType.deepWork:
        writer.writeByte(11);
        break;
      case HabitType.giveBack:
        writer.writeByte(15);
        break;
      case HabitType.adaptAdjust:
        writer.writeByte(16);
        break;
      case HabitType.boldAction:
        writer.writeByte(18);
        break;
      case HabitType.emotionalCheck:
        writer.writeByte(19);
        break;
      case HabitType.reflection:
        writer.writeByte(20);
        break;
      case HabitType.moneyCheck:
        writer.writeByte(14);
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
