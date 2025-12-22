import 'package:flutter/material.dart';
import '../data/models_new.dart';
import '../services/task_service.dart';
import '../widgets/task_creation_dialog.dart';
import '../widgets/task_list_widget.dart';
import '../widgets/task_dashboard_cards.dart';

class TodaysSchedulePage extends StatefulWidget {
  const TodaysSchedulePage({Key? key}) : super(key: key);

  @override
  State<TodaysSchedulePage> createState() => _TodaysSchedulePageState();
}

class _TodaysSchedulePageState extends State<TodaysSchedulePage> {
  final _taskService = TaskService();
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  Future<void> _showCreateTaskDialog() async {
    final result = await showDialog(
      context: context,
      builder: (context) => TaskCreationDialog(
        initialDate: _selectedDate,
        initialPriority: TaskPriorityNew.priority,
        onTaskCreated: () {
          setState(() {});
        },
      ),
    );
  }

  Future<void> _carryForwardIncompleteTasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final yesterday = _selectedDate.subtract(const Duration(days: 1));
      final carriedCount = await _taskService.carryForwardIncompleteTasks(
        yesterday,
        _selectedDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$carriedCount tasks carried forward successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to carry forward tasks: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Schedule"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showCreateTaskDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add Priority Task',
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with Date and Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Date Display
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.orange,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'TODAY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Carry Forward Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _carryForwardIncompleteTasks,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.forward),
                  label: const Text('Carry Forward'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Task Count Cards
          TaskDashboardCards(
            date: _selectedDate,
            onTaskCountsUpdated: () {
              setState(() {});
            },
          ),
          
          // Priority Tasks List
          Expanded(
            child: TaskListWidget(
              date: _selectedDate,
              priorityFilter: TaskPriorityNew.priority,
              onTaskUpdated: () {
                setState(() {});
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTaskDialog,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.star, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}







