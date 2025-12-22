import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models.dart';
import '../data/models_new.dart';

/// Shared service for task completion logic
/// Ensures consistent behavior across Daily Planner and Today's Schedule
class TaskCompletionService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Toggle completion status for a Task (from tasks table)
  /// Never deletes the task - only updates is_completed and completed_at
  Future<Task> toggleTaskCompletion(Task task) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Determine new completion state
      final newIsCompleted = !task.isCompleted;
      final now = DateTime.now();

      // Update the task in the database
      final updateData = {
        'is_completed': newIsCompleted,
        'completed_at': newIsCompleted ? now.toIso8601String() : null,
        'status': newIsCompleted ? 'completed' : 'pending',
        'updated_at': now.toIso8601String(),
      };

      await _client
          .from('tasks')
          .update(updateData)
          .eq('id', task.id)
          .eq('assigned_mfd_user_id', currentUser.id);

      // Return updated task
      return task.copyWith(
        isCompleted: newIsCompleted,
        completedAt: newIsCompleted ? now : null,
        status: newIsCompleted ? TaskStatus.completed : TaskStatus.pending,
      );
    } catch (e) {
      throw Exception('Failed to toggle task completion: $e');
    }
  }

  /// Toggle completion status for a TaskNew (from tasks_new table)
  /// Never deletes the task - only updates is_completed and completed_at
  Future<TaskNew> toggleTaskNewCompletion(TaskNew task) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Determine new completion state
      final newIsCompleted = !task.isCompleted;
      final now = DateTime.now();

      // Update the task in the database
      final updateData = {
        'is_completed': newIsCompleted,
        'completed_at': newIsCompleted ? now.toIso8601String() : null,
        'status': newIsCompleted ? 'completed' : 'pending',
        'updated_at': now.toIso8601String(),
      };

      await _client
          .from('tasks_new')
          .update(updateData)
          .eq('id', task.id)
          .eq('assigned_mfd_user_id', currentUser.id);

      // Return updated task
      return task.copyWith(
        isCompleted: newIsCompleted,
        completedAt: newIsCompleted ? now : null,
        status: newIsCompleted ? TaskStatusNew.completed : TaskStatusNew.pending,
      );
    } catch (e) {
      throw Exception('Failed to toggle task completion: $e');
    }
  }
}






