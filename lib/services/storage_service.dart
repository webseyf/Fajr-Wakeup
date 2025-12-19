import 'package:hive_flutter/hive_flutter.dart';
import '../models/alarm_model.dart';

class StorageService {
  static const String _boxName = 'alarmsBox';
  late Box<AlarmModel> _box;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(AlarmModelAdapter());
    _box = await Hive.openBox<AlarmModel>(_boxName);
  }

  List<AlarmModel> getAlarms() {
    return _box.values.toList();
  }

  Future<void> saveAlarm(AlarmModel alarm) async {
    if (alarm.isInBox) {
      await alarm.save();
    } else {
      await _box.add(alarm);
    }
  }

  Future<void> deleteAlarm(AlarmModel alarm) async {
    await alarm.delete();
  }
}
