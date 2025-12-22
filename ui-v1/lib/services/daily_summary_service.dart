import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models.dart';
import 'email_service.dart';
import 'supabase_data_service.dart';

class DailySummaryService {
  final SupabaseClient _client = Supabase.instance.client;
  final SupabaseDataService _dataService = SupabaseDataService();

  /// Get all tasks due today for the logged-in MFD
  Future<Map<String, dynamic>> getTodaySummary(String mfdUserId) async {
    try {
      final today = DateTime.now();
      final todayStr = today.toIso8601String().split('T')[0];

      print('DailySummary: Fetching summary for MFD: $mfdUserId on $todayStr');

      // Fetch all data due today
      final ncaTasks = await _getNcaTasksDueToday(mfdUserId, today);
      final ebuTasks = await _getEbuTasksDueToday(mfdUserId, today);
      final touchpoints = await _getTouchpointsDueToday(mfdUserId, today);
      final notes = await _getNotesDueToday(mfdUserId, today);

      return {
        'date': todayStr,
        'mfdUserId': mfdUserId,
        'ncaTasks': ncaTasks,
        'ebuTasks': ebuTasks,
        'touchpoints': touchpoints,
        'notes': notes,
        'totalItems': ncaTasks.length + ebuTasks.length + touchpoints.length + notes.length,
      };
    } catch (e) {
      print('Error fetching daily summary: $e');
      return {
        'date': DateTime.now().toIso8601String().split('T')[0],
        'mfdUserId': mfdUserId,
        'ncaTasks': [],
        'ebuTasks': [],
        'touchpoints': [],
        'notes': [],
        'totalItems': 0,
        'error': e.toString(),
      };
    }
  }

  /// Get NCA tasks due today
  Future<List<Map<String, dynamic>>> _getNcaTasksDueToday(String mfdUserId, DateTime today) async {
    try {
      final ncaEntries = await _dataService.getNCAEntries();
      final clients = await _dataService.getClients();
      
      print('🔍 NCA Debug - Total NCA entries: ${ncaEntries.length}');
      print('🔍 NCA Debug - Looking for MFD: $mfdUserId');
      print('🔍 NCA Debug - Today: ${today.toIso8601String()}');
      
      // First, let's see all NCA entries and their details
      for (final nca in ncaEntries.take(5)) { // Show first 5 for debugging
        final dueDate = nca.dueDate ?? nca.date;
        print('🔍 NCA Sample ${nca.id}: dueDate=$dueDate, assignedMfdUserId=${nca.assignedMfdUserId}, clientId=${nca.clientId}');
      }
      
      final filteredNca = ncaEntries.where((nca) {
        final dueDate = nca.dueDate ?? nca.date;
        final isToday = _isSameDay(dueDate.toLocal(), today);
        // FIXED: Only include tasks assigned to the current user (strict isolation)
        final isAssigned = nca.assignedMfdUserId == mfdUserId;
        
        print('🔍 NCA ${nca.id}: dueDate=$dueDate, isToday=$isToday, assignedMfdUserId=${nca.assignedMfdUserId}, isAssigned=$isAssigned');
        
        return isToday && isAssigned;
      }).toList();
      
      print('🔍 NCA Debug - Filtered NCA entries: ${filteredNca.length}');
      
      return filteredNca.map((nca) {
        final client = clients.where((c) => c.id == nca.clientId).firstOrNull;
        final clientName = client?.name ?? 'Unknown Client';
        
        return {
          'id': nca.id,
          'title': nca.taskDescription ?? 'NCA Task',
          'description': nca.remark ?? 'No description',
          'clientName': clientName,
          'amount': nca.amount,
          'status': _getNcaStatus(nca.status),
          'dueDate': nca.dueDate?.toIso8601String(),
          'type': 'NCA',
        };
      }).toList();
    } catch (e) {
      print('Error fetching NCA tasks: $e');
      return [];
    }
  }

  /// Get EBU tasks due today
  Future<List<Map<String, dynamic>>> _getEbuTasksDueToday(String mfdUserId, DateTime today) async {
    try {
      final ebuEntries = await _dataService.getEBUEntries();
      final clients = await _dataService.getClients();
      
      print('🔍 EBU Debug - Total EBU entries: ${ebuEntries.length}');
      print('🔍 EBU Debug - Looking for MFD: $mfdUserId');
      print('🔍 EBU Debug - Today: ${today.toIso8601String()}');
      
      final filteredEbu = ebuEntries.where((ebu) {
        final dueDate = ebu.dueDate ?? ebu.date;
        final isToday = _isSameDay(dueDate.toLocal(), today);
        // FIXED: Only include tasks assigned to the current user (strict isolation)
        final isAssigned = ebu.assignedMfdUserId == mfdUserId;
        
        print('🔍 EBU ${ebu.id}: dueDate=$dueDate, isToday=$isToday, assignedMfdUserId=${ebu.assignedMfdUserId}, isAssigned=$isAssigned');
        
        return isToday && isAssigned;
      }).toList();
      
      print('🔍 EBU Debug - Filtered EBU entries: ${filteredEbu.length}');
      
      return filteredEbu.map((ebu) {
        final client = clients.where((c) => c.id == ebu.clientId).firstOrNull;
        final clientName = client?.name ?? 'Unknown Client';
        
        return {
          'id': ebu.id,
          'title': ebu.taskDescription ?? 'EBU Task',
          'description': ebu.remark ?? 'No description',
          'clientName': clientName,
          'amount': ebu.amount,
          'status': _getEbuStatus(ebu.status),
          'dueDate': ebu.dueDate?.toIso8601String(),
          'type': 'EBU',
        };
      }).toList();
    } catch (e) {
      print('Error fetching EBU tasks: $e');
      return [];
    }
  }

  /// Get touchpoints due today
  Future<List<Map<String, dynamic>>> _getTouchpointsDueToday(String mfdUserId, DateTime today) async {
    try {
      final touchpoints = await _dataService.getTouchpoints();
      final clients = await _dataService.getClients();
      
      print('🔍 Touchpoint Debug - Total touchpoints: ${touchpoints.length}');
      print('🔍 Touchpoint Debug - Looking for MFD: $mfdUserId');
      print('🔍 Touchpoint Debug - Today: ${today.toIso8601String()}');
      
      final filteredTouchpoints = touchpoints.where((tp) {
        final isToday = _isSameDay(tp.date.toLocal(), today);
        // FIXED: Only include touchpoints assigned to the current user (strict isolation)
        final isAssigned = tp.assignedMfdUserId == mfdUserId;
        
        print('🔍 Touchpoint ${tp.id}: date=${tp.date}, isToday=$isToday, assignedMfdUserId=${tp.assignedMfdUserId}, isAssigned=$isAssigned');
        
        return isToday && isAssigned;
      }).toList();
      
      print('🔍 Touchpoint Debug - Filtered touchpoints: ${filteredTouchpoints.length}');
      
      return filteredTouchpoints.map((tp) {
        final client = clients.where((c) => c.id == tp.clientId).firstOrNull;
        final clientName = client?.name ?? 'Unknown Client';
        
        return {
          'id': tp.id,
          'title': tp.title ?? 'Touchpoint',
          'description': tp.notes ?? 'No notes',
          'clientName': clientName,
          'amount': 0.0,
          'status': 'pending',
          'dueDate': tp.date.toIso8601String(),
          'type': tp.type ?? 'Touchpoint',
        };
      }).toList();
    } catch (e) {
      print('Error fetching touchpoints: $e');
      return [];
    }
  }

  /// Get notes due today (from daily schedule)
  Future<List<Map<String, dynamic>>> _getNotesDueToday(String mfdUserId, DateTime today) async {
    try {
      // For now, return empty list as notes are typically part of daily schedule
      // This can be expanded based on your notes implementation
      return [];
    } catch (e) {
      print('Error fetching notes: $e');
      return [];
    }
  }

  /// Get client name by ID
  Future<String> _getClientName(String clientId) async {
    try {
      final clients = await _dataService.getClients();
      final client = clients.firstWhere((c) => c.id == clientId);
      return client.name;
    } catch (e) {
      return 'Unknown Client';
    }
  }

  /// Get MFD email address
  Future<String?> getMfdEmail(String mfdUserId) async {
    try {
      final response = await _client
          .from('mfds')
          .select('email')
          .eq('user_id', mfdUserId)
          .single();

      return response['email'] as String?;
    } catch (e) {
      print('Error fetching MFD email: $e');
      return null;
    }
  }

  /// Send daily summary email
  Future<bool> sendDailySummaryEmail(String mfdUserId) async {
    try {
      // Get MFD email
      final mfdEmail = await getMfdEmail(mfdUserId);
      if (mfdEmail == null) {
        print('No email found for MFD: $mfdUserId');
        return false;
      }

      // Get today's summary
      final summary = await getTodaySummary(mfdUserId);
      
      if (summary['totalItems'] == 0) {
        print('No items due today, skipping email');
        return true; // Not an error, just nothing to send
      }

      // Send email using app-level credentials
      return await EmailService.sendDailySummary(
        mfdEmail: mfdEmail,
        summaryData: summary,
      );
    } catch (e) {
      print('Error sending daily summary email: $e');
      return false;
    }
  }

  /// Get all MFDs with their email addresses
  Future<List<Map<String, String>>> getAllMfds() async {
    try {
      final response = await _client
          .from('mfds')
          .select('user_id, email, name')
          .not('email', 'is', null);

      return response.map<Map<String, String>>((mfd) => {
        'userId': mfd['user_id'] as String,
        'email': mfd['email'] as String,
        'name': mfd['name'] as String? ?? 'Unknown MFD',
      }).toList();
    } catch (e) {
      print('Error fetching all MFDs: $e');
      return [];
    }
  }

  /// Send daily summary emails to all MFDs
  Future<Map<String, dynamic>> sendDailySummaryToAllMfds() async {
    try {
      print('📧 Starting bulk daily summary email to all MFDs...');
      
      // Get all MFDs
      final mfds = await getAllMfds();
      if (mfds.isEmpty) {
        print('❌ No MFDs found with email addresses');
        return {
          'success': false,
          'message': 'No MFDs found with email addresses',
          'sent': 0,
          'failed': 0,
          'total': 0,
        };
      }

      print('📧 Found ${mfds.length} MFDs to send emails to');

      int sentCount = 0;
      int failedCount = 0;
      List<String> failedMfds = [];

      // Prepare MFDs data for bulk sending
      final mfdsData = <Map<String, dynamic>>[];
      
      for (final mfd in mfds) {
        try {
          print('📧 Preparing email for MFD: ${mfd['name']} (${mfd['email']})');
          
          // Get today's summary for this MFD
          final summary = await getTodaySummary(mfd['userId']!);
          
          // Add to bulk data
          mfdsData.add({
            'email': mfd['email']!,
            'name': mfd['name']!,
            'summaryData': summary,
          });
          
        } catch (e) {
          print('❌ Error preparing email for ${mfd['name']}: $e');
        }
      }
      
      // Send bulk emails via EmailService
      final result = await EmailService.sendBulkDailySummary(mfds: mfdsData);
      
      sentCount = result['sent'] ?? 0;
      failedCount = result['failed'] ?? 0;
      failedMfds = List<String>.from(result['failedMfds'] ?? []);

      final finalResult = {
        'success': sentCount > 0,
        'message': 'Bulk email sending completed',
        'sent': sentCount,
        'failed': failedCount,
        'total': mfds.length,
        'failedMfds': failedMfds,
      };

      print('📧 Bulk email summary: $finalResult');
      return finalResult;

    } catch (e) {
      print('❌ Error in bulk email sending: $e');
      return {
        'success': false,
        'message': 'Error in bulk email sending: $e',
        'sent': 0,
        'failed': 0,
        'total': 0,
      };
    }
  }

  /// Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }

  /// Get NCA status string
  String _getNcaStatus(NcaStatus? status) {
    switch (status) {
      case NcaStatus.followup:
        return 'pending';
      case NcaStatus.closedBySelf:
      case NcaStatus.closedByOther:
        return 'completed';
      case NcaStatus.cancelled:
        return 'cancelled';
      default:
        return 'pending';
    }
  }

  /// Get EBU status string
  String _getEbuStatus(EbuStatus? status) {
    switch (status) {
      case EbuStatus.followup:
        return 'pending';
      case EbuStatus.closedBySelf:
      case EbuStatus.closedByOther:
        return 'completed';
      case EbuStatus.cancelled:
        return 'cancelled';
      default:
        return 'pending';
    }
  }
}
