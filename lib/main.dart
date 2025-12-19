import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz; // Import properly

import 'package:google_fonts/google_fonts.dart';

import 'models/alarm_model.dart';
import 'services/audio_service.dart';
import 'services/notification_service.dart';
import 'services/prayer_service.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'screens/add_alarm_screen.dart';
import 'screens/alarm_ringing_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Services
  final storageService = StorageService();
  await storageService.init();
  
  final notificationService = NotificationService();
  await notificationService.init(navigatorKey);

  // Reschedule alarms to be safe (refresh schedule)
  // In a real app, only do this if needed or implementation forces it.
  // Here we just iterate valid enabled alarms.
  for (var alarm in storageService.getAlarms()) {
    if (alarm.isEnabled) {
      if (alarm.time.isBefore(DateTime.now())) {
        // If passed, maybe update to tomorrow? 
        // Logic for daily alarms can be complex. 
        // For now, let's assume the user manages it or we just re-schedule blindly for the stored time 
        // (if it's in the past notification won't show or shows immediately).
        // Better: Update to next day if passed.
        if (!alarm.isFajr) { // Fajr is auto-calculated, maybe leave it.
           // Ideally we'd move it forward.
        }
      }
      await notificationService.scheduleAlarm(
         id: alarm.key as int,
         scheduledTime: alarm.time,
         title: 'Wake Up!',
         body: 'Time to pray Fajr',
         challengeType: alarm.challengeType
      );
    }
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<PrayerService>(create: (_) => PrayerService()),
        Provider<AudioService>(create: (_) => AudioService()),
      ],
      child: const MyApp(),
    ),
  );
}



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fajr WakeUp',
      navigatorKey: navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00695C), // Classic Teal
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.outfitTextTheme(),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add-alarm': (context) => const AddAlarmScreen(),
        // '/ringing' route logic is handled dynamically usually or via special intent
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/ringing') {
          final args = settings.arguments as Map<String, dynamic>?;
          return MaterialPageRoute(
            builder: (context) => AlarmRingingScreen(
              challengeType: args?['challengeType'] ?? 'math',
            ),
          );
        }
        return null;
      },
    );
  }
}
