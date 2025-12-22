import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/models.dart';
import 'birthday_messaging_service.dart';

class BirthdayAutomationService {
  static Timer? _dailyTimer;
  static final List<Client> _clients = [];
  static final List<BirthdayNotification> _notifications = [];
  
  // Callback for when birthdays are detected
  static Function(List<Client>)? onBirthdaysDetected;
  static Function(List<Client>)? onUpcomingBirthdaysDetected;

  // Start the daily birthday checker
  static void startDailyChecker({
    required List<Client> clients,
    Function(List<Client>)? onBirthdaysDetected,
    Function(List<Client>)? onUpcomingBirthdaysDetected,
  }) {
    _clients.clear();
    _clients.addAll(clients);
    
    BirthdayAutomationService.onBirthdaysDetected = onBirthdaysDetected;
    BirthdayAutomationService.onUpcomingBirthdaysDetected = onUpcomingBirthdaysDetected;
    
    // Stop existing timer if any
    _dailyTimer?.cancel();
    
    // Schedule daily check at 9:00 AM IST
    _scheduleNextCheck();
    
    // Also check immediately
    _checkBirthdays();
  }

  // Stop the daily checker
  static void stopDailyChecker() {
    _dailyTimer?.cancel();
    _dailyTimer = null;
  }

  // Update client list
  static void updateClients(List<Client> clients) {
    _clients.clear();
    _clients.addAll(clients);
  }

  // Schedule next daily check
  static void _scheduleNextCheck() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final checkTime = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 9, 0); // 9:00 AM
    
    final delay = checkTime.difference(now);
    
    _dailyTimer = Timer(delay, () {
      _checkBirthdays();
      _scheduleNextCheck(); // Schedule next day
    });
    
    debugPrint('Next birthday check scheduled for: ${DateFormat('yyyy-MM-dd HH:mm').format(checkTime)}');
  }

  // Check for birthdays
  static void _checkBirthdays() {
    debugPrint('Checking for birthdays...');
    
    // Check today's birthdays
    final todayBirthdays = BirthdayMessagingService.getTodayBirthdays(_clients);
    if (todayBirthdays.isNotEmpty) {
      debugPrint('Found ${todayBirthdays.length} birthdays today!');
      onBirthdaysDetected?.call(todayBirthdays);
      
      // Create notifications for today's birthdays
      for (final client in todayBirthdays) {
        _createBirthdayNotification(client, isToday: true);
      }
    }
    
    // Check upcoming birthdays (next 7 days)
    final upcomingBirthdays = BirthdayMessagingService.getUpcomingBirthdays(_clients, 7);
    if (upcomingBirthdays.isNotEmpty) {
      debugPrint('Found ${upcomingBirthdays.length} upcoming birthdays in next 7 days');
      onUpcomingBirthdaysDetected?.call(upcomingBirthdays);
      
      // Create notifications for upcoming birthdays
      for (final client in upcomingBirthdays) {
        if (!todayBirthdays.contains(client)) {
          _createBirthdayNotification(client, isToday: false);
        }
      }
    }
    
    // Clean up old notifications
    _cleanupOldNotifications();
  }

  // Create birthday notification
  static void _createBirthdayNotification(Client client, {required bool isToday}) {
    final existingIndex = _notifications.indexWhere((n) => n.clientId == client.id);
    
    if (existingIndex != -1) {
      // Update existing notification
      _notifications[existingIndex] = _notifications[existingIndex].copyWith(
        lastUpdated: DateTime.now(),
        isToday: isToday,
      );
    } else {
      // Create new notification
      final notification = BirthdayNotification(
        id: 'birthday_${client.id}_${DateTime.now().millisecondsSinceEpoch}',
        clientId: client.id,
        clientName: client.name,
        birthdayDate: client.dateOfBirth!,
        isToday: isToday,
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
        isRead: false,
        isSent: false,
        channels: [],
        message: BirthdayMessagingService.getPersonalizedBirthdayMessage(client),
      );
      
      _notifications.add(notification);
    }
  }

  // Clean up old notifications (older than 30 days)
  static void _cleanupOldNotifications() {
    final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
    _notifications.removeWhere((n) => n.lastUpdated.isBefore(cutoffDate));
  }

  // Get all birthday notifications
  static List<BirthdayNotification> getNotifications() {
    return List.unmodifiable(_notifications);
  }

  // Get unread notifications
  static List<BirthdayNotification> getUnreadNotifications() {
    return _notifications.where((n) => !n.isRead).toList();
  }

  // Mark notification as read
  static void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  // Mark notification as sent
  static void markAsSent(String notificationId, List<MessageChannel> channels) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(
        isSent: true,
        channels: channels,
        sentAt: DateTime.now(),
      );
    }
  }

  // Get today's birthdays
  static List<Client> getTodayBirthdays() {
    return BirthdayMessagingService.getTodayBirthdays(_clients);
  }

  // Get upcoming birthdays
  static List<Client> getUpcomingBirthdays(int days) {
    return BirthdayMessagingService.getUpcomingBirthdays(_clients, days);
  }

  // Get birthday statistics
  static BirthdayStats getBirthdayStats() {
    final today = getTodayBirthdays();
    final thisWeek = getUpcomingBirthdays(7);
    final thisMonth = getUpcomingBirthdays(30);
    
    return BirthdayStats(
      today: today.length,
      thisWeek: thisWeek.length,
      thisMonth: thisMonth.length,
      totalClients: _clients.length,
    );
  }

  // Manual birthday check (for testing or immediate use)
  static void checkBirthdaysNow() {
    _checkBirthdays();
  }

  // Check if client has birthday today
  static bool isBirthdayToday(Client client) {
    return BirthdayMessagingService.isBirthdayToday(client);
  }
}

// Birthday notification model
class BirthdayNotification {
  final String id;
  final String clientId;
  final String clientName;
  final DateTime birthdayDate;
  final bool isToday;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final bool isRead;
  final bool isSent;
  final List<MessageChannel> channels;
  final String message;
  final DateTime? sentAt;

  const BirthdayNotification({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.birthdayDate,
    required this.isToday,
    required this.createdAt,
    required this.lastUpdated,
    required this.isRead,
    required this.isSent,
    required this.channels,
    required this.message,
    this.sentAt,
  });

  BirthdayNotification copyWith({
    String? id,
    String? clientId,
    String? clientName,
    DateTime? birthdayDate,
    bool? isToday,
    DateTime? createdAt,
    DateTime? lastUpdated,
    bool? isRead,
    bool? isSent,
    List<MessageChannel>? channels,
    String? message,
    DateTime? sentAt,
  }) {
    return BirthdayNotification(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      birthdayDate: birthdayDate ?? this.birthdayDate,
      isToday: isToday ?? this.isToday,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isRead: isRead ?? this.isRead,
      isSent: isSent ?? this.isSent,
      channels: channels ?? this.channels,
      message: message ?? this.message,
      sentAt: sentAt ?? this.sentAt,
    );
  }

  // Get days until birthday
  int get daysUntilBirthday {
    final now = DateTime.now();
    final thisYearBirthday = DateTime(now.year, birthdayDate.month, birthdayDate.day);
    
    if (thisYearBirthday.isBefore(now)) {
      final nextYearBirthday = DateTime(now.year + 1, birthdayDate.month, birthdayDate.day);
      return nextYearBirthday.difference(now).inDays;
    } else {
      return thisYearBirthday.difference(now).inDays;
    }
  }

  // Get birthday status text
  String get statusText {
    if (isToday) return 'Today!';
    if (daysUntilBirthday == 1) return 'Tomorrow';
    if (daysUntilBirthday <= 7) return 'In $daysUntilBirthday days';
    return 'In $daysUntilBirthday days';
  }

  // Get birthday status color
  Color get statusColor {
    if (isToday) return Colors.pink;
    if (daysUntilBirthday <= 3) return Colors.orange;
    if (daysUntilBirthday <= 7) return Colors.blue;
    return Colors.grey;
  }
}

// Birthday statistics
class BirthdayStats {
  final int today;
  final int thisWeek;
  final int thisMonth;
  final int totalClients;

  const BirthdayStats({
    required this.today,
    required this.thisWeek,
    required this.thisMonth,
    required this.totalClients,
  });

  // Get birthday percentage
  double get todayPercentage => totalClients > 0 ? (today / totalClients) * 100 : 0;
  double get thisWeekPercentage => totalClients > 0 ? (thisWeek / totalClients) * 100 : 0;
  double get thisMonthPercentage => totalClients > 0 ? (thisMonth / totalClients) * 100 : 0;
}
