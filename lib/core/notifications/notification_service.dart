import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    try {
      // Initialize timezone database
      tz.initializeTimeZones();

      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse details) {
          // Handle notification click if needed
        },
      );

      // Request permissions for Android 13+
      if (Platform.isAndroid) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (e) {
      // Log or ignore notification service startup errors on unsupported desktop envs
      print('Notification Service Initialization Error: $e');
    }
  }

  Future<void> scheduleAppointmentNotification({
    required String id,
    required String clientName,
    required DateTime appointmentTime,
  }) async {
    try {
      final scheduledDate = tz.TZDateTime.from(
        appointmentTime.subtract(const Duration(hours: 2)), // Notify 2 hours before
        tz.local,
      );

      // If scheduled date is in the past, notify in 10 seconds for demo or skip
      if (scheduledDate.isBefore(DateTime.now())) {
        return;
      }

      final int notificationId = id.hashCode;

      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'appointment_reminders',
        'Appointment Reminders',
        channelDescription: 'Notifications for upcoming manicure appointments',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(),
      );

      await _localNotifications.zonedSchedule(
        notificationId,
        'Напоминание о записи',
        'Скоро придет клиент: $clientName в ${appointmentTime.hour.toString().padLeft(2, '0')}:${appointmentTime.minute.toString().padLeft(2, '0')}',
        scheduledDate,
        platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      print('Failed to schedule notification: $e');
    }
  }

  Future<void> cancelNotification(String appointmentId) async {
    try {
      final int notificationId = appointmentId.hashCode;
      await _localNotifications.cancel(notificationId);
    } catch (e) {
      print('Failed to cancel notification: $e');
    }
  }
}
