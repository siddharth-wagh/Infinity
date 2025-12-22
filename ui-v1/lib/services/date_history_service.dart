import 'package:intl/intl.dart';

/// Service for managing date history for tasks, NCA, EBU, and Touchpoints
class DateHistoryService {
  /// Initialize date history if it doesn't exist
  static List<Map<String, dynamic>> initializeHistory(DateTime? currentDate) {
    if (currentDate == null) return [];
    return [
      {
        'date': currentDate.toIso8601String(),
        'action': 'created',
        'timestamp': DateTime.now().toIso8601String(),
      },
    ];
  }

  /// Add a new date entry to history
  static List<Map<String, dynamic>> addDateChange(
    List<Map<String, dynamic>>? existingHistory,
    DateTime newDate,
    String action, // 'carry_forward' or 'reschedule'
    DateTime? currentDate,
  ) {
    final history = List<Map<String, dynamic>>.from(existingHistory ?? []);
    
    // If history is empty, initialize with current date as created
    if (history.isEmpty && currentDate != null) {
      history.add({
        'date': currentDate.toIso8601String(),
        'action': 'created',
        'timestamp': DateTime.now().toIso8601String(),
      });
    }
    
    // Add new entry
    history.add({
      'date': newDate.toIso8601String(),
      'action': action,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    return history;
  }

  /// Get previous dates from history (excluding current)
  static List<Map<String, dynamic>> getPreviousDates(
    List<Map<String, dynamic>>? history,
    DateTime? currentDate,
  ) {
    if (history == null || history.isEmpty) return [];
    if (currentDate == null) return history;
    
    // Filter out current date and return previous dates
    final currentDateStr = currentDate.toIso8601String().split('T')[0];
    return history.where((entry) {
      final entryDateStr = entry['date']?.toString().split('T')[0] ?? '';
      return entryDateStr != currentDateStr;
    }).toList();
  }

  /// Check if revert is possible (more than one entry in history)
  /// If history is null but currentDate exists, we can still revert if there's a previous date
  static bool canRevert(
    List<Map<String, dynamic>>? history,
    DateTime? currentDate,
  ) {
    // Debug logging
    print('DEBUG canRevert: history=$history, currentDate=$currentDate');
    
    // If history is null or empty, can't revert
    if (history == null || history.isEmpty) {
      print('DEBUG canRevert: No history, returning false');
      return false;
    }
    
    // If history has more than one entry, we can revert
    if (history.length > 1) {
      print('DEBUG canRevert: History has ${history.length} entries, returning true');
      return true;
    }
    
    // Only one entry means it's the original creation date, can't revert
    print('DEBUG canRevert: Only one entry in history, returning false');
    return false;
  }

  /// Get the last date before current (for single step revert)
  static DateTime? getLastDate(List<Map<String, dynamic>>? history) {
    if (history == null || history.length < 2) return null;
    // Return second to last entry (last is current)
    final lastEntry = history[history.length - 2];
    final dateStr = lastEntry['date']?.toString();
    if (dateStr == null) return null;
    return DateTime.tryParse(dateStr);
  }

  /// Revert to a specific date (remove entries after it)
  static List<Map<String, dynamic>> revertToDate(
    List<Map<String, dynamic>>? history,
    DateTime targetDate,
  ) {
    if (history == null || history.isEmpty) return [];
    
    final targetDateStr = targetDate.toIso8601String().split('T')[0];
    
    // Find the index of the target date
    int targetIndex = -1;
    for (int i = 0; i < history.length; i++) {
      final entryDateStr = history[i]['date']?.toString().split('T')[0] ?? '';
      if (entryDateStr == targetDateStr) {
        targetIndex = i;
        break;
      }
    }
    
    if (targetIndex == -1) return history;
    
    // Return history up to and including target date
    return history.sublist(0, targetIndex + 1);
  }

  /// Format date for display
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  /// Format date with time for display
  static String formatDateWithTime(DateTime date) {
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }
}

