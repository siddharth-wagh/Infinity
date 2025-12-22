import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for fetching goal importance information from goal_info table
class GoalInfoService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get goal info for a specific tool/calculator
  /// toolName can be: "cash_surplus", "retirement", "child_education", "insurance", "swp", "risk_appetite"
  Future<String?> getGoalInfo(String? toolName) async {
    try {
      if (toolName == null || toolName.isEmpty) {
        return null;
      }

      // Fetch from goal_info table
      final response = await _client
          .from('goal_info')
          .select('importance_explanation')
          .eq('tool_name', toolName.toLowerCase())
          .maybeSingle();

      if (response == null) {
        return null;
      }

      final text = response['importance_explanation'] as String?;
      
      // Normalize escaped newlines before returning
      if (text != null) {
        return text
            .replaceAll(r'\\n', '\n')  // Replace double-escaped newlines
            .replaceAll(r'\n', '\n');   // Replace single-escaped newlines
      }
      
      return text;
    } catch (e) {
      print('GOAL_INFO_SERVICE: Error fetching goal info: $e');
      return null;
    }
  }

  /// Get all goal info entries
  Future<List<Map<String, dynamic>>> getAllGoalInfo() async {
    try {
      final response = await _client
          .from('goal_info')
          .select('*')
          .order('tool_name');

      return (response as List).cast<Map<String, dynamic>>();
    } catch (e) {
      print('GOAL_INFO_SERVICE: Error fetching all goal info: $e');
      return [];
    }
  }
}










