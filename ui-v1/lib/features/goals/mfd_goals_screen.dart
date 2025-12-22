import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/timeline_infographic.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/indian_currency_formatter.dart';

class MfdGoalsScreen extends ConsumerStatefulWidget {
  const MfdGoalsScreen({super.key});

  @override
  ConsumerState<MfdGoalsScreen> createState() => _MfdGoalsScreenState();
}

class _MfdGoalsScreenState extends ConsumerState<MfdGoalsScreen> {
  bool _isTimelineView = true; // Default to timeline view

  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(mfdGoalsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E3A8A)),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        title: const Text(
          'My Goals',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E3A8A),
            fontFamily: 'SF Pro Display',
          ),
        ),
        actions: [
          // View Toggle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.timeline,
                    color: _isTimelineView ? const Color(0xFF1E3A8A) : Colors.grey,
                  ),
                  onPressed: () => setState(() => _isTimelineView = true),
                  tooltip: 'Timeline View',
                ),
                IconButton(
                  icon: Icon(
                    Icons.table_chart,
                    color: !_isTimelineView ? const Color(0xFF1E3A8A) : Colors.grey,
                  ),
                  onPressed: () => setState(() => _isTimelineView = false),
                  tooltip: 'Table View',
                ),
              ],
            ),
          ),
        ],
      ),
      body: goalsAsync.when(
        data: (goals) {
          final pendingGoals = goals.where((g) => g.status == MfdGoalStatus.pending).toList()
            ..sort((a, b) => a.timeToExecute.compareTo(b.timeToExecute));
          final completedGoals = goals.where((g) => g.status == MfdGoalStatus.completed).toList()
            ..sort((a, b) => (b.completedAt ?? DateTime.now()).compareTo(a.completedAt ?? DateTime.now()));

          return Column(
            children: [
              // Add Goal Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddGoalDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6B35),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Add MFD Goal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SF Pro Display',
                    ),
                  ),
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pending Goals Section
                      if (pendingGoals.isNotEmpty) ...[
                        Text(
                          'Pending Goals',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey[800],
                            fontFamily: 'SF Pro Display',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _isTimelineView
                            ? _buildTimelineView(pendingGoals)
                            : _buildTableView(pendingGoals),
                        const SizedBox(height: 32),
                      ],

                      // Completed Goals Section
                      if (completedGoals.isNotEmpty) ...[
                        Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey[800],
                            fontFamily: 'SF Pro Display',
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildCompletedGoalsList(completedGoals),
                      ],

                      // Empty State
                      if (goals.isEmpty)
                        Center(
                          child: Container(
                            padding: const EdgeInsets.all(48),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                  child: const Icon(
                                    Icons.flag,
                                    size: 64,
                                    color: Color(0xFFFF6B35),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'No goals yet',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[800],
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Create your first goal to get started',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                    fontFamily: 'SF Pro Display',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading goals: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(mfdGoalsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineView(List<MfdGoal> goals) {
    final items = goals.map((g) {
      return InfographicTimelineItem(
        date: g.timeToExecute,
        title: g.name,
        description: '${g.description} • ${g.category}',
        icon: Icons.flag,
        color: _getCategoryColor(g.category),
        onTap: () => _showGoalDetails(g),
      );
    }).toList();

    return InfographicTimeline(
      items: items,
    );
  }

  Widget _buildTableView(List<MfdGoal> goals) {
    return Column(
      children: goals.map((goal) => _buildGoalCard(goal)).toList(),
    );
  }

  Widget _buildGoalCard(MfdGoal goal) {
    final isOverdue = goal.timeToExecute.isBefore(DateTime.now()) && goal.status == MfdGoalStatus.pending;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getCategoryColor(goal.category).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.flag,
            color: _getCategoryColor(goal.category),
            size: 24,
          ),
        ),
        title: Text(
          goal.name,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: isOverdue ? Colors.red : Colors.grey[800],
            fontFamily: 'SF Pro Display',
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              goal.description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontFamily: 'SF Pro Display',
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.category, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  goal.category,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontFamily: 'SF Pro Display',
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(goal.timeToExecute),
                  style: TextStyle(
                    fontSize: 12,
                    color: isOverdue ? Colors.red : Colors.grey[600],
                    fontFamily: 'SF Pro Display',
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.check_circle_outline),
              color: Colors.green,
              onPressed: () => _completeGoal(goal),
              tooltip: 'Mark as completed',
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              color: Colors.blue,
              onPressed: () => _showEditGoalDialog(context, goal),
              tooltip: 'Edit',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              color: Colors.red,
              onPressed: () => _deleteGoal(goal),
              tooltip: 'Delete',
            ),
          ],
        ),
        onTap: () => _showGoalDetails(goal),
      ),
    );
  }

  Widget _buildCompletedGoalsList(List<MfdGoal> goals) {
    return Column(
      children: goals.map((goal) {
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 1,
          color: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: const Icon(Icons.check_circle, color: Colors.green, size: 28),
            title: Text(
              goal.name,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: Colors.grey[700],
                decoration: TextDecoration.lineThrough,
                fontFamily: 'SF Pro Display',
              ),
            ),
            subtitle: Text(
              'Completed on ${goal.completedAt != null ? DateFormat('MMM dd, yyyy').format(goal.completedAt!) : 'N/A'}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontFamily: 'SF Pro Display',
              ),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              color: Colors.grey,
              onPressed: () => _deleteGoal(goal),
              tooltip: 'Delete',
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getCategoryColor(String category) {
    final colors = {
      'Business': const Color(0xFF3AA6FF),
      'Personal': const Color(0xFFFF6B35),
      'Professional': const Color(0xFF10B981),
      'Financial': const Color(0xFF7C3AED),
      'Other': Colors.grey,
    };
    return colors[category] ?? Colors.grey;
  }

  void _showAddGoalDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final targetValueController = TextEditingController();
    final notesController = TextEditingController();
    String? selectedCategory;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 30));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('ADD MFD GOAL', style: TextStyle(fontFamily: 'SF Pro Display')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'GOAL NAME',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'WHAT IT IS (DESCRIPTION)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'WHAT IT PERTAINS TO (CATEGORY)',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                  items: const [
                    DropdownMenuItem(value: 'AUM', child: Text('AUM')),
                    DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                    DropdownMenuItem(value: 'Number of clients', child: Text('NUMBER OF CLIENTS')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                      targetValueController.clear();
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (selectedCategory != null) ...[
                  TextField(
                    controller: targetValueController,
                    keyboardType: TextInputType.number,
                    inputFormatters: selectedCategory == 'AUM' || selectedCategory == 'SIP'
                        ? [IndianCurrencyFormatter()]
                        : [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: selectedCategory == 'Number of clients' 
                          ? 'TARGET NUMBER'
                          : 'TARGET AMOUNT',
                      border: const OutlineInputBorder(),
                      prefixText: (selectedCategory == 'AUM' || selectedCategory == 'SIP') ? '₹' : null,
                    ),
                    style: const TextStyle(fontFamily: 'SF Pro Display'),
                  ),
                  if (selectedCategory == 'AUM' || selectedCategory == 'SIP') ...[
                    const SizedBox(height: 8),
                    Text(
                      'INDIAN RUPEES',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'SF Pro Display',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('TIME TO EXECUTE', style: TextStyle(fontFamily: 'SF Pro Display')),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(selectedDate).toUpperCase(),
                    style: const TextStyle(fontFamily: 'SF Pro Display'),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'NOTES (OPTIONAL)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    selectedCategory == null ||
                    targetValueController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PLEASE FILL ALL REQUIRED FIELDS')),
                  );
                  return;
                }

                // Parse target value
                double? targetValue;
                if (selectedCategory == 'Number of clients') {
                  targetValue = double.tryParse(targetValueController.text);
                } else {
                  // Remove currency formatting and parse
                  final cleanValue = targetValueController.text.replaceAll(RegExp(r'[₹,\s]'), '');
                  targetValue = double.tryParse(cleanValue);
                }

                if (targetValue == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PLEASE ENTER A VALID NUMBER')),
                  );
                  return;
                }

                final goal = MfdGoal(
                  id: const Uuid().v4(),
                  name: nameController.text.toUpperCase(),
                  description: descriptionController.text.toUpperCase(),
                  category: selectedCategory!,
                  timeToExecute: selectedDate,
                  targetValue: targetValue,
                  notes: notesController.text.isEmpty ? null : notesController.text.toUpperCase(),
                  createdAt: DateTime.now(),
                );

                ref.read(addMfdGoalProvider(goal).future).then((_) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('GOAL ADDED SUCCESSFULLY')),
                  );
                }).catchError((e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('ERROR ADDING GOAL: $e')),
                  );
                });
              },
              child: const Text('ADD GOAL', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditGoalDialog(BuildContext context, MfdGoal goal) {
    final nameController = TextEditingController(text: goal.name);
    final descriptionController = TextEditingController(text: goal.description);
    final targetValueController = TextEditingController(
      text: goal.targetValue != null
          ? (goal.category == 'Number of clients'
              ? goal.targetValue!.toInt().toString()
              : '₹${NumberFormat('#,##,###').format(goal.targetValue!.toInt())}')
          : '',
    );
    final notesController = TextEditingController(text: goal.notes ?? '');
    String? selectedCategory = goal.category;
    DateTime selectedDate = goal.timeToExecute;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('EDIT GOAL', style: TextStyle(fontFamily: 'SF Pro Display')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'GOAL NAME',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'WHAT IT IS (DESCRIPTION)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'WHAT IT PERTAINS TO (CATEGORY)',
                    border: OutlineInputBorder(),
                  ),
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                  items: const [
                    DropdownMenuItem(value: 'AUM', child: Text('AUM')),
                    DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                    DropdownMenuItem(value: 'Number of clients', child: Text('NUMBER OF CLIENTS')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                      targetValueController.clear();
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (selectedCategory != null) ...[
                  TextField(
                    controller: targetValueController,
                    keyboardType: TextInputType.number,
                    inputFormatters: selectedCategory == 'AUM' || selectedCategory == 'SIP'
                        ? [IndianCurrencyFormatter()]
                        : [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: selectedCategory == 'Number of clients' 
                          ? 'TARGET NUMBER'
                          : 'TARGET AMOUNT',
                      border: const OutlineInputBorder(),
                      prefixText: (selectedCategory == 'AUM' || selectedCategory == 'SIP') ? '₹' : null,
                    ),
                    style: const TextStyle(fontFamily: 'SF Pro Display'),
                  ),
                  if (selectedCategory == 'AUM' || selectedCategory == 'SIP') ...[
                    const SizedBox(height: 8),
                    Text(
                      'INDIAN RUPEES',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontFamily: 'SF Pro Display',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('TIME TO EXECUTE', style: TextStyle(fontFamily: 'SF Pro Display')),
                  subtitle: Text(
                    DateFormat('MMM dd, yyyy').format(selectedDate).toUpperCase(),
                    style: const TextStyle(fontFamily: 'SF Pro Display'),
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setState(() => selectedDate = picked);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'NOTES (OPTIONAL)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                  style: const TextStyle(fontFamily: 'SF Pro Display'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    selectedCategory == null ||
                    targetValueController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PLEASE FILL ALL REQUIRED FIELDS')),
                  );
                  return;
                }

                // Parse target value
                double? targetValue;
                if (selectedCategory == 'Number of clients') {
                  targetValue = double.tryParse(targetValueController.text);
                } else {
                  // Remove currency formatting and parse
                  final cleanValue = targetValueController.text.replaceAll(RegExp(r'[₹,\s]'), '');
                  targetValue = double.tryParse(cleanValue);
                }

                if (targetValue == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PLEASE ENTER A VALID NUMBER')),
                  );
                  return;
                }

                final updatedGoal = goal.copyWith(
                  name: nameController.text.toUpperCase(),
                  description: descriptionController.text.toUpperCase(),
                  category: selectedCategory!,
                  timeToExecute: selectedDate,
                  targetValue: targetValue,
                  notes: notesController.text.isEmpty ? null : notesController.text.toUpperCase(),
                );

                ref.read(updateMfdGoalProvider(updatedGoal).future).then((_) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('GOAL UPDATED SUCCESSFULLY')),
                  );
                }).catchError((e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('ERROR UPDATING GOAL: $e')),
                  );
                });
              },
              child: const Text('UPDATE', style: TextStyle(fontFamily: 'SF Pro Display')),
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDetails(MfdGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(goal.name, style: const TextStyle(fontFamily: 'SF Pro Display')),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Description', goal.description),
              _buildDetailRow('Category', goal.category),
              _buildDetailRow('Time to Execute', DateFormat('MMM dd, yyyy').format(goal.timeToExecute)),
              if (goal.notes != null && goal.notes!.isNotEmpty)
                _buildDetailRow('Notes', goal.notes!),
              if (goal.completedAt != null)
                _buildDetailRow('Completed On', DateFormat('MMM dd, yyyy').format(goal.completedAt!)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
              fontSize: 12,
              fontFamily: 'SF Pro Display',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[900],
              fontFamily: 'SF Pro Display',
            ),
          ),
        ],
      ),
    );
  }

  void _completeGoal(MfdGoal goal) {
    ref.read(completeMfdGoalProvider(goal.id).future).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal marked as completed')),
      );
    }).catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error completing goal: $e')),
      );
    });
  }

  void _deleteGoal(MfdGoal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Goal', style: TextStyle(fontFamily: 'SF Pro Display')),
        content: Text('Are you sure you want to delete "${goal.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(deleteMfdGoalProvider(goal.id).future).then((_) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Goal deleted successfully')),
                );
              }).catchError((e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting goal: $e')),
                );
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

