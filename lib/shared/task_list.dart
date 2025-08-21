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
    // Sort tasks using the new priority algorithm
    final now = DateTime.now();
    final sortedTasks = List<Task>.from(tasks)
      ..sort((a, b) {
        // First, handle completed tasks (always at the bottom)
        if (a.status == TaskStatus.completed && b.status != TaskStatus.completed) {
          return 1;
        }
        if (b.status == TaskStatus.completed && a.status != TaskStatus.completed) {
          return -1;
        }
        if (a.status == TaskStatus.completed && b.status == TaskStatus.completed) {
          // For completed tasks, sort by due date (most recent first)
          return DateTime.parse(b.dueDate).compareTo(DateTime.parse(a.dueDate));
        }
        
        // Calculate priority score for pending tasks
        final aDueDate = DateTime.parse(a.dueDate);
        final bDueDate = DateTime.parse(b.dueDate);
        
        // Check if tasks are overdue
        final aIsOverdue = aDueDate.isBefore(now);
        final bIsOverdue = bDueDate.isBefore(now);
        
        // Overdue tasks have higher priority
        if (aIsOverdue && !bIsOverdue) {
          return -1;
        }
        if (bIsOverdue && !aIsOverdue) {
          return 1;
        }
        
        // If both are overdue or both are not overdue, sort by due date
        if (aIsOverdue && bIsOverdue) {
          // For overdue tasks, the ones that are most overdue come first
          return aDueDate.compareTo(bDueDate);
        } else {
          // For upcoming tasks, the ones due sooner come first
          return aDueDate.compareTo(bDueDate);
        }
      });

    return Column(
      children: sortedTasks.map((task) => _buildTaskItem(context, task)).toList(),
    );
  }

  Widget _buildTaskItem(BuildContext context, Task task) {
    final isCompleted = task.status == TaskStatus.completed;
    final now = DateTime.now();
    final dueDate = DateTime.parse(task.dueDate);
    final isOverdue = task.status == TaskStatus.overdue || 
        (task.status == TaskStatus.pending && dueDate.isBefore(now));
        
    // Calculate priority level
    int priorityLevel = 0; // 0 = normal, 1 = medium, 2 = high
    if (isOverdue) {
      final daysOverdue = now.difference(dueDate).inDays;
      if (daysOverdue > 7) {
        priorityLevel = 2; // High priority if overdue by more than a week
      } else if (daysOverdue > 0) {
        priorityLevel = 1; // Medium priority if overdue by less than a week
      }
    } else if (!isCompleted) {
      final daysUntilDue = dueDate.difference(now).inDays;
      if (daysUntilDue <= 1) {
        priorityLevel = 1; // Medium priority if due today or tomorrow
      }
    }
    
    // Get priority color
    Color priorityColor = Colors.transparent;
    if (priorityLevel == 1) {
      priorityColor = Colors.orange;
    } else if (priorityLevel == 2) {
      priorityColor = Colors.red;
    }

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
          border: !isCompleted
              ? Border.all(
                  color: priorityColor.withOpacity(priorityLevel > 0 ? 0.7 : 0.1),
                  width: priorityLevel > 0 ? 1.5 : 1,
                )
              : null,
        ),
        child: Row(
          children: [
            // Priority indicator
            if (!isCompleted && priorityLevel > 0)
              Container(
                width: 4,
                height: 70,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    bottomLeft: Radius.circular(8),
                  ),
                ),
              ),
            
            // Task content
            Expanded(
              child: ListTile(
                contentPadding: EdgeInsets.only(
                  left: (!isCompleted && priorityLevel > 0) ? 8 : 12,
                  right: 12,
                  top: 4,
                  bottom: 4,
                ),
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
                    fontWeight: !isCompleted && priorityLevel > 0 ? FontWeight.w600 : null,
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
                              ? priorityColor
                              : isCompleted
                                  ? Colors.green
                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDueDate(task.dueDate, isOverdue && !isCompleted),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isOverdue && !isCompleted
                                ? priorityColor
                                : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            fontWeight: isOverdue && !isCompleted ? FontWeight.w500 : null,
                          ),
                        ),
                        const Spacer(),
                        _buildStatusChip(context, task.status, priorityLevel),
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, TaskStatus status, int priorityLevel) {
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
        // Use priority level for pending tasks
        if (priorityLevel == 2) {
          chipColor = Colors.red;
          label = 'High';
        } else if (priorityLevel == 1) {
          chipColor = Colors.orange;
          label = 'Medium';
        } else {
          chipColor = Colors.blue;
          label = 'Normal';
        }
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