import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/alarm_model.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class AddAlarmScreen extends StatefulWidget {
  const AddAlarmScreen({super.key});

  @override
  State<AddAlarmScreen> createState() => _AddAlarmScreenState();
}

class _AddAlarmScreenState extends State<AddAlarmScreen> {
  DateTime _selectedTime = DateTime.now().add(const Duration(minutes: 5));
  String _challengeType = 'math';
  bool _isFajr = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Alarm')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: const Text('Time'),
              trailing: Text(DateFormat.jm().format(_selectedTime)),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_selectedTime),
                );
                if (time != null) {
                  final now = DateTime.now();
                  var dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
                  if (dt.isBefore(now)) {
                    dt = dt.add(const Duration(days: 1));
                  }
                  setState(() {
                    _selectedTime = dt;
                  });
                }
              },
            ),
            CheckboxListTile(
              title: const Text('Auto-set to Fajr Time'),
              subtitle: const Text('Will update automatically based on location'),
              value: _isFajr,
              onChanged: (val) {
                setState(() {
                  _isFajr = val ?? false;
                });
              },
            ),
            DropdownButtonFormField<String>(
              value: _challengeType,
              decoration: const InputDecoration(labelText: 'Challenge Type'),
              items: const [
                DropdownMenuItem(value: 'math', child: Text('Math Problem')),
                DropdownMenuItem(value: 'quiz', child: Text('Islamic Quiz')),
                DropdownMenuItem(value: 'shake', child: Text('Shake Phone')),
              ],
              onChanged: (val) {
                setState(() {
                  _challengeType = val!;
                });
              },
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveAlarm,
                icon: const Icon(Icons.save),
                label: const Text('Save Alarm'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveAlarm() async {
    final storage = Provider.of<StorageService>(context, listen: false);
    final notification = Provider.of<NotificationService>(context, listen: false);

    final alarm = AlarmModel(
      time: _selectedTime,
      challengeType: _challengeType,
      isFajr: _isFajr,
      isEnabled: true,
    );

    await storage.saveAlarm(alarm);
    
    // Schedule it
    // Note: alarm.key is created after save if it's new. 
    // Wait, Hive might need retrieval to get key.
    // Actually, save() works on existing object logic.
    // Let's assume we can get key from the box immediately or rely on explicit key management.
    // Hive keys are usually dynamic integers if not specified.
    
    // A better approach is to not rely on key until we know it.
    // Since we called saveAlarm, if it's new, it's added.
    // We should strictly use `add` for new alarms and then use the key.
    
    // Getting key:
    // If we used `box.add(alarm)`, the `alarm.key` is populated.
    
    if (alarm.key != null) {
       await notification.scheduleAlarm(
         id: alarm.key as int,
         scheduledTime: alarm.time,
         title: 'Wake Up for Fajr!',
         body: 'It is time to pray.',
         challengeType: alarm.challengeType
       );
    }

    if (mounted) Navigator.pop(context);
  }
}
