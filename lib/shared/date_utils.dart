import 'package:intl/intl.dart';

/// Date utility functions for consistent date handling across the app
class DateUtils {
  /// Check if two DateTime objects represent the same local day
  /// This uses local calendar day comparison (no timezone math)
  static bool isSameLocalDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  /// Check if a DateTime is today (local time)
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return isSameLocalDay(date, now);
  }
  
  /// Check if a DateTime is yesterday (local time)
  static bool isYesterday(DateTime date) {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameLocalDay(date, yesterday);
  }
  
  /// Check if a DateTime is tomorrow (local time)
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return isSameLocalDay(date, tomorrow);
  }
  
  /// Format a DateTime for display
  static String formatDate(DateTime date) {
    if (isToday(date)) return 'Today';
    if (isYesterday(date)) return 'Yesterday';
    if (isTomorrow(date)) return 'Tomorrow';
    
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    // Handle future dates
    if (difference > 0) {
      if (difference < 7) return 'In $difference day${difference == 1 ? '' : 's'}';
      if (difference < 30) return 'In ${(difference / 7).floor()} week${(difference / 7).floor() == 1 ? '' : 's'}';
      if (difference < 365) return 'In ${(difference / 30).floor()} month${(difference / 30).floor() == 1 ? '' : 's'}';
      return DateFormat('MMM dd, yyyy').format(date);
    }
    
    // Handle past dates
    final pastDifference = now.difference(date).inDays;
    if (pastDifference < 7) return '$pastDifference day${pastDifference == 1 ? '' : 's'} ago';
    if (pastDifference < 30) return '${(pastDifference / 7).floor()} week${(pastDifference / 7).floor() == 1 ? '' : 's'} ago';
    if (pastDifference < 365) return '${(pastDifference / 30).floor()} month${(pastDifference / 30).floor() == 1 ? '' : 's'} ago';
    
    return DateFormat('MMM dd, yyyy').format(date);
  }
  
  /// Format a DateTime for display with time
  static String formatDateTime(DateTime date) {
    if (isToday(date)) {
      return 'Today ${DateFormat('HH:mm').format(date)}';
    }
    if (isYesterday(date)) {
      return 'Yesterday ${DateFormat('HH:mm').format(date)}';
    }
    if (isTomorrow(date)) {
      return 'Tomorrow ${DateFormat('HH:mm').format(date)}';
    }
    
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    // Handle future dates
    if (difference > 0) {
      if (difference < 7) return 'In $difference day${difference == 1 ? '' : 's'} ${DateFormat('HH:mm').format(date)}';
      if (difference < 30) return 'In ${(difference / 7).floor()} week${(difference / 7).floor() == 1 ? '' : 's'} ${DateFormat('HH:mm').format(date)}';
      if (difference < 365) return 'In ${(difference / 30).floor()} month${(difference / 30).floor() == 1 ? '' : 's'} ${DateFormat('HH:mm').format(date)}';
      return DateFormat('MMM dd, yyyy HH:mm').format(date);
    }
    
    // Handle past dates
    final pastDifference = now.difference(date).inDays;
    if (pastDifference < 7) return '$pastDifference day${pastDifference == 1 ? '' : 's'} ago ${DateFormat('HH:mm').format(date)}';
    if (pastDifference < 30) return '${(pastDifference / 7).floor()} week${(pastDifference / 7).floor() == 1 ? '' : 's'} ago ${DateFormat('HH:mm').format(date)}';
    if (pastDifference < 365) return '${(pastDifference / 30).floor()} month${(pastDifference / 30).floor() == 1 ? '' : 's'} ago ${DateFormat('HH:mm').format(date)}';
    
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }
  
  /// Get the start of the day (00:00:00) for a given date
  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
  
  /// Get the end of the day (23:59:59) for a given date
  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59);
  }
  
  /// Get today's date range (start and end of today)
  static Map<String, DateTime> getTodayRange() {
    final now = DateTime.now();
    return {
      'start': startOfDay(now),
      'end': endOfDay(now),
    };
  }
}















