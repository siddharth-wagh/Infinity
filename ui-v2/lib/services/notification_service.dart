import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  Timer? _dailyTimer;

  // Method to stop all reminders
  void stopAllReminders() {
    _dailyTimer?.cancel();
    _dailyTimer = null;
    print('DEBUG: NotificationService - All reminders stopped');
  }

  Future<void> initialize() async {
    // Initialize timezone data
    tz.initializeTimeZones();
    
    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    await _notifications.initialize(initSettings);
    
    // Schedule daily 9 PM IST reminder
    _scheduleDailyReminder();
  }

  void _scheduleDailyReminder() {
    // Cancel existing timer
    _dailyTimer?.cancel();
    
    // Calculate next 9 PM IST
    final now = DateTime.now();
    final istNow = now.toUtc().add(const Duration(hours: 5, minutes: 30)); // Convert to IST
    var next9PM = DateTime(istNow.year, istNow.month, istNow.day, 21, 0); // 9 PM IST
    
    // If it's already past 9 PM today, schedule for tomorrow
    if (istNow.hour >= 21) {
      next9PM = next9PM.add(const Duration(days: 1));
    }
    
    // Convert back to UTC for scheduling
    final next9PMUTC = next9PM.subtract(const Duration(hours: 5, minutes: 30));
    
    final duration = next9PMUTC.difference(now);
    
    _dailyTimer = Timer(duration, () {
      _showRescheduleReminder();
      _scheduleDailyReminder(); // Schedule next day
    });
    
    print('DEBUG: Scheduled next 9 PM IST reminder in ${duration.inHours}h ${duration.inMinutes % 60}m');
  }

  Future<void> _showRescheduleReminder() async {
    // This will be called at 9 PM IST daily
    print('DEBUG: 9 PM IST reminder triggered - checking for incomplete items');
    
    // We'll need to check for incomplete EBU, NCA, and Touchpoints
    // This will be handled by the main app when it receives this trigger
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'daily_reminders',
      'Daily Reminders',
      channelDescription: 'Daily reminder notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    const iosDetails = DarwinNotificationDetails();
    
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  void dispose() {
    _dailyTimer?.cancel();
  }
}

