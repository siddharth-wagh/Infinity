import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../services/goal_reminder_service.dart';
import '../../data/providers.dart';

class GoalRemindersScreen extends ConsumerStatefulWidget {
  const GoalRemindersScreen({super.key});

  @override
  ConsumerState<GoalRemindersScreen> createState() => _GoalRemindersScreenState();
}

class _GoalRemindersScreenState extends ConsumerState<GoalRemindersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GoalReminderService _reminderService = GoalReminderService();
  
  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color teal = Color(0xFF14B8A6);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: const Text(
          'Goal Reminders',
          style: TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: softWhite,
        surfaceTintColor: Colors.transparent,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryGold,
          labelColor: deepBlue,
          unselectedLabelColor: subtleGrey,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Due Today', icon: Icon(Icons.today)),
            Tab(text: 'Overdue', icon: Icon(Icons.warning)),
            Tab(text: 'Upcoming', icon: Icon(Icons.schedule)),
            Tab(text: 'Milestones', icon: Icon(Icons.flag)),
            Tab(text: 'Deadlines', icon: Icon(Icons.flag_circle)),
            Tab(text: 'All', icon: Icon(Icons.list)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: deepBlue),
            onPressed: () {
              // Refresh all reminder providers
              ref.invalidate(dueGoalRemindersProvider);
              ref.invalidate(overdueGoalRemindersProvider);
              ref.invalidate(upcomingGoalRemindersProvider);
              ref.invalidate(milestoneGoalRemindersProvider);
            ref.invalidate(deadlineGoalRemindersProvider);
              ref.invalidate(allGoalRemindersProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDueTodayTab(),
          _buildOverdueTab(),
          _buildUpcomingTab(),
          _buildMilestonesTab(),
          _buildDeadlinesTab(),
          _buildAllTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateReminderDialog,
        icon: const Icon(Icons.add),
        label: const Text('Create Reminder'),
        backgroundColor: primaryGold,
        foregroundColor: Colors.white,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDueTodayTab() {
    return Consumer(
      builder: (context, ref, child) {
        final dueRemindersAsync = ref.watch(dueGoalRemindersProvider);
        
        return dueRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'Due Today'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(dueGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildOverdueTab() {
    return Consumer(
      builder: (context, ref, child) {
        final overdueRemindersAsync = ref.watch(overdueGoalRemindersProvider);
        
        return overdueRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'Overdue'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(overdueGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildUpcomingTab() {
    return Consumer(
      builder: (context, ref, child) {
        final upcomingRemindersAsync = ref.watch(upcomingGoalRemindersProvider);
        
        return upcomingRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'Upcoming'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(upcomingGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildMilestonesTab() {
    return Consumer(
      builder: (context, ref, child) {
        final milestoneRemindersAsync = ref.watch(milestoneGoalRemindersProvider);
        
        return milestoneRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'Milestones'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(milestoneGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildDeadlinesTab() {
    return Consumer(
      builder: (context, ref, child) {
        final deadlineRemindersAsync = ref.watch(deadlineGoalRemindersProvider);
        
        return deadlineRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'Deadlines'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(deadlineGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildAllTab() {
    return Consumer(
      builder: (context, ref, child) {
        final allRemindersAsync = ref.watch(allGoalRemindersProvider);
        
        return allRemindersAsync.when(
          data: (reminders) => _buildRemindersList(reminders, 'All Reminders'),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error, () => ref.invalidate(allGoalRemindersProvider)),
        );
      },
    );
  }

  Widget _buildErrorWidget(Object error, VoidCallback onRetry) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error, size: 64, color: dangerRed),
          const SizedBox(height: 16),
          Text('Error loading reminders: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildRemindersList(List<GoalReminder> reminders, String title) {
    if (reminders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getEmptyStateIcon(title),
              size: 64,
              color: subtleGrey,
            ),
            const SizedBox(height: 16),
            Text(
              _getEmptyStateMessage(title),
              style: const TextStyle(
                fontSize: 18,
                color: subtleGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    // If we're on Deadlines, group by client name for readability
    if (title == 'Deadlines') {
      final Map<String, List<GoalReminder>> byClient = {};
      for (final r in reminders) {
        final key = r.clientName ?? 'Unknown Client';
        byClient.putIfAbsent(key, () => []).add(r);
      }
      final clientNames = byClient.keys.toList()..sort();

      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: clientNames.length,
        itemBuilder: (context, index) {
          final client = clientNames[index];
          final clientReminders = byClient[client]!..sort((a, b) => a.remindAt.compareTo(b.remindAt));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  client,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: deepBlue,
                  ),
                ),
              ),
              ...clientReminders!.map(_buildReminderCard),
              const SizedBox(height: 8),
            ],
          );
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reminders.length,
      itemBuilder: (context, index) {
        final reminder = reminders[index];
        return _buildReminderCard(reminder);
      },
    );
  }

  Widget _buildReminderCard(GoalReminder reminder) {
    final isOverdue = reminder.remindAt.isBefore(DateTime.now());
    final isDueToday = DateUtils.isSameDay(reminder.remindAt, DateTime.now());
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getReminderColor(reminder.reminderCategory, isOverdue, isDueToday),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(reminder.reminderCategory),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    reminder.reminderCategory.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTypeColor(reminder.reminderType),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    reminder.reminderType.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Spacer(),
                if (isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: dangerRed,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'OVERDUE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                if (isDueToday && !isOverdue)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: warningOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'DUE TODAY',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (reminder.goal != null) ...[
              Text(
                reminder.goal!.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: deepBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Type: ${reminder.goal!.type.name}',
                style: const TextStyle(
                  fontSize: 14,
                  color: subtleGrey,
                ),
              ),
              if (reminder.goal!.notes != null && reminder.goal!.notes!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  reminder.goal!.notes!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: subtleGrey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: isOverdue ? dangerRed : warningOrange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Remind on: ${DateFormat('MMM dd, yyyy').format(reminder.remindAt)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isOverdue ? dangerRed : deepBlue,
                  ),
                ),
              ],
            ),
            if (reminder.goal != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.flag,
                    size: 16,
                    color: subtleGrey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Goal Deadline: ${DateFormat('MMM dd, yyyy').format(reminder.goal!.targetDate)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: subtleGrey,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (!reminder.sent) ...[
                  ElevatedButton.icon(
                    onPressed: () => _markAsSent(reminder),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text('Mark as Sent'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: successGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                OutlinedButton.icon(
                  onPressed: () => _showEditReminderDialog(reminder),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: deepBlue,
                    side: const BorderSide(color: deepBlue),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showDeleteReminderDialog(reminder),
                  icon: const Icon(Icons.delete, color: dangerRed),
                  tooltip: 'Delete',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'milestone':
        return primaryGold;
      case 'deadline':
        return dangerRed;
      case 'review':
        return teal;
      case 'followup':
        return primaryGold;
      default:
        return subtleGrey;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'auto':
        return primaryGold;
      case 'manual':
        return deepBlue;
      default:
        return subtleGrey;
    }
  }

  Color _getReminderColor(String category, bool isOverdue, bool isDueToday) {
    if (isOverdue) return dangerRed;
    if (isDueToday) return warningOrange;
    return _getCategoryColor(category);
  }

  IconData _getEmptyStateIcon(String title) {
    switch (title) {
      case 'Due Today':
        return Icons.today;
      case 'Overdue':
        return Icons.warning;
      case 'Upcoming':
        return Icons.schedule;
      case 'Milestones':
        return Icons.flag;
      default:
        return Icons.list;
    }
  }

  String _getEmptyStateMessage(String title) {
    switch (title) {
      case 'Due Today':
        return 'No reminders due today';
      case 'Overdue':
        return 'No overdue reminders';
      case 'Upcoming':
        return 'No upcoming reminders';
      case 'Milestones':
        return 'No milestone reminders';
      default:
        return 'No reminders found';
    }
  }

  Future<void> _markAsSent(GoalReminder reminder) async {
    try {
      await _reminderService.markReminderSent(reminder.id);
      
      // Refresh all providers
      ref.invalidate(dueGoalRemindersProvider);
      ref.invalidate(overdueGoalRemindersProvider);
      ref.invalidate(upcomingGoalRemindersProvider);
      ref.invalidate(milestoneGoalRemindersProvider);
      ref.invalidate(allGoalRemindersProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reminder marked as sent'),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _showCreateReminderDialog() {
    // This would open a dialog to create a new manual reminder
    // For now, show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Create reminder feature coming soon!'),
        backgroundColor: primaryGold,
      ),
    );
  }

  void _showEditReminderDialog(GoalReminder reminder) {
    // This would open a dialog to edit the reminder
    // For now, show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Edit reminder feature coming soon!'),
        backgroundColor: primaryGold,
      ),
    );
  }

  void _showDeleteReminderDialog(GoalReminder reminder) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: const Text('Are you sure you want to delete this reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _reminderService.deleteReminder(reminder.id);
                
                // Refresh all providers
                ref.invalidate(dueGoalRemindersProvider);
                ref.invalidate(overdueGoalRemindersProvider);
                ref.invalidate(upcomingGoalRemindersProvider);
                ref.invalidate(milestoneGoalRemindersProvider);
                ref.invalidate(allGoalRemindersProvider);
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reminder deleted'),
                      backgroundColor: successGreen,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: dangerRed,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
