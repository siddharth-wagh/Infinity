import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/models.dart';
import '../shared/indian_currency_formatter.dart';
import '../shared/formatters/indian_number_formatter.dart' as formatter;

/// Dialog for manually adding goals to a client profile
class AddGoalDialog extends StatefulWidget {
  final String clientId;
  final Function(Goal) onSave;

  const AddGoalDialog({
    super.key,
    required this.clientId,
    required this.onSave,
  });

  @override
  State<AddGoalDialog> createState() => _AddGoalDialogState();
}

class _AddGoalDialogState extends State<AddGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  final _notesController = TextEditingController();
  
  GoalType _selectedType = GoalType.other;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 365));

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    _currentAmountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 50)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveGoal() {
    if (_formKey.currentState!.validate()) {
      final goal = Goal(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        clientId: widget.clientId,
        name: _nameController.text.trim(),
        type: _selectedType,
        targetDate: _selectedDate,
        targetAmount: double.parse(_targetAmountController.text.replaceAll(',', '')),
        currentAmount: _currentAmountController.text.isNotEmpty
            ? double.parse(_currentAmountController.text.replaceAll(',', ''))
            : 0.0,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
      );
      
      widget.onSave(goal);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Icon(Icons.flag, color: Theme.of(context).primaryColor, size: 28),
                    const SizedBox(width: 12),
                    const Text(
                      'Add New Goal',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Goal Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Goal Name',
                    hintText: 'e.g., New House, Car Purchase, Vacation',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.edit),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a goal name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Goal Type
                DropdownButtonFormField<GoalType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Goal Type',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: GoalType.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Row(
                        children: [
                          Icon(_getGoalTypeIcon(type), size: 20),
                          const SizedBox(width: 8),
                          Text(_getGoalTypeLabel(type)),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedType = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                
                // Target Date
                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Target Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Target Amount
                TextFormField(
                  controller: _targetAmountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [IndianCurrencyFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Target Amount (₹)',
                    hintText: 'e.g., 5000000',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.account_balance_wallet),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter target amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Current Amount (Optional)
                TextFormField(
                  controller: _currentAmountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [IndianCurrencyFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Current Amount (₹) - Optional',
                    hintText: 'e.g., 500000',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.money),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Notes (Optional)
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes - Optional',
                    hintText: 'Additional details about this goal...',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.note),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _saveGoal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Add Goal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getGoalTypeIcon(GoalType type) {
    switch (type) {
      case GoalType.retirement:
        return Icons.beach_access;
      case GoalType.education:
        return Icons.school;
      case GoalType.house:
        return Icons.home;
      case GoalType.car:
        return Icons.directions_car;
      case GoalType.vacation:
        return Icons.flight;
      case GoalType.marriage:
        return Icons.favorite;
      case GoalType.other:
        return Icons.flag;
    }
  }

  String _getGoalTypeLabel(GoalType type) {
    switch (type) {
      case GoalType.retirement:
        return 'Retirement';
      case GoalType.education:
        return 'Education';
      case GoalType.house:
        return 'House';
      case GoalType.car:
        return 'Car';
      case GoalType.vacation:
        return 'Vacation';
      case GoalType.marriage:
        return 'Marriage';
      case GoalType.other:
        return 'Other';
    }
  }
}






















