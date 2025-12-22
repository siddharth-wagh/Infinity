import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models.dart';

class DebugImportService {
  final SupabaseClient _client = Supabase.instance.client;

  // Simple test method to debug import issues
  Future<Map<String, dynamic>> testImport(List<Client> clients) async {
    return await testImportWithProgress(clients);
  }

  // FAST Test method with progress updates
  Future<Map<String, dynamic>> testImportWithProgress(
    List<Client> clients, {
    Function(int current, int total)? onProgress,
  }) async {
    print('🚀 === FAST DEBUG IMPORT TEST ===');
    print('Testing FAST import of ${clients.length} clients');
    
    int successful = 0;
    int errors = 0;
    int duplicates = 0;
    List<String> errorDetails = [];
    
    // Prepare all clients with unique IDs upfront
    final clientsWithIds = clients.asMap().entries.map((entry) {
      final index = entry.key;
      final client = entry.value;
      return client.id.isEmpty 
          ? client.copyWith(id: 'client_${DateTime.now().millisecondsSinceEpoch}_$index')
          : client;
    }).toList();
    
    // Process in batches of 1000 for maximum speed
    const batchSize = 1000;
    for (int i = 0; i < clientsWithIds.length; i += batchSize) {
      final batchEnd = (i + batchSize < clientsWithIds.length) ? i + batchSize : clientsWithIds.length;
      final batch = clientsWithIds.sublist(i, batchEnd);
      
      print('⚡ Processing batch ${(i ~/ batchSize) + 1}: clients ${i + 1}-$batchEnd (${batch.length} clients)');
      
      try {
        // Get current user for assignment
        final currentUser = _client.auth.currentUser;
        if (currentUser == null) {
          throw Exception('User must be authenticated for debug import');
        }
        
        // Convert clients to map format for bulk upsert
        final clientMaps = batch.map((client) => {
          'id': client.id,
          'name': client.name,
          'age': client.age,
          'risk_profile': client.riskProfile,
          'area': client.area,
          'source': client.source,
          'sourced_by': client.sourcedBy,
          'hlv': client.hlv,
          'mediclaim_need': client.mediclaimNeed,
          'aadhaar_number': client.aadhaarNumber,
          'pan_number': client.panNumber,
          'demat_account_number': client.dematAccountNumber,
          'sip_amount': client.sipAmount,
          'aum': client.aum,
          'email': client.email,
          'phone': client.phone,
          'address': client.address,
          'date_of_birth': client.dateOfBirth?.toIso8601String(),
          'newsletter_opt_in': client.newsletterOptIn ?? false,
          'notes': client.notes,
          'gender': client.gender,
          'marital_status': client.maritalStatus,
          'occupation': client.occupation,
          'income_group': client.incomeGroup,
          'dependants': client.dependants,
          'investment_age': client.investmentAge,
          // Set assigned_mfd_user_id to satisfy RLS policy
          'assigned_mfd_user_id': client.assignedMfdUserId ?? currentUser.id,
        }).toList();
        
        // Use bulk upsert - much faster than individual inserts
        final result = await _client.from('clients').upsert(clientMaps).select('id');
        
        successful += batch.length;
        print('✅ Batch ${(i ~/ batchSize) + 1} completed: ${batch.length} clients processed');
        
      } catch (e) {
        print('❌ Error processing batch ${(i ~/ batchSize) + 1}: $e');
        errorDetails.add('Error processing batch ${(i ~/ batchSize) + 1}: $e');
        errors += batch.length;
      }
      
      // Update progress after each batch
      onProgress?.call(batchEnd, clients.length);
      
      // Minimal delay only between batches
      if (batchEnd < clientsWithIds.length) {
        await Future.delayed(const Duration(milliseconds: 5));
      }
    }
    
    // Final progress update
    onProgress?.call(clients.length, clients.length);
    
    print('\n🎉 === FAST IMPORT TEST RESULTS ===');
    print('Total clients: ${clients.length}');
    print('Successful: $successful');
    print('Duplicates: $duplicates');
    print('Errors: $errors');
    print('Success rate: ${((successful / clients.length) * 100).toStringAsFixed(2)}%');
    
    if (errorDetails.isNotEmpty) {
      print('\n=== ERROR DETAILS ===');
      for (int k = 0; k < errorDetails.length && k < 3; k++) {
        print(errorDetails[k]);
      }
      if (errorDetails.length > 3) {
        print('... and ${errorDetails.length - 3} more errors');
      }
    }
    
    return {
      'successful': successful,
      'errors': errors,
      'duplicates': duplicates,
      'total': clients.length
    };
  }
}