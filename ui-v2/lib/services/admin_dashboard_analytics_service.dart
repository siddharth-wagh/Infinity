import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

/// Service for fetching admin dashboard analytics
class AdminDashboardAnalyticsService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetch comprehensive dashboard analytics for an admin
  Future<Map<String, dynamic>> fetchAdminDashboardAnalytics(String adminId) async {
    try {
      print('ANALYTICS: Fetching analytics for admin: $adminId');
      
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Step 1: Fetch all MFDs managed by this admin
      final mfdsResponse = await _client
          .from('mfds')
          .select('id, user_id')
          .or('assigned_mfd_admin_id.eq.$adminId,created_by_mfd_admin_id.eq.$adminId');

      if (mfdsResponse.isEmpty) {
        print('ANALYTICS: No MFDs found for admin');
        return _getEmptyAnalytics();
      }

      final mfdUserIds = (mfdsResponse as List)
          .map((m) => m['user_id'] as String)
          .where((id) => id != null)
          .toList();

      print('ANALYTICS: Found ${mfdUserIds.length} MFD user IDs');

      if (mfdUserIds.isEmpty) {
        return _getEmptyAnalytics();
      }

      // Step 2: Fetch all analytics data in parallel
      final results = await Future.wait([
        _fetchTodayTasks(mfdUserIds, today),
        _fetchCompletedTasks(mfdUserIds),
        _fetchGoals(mfdUserIds),
        _fetchClients(mfdUserIds),
        _fetchTouchpoints(mfdUserIds),
        _fetchLateTasks(mfdUserIds),
      ]);

      final todayTasks = results[0] as List;
      final completedTasks = results[1] as List;
      final goals = results[2] as List;
      final clients = results[3] as List;
      final touchpoints = results[4] as List;
      final lateTasks = results[5] as List;

      print('ANALYTICS: Today tasks: ${todayTasks.length}');
      print('ANALYTICS: Completed tasks: ${completedTasks.length}');
      print('ANALYTICS: Goals: ${goals.length}');
      print('ANALYTICS: Clients: ${clients.length}');

      // Step 3: Compute statistics
      final avgTurnaround = _calculateAverageTurnaround(completedTasks);
      final completedTodayTasks = todayTasks.where((t) => t['is_completed'] == true).length;
      final todayTasksPercentage = todayTasks.isEmpty 
          ? 0.0 
          : (completedTodayTasks / todayTasks.length * 100);

      final totalGoals = goals.length;
      final notReachedGoals = goals.where((g) => 
          g['status'] != 'completed' && g['status'] != 'achieved'
      ).length;
      
      final clientsWithGoals = goals
          .map((g) => g['client_id'])
          .where((id) => id != null)
          .toSet()
          .length;

      final lateTouchpoints = _calculateLateTouchpoints(touchpoints);

      return {
        'today_tasks': todayTasks.length,
        'today_tasks_completed': completedTodayTasks,
        'today_tasks_percentage': todayTasksPercentage,
        'avg_turnaround': avgTurnaround,
        'total_goals': totalGoals,
        'not_reached_goals': notReachedGoals,
        'total_clients': clients.length,
        'clients_with_goals': clientsWithGoals,
        'late_touchpoints': lateTouchpoints,
        'late_tasks': lateTasks.length,
        'total_mfds': mfdUserIds.length,
      };
    } catch (e) {
      print('ANALYTICS: Error fetching analytics: $e');
      return _getEmptyAnalytics();
    }
  }

  Future<List> _fetchTodayTasks(List<String> mfdUserIds, String today) async {
    try {
      final response = await _client
          .from('daily_tasks')
          .select('id, is_completed, assigned_mfd_user_id')
          .inFilter('assigned_mfd_user_id', mfdUserIds)
          .eq('task_date', today)
          .eq('is_deleted', false);
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching today tasks: $e');
      return [];
    }
  }

  Future<List> _fetchCompletedTasks(List<String> mfdUserIds) async {
    try {
      final response = await _client
          .from('daily_tasks')
          .select('created_at, updated_at, is_completed')
          .inFilter('assigned_mfd_user_id', mfdUserIds)
          .eq('is_completed', true)
          .eq('is_deleted', false)
          .limit(100); // Limit for performance
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching completed tasks: $e');
      return [];
    }
  }

  Future<List> _fetchGoals(List<String> mfdUserIds) async {
    try {
      final response = await _client
          .from('goals')
          .select('id, status, client_id, assigned_mfd_user_id')
          .inFilter('assigned_mfd_user_id', mfdUserIds);
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching goals: $e');
      return [];
    }
  }

  Future<List> _fetchClients(List<String> mfdUserIds) async {
    try {
      final response = await _client
          .from('clients')
          .select('id, assigned_mfd_user_id')
          .inFilter('assigned_mfd_user_id', mfdUserIds);
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching clients: $e');
      return [];
    }
  }

  Future<List> _fetchTouchpoints(List<String> mfdUserIds) async {
    try {
      final response = await _client
          .from('touchpoints')
          .select('id, date, status, assigned_mfd_user_id')
          .inFilter('assigned_mfd_user_id', mfdUserIds);
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching touchpoints: $e');
      return [];
    }
  }

  Future<List> _fetchLateTasks(List<String> mfdUserIds) async {
    try {
      final today = DateTime.now();
      final todayStr = DateFormat('yyyy-MM-dd').format(today);
      
      final response = await _client
          .from('daily_tasks')
          .select('id, task_date, is_completed')
          .inFilter('assigned_mfd_user_id', mfdUserIds)
          .eq('is_completed', false)
          .eq('is_deleted', false)
          .lt('task_date', todayStr);
      return response as List;
    } catch (e) {
      print('ANALYTICS: Error fetching late tasks: $e');
      return [];
    }
  }

  double _calculateAverageTurnaround(List completedTasks) {
    if (completedTasks.isEmpty) return 0.0;

    try {
      final turnarounds = completedTasks.map((t) {
        final created = DateTime.parse(t['created_at'] as String);
        final updated = DateTime.parse(t['updated_at'] as String);
        return updated.difference(created).inHours / 24.0;
      }).where((days) => days >= 0 && days < 365); // Filter out invalid data

      if (turnarounds.isEmpty) return 0.0;

      final sum = turnarounds.reduce((a, b) => a + b);
      return sum / turnarounds.length;
    } catch (e) {
      print('ANALYTICS: Error calculating turnaround: $e');
      return 0.0;
    }
  }

  int _calculateLateTouchpoints(List touchpoints) {
    if (touchpoints.isEmpty) return 0;

    try {
      final now = DateTime.now();
      return touchpoints.where((tp) {
        final status = tp['status'] as String?;
        if (status == 'cancelled' || status == 'completed') return false;

        final dateStr = tp['date'] as String?;
        if (dateStr == null) return false;

        final date = DateTime.parse(dateStr);
        return date.isBefore(now.subtract(const Duration(days: 1)));
      }).length;
    } catch (e) {
      print('ANALYTICS: Error calculating late touchpoints: $e');
      return 0;
    }
  }

  Map<String, dynamic> _getEmptyAnalytics() {
    return {
      'today_tasks': 0,
      'today_tasks_completed': 0,
      'today_tasks_percentage': 0.0,
      'avg_turnaround': 0.0,
      'total_goals': 0,
      'not_reached_goals': 0,
      'total_clients': 0,
      'clients_with_goals': 0,
      'late_touchpoints': 0,
      'late_tasks': 0,
      'total_mfds': 0,
    };
  }
}

