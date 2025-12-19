// GENERATED CODE - BUT MANUALLY WROTE DUE TO BUILD RUNNER ISSUES
part of 'alarm_model.dart';

class AlarmModelAdapter extends TypeAdapter<AlarmModel> {
  @override
  final int typeId = 0;

  @override
  AlarmModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AlarmModel(
      time: fields[0] as DateTime,
      isEnabled: fields[1] as bool,
      challengeType: fields[2] as String,
      isFajr: fields[3] as bool,
      shakeCount: fields[4] as int?,
      mathDifficulty: fields[5] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, AlarmModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.time)
      ..writeByte(1)
      ..write(obj.isEnabled)
      ..writeByte(2)
      ..write(obj.challengeType)
      ..writeByte(3)
      ..write(obj.isFajr)
      ..writeByte(4)
      ..write(obj.shakeCount)
      ..writeByte(5)
      ..write(obj.mathDifficulty);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AlarmModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
