import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../data/models_new.dart';

class TaskService {
  final SupabaseClient _client = Supabase.instance.client;

  // ============================================================================
  // TASK CRUD OPERATIONS
  // ============================================================================

  /// Create a new task
  Future<TaskNew> createTask(TaskCreationRequest request) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final taskData = {
        'id': _generateTaskId(),
        'title': request.title,
        'description': request.description,
        'due_date': request.dueDate.toIso8601String().split('T')[0], // YYYY-MM-DD format
        // Note: 'time' column removed - not present in tasks_new table schema
        'priority': request.priority.name,
        'is_all_day': request.isAllDay,
        'assigned_mfd_user_id': currentUser.id,
      };

      final response = await _client
          .from('tasks_new')
          .insert(taskData)
          .select()
          .single();

      return TaskNew.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  /// Get all tasks for a specific date
  Future<List<TaskNew>> getTasksForDate(DateTime date, {TaskFilter? filter}) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final dateStr = date.toIso8601String().split('T')[0];
      
      var query = _client
          .from('tasks_new')
          .select()
          .eq('assigned_mfd_user_id', currentUser.id)
          .eq('due_date', dateStr);

      // Apply filters
      if (filter != null) {
        if (filter.status != null) {
          query = query.eq('status', filter.status!.name);
        }
        if (filter.priority != null) {
          query = query.eq('priority', filter.priority!.name);
        }
        if (filter.isCarriedForward != null) {
          query = query.eq('is_carried_forward', filter.isCarriedForward!);
        }
      }

      // Order by priority first, then by creation date
      final orderedQuery = query.order('priority', ascending: true).order('created_at', ascending: true);

      final response = await orderedQuery;
      
      return (response as List)
          .map((json) => TaskNew.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get tasks: $e');
    }
  }

  /// Get tasks for today
  Future<List<TaskNew>> getTasksForToday() async {
    return getTasksForDate(DateTime.now());
  }

  /// Get priority tasks for today
  Future<List<TaskNew>> getPriorityTasksForToday() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _client
          .from('tasks_new')
          .select()
          .eq('assigned_mfd_user_id', currentUser.id)
          .eq('due_date', today)
          .eq('priority', 'priority')
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => TaskNew.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get priority tasks: $e');
    }
  }

  /// Get normal tasks for today
  Future<List<TaskNew>> getNormalTasksForToday() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _client
          .from('tasks_new')
          .select()
          .eq('assigned_mfd_user_id', currentUser.id)
          .eq('due_date', today)
          .eq('priority', 'normal')
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => TaskNew.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get normal tasks: $e');
    }
  }

  /// Update a task
  Future<TaskNew> updateTask(String taskId, TaskUpdateRequest request) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = <String, dynamic>{};
      final now = DateTime.now();
      
      if (request.title != null) updateData['title'] = request.title;
      if (request.description != null) updateData['description'] = request.description;
      if (request.dueDate != null) updateData['due_date'] = request.dueDate!.toIso8601String().split('T')[0];
      // Note: 'time' column removed - not present in tasks_new table schema
      // if (request.time != null) updateData['time'] = request.time;
      if (request.isAllDay != null) {
        updateData['is_all_day'] = request.isAllDay;
        if (request.isAllDay == true) {
          // Note: 'time' column removed - not present in tasks_new table schema
          // updateData['time'] = null;
        } else if (request.time == null) {
          // Note: 'time' column removed - not present in tasks_new table schema
          // updateData['time'] = null;
        }
      } else if (request.time == null && request.status == null && request.priority == null) {
        // Note: 'time' column removed - not present in tasks_new table schema
        // Explicitly allow clearing the time when time is intentionally null
        // updateData['time'] = null;
      }
      if (request.status != null) {
        updateData['status'] = request.status!.name;
        // Sync is_completed and completed_at with status
        final isCompleted = request.status == TaskStatusNew.completed;
        updateData['is_completed'] = isCompleted;
        updateData['completed_at'] = isCompleted ? now.toIso8601String() : null;
      }
      if (request.priority != null) updateData['priority'] = request.priority!.name;
      if (request.isCarriedForward != null) updateData['is_carried_forward'] = request.isCarriedForward!;

      // Always update updated_at
      updateData['updated_at'] = now.toIso8601String();

      final response = await _client
          .from('tasks_new')
          .update(updateData)
          .eq('id', taskId)
          .eq('assigned_mfd_user_id', currentUser.id)
          .select()
          .single();

      return TaskNew.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  /// Mark task as completed
  /// Never deletes - only updates is_completed and completed_at
  Future<TaskNew> completeTask(String taskId) async {
    final now = DateTime.now();
    return updateTask(taskId, TaskUpdateRequest(
      status: TaskStatusNew.completed,
    ));
  }

  /// Mark task as pending
  /// Sets is_completed to false and clears completed_at
  Future<TaskNew> markTaskPending(String taskId) async {
    return updateTask(taskId, TaskUpdateRequest(status: TaskStatusNew.pending));
  }

  /// Delete a task
  Future<void> deleteTask(String taskId) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      await _client
          .from('tasks_new')
          .delete()
          .eq('id', taskId)
          .eq('assigned_mfd_user_id', currentUser.id);
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  /// Carry forward incomplete tasks from one date to another
  Future<int> carryForwardIncompleteTasks(DateTime fromDate, DateTime toDate) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final fromDateStr = fromDate.toIso8601String().split('T')[0];
      final toDateStr = toDate.toIso8601String().split('T')[0];

      // Call the database function
      final response = await _client.rpc('carry_forward_incomplete_tasks', params: {
        'mfd_user_id': currentUser.id,
        'from_date': fromDateStr,
        'to_date': toDateStr,
      });

      return response as int;
    } catch (e) {
      throw Exception('Failed to carry forward tasks: $e');
    }
  }

  /// Get task counts for dashboard
  Future<TaskCounts> getTaskCountsForDate(DateTime date) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final dateStr = date.toIso8601String().split('T')[0];

      // Call the database function
      final response = await _client.rpc('get_task_counts_for_dashboard', params: {
        'mfd_user_id': currentUser.id,
        'target_date': dateStr,
      });

      if (response is List && response.isNotEmpty) {
        return TaskCounts.fromJson(response.first);
      } else {
        return const TaskCounts();
      }
    } catch (e) {
      throw Exception('Failed to get task counts: $e');
    }
  }

  /// Get task counts for today
  Future<TaskCounts> getTaskCountsForToday() async {
    return getTaskCountsForDate(DateTime.now());
  }

  /// Promote a normal task to priority
  Future<TaskNew> promoteToPriority(String taskId) async {
    return updateTask(taskId, TaskUpdateRequest(priority: TaskPriorityNew.priority));
  }

  /// Demote a priority task to normal
  Future<TaskNew> demoteToNormal(String taskId) async {
    return updateTask(taskId, TaskUpdateRequest(priority: TaskPriorityNew.normal));
  }

  /// Get tasks with pagination
  Future<List<TaskNew>> getTasksWithPagination({
    int page = 0,
    int limit = 20,
    TaskFilter? filter,
    TaskSort? sort,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      var query = _client
          .from('tasks_new')
          .select()
          .eq('assigned_mfd_user_id', currentUser.id);

      // Apply filters
      if (filter != null) {
        if (filter.date != null) {
          final dateStr = filter.date!.toIso8601String().split('T')[0];
          query = query.eq('due_date', dateStr);
        }
        if (filter.status != null) {
          query = query.eq('status', filter.status!.name);
        }
        if (filter.priority != null) {
          query = query.eq('priority', filter.priority!.name);
        }
        if (filter.isCarriedForward != null) {
          query = query.eq('is_carried_forward', filter.isCarriedForward!);
        }
      }

      // Apply sorting
      PostgrestTransformBuilder<List<Map<String, dynamic>>> sortedQuery;
      if (sort != null) {
        final ascending = sort.sortOrder == TaskSortOrder.ascending;
        sortedQuery = query.order(sort.sortBy.name, ascending: ascending);
      } else {
        // Default sorting: priority first, then creation date
        sortedQuery = query.order('priority', ascending: true).order('created_at', ascending: true);
      }

      // Apply pagination
      final from = page * limit;
      final to = from + limit - 1;
      final paginatedQuery = sortedQuery.range(from, to);

      final response = await paginatedQuery;
      
      return (response as List)
          .map((json) => TaskNew.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get tasks with pagination: $e');
    }
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  /// Generate a unique task ID using UUID
  String _generateTaskId() {
    // Use UUID for guaranteed uniqueness
    const uuid = Uuid();
    return 'task_${uuid.v4()}';
  }

  /// Validate task data
  bool validateTaskData(TaskCreationRequest request) {
    if (request.title.trim().isEmpty) return false;
    if (request.dueDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) return false;
    return true;
  }

  /// Get task statistics for a date range
  Future<Map<String, int>> getTaskStatistics(DateTime startDate, DateTime endDate) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final startDateStr = startDate.toIso8601String().split('T')[0];
      final endDateStr = endDate.toIso8601String().split('T')[0];

      final response = await _client
          .from('tasks_new')
          .select('status, priority, is_carried_forward')
          .eq('assigned_mfd_user_id', currentUser.id)
          .gte('due_date', startDateStr)
          .lte('due_date', endDateStr);

      final tasks = response as List;
      
      return {
        'total': tasks.length,
        'completed': tasks.where((t) => t['status'] == 'completed').length,
        'pending': tasks.where((t) => t['status'] == 'pending').length,
        'carried_forward': tasks.where((t) => t['is_carried_forward'] == true).length,
        'priority': tasks.where((t) => t['priority'] == 'priority').length,
        'normal': tasks.where((t) => t['priority'] == 'normal').length,
      };
    } catch (e) {
      throw Exception('Failed to get task statistics: $e');
    }
  }
}

