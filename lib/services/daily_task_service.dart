import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models.dart';
import 'supabase_data_service.dart';
import '../config.dart';

class DailyTaskService {
  static final DailyTaskService _instance = DailyTaskService._internal();
  factory DailyTaskService() => _instance;
  DailyTaskService._internal();

  Timer? _midnightTimer;

  Future<void> initialize() async {
    // Midnight check is now handled by MidnightCarryForwardService
    // _scheduleMidnightCheck();
    print('DailyTaskService: Initialized (midnight carry-forward handled by MidnightCarryForwardService)');
  }

  void _scheduleMidnightCheck() {
    // Cancel existing timer
    _midnightTimer?.cancel();
    
    // Calculate next midnight
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0);
    final duration = nextMidnight.difference(now);
    
    _midnightTimer = Timer(duration, () {
      _processDailyTaskCarryover();
      _scheduleMidnightCheck(); // Schedule next midnight
    });
    
    print('DEBUG: Scheduled next midnight check in ${duration.inHours}h ${duration.inMinutes % 60}m');
  }

  Future<void> _processDailyTaskCarryover() async {
    print('🔄 Processing daily task carryover at midnight (12:00 AM)');
    
    try {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      
      // Use database if available, otherwise fallback to SharedPreferences
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        
        // Get yesterday's incomplete tasks from database
        final yesterdayTasks = await supabaseService.getDailyTasks(yesterday);
        final incompleteTasks = yesterdayTasks.where((task) => !task.isCompleted).toList();
        
        if (incompleteTasks.isNotEmpty) {
          print('📋 Found ${incompleteTasks.length} incomplete tasks from yesterday to carry forward');
          
          // Get today's existing tasks
          final todayTasks = await supabaseService.getDailyTasks(today);
          
          // Create new tasks for today with new IDs
          final carriedForwardTasks = incompleteTasks.map((task) {
            return DailyTask(
              id: 'task_${DateTime.now().millisecondsSinceEpoch}_${task.id.hashCode}', // New unique ID
              title: task.title,
              time: task.time,
              isCompleted: false, // Reset completion status
              notes: task.notes,
              priority: task.priority,
              carriedForward: true, // Mark as carried forward
              dueDate: today, // Set due date to today
            );
          }).toList();
          
          // Add carried forward tasks to today's tasks
          final allTodayTasks = [...todayTasks, ...carriedForwardTasks];
          
          // Save all tasks for today
          await supabaseService.saveDailyTasks(allTodayTasks, today);
          
          // DELETE incomplete tasks from yesterday (MOVE operation, not copy)
          final completedTasks = yesterdayTasks.where((task) => task.isCompleted).toList();
          await supabaseService.saveDailyTasks(completedTasks, yesterday);
          
          print('✅ Successfully MOVED ${carriedForwardTasks.length} incomplete tasks from ${yesterday.toIso8601String().split('T')[0]} to ${today.toIso8601String().split('T')[0]} (removed from yesterday)');
        } else {
          print('ℹ️ No incomplete tasks to carry forward from yesterday');
        }
      } else {
        // Fallback to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        
        // Get yesterday's incomplete tasks
        final yesterdayKey = 'daily_tasks_${yesterday.toIso8601String().split('T')[0]}';
        final yesterdayTasksJson = prefs.getString(yesterdayKey);
        
        if (yesterdayTasksJson != null) {
          // Parse yesterday's tasks and carry forward incomplete ones
          final yesterdayTasks = _parseTasksFromJson(yesterdayTasksJson);
          final incompleteTasks = yesterdayTasks.where((task) => !task.isCompleted).toList();
          
          if (incompleteTasks.isNotEmpty) {
            // Update due dates for carried forward tasks
            final carriedForwardTasks = incompleteTasks.map((task) {
              return DailyTask(
                id: 'task_${DateTime.now().millisecondsSinceEpoch}_${task.id.hashCode}', // New unique ID
                title: task.title,
                time: task.time,
                isCompleted: false, // Reset completion status
                notes: task.notes,
                priority: task.priority,
                carriedForward: true, // Mark as carried forward
              );
            }).toList();
            
            // Save carried forward tasks for today
            final todayKey = 'daily_tasks_${today.toIso8601String().split('T')[0]}';
            final todayTasksJson = prefs.getString(todayKey);
            List<DailyTask> todayTasks = [];
            
            if (todayTasksJson != null) {
              todayTasks = _parseTasksFromJson(todayTasksJson);
            }
            
            // Add carried forward tasks to today's tasks
            todayTasks.addAll(carriedForwardTasks);
            
            // Save updated today's tasks
            await prefs.setString(todayKey, _tasksToJson(todayTasks));
            
            // DELETE incomplete tasks from yesterday (MOVE operation)
            final completedTasks = yesterdayTasks.where((task) => task.isCompleted).toList();
            await prefs.setString(yesterdayKey, _tasksToJson(completedTasks));
            
            print('✅ MOVED ${carriedForwardTasks.length} incomplete tasks to today (SharedPreferences) - removed from yesterday');
          }
        }
      }
    } catch (e) {
      print('❌ ERROR: Failed to process daily task carryover: $e');
    }
  }

  Future<void> saveDailyTasks(List<DailyTask> tasks, DateTime date) async {
    try {
      // Use database if available, otherwise fallback to SharedPreferences
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.saveDailyTasks(tasks, date);
        print('DailyTaskService: Saved ${tasks.length} tasks to database for ${date.toIso8601String().split('T')[0]}');
      } else {
        // Fallback to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final key = 'daily_tasks_${date.toIso8601String().split('T')[0]}';
        await prefs.setString(key, _tasksToJson(tasks));
        print('DailyTaskService: Saved ${tasks.length} tasks to SharedPreferences for ${date.toIso8601String().split('T')[0]}');
      }
    } catch (e) {
      print('ERROR: Failed to save daily tasks: $e');
    }
  }

  Future<List<DailyTask>> getDailyTasks(DateTime date) async {
    try {
      // Use database if available, otherwise fallback to SharedPreferences
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        final tasks = await supabaseService.getDailyTasks(date);
        print('DailyTaskService: Loaded ${tasks.length} tasks from database for ${date.toIso8601String().split('T')[0]}');
        return tasks;
      } else {
        // Fallback to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        final key = 'daily_tasks_${date.toIso8601String().split('T')[0]}';
        final tasksJson = prefs.getString(key);
        
        if (tasksJson != null) {
          final tasks = _parseTasksFromJson(tasksJson);
          print('DailyTaskService: Loaded ${tasks.length} tasks from SharedPreferences for ${date.toIso8601String().split('T')[0]}');
          return tasks;
        }
      }
    } catch (e) {
      print('ERROR: Failed to get daily tasks: $e');
    }
    
    return [];
  }

  String _tasksToJson(List<DailyTask> tasks) {
    // Proper JSON serialization for DailyTask objects
    final taskMaps = tasks.map((task) => {
      'id': task.id,
      'title': task.title,
      'time': task.time,
      'isCompleted': task.isCompleted,
      'notes': task.notes,
      'priority': task.priority.index,
      'carriedForward': task.carriedForward,
    }).toList();
    
    return jsonEncode(taskMaps);
  }

  List<DailyTask> _parseTasksFromJson(String json) {
    // Proper JSON parsing for DailyTask objects
    try {
      final List<dynamic> taskMaps = jsonDecode(json);
      return taskMaps.map((taskMap) {
        return DailyTask(
          id: taskMap['id'] as String,
          title: taskMap['title'] as String,
          time: taskMap['time'] as String,
          isCompleted: taskMap['isCompleted'] as bool,
          notes: taskMap['notes'] as String?,
          priority: TaskPriority.values[taskMap['priority'] as int],
          carriedForward: taskMap['carriedForward'] as bool? ?? false,
        );
      }).toList();
    } catch (e) {
      print('ERROR: Failed to parse tasks from JSON: $e');
      return [];
    }
  }

  void dispose() {
    _midnightTimer?.cancel();
  }
}
