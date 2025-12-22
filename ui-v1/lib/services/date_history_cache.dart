import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Cache for date_history to persist across app sessions
/// This is a temporary solution until the date_history column is added to the database
class DateHistoryCache {
  static const String _prefix = 'date_history_';
  
  /// Save date history for a task
  static Future<void> saveDateHistory(String taskId, List<Map<String, dynamic>> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_prefix$taskId';
      final jsonString = json.encode(history);
      await prefs.setString(key, jsonString);
      print('DateHistoryCache: Saved history for task $taskId');
    } catch (e) {
      print('DateHistoryCache: Error saving history: $e');
    }
  }
  
  /// Load date history for a task
  static Future<List<Map<String, dynamic>>?> loadDateHistory(String taskId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_prefix$taskId';
      final jsonString = prefs.getString(key);
      if (jsonString != null) {
        final history = (json.decode(jsonString) as List)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        print('DateHistoryCache: Loaded history for task $taskId');
        return history;
      }
    } catch (e) {
      print('DateHistoryCache: Error loading history: $e');
    }
    return null;
  }
  
  /// Delete date history for a task
  static Future<void> deleteDateHistory(String taskId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_prefix$taskId';
      await prefs.remove(key);
      print('DateHistoryCache: Deleted history for task $taskId');
    } catch (e) {
      print('DateHistoryCache: Error deleting history: $e');
    }
  }
  
  /// Load all date histories (for debugging)
  static Future<Map<String, List<Map<String, dynamic>>>> loadAllDateHistories() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix));
    final Map<String, List<Map<String, dynamic>>> result = {};
    
    for (final key in keys) {
      final taskId = key.replaceFirst(_prefix, '');
      final history = await loadDateHistory(taskId);
      if (history != null) {
        result[taskId] = history;
      }
    }
    
    return result;
  }
}






















