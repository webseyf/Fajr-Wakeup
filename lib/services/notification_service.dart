import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:flutter/material.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // Initialize the plugin
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        if (response.payload != null) {
          navigatorKey.currentState?.pushNamed(
            '/ringing', 
            arguments: {'challengeType': response.payload},
          );
        }
      },
    );

    // CHECK FOR APP LAUNCH FROM NOTIFICATION (For Full Screen Intent mostly)
    final NotificationAppLaunchDetails? notificationAppLaunchDetails =
        await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
    
    if (notificationAppLaunchDetails?.didNotificationLaunchApp ?? false) {
      final payload = notificationAppLaunchDetails?.notificationResponse?.payload;
      if (payload != null) {
        // We need to wait for the app to mount, so we schedule this
        Future.delayed(const Duration(milliseconds: 100), () {
          navigatorKey.currentState?.pushNamed(
            '/ringing',
            arguments: {'challengeType': payload},
          );
        });
      }
    }
  }

  // NOTE: To make this robust, we need to handle "AppLaunchDetails" in main.dart 
  // because fullScreenIntent launches the app. 
  // Standard onDidReceiveNotificationResponse triggers only on tap.
  // We need to check launch details in main().


  Future<void> scheduleAlarm({
    required int id,
    required DateTime scheduledTime,
    required String title,
    required String body,
    required String challengeType,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'alarm_channel',
          'Alarm Channel',
          channelDescription: 'Channel for Alarm Notifications',
          importance: Importance.high,
          priority: Priority.high,
          fullScreenIntent: true,
          // sound: RawResourceAndroidNotificationSound('alarm_sound'), // Removed to prevent crash, AudioPlayer will handle sound
          playSound: true,
          additionalFlags: Int32List.fromList(<int>[4]), // FLAG_INSISTENT if needed, but handled by fullScreenIntent usually
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.alarmClock,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      payload: challengeType,
    );
  }

  Future<void> cancelAlarm(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }
}
