import 'package:flutter/material.dart';
import '../data/models_new.dart';
import '../services/task_service.dart';
import 'task_item_widget.dart';

class TaskListWidget extends StatefulWidget {
  final DateTime date;
  final TaskPriorityNew? priorityFilter;
  final bool showCarriedForward;
  final VoidCallback? onTaskUpdated;

  const TaskListWidget({
    Key? key,
    required this.date,
    this.priorityFilter,
    this.showCarriedForward = true,
    this.onTaskUpdated,
  }) : super(key: key);

  @override
  State<TaskListWidget> createState() => _TaskListWidgetState();
}

class _TaskListWidgetState extends State<TaskListWidget> {
  final _taskService = TaskService();
  List<TaskNew> _tasks = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  @override
  void didUpdateWidget(TaskListWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.date != widget.date || 
        oldWidget.priorityFilter != widget.priorityFilter ||
        oldWidget.showCarriedForward != widget.showCarriedForward) {
      _loadTasks();
    }
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final filter = TaskFilter(
        date: widget.date,
        priority: widget.priorityFilter,
        isCarriedForward: widget.showCarriedForward ? null : false,
      );

      final tasks = await _taskService.getTasksForDate(widget.date, filter: filter);
      
      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshTasks() async {
    await _loadTasks();
    widget.onTaskUpdated?.call();
  }

  Future<void> _handleTaskUpdate(TaskNew task) async {
    try {
      await _taskService.updateTask(task.id, TaskUpdateRequest(
        status: task.status,
        priority: task.priority,
        time: task.isAllDay ? null : task.time,
        isAllDay: task.isAllDay,
      ));
      
      await _refreshTasks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleTaskDelete(String taskId) async {
    try {
      await _taskService.deleteTask(taskId);
      await _refreshTasks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task deleted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handlePriorityToggle(TaskNew task) async {
    try {
      final newPriority = task.priority == TaskPriorityNew.priority 
          ? TaskPriorityNew.normal 
          : TaskPriorityNew.priority;
      
      await _taskService.updateTask(task.id, TaskUpdateRequest(
        priority: newPriority,
      ));
      
      await _refreshTasks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task priority updated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update priority: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleCarryForward(TaskNew task) async {
    try {
      // Get tomorrow's date
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      
      // Create the carried forward task
      await _taskService.createTask(TaskCreationRequest(
        title: task.title,
        description: task.description,
        dueDate: tomorrow,
        time: task.isAllDay ? null : task.time,
        isAllDay: task.isAllDay,
        priority: task.priority,
      ));

      // Update the original task to mark it as carried forward
      await _taskService.updateTask(task.id, TaskUpdateRequest(
        status: TaskStatusNew.carriedForward,
        isCarriedForward: true,
      ));
      
      await _refreshTasks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task "${task.title}" carried forward to tomorrow'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to carry forward task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading tasks',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadTasks,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 64,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first task to get started!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refreshTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _tasks.length,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TaskItemWidget(
              task: task,
              onTaskUpdate: _handleTaskUpdate,
              onTaskDelete: _handleTaskDelete,
              onPriorityToggle: _handlePriorityToggle,
              onCarryForward: _handleCarryForward,
            ),
          );
        },
      ),
    );
  }
}

