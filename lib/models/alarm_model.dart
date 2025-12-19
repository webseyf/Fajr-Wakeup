import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

@HiveType(typeId: 0)
class AlarmModel extends HiveObject {
  @HiveField(0)
  DateTime time;

  @HiveField(1)
  bool isEnabled;

  @HiveField(2)
  String challengeType; // 'math', 'quiz', 'shake'

  @HiveField(3)
  bool isFajr;

  @HiveField(4)
  int? shakeCount;

  @HiveField(5)
  int? mathDifficulty;

  AlarmModel({
    required this.time,
    this.isEnabled = true,
    this.challengeType = 'math',
    this.isFajr = false,
    this.shakeCount,
    this.mathDifficulty,
  });
}
