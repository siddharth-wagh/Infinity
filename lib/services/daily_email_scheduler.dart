import 'dart:async';
import 'dart:io';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'daily_summary_service.dart';

class DailyEmailScheduler {
  static const String _alarmIdKey = 'daily_email_alarm_id';
  static const int _alarmId = 12345; // Unique ID for our alarm
  static const int _scheduledHour = 16; // 4 PM IST
  static const int _scheduledMinute = 30; // 4:30 PM IST

  /// Initialize the daily email scheduler
  static Future<void> initialize() async {
    try {
      // Initialize Android Alarm Manager
      await AndroidAlarmManager.initialize();
      
      // Check if alarm is already set
      final prefs = await SharedPreferences.getInstance();
      final isAlarmSet = prefs.getBool(_alarmIdKey) ?? false;
      
      if (!isAlarmSet) {
        await scheduleDailyEmail();
      }
      
      print('DailyEmailScheduler: Initialized successfully');
    } catch (e) {
      print('Error initializing daily email scheduler: $e');
    }
  }

  /// Schedule daily email at 4:30 PM IST
  static Future<void> scheduleDailyEmail() async {
    try {
      // Cancel existing alarm if any
      await AndroidAlarmManager.cancel(_alarmId);
      
      // Calculate next 4:30 PM IST
      final now = DateTime.now();
      var scheduledTime = DateTime(now.year, now.month, now.day, _scheduledHour, _scheduledMinute);
      
      // If it's already past 4:30 PM today, schedule for tomorrow
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }
      
      // Schedule the alarm
      await AndroidAlarmManager.periodic(
        const Duration(days: 1), // Repeat daily
        _alarmId,
        _sendDailyEmailCallback,
        startAt: scheduledTime,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
      );
      
      // Save alarm state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_alarmIdKey, true);
      
      print('DailyEmailScheduler: Daily email scheduled for ${scheduledTime.toString()}');
    } catch (e) {
      print('Error scheduling daily email: $e');
    }
  }

  /// Cancel daily email schedule
  static Future<void> cancelDailyEmail() async {
    try {
      await AndroidAlarmManager.cancel(_alarmId);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_alarmIdKey, false);
      
      print('DailyEmailScheduler: Daily email schedule cancelled');
    } catch (e) {
      print('Error cancelling daily email: $e');
    }
  }

  /// Check if daily email is scheduled
  static Future<bool> isDailyEmailScheduled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_alarmIdKey) ?? false;
    } catch (e) {
      print('Error checking daily email schedule: $e');
      return false;
    }
  }

  /// Get next scheduled time
  static Future<DateTime?> getNextScheduledTime() async {
    try {
      final now = DateTime.now();
      var scheduledTime = DateTime(now.year, now.month, now.day, _scheduledHour, _scheduledMinute);
      
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }
      
      return scheduledTime;
    } catch (e) {
      print('Error getting next scheduled time: $e');
      return null;
    }
  }

  /// Callback function for the alarm
  @pragma('vm:entry-point')
  static Future<void> _sendDailyEmailCallback() async {
    try {
      print('DailyEmailScheduler: Alarm triggered - sending daily emails to all MFDs');
      
      // Send daily summary emails to all MFDs
      final summaryService = DailySummaryService();
      final result = await summaryService.sendDailySummaryToAllMfds();
      
      if (result['success']) {
        print('DailyEmailScheduler: Bulk daily emails sent successfully');
        print('📧 Sent: ${result['sent']}, Failed: ${result['failed']}, Total: ${result['total']}');
        if (result['failedMfds'].isNotEmpty) {
          print('❌ Failed MFDs: ${result['failedMfds']}');
        }
      } else {
        print('DailyEmailScheduler: Failed to send bulk daily emails');
        print('❌ Error: ${result['message']}');
      }
    } catch (e) {
      print('DailyEmailScheduler: Error in email callback: $e');
    }
  }

  /// Send email immediately (for testing or manual trigger)
  static Future<Map<String, dynamic>> sendEmailNow() async {
    try {
      print('DailyEmailScheduler: Manual trigger - sending daily emails to all MFDs');
      
      final summaryService = DailySummaryService();
      final result = await summaryService.sendDailySummaryToAllMfds();
      
      if (result['success']) {
        print('DailyEmailScheduler: Manual bulk emails sent successfully');
        print('📧 Sent: ${result['sent']}, Failed: ${result['failed']}, Total: ${result['total']}');
      } else {
        print('DailyEmailScheduler: Failed to send manual bulk emails');
        print('❌ Error: ${result['message']}');
      }
      
      return result;
    } catch (e) {
      print('DailyEmailScheduler: Error sending email now: $e');
      return {
        'success': false,
        'message': 'Error in manual email sending: $e',
        'sent': 0,
        'failed': 0,
        'total': 0,
      };
    }
  }

  /// Update schedule time
  static Future<void> updateScheduleTime(int hour, int minute) async {
    try {
      // Cancel existing alarm
      await cancelDailyEmail();
      
      // Update scheduled time
      final now = DateTime.now();
      var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
      
      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }
      
      // Schedule new alarm
      await AndroidAlarmManager.periodic(
        const Duration(days: 1),
        _alarmId,
        _sendDailyEmailCallback,
        startAt: scheduledTime,
        exact: true,
        wakeup: true,
        rescheduleOnReboot: true,
      );
      
      // Save alarm state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_alarmIdKey, true);
      
      print('DailyEmailScheduler: Schedule updated to ${hour}:${minute.toString().padLeft(2, '0')}');
    } catch (e) {
      print('Error updating schedule time: $e');
    }
  }
}
