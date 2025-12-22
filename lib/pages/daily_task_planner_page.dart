import 'package:flutter/material.dart';
import '../data/models_new.dart';
import '../services/task_service.dart';
import '../widgets/task_creation_dialog.dart';
import '../widgets/task_list_widget.dart';
import '../widgets/task_dashboard_cards.dart';

class DailyTaskPlannerPage extends StatefulWidget {
  final DateTime? initialDate;

  const DailyTaskPlannerPage({
    Key? key,
    this.initialDate,
  }) : super(key: key);

  @override
  State<DailyTaskPlannerPage> createState() => _DailyTaskPlannerPageState();
}

class _DailyTaskPlannerPageState extends State<DailyTaskPlannerPage>
    with TickerProviderStateMixin {
  final _taskService = TaskService();
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate!;
    }
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _showCreateTaskDialog() async {
    final result = await showDialog(
      context: context,
      builder: (context) => TaskCreationDialog(
        initialDate: _selectedDate,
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
        title: const Text('Daily Task Planner'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showCreateTaskDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add New Task',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Normal Tasks'),
            Tab(text: 'Priority Tasks'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Date Selector and Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                // Date Selector
                Expanded(
                  child: InkWell(
                    onTap: _selectDate,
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
                            color: Theme.of(context).primaryColor,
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
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Carry Forward Button
                if (_selectedDate.isAfter(DateTime.now().subtract(const Duration(days: 1))))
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
          
          // Task Lists
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Normal Tasks Tab
                TaskListWidget(
                  date: _selectedDate,
                  priorityFilter: TaskPriorityNew.normal,
                  onTaskUpdated: () {
                    setState(() {});
                  },
                ),
                
                // Priority Tasks Tab
                TaskListWidget(
                  date: _selectedDate,
                  priorityFilter: TaskPriorityNew.priority,
                  onTaskUpdated: () {
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateTaskDialog,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}







