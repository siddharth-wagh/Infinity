import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models.dart';

class DuplicateRemovalService {
  final SupabaseClient _client = Supabase.instance.client;

  // Find duplicate clients based on different criteria
  Future<Map<String, List<List<Client>>>> findDuplicates() async {
    print('🔍 Starting duplicate detection...');
    
    // Fetch all clients
    final allClients = await _fetchAllClients();
    print('📊 Total clients to analyze: ${allClients.length}');
    
    // Group by different criteria
    final emailDuplicates = _findDuplicatesByEmail(allClients);
    final phoneDuplicates = _findDuplicatesByPhone(allClients);
    final panDuplicates = _findDuplicatesByPAN(allClients);
    final nameDuplicates = _findDuplicatesByName(allClients);
    
    print('📈 Duplicate analysis results:');
    print('  - Email duplicates: ${emailDuplicates.length} groups');
    print('  - Phone duplicates: ${phoneDuplicates.length} groups');
    print('  - PAN duplicates: ${panDuplicates.length} groups');
    print('  - Name duplicates: ${nameDuplicates.length} groups');
    
    return {
      'email': emailDuplicates,
      'phone': phoneDuplicates,
      'pan': panDuplicates,
      'name': nameDuplicates,
    };
  }

  // Fetch all clients with pagination
  Future<List<Client>> _fetchAllClients() async {
    List<Map<String, dynamic>> allClientsRows = [];
    int offset = 0;
    const int limit = 1000;
    bool hasMore = true;
    
    while (hasMore) {
      final batch = await _client
          .from('clients')
          .select('id,name,age,risk_profile,area,source,sourced_by,hlv,mediclaim_need,aadhaar_number,pan_number,demat_account_number,sip_amount,aum,email,phone,address,date_of_birth,newsletter_opt_in,notes,gender,marital_status,occupation,income_group,dependants,investment_age')
          .range(offset, offset + limit - 1);
      
      if (batch is List && batch.isNotEmpty) {
        allClientsRows.addAll(batch.cast<Map<String, dynamic>>());
        if (batch.length < limit) {
          hasMore = false;
        } else {
          offset += limit;
        }
      } else {
        hasMore = false;
      }
    }
    
    return allClientsRows.map((row) => _mapRowToClient(row)).toList();
  }

  // Map database row to Client object
  Client _mapRowToClient(Map<String, dynamic> row) {
    return Client(
      id: row['id'] as String,
      name: (row['name'] ?? '') as String,
      age: (row['age'] ?? 0) as int,
      riskProfile: (row['risk_profile'] ?? '') as String,
      area: row['area'] as String?,
      source: row['source'] as String?,
      sourcedBy: row['sourced_by'] as String?,
      hlv: (row['hlv'] as num?)?.toDouble(),
      mediclaimNeed: (row['mediclaim_need'] as num?)?.toDouble(),
      aadhaarNumber: row['aadhaar_number'] as String?,
      panNumber: row['pan_number'] as String?,
      dematAccountNumber: row['demat_account_number'] as String?,
      sipAmount: (row['sip_amount'] as num?)?.toDouble(),
      aum: (row['aum'] as num?)?.toDouble(),
      email: row['email'] as String?,
      phone: row['phone'] as String?,
      address: row['address'] as String?,
      dateOfBirth: (row['date_of_birth'] != null) ? DateTime.tryParse(row['date_of_birth'] as String) : null,
      newsletterOptIn: row['newsletter_opt_in'] as bool?,
      notes: row['notes'] as String?,
      gender: row['gender'] as String?,
      maritalStatus: row['marital_status'] as String?,
      occupation: row['occupation'] as String?,
      incomeGroup: row['income_group'] as String?,
      dependants: row['dependants'] as int?,
      investmentAge: row['investment_age'] as int?,
      netWorthHistory: const [],
      events: const [],
      tasks: const [],
    );
  }

  // Find duplicates by email
  List<List<Client>> _findDuplicatesByEmail(List<Client> clients) {
    final emailGroups = <String, List<Client>>{};
    
    for (final client in clients) {
      if (client.email != null && client.email!.isNotEmpty) {
        final email = client.email!.toLowerCase().trim();
        (emailGroups[email] ??= []).add(client);
      }
    }
    
    return emailGroups.values.where((group) => group.length > 1).toList();
  }

  // Find duplicates by phone
  List<List<Client>> _findDuplicatesByPhone(List<Client> clients) {
    final phoneGroups = <String, List<Client>>{};
    
    for (final client in clients) {
      if (client.phone != null && client.phone!.isNotEmpty) {
        final phone = _normalizePhone(client.phone!);
        (phoneGroups[phone] ??= []).add(client);
      }
    }
    
    return phoneGroups.values.where((group) => group.length > 1).toList();
  }

  // Find duplicates by PAN
  List<List<Client>> _findDuplicatesByPAN(List<Client> clients) {
    final panGroups = <String, List<Client>>{};
    
    for (final client in clients) {
      if (client.panNumber != null && client.panNumber!.isNotEmpty) {
        final pan = client.panNumber!.toUpperCase().trim();
        (panGroups[pan] ??= []).add(client);
      }
    }
    
    return panGroups.values.where((group) => group.length > 1).toList();
  }

  // Find duplicates by name (fuzzy matching)
  List<List<Client>> _findDuplicatesByName(List<Client> clients) {
    final nameGroups = <String, List<Client>>{};
    
    for (final client in clients) {
      if (client.name.isNotEmpty) {
        final normalizedName = _normalizeName(client.name);
        (nameGroups[normalizedName] ??= []).add(client);
      }
    }
    
    return nameGroups.values.where((group) => group.length > 1).toList();
  }

  // Normalize phone number
  String _normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^\d]'), '');
  }

  // Normalize name for comparison
  String _normalizeName(String name) {
    return name.toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // Remove duplicate clients (keep the first one, delete the rest)
  Future<Map<String, int>> removeDuplicates({
    required List<List<Client>> duplicateGroups,
    required String criteria,
    Function(int current, int total)? onProgress,
  }) async {
    print('🗑️ Starting duplicate removal for $criteria...');
    
    int removed = 0;
    int errors = 0;
    int totalDuplicates = duplicateGroups.fold(0, (sum, group) => sum + group.length - 1);
    
    for (int i = 0; i < duplicateGroups.length; i++) {
      final group = duplicateGroups[i];
      print('Processing group ${i + 1}/${duplicateGroups.length}: ${group.length} duplicates');
      
      // Keep the first client, remove the rest
      for (int j = 1; j < group.length; j++) {
        try {
          await _client.from('clients').delete().eq('id', group[j].id);
          removed++;
          print('  ✅ Removed duplicate: ${group[j].name} (${group[j].email})');
        } catch (e) {
          errors++;
          print('  ❌ Error removing ${group[j].name}: $e');
        }
      }
      
      onProgress?.call(i + 1, duplicateGroups.length);
    }
    
    print('🎉 Duplicate removal completed:');
    print('  - Removed: $removed clients');
    print('  - Errors: $errors clients');
    print('  - Total duplicates found: $totalDuplicates');
    
    return {
      'removed': removed,
      'errors': errors,
      'total': totalDuplicates,
    };
  }

  // Merge duplicate clients (combine data from duplicates into one)
  Future<Map<String, int>> mergeDuplicates({
    required List<List<Client>> duplicateGroups,
    required String criteria,
    Function(int current, int total)? onProgress,
  }) async {
    print('🔀 Starting duplicate merging for $criteria...');
    
    int merged = 0;
    int errors = 0;
    
    for (int i = 0; i < duplicateGroups.length; i++) {
      final group = duplicateGroups[i];
      print('Merging group ${i + 1}/${duplicateGroups.length}: ${group.length} duplicates');
      
      try {
        // Merge all clients in the group into the first one
        final mergedClient = _mergeClientGroup(group);
        
        // Update the first client with merged data
        await _client.from('clients').update({
          'name': mergedClient.name,
          'age': mergedClient.age,
          'risk_profile': mergedClient.riskProfile,
          'area': mergedClient.area,
          'source': mergedClient.source,
          'sourced_by': mergedClient.sourcedBy,
          'hlv': mergedClient.hlv,
          'mediclaim_need': mergedClient.mediclaimNeed,
          'aadhaar_number': mergedClient.aadhaarNumber,
          'pan_number': mergedClient.panNumber,
          'demat_account_number': mergedClient.dematAccountNumber,
          'sip_amount': mergedClient.sipAmount,
          'aum': mergedClient.aum,
          'email': mergedClient.email,
          'phone': mergedClient.phone,
          'address': mergedClient.address,
          'date_of_birth': mergedClient.dateOfBirth?.toIso8601String(),
          'newsletter_opt_in': mergedClient.newsletterOptIn,
          'notes': mergedClient.notes,
          'gender': mergedClient.gender,
          'marital_status': mergedClient.maritalStatus,
          'occupation': mergedClient.occupation,
          'income_group': mergedClient.incomeGroup,
          'dependants': mergedClient.dependants,
          'investment_age': mergedClient.investmentAge,
        }).eq('id', group[0].id);
        
        // Remove the duplicate clients
        for (int j = 1; j < group.length; j++) {
          await _client.from('clients').delete().eq('id', group[j].id);
        }
        
        merged += group.length - 1;
        print('  ✅ Merged ${group.length} clients into one');
        
      } catch (e) {
        errors += group.length - 1;
        print('  ❌ Error merging group: $e');
      }
      
      onProgress?.call(i + 1, duplicateGroups.length);
    }
    
    print('🎉 Duplicate merging completed:');
    print('  - Merged: $merged clients');
    print('  - Errors: $errors clients');
    
    return {
      'merged': merged,
      'errors': errors,
    };
  }

  // Merge a group of duplicate clients into one
  Client _mergeClientGroup(List<Client> group) {
    final first = group[0];
    
    // Use the most complete data from all clients
    String mergedName = first.name;
    int mergedAge = first.age;
    String mergedRiskProfile = first.riskProfile;
    String? mergedArea = first.area;
    String? mergedSource = first.source;
    String? mergedSourcedBy = first.sourcedBy;
    double? mergedHlv = first.hlv;
    double? mergedMediclaimNeed = first.mediclaimNeed;
    String? mergedAadhaarNumber = first.aadhaarNumber;
    String? mergedPanNumber = first.panNumber;
    String? mergedDematAccountNumber = first.dematAccountNumber;
    double? mergedSipAmount = first.sipAmount;
    double? mergedAum = first.aum;
    String? mergedEmail = first.email;
    String? mergedPhone = first.phone;
    String? mergedAddress = first.address;
    DateTime? mergedDateOfBirth = first.dateOfBirth;
    bool? mergedNewsletterOptIn = first.newsletterOptIn;
    String? mergedNotes = first.notes;
    String? mergedGender = first.gender;
    String? mergedMaritalStatus = first.maritalStatus;
    String? mergedOccupation = first.occupation;
    String? mergedIncomeGroup = first.incomeGroup;
    int? mergedDependants = first.dependants;
    int? mergedInvestmentAge = first.investmentAge;
    
    for (int i = 1; i < group.length; i++) {
      final client = group[i];
      
      // Use non-empty values from other clients
      if (mergedName.isEmpty && client.name.isNotEmpty) mergedName = client.name;
      if (mergedAge == 0 && client.age > 0) mergedAge = client.age;
      if (mergedRiskProfile.isEmpty && client.riskProfile.isNotEmpty) mergedRiskProfile = client.riskProfile;
      if (mergedArea == null && client.area != null) mergedArea = client.area;
      if (mergedSource == null && client.source != null) mergedSource = client.source;
      if (mergedSourcedBy == null && client.sourcedBy != null) mergedSourcedBy = client.sourcedBy;
      if (mergedHlv == null && client.hlv != null) mergedHlv = client.hlv;
      if (mergedMediclaimNeed == null && client.mediclaimNeed != null) mergedMediclaimNeed = client.mediclaimNeed;
      if (mergedAadhaarNumber == null && client.aadhaarNumber != null) mergedAadhaarNumber = client.aadhaarNumber;
      if (mergedPanNumber == null && client.panNumber != null) mergedPanNumber = client.panNumber;
      if (mergedDematAccountNumber == null && client.dematAccountNumber != null) mergedDematAccountNumber = client.dematAccountNumber;
      if (mergedSipAmount == null && client.sipAmount != null) mergedSipAmount = client.sipAmount;
      if (mergedAum == null && client.aum != null) mergedAum = client.aum;
      if (mergedEmail == null && client.email != null) mergedEmail = client.email;
      if (mergedPhone == null && client.phone != null) mergedPhone = client.phone;
      if (mergedAddress == null && client.address != null) mergedAddress = client.address;
      if (mergedDateOfBirth == null && client.dateOfBirth != null) mergedDateOfBirth = client.dateOfBirth;
      if (mergedNewsletterOptIn == null && client.newsletterOptIn != null) mergedNewsletterOptIn = client.newsletterOptIn;
      if (mergedNotes == null && client.notes != null) mergedNotes = client.notes;
      if (mergedGender == null && client.gender != null) mergedGender = client.gender;
      if (mergedMaritalStatus == null && client.maritalStatus != null) mergedMaritalStatus = client.maritalStatus;
      if (mergedOccupation == null && client.occupation != null) mergedOccupation = client.occupation;
      if (mergedIncomeGroup == null && client.incomeGroup != null) mergedIncomeGroup = client.incomeGroup;
      if (mergedDependants == null && client.dependants != null) mergedDependants = client.dependants;
      if (mergedInvestmentAge == null && client.investmentAge != null) mergedInvestmentAge = client.investmentAge;
    }
    
    return first.copyWith(
      name: mergedName,
      age: mergedAge,
      riskProfile: mergedRiskProfile,
      area: mergedArea,
      source: mergedSource,
      sourcedBy: mergedSourcedBy,
      hlv: mergedHlv,
      mediclaimNeed: mergedMediclaimNeed,
      aadhaarNumber: mergedAadhaarNumber,
      panNumber: mergedPanNumber,
      dematAccountNumber: mergedDematAccountNumber,
      sipAmount: mergedSipAmount,
      aum: mergedAum,
      email: mergedEmail,
      phone: mergedPhone,
      address: mergedAddress,
      dateOfBirth: mergedDateOfBirth,
      newsletterOptIn: mergedNewsletterOptIn,
      notes: mergedNotes,
      gender: mergedGender,
      maritalStatus: mergedMaritalStatus,
      occupation: mergedOccupation,
      incomeGroup: mergedIncomeGroup,
      dependants: mergedDependants,
      investmentAge: mergedInvestmentAge,
    );
  }
}
