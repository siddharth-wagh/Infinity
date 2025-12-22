import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Smart Centralization System Service
/// Checks for incomplete/overdue tasks, NCA, EBU, and goals
class CentralizationService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Centralization status data model
  Map<String, dynamic> _lastStatus = {
    'isHealthy': true,
    'totalIssues': 0,
    'overdueTasks': 0,
    'incompleteTasks': 0,
    'overdueNCA': 0,
    'overdueEBU': 0,
    'missingFollowUps': 0,
    'overdueGoals': 0,
    'lastChecked': DateTime.now().toIso8601String(),
  };

  /// Get current centralization status
  Future<Map<String, dynamic>> getCentralizationStatus() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        return _lastStatus;
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      // Check overdue tasks
      final overdueTasks = await _checkOverdueTasks(currentUser.id, today);
      
      // Check incomplete tasks
      final incompleteTasks = await _checkIncompleteTasks(currentUser.id, today);
      
      // Check overdue NCA
      final overdueNCA = await _checkOverdueNCA(currentUser.id, today);
      
      // Check overdue EBU
      final overdueEBU = await _checkOverdueEBU(currentUser.id, today);
      
      // Check missing follow-ups
      final missingFollowUps = await _checkMissingFollowUps(currentUser.id);
      
      // Check overdue goals
      final overdueGoals = await _checkOverdueGoals(currentUser.id);

      final totalIssues = overdueTasks +
          incompleteTasks +
          overdueNCA +
          overdueEBU +
          missingFollowUps +
          overdueGoals;

      _lastStatus = {
        'isHealthy': totalIssues == 0,
        'totalIssues': totalIssues,
        'overdueTasks': overdueTasks,
        'incompleteTasks': incompleteTasks,
        'overdueNCA': overdueNCA,
        'overdueEBU': overdueEBU,
        'missingFollowUps': missingFollowUps,
        'overdueGoals': overdueGoals,
        'lastChecked': DateTime.now().toIso8601String(),
      };

      return _lastStatus;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking status: $e');
      return _lastStatus;
    }
  }

  /// Check overdue tasks
  Future<int> _checkOverdueTasks(String userId, DateTime today) async {
    try {
      final response = await _client
          .from('tasks_new')
          .select('id')
          .eq('assigned_mfd_user_id', userId)
          .lt('due_date', today.toIso8601String().split('T')[0])
          .neq('status', 'completed')
          .count();

      return response.count ?? 0;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking overdue tasks: $e');
      return 0;
    }
  }

  /// Check incomplete tasks for today
  Future<int> _checkIncompleteTasks(String userId, DateTime today) async {
    try {
      final response = await _client
          .from('tasks_new')
          .select('id')
          .eq('assigned_mfd_user_id', userId)
          .eq('due_date', today.toIso8601String().split('T')[0])
          .neq('status', 'completed')
          .count();

      return response.count ?? 0;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking incomplete tasks: $e');
      return 0;
    }
  }

  /// Check overdue NCA entries
  Future<int> _checkOverdueNCA(String userId, DateTime today) async {
    try {
      // Fetch entries and filter in memory for null closing_date
      final response = await _client
          .from('nca')
          .select('id,closing_date')
          .eq('assigned_mfd_user_id', userId)
          .lt('due_date', today.toIso8601String().split('T')[0]);
      
      if (response is List) {
        return response.where((r) => r['closing_date'] == null).length;
      }
      return 0;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking overdue NCA: $e');
      return 0;
    }
  }

  /// Check overdue EBU entries
  Future<int> _checkOverdueEBU(String userId, DateTime today) async {
    try {
      // Fetch entries and filter in memory for null closing_date
      final response = await _client
          .from('ebu')
          .select('id,closing_date')
          .eq('assigned_mfd_user_id', userId)
          .lt('due_date', today.toIso8601String().split('T')[0]);
      
      if (response is List) {
        return response.where((r) => r['closing_date'] == null).length;
      }
      return 0;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking overdue EBU: $e');
      return 0;
    }
  }

  /// Check missing follow-ups (touchpoints that should have been completed)
  Future<int> _checkMissingFollowUps(String userId) async {
    try {
      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));
      
      // Check for scheduled touchpoints that should have been completed
      final response = await _client
          .from('touchpoints')
          .select('id')
          .eq('assigned_mfd_user_id', userId)
          .lte('date', today.toIso8601String())
          .gte('date', yesterday.toIso8601String())
          .neq('status', 'completed')
          .count();

      return response.count ?? 0;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking missing follow-ups: $e');
      return 0;
    }
  }

  /// Check overdue goals
  Future<int> _checkOverdueGoals(String userId) async {
    try {
      final today = DateTime.now();
      
      // Get clients for this user
      final clientsResponse = await _client
          .from('clients')
          .select('id')
          .eq('assigned_mfd_user_id', userId);
      
      if (clientsResponse.isEmpty) return 0;
      
      final clientIds = (clientsResponse as List).map((c) => c['id'] as String).toList();
      
      // Check for goals with target dates in the past that haven't been achieved
      // First get all overdue goals
      final overdueGoals = await _client
          .from('goals')
          .select('id,current_amount,target_amount')
          .inFilter('client_id', clientIds)
          .lt('target_date', today.toIso8601String().split('T')[0]);
      
      // Filter in memory for goals where current_amount < target_amount or current_amount is null
      int count = 0;
      if (overdueGoals is List) {
        for (final goal in overdueGoals) {
          final currentAmount = goal['current_amount'] as num?;
          final targetAmount = goal['target_amount'] as num?;
          if (targetAmount != null && (currentAmount == null || currentAmount < targetAmount)) {
            count++;
          }
        }
      }

      return count;
    } catch (e) {
      print('CENTRALIZATION_SERVICE: Error checking overdue goals: $e');
      return 0;
    }
  }
}

