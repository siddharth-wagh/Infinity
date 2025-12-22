import 'package:flutter/material.dart';
import '../data/models_new.dart';
import '../services/task_service.dart';

class TaskDashboardCards extends StatefulWidget {
  final DateTime date;
  final VoidCallback? onTaskCountsUpdated;

  const TaskDashboardCards({
    Key? key,
    required this.date,
    this.onTaskCountsUpdated,
  }) : super(key: key);

  @override
  State<TaskDashboardCards> createState() => _TaskDashboardCardsState();
}

class _TaskDashboardCardsState extends State<TaskDashboardCards> {
  final _taskService = TaskService();
  TaskCounts _taskCounts = const TaskCounts();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTaskCounts();
  }

  @override
  void didUpdateWidget(TaskDashboardCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date) {
      _loadTaskCounts();
    }
  }

  Future<void> _loadTaskCounts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final counts = await _taskService.getTaskCountsForDate(widget.date);
      setState(() {
        _taskCounts = counts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshCounts() async {
    await _loadTaskCounts();
    widget.onTaskCountsUpdated?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshCounts,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _buildTaskCard(
              title: 'Tasks Today',
              count: _taskCounts.totalTasksToday,
              icon: Icons.task_alt,
              color: Colors.blue,
              onTap: () => _navigateToTasks(context, TaskPriorityNew.normal),
            ),
            const SizedBox(width: 16),
            _buildTaskCard(
              title: 'Completed',
              count: _taskCounts.completedTasksToday,
              icon: Icons.check_circle,
              color: Colors.green,
              onTap: () => _navigateToCompletedTasks(context),
            ),
            const SizedBox(width: 16),
            _buildTaskCard(
              title: 'Pending',
              count: _taskCounts.pendingTasksToday,
              icon: Icons.pending_actions,
              color: Colors.orange,
              onTap: () => _navigateToPendingTasks(context),
            ),
            const SizedBox(width: 16),
            _buildTaskCard(
              title: 'Priority',
              count: _taskCounts.priorityTasksToday,
              icon: Icons.star,
              color: Colors.red,
              onTap: () => _navigateToPriorityTasks(context),
            ),
            const SizedBox(width: 16),
            _buildTaskCard(
              title: 'Carried Forward',
              count: _taskCounts.carriedForwardTasks,
              icon: Icons.forward,
              color: Colors.purple,
              onTap: () => _navigateToCarriedForwardTasks(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                count.toString(),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToTasks(BuildContext context, TaskPriorityNew priority) {
    // Navigate to tasks page with priority filter
    // This would be implemented based on your navigation structure
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Navigate to ${priority.name} tasks'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _navigateToCompletedTasks(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigate to completed tasks'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _navigateToPendingTasks(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigate to pending tasks'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _navigateToPriorityTasks(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigate to priority tasks'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _navigateToCarriedForwardTasks(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigate to carried forward tasks'),
        duration: Duration(seconds: 1),
      ),
    );
  }
}







