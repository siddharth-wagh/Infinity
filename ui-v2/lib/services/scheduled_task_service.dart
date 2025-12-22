import 'package:supabase_flutter/supabase_flutter.dart';
import 'recycle_bin_service.dart';

class ScheduledTaskService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Run auto-cleanup for recycle bin (should be called daily)
  Future<void> runDailyCleanup() async {
    try {
      print('🧹 Running daily cleanup tasks...');
      
      final recycleBinService = RecycleBinService();
      await recycleBinService.autoCleanup();
      
      print('✅ Daily cleanup completed');
    } catch (e) {
      print('❌ Error during daily cleanup: $e');
    }
  }

  /// Check if cleanup is needed and run it
  Future<void> checkAndRunCleanup() async {
    try {
      // Check if there are items older than 45 days
      final response = await _client
          .from('recycle_bin')
          .select('id')
          .lt('deleted_at', DateTime.now().subtract(const Duration(days: 45)).toIso8601String())
          .limit(1);

      if (response is List && response.isNotEmpty) {
        print('🗑️ Found items older than 45 days, running cleanup...');
        await runDailyCleanup();
      } else {
        print('ℹ️ No items need cleanup');
      }
    } catch (e) {
      print('❌ Error checking cleanup status: $e');
    }
  }
}


