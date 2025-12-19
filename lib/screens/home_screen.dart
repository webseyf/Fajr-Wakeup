import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/alarm_model.dart';
import '../services/storage_service.dart';
import '../services/prayer_service.dart';
import '../services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _nextFajr;
  
  @override
  void initState() {
    super.initState();
    _loadFajrTime();
  }

  Future<void> _loadFajrTime() async {
    try {
      final prayerService = Provider.of<PrayerService>(context, listen: false);
      // Hardcoded coordinates for demo / fallback if permission denied
      // Ideally ask for permission and get real location
      // Using Mecca coordinates as default placeholder or user location
      // 21.4225° N, 39.8262° E
      
      // Attempt to get position
      try {
        final position = await prayerService.determinePosition();
        final fajr = await prayerService.getNextFajr(position.latitude, position.longitude);
        setState(() {
          _nextFajr = fajr;
        });
      } catch (e) {
        // Fallback or show error
        print('Location error: $e');
      }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fajr WakeUp')),
      body: Column(
        children: [
          if (_nextFajr != null)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.shade700, Colors.teal.shade500],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   const Text(
                     'Next Fajr Estimate', 
                     style: TextStyle(fontSize: 16, color: Colors.white70),
                   ),
                   const SizedBox(height: 8),
                   Text(
                     DateFormat.jm().format(_nextFajr!),
                     style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white),
                   ),
                   const SizedBox(height: 8),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       const Icon(Icons.location_on, size: 12, color: Colors.white60),
                       const SizedBox(width: 4),
                       const Text('Based on device location', style: TextStyle(fontSize: 12, color: Colors.white60)),
                     ],
                   ),
                ],
              ),
            ),
          Expanded(
            child: Consumer<StorageService>(
              builder: (context, storage, child) {
                final alarms = storage.getAlarms();
                if (alarms.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.alarm_off, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text('No alarms set', style: TextStyle(color: Colors.grey.shade500)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: alarms.length,
                  itemBuilder: (context, index) {
                    final alarm = alarms[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        title: Text(
                          DateFormat.jm().format(alarm.time),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Row(
                          children: [
                            if (alarm.isFajr) 
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                margin: const EdgeInsets.only(right: 8, top: 4),
                                decoration: BoxDecoration(
                                  color: Colors.teal.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('Fajr', style: TextStyle(fontSize: 12, color: Colors.teal.shade900)),
                              ),
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                '${alarm.challengeType.toUpperCase()} Challenge',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                        trailing: Transform.scale(
                          scale: 0.9,
                          child: Switch(
                            activeColor: Colors.teal,
                            value: alarm.isEnabled,
                            onChanged: (val) async {
                              alarm.isEnabled = val;
                              await alarm.save();
                              if (val) {
                                 Provider.of<NotificationService>(context, listen: false)
                                   .scheduleAlarm(
                                     id: alarm.key as int, 
                                     scheduledTime: alarm.time, 
                                     title: 'Wake Up!', 
                                     body: 'Time to pray Fajr',
                                     challengeType: alarm.challengeType,
                                   );
                              } else {
                                 Provider.of<NotificationService>(context, listen: false)
                                   .cancelAlarm(alarm.key as int);
                              }
                              setState(() {});
                            },
                          ),
                        ),
                        onLongPress: () async {
                           await storage.deleteAlarm(alarm);
                           setState(() {});
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Alarm deleted')),
                           );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add-alarm');
          setState(() {}); // Refresh list
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
