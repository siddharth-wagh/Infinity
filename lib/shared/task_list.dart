import 'package:flutter/material.dart';
import '../data/models.dart';

class TaskListWidget extends StatelessWidget {
  final List<Task> tasks;
  final String title;
  final Function(Task)? onTaskToggle;
  final Function(Task)? onTaskDismissed;

  const TaskListWidget({
    super.key,
    required this.tasks,
    this.title = 'Tasks',
    this.onTaskToggle,
    this.onTaskDismissed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            tasks.isEmpty ? _buildEmptyState(context) : _buildTaskList(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.task_alt,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'No tasks to display',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    // Sort tasks: pending first, then by due date
    final sortedTasks = List<Task>.from(tasks)
      ..sort((a, b) {
        if (a.status != b.status) {
          if (a.status == TaskStatus.pending) return -1;
          if (b.status == TaskStatus.pending) return 1;
        }
        return DateTime.parse(a.dueDate).compareTo(DateTime.parse(b.dueDate));
      });

    return Column(
      children: sortedTasks.map((task) => _buildTaskItem(context, task)).toList(),
    );
  }

  Widget _buildTaskItem(BuildContext context, Task task) {
    final isCompleted = task.status == TaskStatus.completed;
    final isOverdue = task.status == TaskStatus.overdue || 
        (task.status == TaskStatus.pending && 
         DateTime.parse(task.dueDate).isBefore(DateTime.now()));

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      onDismissed: (direction) {
        onTaskDismissed?.call(task);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task "${task.title}" dismissed'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // Handle undo if needed
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isCompleted 
              ? Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3)
              : null,
          borderRadius: BorderRadius.circular(8),
          border: isOverdue && !isCompleted
              ? Border.all(color: Colors.red.withOpacity(0.3))
              : null,
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Checkbox(
            value: isCompleted,
            onChanged: (value) {
              onTaskToggle?.call(task);
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          title: Text(
            task.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              color: isCompleted 
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                  : null,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    isOverdue && !isCompleted
                        ? Icons.warning
                        : isCompleted
                            ? Icons.check_circle
                            : Icons.schedule,
                    size: 16,
                    color: isOverdue && !isCompleted
                        ? Colors.red
                        : isCompleted
                            ? Colors.green
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _formatDueDate(task.dueDate, isOverdue && !isCompleted),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isOverdue && !isCompleted
                          ? Colors.red
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      fontWeight: isOverdue && !isCompleted ? FontWeight.w500 : null,
                    ),
                  ),
                  const Spacer(),
                  _buildStatusChip(context, task.status),
                ],
              ),
            ],
          ),
          trailing: Icon(
            Icons.drag_handle,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, TaskStatus status) {
    Color chipColor;
    String label;

    switch (status) {
      case TaskStatus.completed:
        chipColor = Colors.green;
        label = 'Done';
        break;
      case TaskStatus.overdue:
        chipColor = Colors.red;
        label = 'Overdue';
        break;
      case TaskStatus.pending:
        chipColor = Colors.orange;
        label = 'Pending';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: chipColor,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDueDate(String dateString, bool isOverdue) {
    try {
      final dueDate = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = dueDate.difference(now).inDays;

      if (isOverdue) {
        return 'Overdue by ${difference.abs()} days';
      } else if (difference == 0) {
        return 'Due today';
      } else if (difference == 1) {
        return 'Due tomorrow';
      } else if (difference > 0) {
        return 'Due in $difference days';
      } else {
        return 'Overdue by ${difference.abs()} days';
      }
    } catch (e) {
      return dateString;
    }
  }
}