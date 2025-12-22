import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/fund_models.dart';

/// Service for managing fund alerts
class FundAlertsService {
  final _supabase = Supabase.instance.client;
  
  /// Get alerts for funds
  Future<List<FundAlert>> getAlerts({
    String? schemeCode,
    bool? unreadOnly,
    int? limit,
  }) async {
    try {
      var query = _supabase.from('fund_alerts').select().order('alert_date', ascending: false);
      
      if (schemeCode != null) {
        query = query.eq('scheme_code', schemeCode);
      }
      
      if (unreadOnly == true) {
        query = query.eq('is_read', false);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      final response = await query;
      return (response as List)
          .map((json) => FundAlert.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Error fetching alerts: $e');
      rethrow;
    }
  }
  
  /// Mark alert as read
  Future<void> markAsRead(int alertId) async {
    try {
      await _supabase
          .from('fund_alerts')
          .update({'is_read': true})
          .eq('id', alertId);
    } catch (e) {
      print('❌ Error marking alert as read: $e');
      rethrow;
    }
  }
  
  /// Mark all alerts as read
  Future<void> markAllAsRead() async {
    try {
      await _supabase
          .from('fund_alerts')
          .update({'is_read': true})
          .eq('is_read', false);
    } catch (e) {
      print('❌ Error marking all alerts as read: $e');
      rethrow;
    }
  }
  
  /// Create alert (typically called by backend/sync process)
  Future<void> createAlert({
    required String schemeCode,
    required String alertType,
    required String alertMessage,
    String? oldValue,
    String? newValue,
  }) async {
    try {
      await _supabase.from('fund_alerts').insert({
        'scheme_code': schemeCode,
        'alert_type': alertType,
        'alert_message': alertMessage,
        'old_value': oldValue,
        'new_value': newValue,
        'alert_date': DateTime.now().toIso8601String().split('T')[0],
        'is_read': false,
      });
    } catch (e) {
      print('❌ Error creating alert: $e');
      rethrow;
    }
  }
}









