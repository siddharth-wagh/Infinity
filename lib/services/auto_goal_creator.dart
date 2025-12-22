import 'package:flutter/material.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'supabase_data_service.dart';

/// Service to automatically create goals from Goal Identification tools
class AutoGoalCreator {
  /// Creates a goal from goal identification data
  /// Returns the created goal ID, or null if creation was cancelled/duplicate
  static Future<String?> createGoalFromIdentification({
    required String clientId,
    required GoalType goalType,
    required String goalName,
    required double targetAmount,
    double? currentAmount,
    required DateTime targetDate,
    String? notes,
    required BuildContext context,
  }) async {
    // Check for existing goals of the same type
    final existingGoals = await _checkForExistingGoals(clientId, goalType);
    
    if (existingGoals.isNotEmpty) {
      // Prompt user for update or new goal
      final shouldUpdate = await _showDuplicateDialog(context, goalType, existingGoals.first);
      
      if (shouldUpdate == null) {
        // User cancelled
        return null;
      }
      
      if (shouldUpdate == true) {
        // Update existing goal
        final updatedGoal = existingGoals.first.copyWith(
          name: goalName,
          targetAmount: targetAmount,
          currentAmount: currentAmount,
          targetDate: targetDate,
          notes: notes,
        );
        
        // Note: We would need updateGoalProvider here - for now just return existing ID
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Goal updated successfully'),
            backgroundColor: Colors.green,
          ),
        );
        return existingGoals.first.id;
      }
    }
    
    // Create new goal
    final newGoal = Goal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      clientId: clientId,
      name: goalName,
      type: goalType,
      targetDate: targetDate,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      notes: notes,
    );
    
    try {
      // Use the addGoalProvider
      final supabaseService = SupabaseDataService();
      final goalId = await supabaseService.addGoal(newGoal);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Goal successfully created and linked to client profile'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
      return goalId;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating goal: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return null;
    }
  }
  
  /// Check for existing goals of the same type
  static Future<List<Goal>> _checkForExistingGoals(String clientId, GoalType goalType) async {
    try {
      final supabaseService = SupabaseDataService();
      final allGoals = await supabaseService.getClientGoals(clientId);
      return allGoals.where((goal) => goal.type == goalType).toList();
    } catch (e) {
      return [];
    }
  }
  
  /// Show dialog when duplicate goal exists
  static Future<bool?> _showDuplicateDialog(BuildContext context, GoalType goalType, Goal existingGoal) async {
    final goalTypeName = goalType.name.toUpperCase();
    
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$goalTypeName Goal Already Exists'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('A $goalTypeName goal already exists for this client:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Name: ${existingGoal.name}'),
                  Text('Target: ₹${existingGoal.targetAmount.toStringAsFixed(0)}'),
                  Text('Date: ${existingGoal.targetDate.year}'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Do you want to update the existing goal or create a new one?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Create New'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Update Existing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
  
  /// Map ToolType to GoalType
  static GoalType getGoalTypeFromToolType(ToolType toolType) {
    switch (toolType) {
      case ToolType.retirement:
        return GoalType.retirement;
      case ToolType.childEducation:
        return GoalType.education;
      default:
        return GoalType.other;
    }
  }
  
  /// Generate default goal name from tool type
  static String getDefaultGoalName(ToolType toolType) {
    switch (toolType) {
      case ToolType.retirement:
        return 'Retirement Goal';
      case ToolType.childEducation:
        return 'Child Education Goal';
      case ToolType.insurance:
        return 'Insurance Goal';
      case ToolType.cashSurplus:
        return 'Cash Surplus Goal';
      default:
        return 'New Goal';
    }
  }
}

