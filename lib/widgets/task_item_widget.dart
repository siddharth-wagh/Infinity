import 'package:flutter/material.dart';
import '../data/models_new.dart';
import '../../shared/uppercase_text_formatter.dart';
import 'time_picker_clock.dart';

class TaskItemWidget extends StatelessWidget {
  final TaskNew task;
  final Function(TaskNew) onTaskUpdate;
  final Function(String) onTaskDelete;
  final Function(TaskNew) onPriorityToggle;
  final Function(TaskNew)? onCarryForward;

  const TaskItemWidget({
    Key? key,
    required this.task,
    required this.onTaskUpdate,
    required this.onTaskDelete,
    required this.onPriorityToggle,
    this.onCarryForward,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: task.priority == TaskPriorityNew.priority 
              ? Colors.red.shade200 
              : Colors.grey.shade200,
          width: task.priority == TaskPriorityNew.priority ? 2 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Task Row
            Row(
              children: [
                // Checkbox - uses shared completion logic
                GestureDetector(
                  onTap: () {
                    // Toggle completion - never deletes, only updates state
                    final newStatus = task.status == TaskStatusNew.completed 
                        ? TaskStatusNew.pending 
                        : TaskStatusNew.completed;
                    final newIsCompleted = !task.isCompleted;
                    final now = newIsCompleted ? DateTime.now() : null;
                    onTaskUpdate(task.copyWith(
                      status: newStatus,
                      isCompleted: newIsCompleted,
                      completedAt: now,
                    ));
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: (task.isCompleted || task.status == TaskStatusNew.completed)
                            ? Colors.green 
                            : Colors.grey.shade400,
                        width: 2,
                      ),
                      color: (task.isCompleted || task.status == TaskStatusNew.completed)
                          ? Colors.green 
                          : Colors.transparent,
                    ),
                    child: (task.isCompleted || task.status == TaskStatusNew.completed)
                        ? const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 16,
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Priority Indicator (Red square with exclamation)
                if (task.priority == TaskPriorityNew.priority)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.priority_high,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                
                const SizedBox(width: 8),
                
                // Task Title and Time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          decoration: (task.isCompleted || task.status == TaskStatusNew.completed)
                              ? TextDecoration.lineThrough 
                              : null,
                          color: (task.isCompleted || task.status == TaskStatusNew.completed)
                              ? Colors.grey.shade600 
                              : null,
                        ),
                      ),
                      if (task.isAllDay) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.event_available,
                              size: 12,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'All day',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ] else if (task.time != null && task.time!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 12,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              task.time!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Priority Badge (P0, P1, etc.)
                if (task.priority == TaskPriorityNew.priority)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.pink.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'P0',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.pink.shade800,
                      ),
                    ),
                  ),
                
                const SizedBox(width: 8),
                
                // Action Buttons Row - different for completed vs incomplete tasks
                if (!(task.isCompleted || task.status == TaskStatusNew.completed)) ...[
                  // All action buttons for incomplete tasks
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Time/Clock Button
                      IconButton(
                        onPressed: () => _showTimePicker(context),
                        icon: Icon(
                          Icons.access_time,
                          size: 20,
                          color: Colors.grey.shade600,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      
                      // Edit Button
                      IconButton(
                        onPressed: () => _showEditDialog(context),
                        icon: Icon(
                          Icons.edit,
                          size: 20,
                          color: Colors.grey.shade600,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      
                      // Delete Button
                      IconButton(
                        onPressed: () => _showDeleteConfirmation(context),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.red.shade400,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ] else ...[
                  // Only delete button for completed tasks
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Completed indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16,
                              color: Colors.green.shade800,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Completed',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Delete button (dustbin) for completed tasks
                      IconButton(
                        onPressed: () => _showDeleteConfirmation(context),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.red.shade400,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ],
            ),
            
            // Description and Additional Info
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.description!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            
            // Carried Forward Indicator
            if (task.isCarriedForward) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.forward,
                      size: 12,
                      color: Colors.blue.shade800,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Carried Forward',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context) async {
    TimeOfDay? localTime = _parseTaskTime();
    bool localAllDay = task.isAllDay;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Schedule Time'),
          content: StatefulBuilder(
            builder: (ctx, setState) {
              return TimePickerClock(
                label: 'Task time',
                initialTime: localTime,
                isAllDay: localAllDay,
                onTimeChanged: (time) {
                  setState(() => localTime = time);
                },
                onAllDayChanged: (value) {
                  setState(() {
                    localAllDay = value;
                    if (value) {
                      localTime = null;
                    }
                  });
                },
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final updatedTask = task.copyWith(
                  time: localAllDay || localTime == null
                      ? null
                      : _formatTime(localTime!),
                  isAllDay: localAllDay,
                );
                Navigator.of(dialogContext).pop();
                onTaskUpdate(updatedTask);

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      localAllDay
                          ? 'Task marked as all-day'
                          : localTime != null
                              ? 'Task time set to ${localTime!.format(context)}'
                              : 'Task time cleared',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  TimeOfDay? _parseTaskTime() {
    if (task.time == null || task.time!.isEmpty) {
      return null;
    }
    try {
      final parts = task.time!.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    } catch (_) {
      return null;
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  void _showEditDialog(BuildContext context) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
              ),
              inputFormatters: [UppercaseTextFormatter()],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              inputFormatters: [UppercaseTextFormatter()],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                final updatedTask = task.copyWith(
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim().isEmpty 
                      ? null 
                      : descriptionController.text.trim(),
                );
                onTaskUpdate(updatedTask);
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task updated successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onTaskDelete(task.id);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);
    
    if (taskDate == today) {
      return 'Today';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getStatusColor(TaskStatusNew status) {
    switch (status) {
      case TaskStatusNew.completed:
        return Colors.green;
      case TaskStatusNew.pending:
        return Colors.orange;
      case TaskStatusNew.carriedForward:
        return Colors.blue;
    }
  }

  String _getStatusText(TaskStatusNew status) {
    switch (status) {
      case TaskStatusNew.completed:
        return 'Completed';
      case TaskStatusNew.pending:
        return 'Pending';
      case TaskStatusNew.carriedForward:
        return 'Carried Forward';
    }
  }
}



