import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../data/models.dart';

class GoalReminderService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetch reminders that are due today
  Future<List<GoalReminder>> fetchDueReminders() async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _client
          .from('goal_reminders')
          .select('id, goal_id, client_name, remind_at, sent, reminder_type, reminder_category, created_at, updated_at')
          .eq('sent', false)
          .eq('remind_at', today)
          .order('remind_at', ascending: true);

      return (response as List).map((data) => GoalReminder.fromJson(data)).toList();
    } catch (e) {
      print('Error fetching due reminders: $e');
      return [];
    }
  }

  /// Fetch all reminders for a specific goal
  Future<List<GoalReminder>> getGoalReminders(String goalId) async {
    try {
      final response = await _client
          .from('goal_reminders')
          .select('*')
          .eq('goal_id', goalId)
          .order('remind_at', ascending: true);

      return (response as List).map((data) => GoalReminder.fromJson(data)).toList();
    } catch (e) {
      print('Error fetching goal reminders: $e');
      return [];
    }
  }

  /// Mark a reminder as sent after user has been notified
  Future<void> markReminderSent(int reminderId) async {
    try {
      await _client
          .from('goal_reminders')
          .update({
            'sent': true,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', reminderId);
    } catch (e) {
      print('Error marking reminder as sent: $e');
      rethrow;
    }
  }

  /// Create a manual reminder for a goal
  Future<GoalReminder> createManualReminder({
    required String goalId,
    required DateTime remindAt,
    String category = 'followup',
  }) async {
    try {
      final response = await _client
          .from('goal_reminders')
          .insert({
            'goal_id': goalId,
            'remind_at': remindAt.toIso8601String().split('T')[0],
            'sent': false,
            'reminder_type': 'manual',
            'reminder_category': category,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();

      return GoalReminder.fromJson(response);
    } catch (e) {
      print('Error creating manual reminder: $e');
      rethrow;
    }
  }

  /// Update a reminder
  Future<void> updateReminder({
    required int reminderId,
    required DateTime remindAt,
    String? category,
  }) async {
    try {
      final updateData = {
        'remind_at': remindAt.toIso8601String().split('T')[0],
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (category != null) {
        updateData['reminder_category'] = category;
      }
      
      await _client
          .from('goal_reminders')
          .update(updateData)
          .eq('id', reminderId);
    } catch (e) {
      print('Error updating reminder: $e');
      rethrow;
    }
  }

  /// Delete a reminder
  Future<void> deleteReminder(int reminderId) async {
    try {
      await _client
          .from('goal_reminders')
          .delete()
          .eq('id', reminderId);
    } catch (e) {
      print('Error deleting reminder: $e');
      rethrow;
    }
  }

  /// Get upcoming reminders (unlimited future, closest per goal)
  Future<List<GoalReminder>> getUpcomingReminders() async {
    try {
      final today = DateTime.now();
      
      print('🔍 Fetching ALL upcoming reminders from ${today.toIso8601String().split('T')[0]} onwards');
      
      // Get ALL future reminders (no upper limit)
      final response = await _client
          .from('goal_reminders')
          .select('id, goal_id, client_name, remind_at, sent, reminder_type, reminder_category, created_at, updated_at')
          .eq('sent', false)
          .gte('remind_at', today.toIso8601String().split('T')[0])
          .order('remind_at', ascending: true);

      print('📊 Found ${response.length} total upcoming reminders');
      
      if (response is List && response.isNotEmpty) {
        for (final reminder in response) {
          print('📅 Reminder: ${reminder['client_name']} - ${reminder['remind_at']}');
        }
      }

      // Group by goal_id and get the closest reminder for each goal
      Map<String, GoalReminder> closestReminders = {};
      
      for (final reminderData in response) {
        final reminder = GoalReminder.fromJson(reminderData);
        
        if (!closestReminders.containsKey(reminder.goalId)) {
          // First reminder for this goal
          closestReminders[reminder.goalId] = reminder;
        } else {
          // Keep the closest reminder (earliest date)
          if (reminder.remindAt.isBefore(closestReminders[reminder.goalId]!.remindAt)) {
            closestReminders[reminder.goalId] = reminder;
          }
        }
      }
      
      final result = closestReminders.values.toList()
        ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
      
      print('🎯 Returning ${result.length} closest reminders (one per goal)');
      
      return result;
    } catch (e) {
      print('❌ Error fetching upcoming reminders: $e');
      return [];
    }
  }

  /// Get overdue reminders (past due date but not sent)
  Future<List<GoalReminder>> getOverdueReminders() async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      final response = await _client
          .from('goal_reminders')
          .select('id, goal_id, client_name, remind_at, sent, reminder_type, reminder_category, created_at, updated_at')
          .eq('sent', false)
          .lt('remind_at', today)
          .order('remind_at', ascending: true);

      return (response as List).map((data) => GoalReminder.fromJson(data)).toList();
    } catch (e) {
      print('Error fetching overdue reminders: $e');
      return [];
    }
  }

  /// Delete test goals (goals with "Test Goal" in the name)
  Future<void> deleteTestGoals() async {
    try {
      print('🗑️ Deleting test goals...');
      
      // Find and delete test goals
      final testGoalsResponse = await _client
          .from('goals')
          .select('id')
          .ilike('name', '%Test Goal%');
      
      if (testGoalsResponse is List && testGoalsResponse.isNotEmpty) {
        for (final goal in testGoalsResponse) {
          final goalId = goal['id'] as String;
          
          // Delete associated reminders first
          await _client
              .from('goal_reminders')
              .delete()
              .eq('goal_id', goalId);
          
          // Delete the goal
          await _client
              .from('goals')
              .delete()
              .eq('id', goalId);
          
          print('✅ Deleted test goal: $goalId');
        }
        
        print('🎉 Deleted ${testGoalsResponse.length} test goals');
      } else {
        print('ℹ️ No test goals found to delete');
      }
    } catch (e) {
      print('❌ Error deleting test goals: $e');
      rethrow;
    }
  }

  /// Create a test goal with reminders in the next few months
  Future<void> createTestGoalWithReminders() async {
    try {
      print('🧪 Creating test goal with reminders in next few months...');
      
      // Create a test goal with target date 6 months from now
      final testTargetDate = DateTime.now().add(const Duration(days: 180));
      final testGoalId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Get the first client to use for the test
      final clientsResponse = await _client
          .from('clients')
          .select('id, name')
          .limit(1);
      
      if (clientsResponse is List && clientsResponse.isNotEmpty) {
        final client = clientsResponse.first;
        final clientId = client['id'] as String;
        final clientName = client['name'] as String;
        
        // Create the test goal
        await _client.from('goals').insert({
          'id': testGoalId,
          'client_id': clientId,
          'name': 'Test Goal - Retirement Planning',
          'type': 'retirement',
          'target_date': testTargetDate.toIso8601String(),
          'target_amount': 1000000,
          'current_amount': 0,
          'notes': 'Test goal to demonstrate reminder system',
        });
        
        print('✅ Created test goal with target date: $testTargetDate');
        
        // Create reminders for this test goal
        final reminders = [
          {
            'goal_id': testGoalId,
            'client_name': clientName,
            'remind_at': testTargetDate.subtract(const Duration(days: 365)).toIso8601String().split('T')[0],
            'reminder_type': 'auto',
            'reminder_category': 'deadline',
          },
          {
            'goal_id': testGoalId,
            'client_name': clientName,
            'remind_at': testTargetDate.subtract(const Duration(days: 180)).toIso8601String().split('T')[0],
            'reminder_type': 'auto',
            'reminder_category': 'deadline',
          },
          {
            'goal_id': testGoalId,
            'client_name': clientName,
            'remind_at': testTargetDate.subtract(const Duration(days: 90)).toIso8601String().split('T')[0],
            'reminder_type': 'auto',
            'reminder_category': 'deadline',
          },
        ];
        
        await _client.from('goal_reminders').insert(reminders);
        print('✅ Created test reminders for goal: $testGoalId');
      }
    } catch (e) {
      print('❌ Error creating test goal: $e');
      rethrow;
    }
  }

  /// Create reminders for existing goals (backfill)
  Future<void> createRemindersForExistingGoals() async {
    try {
      print('🔍 Starting to create reminders for existing goals...');
      
      // Get all goals that don't have reminders yet
      final goalsResponse = await _client
          .from('goals')
          .select('id, client_id, target_date, name');
      
      print('📊 Found ${goalsResponse.length} goals');
      
      if (goalsResponse is! List) {
        print('❌ Goals response is not a list: $goalsResponse');
        return;
      }
      
      if (goalsResponse.isEmpty) {
        print('⚠️ No goals found in database');
        return;
      }
      
      for (final goalData in goalsResponse) {
        print('🎯 Processing goal: ${goalData['name']} (ID: ${goalData['id']})');
        
        final goalId = goalData['id'] as String;
        final targetDateStr = goalData['target_date'] as String?;
        
        if (targetDateStr == null) {
          print('⚠️ Goal ${goalData['name']} has no target date, skipping');
          continue;
        }
        
        final targetDate = DateTime.parse(targetDateStr);
        final clientId = goalData['client_id'] as String;
        
        print('📅 Target date: $targetDate');
        
        // Get client name
        try {
          final clientResponse = await _client
              .from('clients')
              .select('name')
              .eq('id', clientId)
              .single();
          
          final clientName = clientResponse['name'] as String? ?? 'Unknown Client';
          print('👤 Client: $clientName');
          
          // Check if reminders already exist for this goal
          final existingReminders = await _client
              .from('goal_reminders')
              .select('id')
              .eq('goal_id', goalId);
          
          print('🔍 Existing reminders: ${existingReminders.length}');
          
          if (existingReminders is List && existingReminders.isEmpty) {
            print('✅ Creating reminders for goal: ${goalData['name']}');
            
            // Create the three reminders
            final reminders = [
              {
                'goal_id': goalId,
                'client_name': clientName,
                'remind_at': targetDate.subtract(const Duration(days: 365)).toIso8601String().split('T')[0],
                'reminder_type': 'auto',
                'reminder_category': 'deadline',
              },
              {
                'goal_id': goalId,
                'client_name': clientName,
                'remind_at': targetDate.subtract(const Duration(days: 180)).toIso8601String().split('T')[0],
                'reminder_type': 'auto',
                'reminder_category': 'deadline',
              },
              {
                'goal_id': goalId,
                'client_name': clientName,
                'remind_at': targetDate.subtract(const Duration(days: 90)).toIso8601String().split('T')[0],
                'reminder_type': 'auto',
                'reminder_category': 'deadline',
              },
            ];
            
            print('📝 Inserting reminders: $reminders');
            await _client.from('goal_reminders').insert(reminders);
            print('✅ Successfully created reminders for goal: ${goalData['name']}');
          } else {
            print('⚠️ Reminders already exist for goal: ${goalData['name']}');
          }
        } catch (e) {
          print('❌ Error processing goal ${goalData['name']}: $e');
        }
      }
      
      print('🎉 Finished creating reminders for existing goals');
    } catch (e) {
      print('❌ Error creating reminders for existing goals: $e');
      rethrow;
    }
  }

  /// Get reminders by category
  Future<List<GoalReminder>> getRemindersByCategory(String category) async {
    try {
      final response = await _client
          .from('goal_reminders')
          .select('id, goal_id, client_name, remind_at, sent, reminder_type, reminder_category, created_at, updated_at')
          .eq('sent', false)
          .eq('reminder_category', category)
          .order('remind_at', ascending: true);

      return (response as List).map((data) => GoalReminder.fromJson(data)).toList();
    } catch (e) {
      print('Error fetching reminders by category: $e');
      return [];
    }
  }

  /// Bulk mark reminders as sent
  Future<void> markMultipleRemindersSent(List<int> reminderIds) async {
    try {
      await _client
          .from('goal_reminders')
          .update({
            'sent': true,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .inFilter('id', reminderIds);
    } catch (e) {
      print('Error marking multiple reminders as sent: $e');
      rethrow;
    }
  }

  /// Get reminder statistics
  Future<GoalReminderStats> getReminderStats() async {
    try {
      // Get all reminders and calculate stats
      final allReminders = await _client
          .from('goal_reminders')
          .select('id, sent, remind_at, reminder_category');
      
      final today = DateTime.now();
      final nextWeek = today.add(const Duration(days: 7));
      
      int total = 0;
      int dueToday = 0;
      int overdue = 0;
      int upcoming = 0;
      int milestones = 0;
      int deadlines = 0;
      int reviews = 0;
      int followups = 0;
      
      for (final reminder in allReminders as List) {
        if (reminder['sent'] == false) {
          total++;
          final remindAt = DateTime.parse(reminder['remind_at']);
          final category = reminder['reminder_category'] as String;
          
          // Count by category
          switch (category) {
            case 'milestone':
              milestones++;
              break;
            case 'deadline':
              deadlines++;
              break;
            case 'review':
              reviews++;
              break;
            case 'followup':
              followups++;
              break;
          }
          
          if (DateUtils.isSameDay(remindAt, today)) {
            dueToday++;
          } else if (remindAt.isBefore(today)) {
            overdue++;
          } else if (remindAt.isBefore(nextWeek)) {
            upcoming++;
          }
        }
      }

      return GoalReminderStats(
        total: total,
        dueToday: dueToday,
        overdue: overdue,
        upcoming: upcoming,
        milestones: milestones,
        deadlines: deadlines,
        reviews: reviews,
        followups: followups,
      );
    } catch (e) {
      print('Error fetching reminder stats: $e');
      return GoalReminderStats(
        total: 0, dueToday: 0, overdue: 0, upcoming: 0,
        milestones: 0, deadlines: 0, reviews: 0, followups: 0,
      );
    }
  }
}

class GoalReminderStats {
  final int total;
  final int dueToday;
  final int overdue;
  final int upcoming;
  final int milestones;
  final int deadlines;
  final int reviews;
  final int followups;

  GoalReminderStats({
    required this.total,
    required this.dueToday,
    required this.overdue,
    required this.upcoming,
    required this.milestones,
    required this.deadlines,
    required this.reviews,
    required this.followups,
  });
}

