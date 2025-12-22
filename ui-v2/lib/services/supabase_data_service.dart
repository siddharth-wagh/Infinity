import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io' show File;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../data/models.dart';
import 'recycle_bin_service.dart';

class SupabaseDataService {
  final SupabaseClient _client = Supabase.instance.client;

  double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value.replaceAll(',', '').trim()) ?? 0;
    }
    return 0;
  }

  // ===== CLIENT CRUD OPERATIONS =====
  
  /// Alias for getClients() - used by Shardul AI
  Future<List<Client>> getAllClients() async {
    return getClients();
  }
  
  Future<List<Client>> getClients() async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty list');
        return [];
      }
      
      print('BULLETPROOF: Fetching clients for user: ${currentUser.id}');
      
      // BULLETPROOF: Explicitly filter by assigned_mfd_user_id to ensure we get clients
      // RLS should also filter, but we'll be explicit for reliability
      List<Map<String, dynamic>> allClientsRows = [];
      int offset = 0;
      const int limit = 1000;
      bool hasMore = true;
      
      while (hasMore) {
        print('BULLETPROOF: Fetching clients batch starting at offset $offset...');
        
        // Try with explicit filter first, then fallback to RLS-only if no results
        var query = _client
            .from('clients')
            .select('id,name,age,risk_profile,area,source,sourced_by,hlv,mediclaim_need,aadhaar_number,pan_number,demat_account_number,sip_amount,aum,email,phone,address,date_of_birth,newsletter_opt_in,notes,gender,marital_status,occupation,income_group,dependants,investment_age,assigned_mfd_user_id,zero_sip,zero_aum,no_goals,best_call_time,client_creation_year,source_description,term,health,pa,swp_corpus,pms_aif,las,li_premium,ulips')
            .eq('assigned_mfd_user_id', currentUser.id);
        
        var batch = await query.range(offset, offset + limit - 1);
        
        // If no results with explicit filter, try without filter (rely on RLS)
        if ((batch is List && batch.isEmpty) || (batch == null)) {
          print('BULLETPROOF: No clients with explicit filter, trying RLS-only query...');
          query = _client
              .from('clients')
              .select('id,name,age,risk_profile,area,source,sourced_by,hlv,mediclaim_need,aadhaar_number,pan_number,demat_account_number,sip_amount,aum,email,phone,address,date_of_birth,newsletter_opt_in,notes,gender,marital_status,occupation,income_group,dependants,investment_age,assigned_mfd_user_id,zero_sip,zero_aum,no_goals,best_call_time,client_creation_year,source_description,term,health,pa,swp_corpus,pms_aif,las,li_premium,ulips');
          batch = await query.range(offset, offset + limit - 1);
        }
        
        if (batch is List) {
          final batchList = batch.cast<Map<String, dynamic>>();
          if (batchList.isNotEmpty) {
            allClientsRows.addAll(batchList);
            print('BULLETPROOF: Fetched ${batchList.length} clients in this batch (total: ${allClientsRows.length})');
          }
          
          if (batchList.length < limit) {
            hasMore = false; // No more data
          } else {
            offset += limit;
          }
        } else {
          print('BULLETPROOF: Batch is not a List, stopping');
          hasMore = false;
        }
      }
      
      final clientsRows = allClientsRows;
      print('BULLETPROOF: Fetched ${clientsRows.length} total client rows for user ${currentUser.id}');

      if (clientsRows is! List) {
        print('Supabase: clientsRows is not a List, returning empty');
        return [];
      }
      
      final clientIds = clientsRows.map<String>((c) => c['id'] as String).toList();
      if (clientIds.isEmpty) {
        print('Supabase: No client IDs found, returning empty');
        return [];
      }
      
      print('Supabase: Processing ${clientIds.length} clients...');

    // Batch fetch children - only if we have client IDs
    List<Map<String, dynamic>> netWorthRows = [];
    List<Map<String, dynamic>> eventRows = [];
    List<Map<String, dynamic>> taskRows = [];
    List<Map<String, dynamic>> goalRows = [];
    List<Map<String, dynamic>> touchpointRows = [];
    
    if (clientIds.isNotEmpty) {
      print('Supabase: Fetching related data for ${clientIds.length} clients...');
      
      // Process client IDs in batches to avoid URL length limits
      const int batchSize = 500; // Smaller batch size for related data
      for (int i = 0; i < clientIds.length; i += batchSize) {
        final batchEnd = (i + batchSize < clientIds.length) ? i + batchSize : clientIds.length;
        final clientIdBatch = clientIds.sublist(i, batchEnd);
        
        try {
          final netWorthBatch = await _client
              .from('net_worth_points')
              .select('client_id, period, value')
              .inFilter('client_id', clientIdBatch);
          netWorthRows.addAll(netWorthBatch.cast<Map<String, dynamic>>());
        } catch (e) {
          print('Supabase: Error fetching net worth points for batch ${i ~/ batchSize + 1}: $e');
        }

        try {
          final eventBatch = await _client
              .from('events')
              .select('id, client_id, date, type, description')
              .inFilter('client_id', clientIdBatch);
          eventRows.addAll(eventBatch.cast<Map<String, dynamic>>());
        } catch (e) {
          // Gracefully handle if events table doesn't exist or has different schema
          final errorStr = e.toString().toLowerCase();
          if (errorStr.contains('does not exist') || errorStr.contains('column')) {
            print('Supabase: Events table may have different schema, skipping events fetch');
          } else {
            print('Supabase: Error fetching events for batch ${i ~/ batchSize + 1}: $e');
          }
        }

        try {
          final taskBatch = await _client
              .from('tasks_new')
              .select('id, title, description, due_date, status, priority, is_all_day, is_carried_forward, carried_forward_from_date, created_at, updated_at, assigned_mfd_user_id')
              .inFilter('assigned_mfd_user_id', [currentUser.id]);
          taskRows.addAll(taskBatch.cast<Map<String, dynamic>>());
        } catch (e) {
          print('Supabase: Error fetching tasks for batch ${i ~/ batchSize + 1}: $e');
        }

        try {
          final goalBatch = await _client
              .from('goals')
              .select('id, client_id, name, type, target_date, target_amount, current_amount, notes')
              .inFilter('client_id', clientIdBatch);
          goalRows.addAll(goalBatch.cast<Map<String, dynamic>>());
        } catch (e) {
          print('Supabase: Error fetching goals for batch ${i ~/ batchSize + 1}: $e');
        }

        try {
          final touchpointBatch = await _client
              .from('touchpoints')
              .select('id, client_id, title, date, type, notes, status')
              .inFilter('client_id', clientIdBatch);
          touchpointRows.addAll(touchpointBatch.cast<Map<String, dynamic>>());
        } catch (e) {
          print('Supabase: Error fetching touchpoints for batch ${i ~/ batchSize + 1}: $e');
        }
      }
      
      print('Supabase: Fetched ${netWorthRows.length} net worth points, ${eventRows.length} events, ${taskRows.length} tasks, ${goalRows.length} goals, ${touchpointRows.length} touchpoints');
    }

    // Group by client_id
    Map<String, List<Map<String, dynamic>>> groupBy(List list, String key) {
      final map = <String, List<Map<String, dynamic>>>{};
      for (final row in list.cast<Map<String, dynamic>>()) {
        final k = (row[key] ?? '') as String;
        (map[k] ??= []).add(row);
      }
      return map;
    }

    final nwByClient = groupBy(netWorthRows, 'client_id');
    final evByClient = groupBy(eventRows, 'client_id');
    final taskByClient = groupBy(taskRows, 'client_id');
    final goalByClient = groupBy(goalRows, 'client_id');
    final touchpointByClient = groupBy(touchpointRows, 'client_id');

    // Build models
    final clients = <Client>[];
    for (final c in clientsRows.cast<Map<String, dynamic>>()) {
      final id = c['id'] as String;

      final netWorth = (nwByClient[id] ?? const [])
          .map((p) => NetWorthPoint(date: (p['period'] ?? '') as String, value: (p['value'] ?? 0).toDouble()))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      final events = (evByClient[id] ?? const [])
          .map((e) => Event(
                id: e['id'] as String,
                date: (e['date'] as String),
                type: EventType.values.firstWhere(
                  (t) => t.name == (e['type'] as String),
                  orElse: () => EventType.other,
                ),
                description: (e['description'] ?? '') as String,
              ))
          .toList();

      final tasks = (taskByClient[id] ?? const [])
          .map((t) => Task(
                id: t['id'] as String,
                title: (t['title'] ?? '') as String,
                dueDate: (t['due_date'] ?? '') as String,
                status: TaskStatus.values.firstWhere(
                  (s) => s.name == (t['status'] as String),
                  orElse: () => TaskStatus.pending,
                ),
                clientName: t['client_name'] as String?,
                amount: (t['amount'] as num?)?.toDouble(),
                remark: t['remark'] as String?,
                closingDate: t['closing_date'] as String?,
                businessOpportunity: t['business_opportunity'] as String?,
                priority: TaskPriority.values.firstWhere(
                  (p) => p.name.toUpperCase() == ((t['priority'] ?? 'P1') as String),
                  orElse: () => TaskPriority.p1,
                ),
                assignedMfdUserId: t['assigned_mfd_user_id'] as String?,
              ))
          .toList();

      final goals = (goalByClient[id] ?? const [])
          .map((g) => Goal(
                id: g['id'] as String,
                clientId: g['client_id'] as String,
                name: (g['name'] ?? '') as String,
                type: g['type'] != null 
                    ? GoalType.values.firstWhere(
                        (t) => t.name == (g['type'] as String),
                        orElse: () => GoalType.other,
                      )
                    : GoalType.other,
                targetDate: g['target_date'] != null ? DateTime.parse(g['target_date'] as String) : DateTime.now(),
                targetAmount: (g['target_amount'] ?? 0).toDouble(),
                currentAmount: (g['current_amount'] as num?)?.toDouble(),
                notes: g['notes'] as String?,
                milestones: null, // TODO: Implement milestones if needed
              ))
          .toList();

      final touchpoints = (touchpointByClient[id] ?? const [])
          .map((tp) => Touchpoint(
                id: tp['id'] as String,
                clientId: tp['client_id'] as String,
                title: (tp['title'] ?? '') as String,
                date: tp['date'] != null ? DateTime.parse(tp['date'] as String) : DateTime.now(),
                type: (tp['type'] ?? '') as String,
                notes: tp['notes'] as String?,
                status: tp['status'] != null 
                    ? TouchpointStatus.values.firstWhere(
                        (s) => s.name == (tp['status'] as String),
                        orElse: () => TouchpointStatus.completed,
                      )
                    : TouchpointStatus.completed,
                tags: tp['tags'] != null ? List<String>.from(tp['tags']) : null,
                assignedMfdUserId: null, // This column doesn't exist in database
                dateHistory: null, // date_history column doesn't exist in database - loaded from cache instead
              ))
          .toList();

      final double sipAmount = _toDouble(c['sip_amount']);
      final double aumAmount = _toDouble(c['aum']);
      final bool zeroSipFlag = sipAmount <= 0;
      final bool zeroAumFlag = aumAmount <= 0;
      final bool noGoalsFlag = goals.isEmpty;

      clients.add(Client(
        id: id,
        name: ((c['name'] ?? '') as String).toUpperCase(),
        age: (c['age'] ?? 0) as int,
        riskProfile: (c['risk_profile'] ?? '') as String,
        area: c['area'] as String?,
        source: c['source'] as String?,
        sourcedBy: c['sourced_by'] as String?,
        hlv: (c['hlv'] as num?)?.toDouble(),
        mediclaimNeed: (c['mediclaim_need'] as num?)?.toDouble(),
        aadhaarNumber: c['aadhaar_number'] as String?,
        panNumber: c['pan_number'] as String?,
        dematAccountNumber: c['demat_account_number'] as String?,
        sipAmount: (c['sip_amount'] as num?)?.toDouble(),
        aum: (c['aum'] as num?)?.toDouble(),
        email: c['email'] as String?,
        phone: c['phone'] as String?,
        address: c['address'] as String?,
        dateOfBirth: (c['date_of_birth'] != null) ? DateTime.tryParse(c['date_of_birth'] as String) : null,
        newsletterOptIn: c['newsletter_opt_in'] as bool?,
        notes: c['notes'] as String?,
        gender: c['gender'] as String?,
        maritalStatus: c['marital_status'] as String?,
        occupation: c['occupation'] as String?,
        incomeGroup: c['income_group'] as String?,
        dependants: c['dependants'] as int?,
        investmentAge: c['investment_age'] as int?,
        assignedMfdUserId: c['assigned_mfd_user_id'] as String?,
        bestCallTime: c['best_call_time'] as String?,
        // Source Profile fields
        clientCreationYear: c['client_creation_year'] as int?,
        sourceDescription: c['source_description'] as String?,
        // Product Profile fields
        term: (c['term'] as num?)?.toDouble(),
        health: (c['health'] as num?)?.toDouble(),
        pa: (c['pa'] as num?)?.toDouble(),
        swpCorpus: (c['swp_corpus'] as num?)?.toDouble(),
        pmsAif: (c['pms_aif'] as num?)?.toDouble(),
        las: (c['las'] as num?)?.toDouble(),
        liPremium: (c['li_premium'] as num?)?.toDouble(),
        ulips: (c['ulips'] as num?)?.toDouble(),
        netWorthHistory: netWorth,
        events: events,
        tasks: tasks,
        goals: goals,
        touchpoints: touchpoints,
        zeroSip: zeroSipFlag,
        zeroAum: zeroAumFlag,
        noGoals: noGoalsFlag,
      ));
    }

    return clients;
    } catch (e, stackTrace) {
      print('Supabase: Error fetching clients: $e');
      print('Supabase: Stack trace: $stackTrace');
      
      // Return empty list on error - this will trigger fallback to mock data
      return [];
    }
  }

  Future<Client> getClient(String clientId) async {
    // Get current user
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    // Fetch single client
    final clientRow = await _client
        .from('clients')
        .select('id,name,age,risk_profile,area,source,sourced_by,hlv,mediclaim_need,aadhaar_number,pan_number,demat_account_number,sip_amount,aum,email,phone,address,date_of_birth,newsletter_opt_in,notes,gender,marital_status,occupation,income_group,dependants,investment_age,assigned_mfd_user_id,zero_sip,zero_aum,no_goals,best_call_time,client_creation_year,source_description,term,health,pa,swp_corpus,pms_aif,las,li_premium,ulips')
        .eq('id', clientId)
        .single();

    if (clientRow == null) {
      throw Exception('Client not found');
    }

    // Fetch related data for this client
    final netWorthRows = await _client
        .from('net_worth_points')
        .select('client_id, period, value')
        .eq('client_id', clientId);

    // Fetch events - handle schema mismatch gracefully
    List<Map<String, dynamic>> eventRows = [];
    try {
      eventRows = await _client
          .from('events')
          .select('id, client_id, date, type, description')
          .eq('client_id', clientId);
      if (eventRows is! List) eventRows = [];
    } catch (e) {
      print('BULLETPROOF: Could not fetch events for client (schema may differ): $e');
      // Continue without events - this is not critical for client retrieval
      eventRows = [];
    }

    final taskRows = await _client
        .from('tasks_new')
        .select('id, title, description, due_date, status, priority, is_all_day, is_carried_forward, carried_forward_from_date, created_at, updated_at, assigned_mfd_user_id')
        .eq('assigned_mfd_user_id', currentUser.id);

    // Fetch goals for this client
    final goalRows = await _client
        .from('goals')
        .select('id,client_id,name,type,target_date,target_amount,current_amount,notes,stage,timeline_group,target_year,parent_goal,icon,monthly_sip,target_age_range')
        .eq('client_id', clientId);

    // Build net worth history
    final netWorth = (netWorthRows is List ? netWorthRows : [])
        .map((p) => NetWorthPoint(date: (p['period'] ?? '') as String, value: (p['value'] ?? 0).toDouble()))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // Build events
    final events = (eventRows is List ? eventRows : [])
        .map((e) => Event(
              id: e['id'] as String,
              date: (e['date'] as String),
              type: EventType.values.firstWhere(
                (t) => t.name == (e['type'] as String),
                orElse: () => EventType.other,
              ),
              description: (e['description'] ?? '') as String,
            ))
        .toList();

    // Build tasks
    final tasks = (taskRows is List ? taskRows : [])
        .map((t) => Task(
              id: t['id'] as String,
              title: (t['title'] ?? '') as String,
              dueDate: (t['due_date'] ?? '') as String,
              status: TaskStatus.values.firstWhere(
                (s) => s.name == (t['status'] as String),
                orElse: () => TaskStatus.pending,
              ),
              clientName: t['client_name'] as String?,
              amount: (t['amount'] as num?)?.toDouble(),
              remark: t['remark'] as String?,
              closingDate: t['closing_date'] as String?,
              businessOpportunity: t['business_opportunity'] as String?,
              priority: TaskPriority.values.firstWhere(
                (p) => p.name.toUpperCase() == ((t['priority'] ?? 'P1') as String),
                orElse: () => TaskPriority.p1,
              ),
              assignedMfdUserId: t['assigned_mfd_user_id'] as String?,
            ))
        .toList();

    // Build goals
    final goals = (goalRows is List ? goalRows : [])
        .map((g) => Goal(
              id: g['id'] as String,
              clientId: g['client_id'] as String,
              name: (g['name'] ?? '') as String,
              type: g['type'] != null
                  ? GoalType.values.firstWhere(
                      (t) => t.name == (g['type'] as String),
                      orElse: () => GoalType.other,
                    )
                  : GoalType.other,
              targetDate: g['target_date'] != null ? DateTime.parse(g['target_date'] as String) : DateTime.now(),
              targetAmount: (g['target_amount'] ?? 0).toDouble(),
              currentAmount: (g['current_amount'] as num?)?.toDouble(),
              notes: g['notes'] as String?,
              stage: g['stage'] as String?,
              timelineGroup: g['timeline_group'] as String?,
              targetYear: g['target_year'] as int?,
              parentGoal: g['parent_goal'] as String?,
              icon: g['icon'] as String?,
              monthlySip: (g['monthly_sip'] as num?)?.toDouble(),
              targetAgeRange: g['target_age_range'] as String?,
            ))
        .toList();

    final double sipAmount = _toDouble(clientRow['sip_amount']);
    final double aumAmount = _toDouble(clientRow['aum']);
    final bool zeroSipFlag = sipAmount <= 0;
    final bool zeroAumFlag = aumAmount <= 0;
    final bool noGoalsFlag = goals.isEmpty;

    return Client(
      id: clientRow['id'] as String,
      name: ((clientRow['name'] ?? '') as String).toUpperCase(),
      age: (clientRow['age'] ?? 0) as int,
      riskProfile: (clientRow['risk_profile'] ?? '') as String,
      area: clientRow['area'] as String?,
      source: clientRow['source'] as String?,
      sourcedBy: clientRow['sourced_by'] as String?,
      hlv: (clientRow['hlv'] as num?)?.toDouble(),
      mediclaimNeed: (clientRow['mediclaim_need'] as num?)?.toDouble(),
      aadhaarNumber: clientRow['aadhaar_number'] as String?,
      panNumber: clientRow['pan_number'] as String?,
      dematAccountNumber: clientRow['demat_account_number'] as String?,
      sipAmount: (clientRow['sip_amount'] as num?)?.toDouble(),
      aum: (clientRow['aum'] as num?)?.toDouble(),
      email: clientRow['email'] as String?,
      phone: clientRow['phone'] as String?,
      address: clientRow['address'] as String?,
      dateOfBirth: (clientRow['date_of_birth'] != null) ? DateTime.tryParse(clientRow['date_of_birth'] as String) : null,
      newsletterOptIn: clientRow['newsletter_opt_in'] as bool?,
      // New fields
      notes: clientRow['notes'] as String?,
      gender: clientRow['gender'] as String?,
      maritalStatus: clientRow['marital_status'] as String?,
      occupation: clientRow['occupation'] as String?,
      incomeGroup: clientRow['income_group'] as String?,
      dependants: clientRow['dependants'] as int?,
      investmentAge: clientRow['investment_age'] as int?,
      assignedMfdUserId: clientRow['assigned_mfd_user_id'] as String?,
      bestCallTime: clientRow['best_call_time'] as String?, // Will be null if column doesn't exist
      // Source Profile fields
      clientCreationYear: clientRow['client_creation_year'] as int?,
      sourceDescription: clientRow['source_description'] as String?,
      // Product Profile fields
      term: (clientRow['term'] as num?)?.toDouble(),
      health: (clientRow['health'] as num?)?.toDouble(),
      pa: (clientRow['pa'] as num?)?.toDouble(),
      swpCorpus: (clientRow['swp_corpus'] as num?)?.toDouble(),
      pmsAif: (clientRow['pms_aif'] as num?)?.toDouble(),
      las: (clientRow['las'] as num?)?.toDouble(),
      liPremium: (clientRow['li_premium'] as num?)?.toDouble(),
      ulips: (clientRow['ulips'] as num?)?.toDouble(),
      netWorthHistory: netWorth,
      events: events,
      tasks: tasks,
      goals: goals,
      zeroSip: zeroSipFlag,
      zeroAum: zeroAumFlag,
      noGoals: noGoalsFlag,
    );
  }

  Future<String> addClient(Client client) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add clients');
      }
      
      print('BULLETPROOF: Adding client: ${client.name} (${client.email}) for user: ${currentUser.id}');
      
      // BULLETPROOF: Set assigned_mfd_user_id to current user to satisfy RLS policy
      // Use client.assignedMfdUserId if provided, otherwise use current user
      final assignedUserId = client.assignedMfdUserId ?? currentUser.id;
      final zeroSipFlag = client.zeroSip ?? ((client.sipAmount ?? 0) <= 0);
      final zeroAumFlag = client.zeroAum ?? ((client.aum ?? 0) <= 0);
      final noGoalsFlag = client.noGoals ?? (client.goals == null || client.goals!.isEmpty);
      
      final result = await _client.from('clients').upsert({
        'id': client.id,
        'name': client.name.toUpperCase(),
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
        // New fields
        'notes': client.notes,
        'gender': client.gender,
        'marital_status': client.maritalStatus,
        'occupation': client.occupation,
        'income_group': client.incomeGroup,
        'dependants': client.dependants,
        'investment_age': client.investmentAge,
        // BULLETPROOF: Set assigned_mfd_user_id to satisfy RLS policy
        'assigned_mfd_user_id': assignedUserId,
        'zero_sip': zeroSipFlag,
        'zero_aum': zeroAumFlag,
        'no_goals': noGoalsFlag,
        'best_call_time': client.bestCallTime,
        // Source Profile fields
        'client_creation_year': client.clientCreationYear,
        'source_description': client.sourceDescription,
        // Product Profile fields
        'term': client.term,
        'health': client.health,
        'pa': client.pa,
        'swp_corpus': client.swpCorpus,
        'pms_aif': client.pmsAif,
        'las': client.las,
        'li_premium': client.liPremium,
        'ulips': client.ulips,
      }).select('id').single();
      
      print('Client ${client.name} added successfully with ID: ${result['id']}');
      return result['id'] as String;
    } catch (e) {
      print('Error adding client ${client.name}: $e');
      rethrow;
    }
  }

  // FAST Batch import method for efficient large imports
  Future<Map<String, int>> batchImportClients(
    List<Client> clients, {
    int batchSize = 1000,
    Function(int current, int total)? onProgress,
  }) async {
    int successful = 0;
    int errors = 0;
    int duplicates = 0;
    
    print('🚀 Starting FAST batch import of ${clients.length} clients with batch size $batchSize');
    
    // Prepare all clients with unique IDs upfront
    final clientsWithIds = clients.asMap().entries.map((entry) {
      final index = entry.key;
      final client = entry.value;
      return client.id.isEmpty 
          ? client.copyWith(id: 'client_${DateTime.now().millisecondsSinceEpoch}_$index')
          : client;
    }).toList();
    
    // Process in large batches for maximum speed
    for (int i = 0; i < clientsWithIds.length; i += batchSize) {
      final batchEnd = (i + batchSize < clientsWithIds.length) ? i + batchSize : clientsWithIds.length;
      final batch = clientsWithIds.sublist(i, batchEnd);
      
      print('⚡ Processing batch ${(i ~/ batchSize) + 1}: clients ${i + 1}-$batchEnd (${batch.length} clients)');
      
      try {
        // Get current user for assignment
        final currentUser = _client.auth.currentUser;
        if (currentUser == null) {
          throw Exception('User must be authenticated for bulk import');
        }
        
        // Convert clients to map format for bulk upsert
        final clientMaps = batch.map((client) => {
          'id': client.id,
          'name': client.name.toUpperCase(),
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
        'best_call_time': client.bestCallTime,
        // Source Profile fields
        'client_creation_year': client.clientCreationYear,
        'source_description': client.sourceDescription,
        // Product Profile fields
        'term': client.term,
        'health': client.health,
        'pa': client.pa,
        'swp_corpus': client.swpCorpus,
        'pms_aif': client.pmsAif,
        'las': client.las,
        'li_premium': client.liPremium,
        'ulips': client.ulips,
        }).toList();
        
        // Use bulk upsert - handles duplicates automatically and is much faster
        final result = await _client.from('clients').upsert(clientMaps).select('id');
        
        successful += batch.length;
        print('✅ Batch ${(i ~/ batchSize) + 1} completed: ${batch.length} clients processed');
        
      } catch (e) {
        print('❌ Error processing batch ${(i ~/ batchSize) + 1}: $e');
        errors += batch.length;
      }
      
      // Update progress after each batch (not per client)
      onProgress?.call(batchEnd, clients.length);
      
      // Minimal delay only between batches
      if (batchEnd < clientsWithIds.length) {
        await Future.delayed(const Duration(milliseconds: 10));
      }
    }
    
    // Final progress update
    onProgress?.call(clients.length, clients.length);
    
    print('🎉 FAST Import completed: $successful successful, $duplicates duplicates, $errors errors');
    
    return {
      'successful': successful,
      'errors': errors,
      'duplicates': duplicates,
      'total': clients.length
    };
  }

  Future<void> updateClient(Client client) async {
    final zeroSip = client.zeroSip ?? ((client.sipAmount ?? 0) <= 0);
    final zeroAum = client.zeroAum ?? ((client.aum ?? 0) <= 0);
    final noGoals = client.noGoals ?? (client.goals == null || client.goals!.isEmpty);

    await _client.from('clients').update({
      'name': client.name.toUpperCase(),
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
      // New fields
      'notes': client.notes,
      'gender': client.gender,
      'marital_status': client.maritalStatus,
      'occupation': client.occupation,
      'income_group': client.incomeGroup,
      'dependants': client.dependants,
      'investment_age': client.investmentAge,
      'zero_sip': zeroSip,
      'zero_aum': zeroAum,
      'no_goals': noGoals,
      'best_call_time': client.bestCallTime,
      // Source Profile fields
      'client_creation_year': client.clientCreationYear,
      'source_description': client.sourceDescription,
      // Product Profile fields
      'term': client.term,
      'health': client.health,
      'pa': client.pa,
      'swp_corpus': client.swpCorpus,
      'pms_aif': client.pmsAif,
      'las': client.las,
      'li_premium': client.liPremium,
      'ulips': client.ulips,
    }).eq('id', client.id);
  }

  Future<void> deleteClient(String clientId) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to delete clients');
      }
      
      print('BULLETPROOF: Deleting client $clientId for user: ${currentUser.id}');
      
      // Delete client - cascade deletes will handle related records automatically
      // The database schema has ON DELETE CASCADE for related tables
      // We don't need to manually delete events, net_worth_points, etc.
      await _client.from('clients').delete().eq('id', clientId).eq('assigned_mfd_user_id', currentUser.id);
      
      print('BULLETPROOF: Successfully deleted client $clientId');
    } catch (e) {
      print('BULLETPROOF: Error deleting client $clientId: $e');
      // If error mentions events.client_id, it's likely a schema mismatch
      // Provide a clearer error message
      final errorStr = e.toString();
      if (errorStr.contains('events.client_id') || errorStr.contains('column') && errorStr.contains('does not exist')) {
        throw Exception('Database schema issue detected. The deletion may have partially succeeded. Please refresh and try again.');
      }
      rethrow;
    }
  }

  Future<int> deleteAllClients() async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, cannot delete all clients');
        throw Exception('Not authenticated');
      }
      
      print('BULLETPROOF: Deleting all clients for user: ${currentUser.id}');
      
      // Delete all clients assigned to current user (RLS will handle filtering)
      final response = await _client.from('clients').delete().neq('id', 'never-matches-this-id');
      
      print('BULLETPROOF: Delete all clients completed');
      return 1; // Return 1 for success
    } catch (e) {
      print('BULLETPROOF: Error deleting all clients: $e');
      rethrow;
    }
  }

  // ===== NCA CRUD OPERATIONS =====
  
  Future<List<NCA>> getNCAEntries({int limit = 2000, int offset = 0}) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty NCA list');
        return [];
      }
      
      print('BULLETPROOF: Fetching NCA entries for user: ${currentUser.id} (limit: $limit, offset: $offset)...');
      
      List<Map<String, dynamic>> allRows = [];
      int currentOffset = offset;
      const int batchSize = 1000; // Supabase's max per request
      bool hasMore = true;
      
      while (hasMore && allRows.length < limit) {
        final remainingLimit = (limit - allRows.length).clamp(0, batchSize);
        
        final rows = await _client
            .from('nca')
            .select('id,client_id,date,amount,month,process,product_type,task_type,task_description,task_medium,remark,closing_date,due_date,turnaround_time,product,notes,status,is_priority,calculated_priority,priority_reason,assigned_mfd_user_id,prospect_name,age_group,gender,marital_status,occupation,income_group,contact,area,source,source_description,dependants,sourced_by,conversion_date,tools_used')
            .order('date', ascending: false)
            .range(currentOffset, currentOffset + remainingLimit - 1);

        if (rows is! List || rows.isEmpty) {
          hasMore = false;
        } else {
          allRows.addAll(rows.cast<Map<String, dynamic>>());
          currentOffset += rows.length;
          
          if (rows.length < remainingLimit) {
            hasMore = false;
          }
        }
      }

      if (allRows.isEmpty) {
        print('Supabase: No NCA rows found, returning empty');
        return [];
      }
      
      final ncaEntries = allRows.map((r) => NCA(
        id: r['id'] as String,
        clientId: r['client_id'] as String,
        date: DateTime.parse(r['date'] as String),
        amount: (r['amount'] ?? 0).toDouble(),
        month: r['month'] as String?,
        process: r['process'] as String?,
        productType: r['product_type'] as String?,
        taskType: r['task_type'] as String?,
        taskDescription: r['task_description'] as String?,
        taskMedium: r['task_medium'] as String?,
        remark: r['remark'] as String?,
        closingDate: r['closing_date'] != null ? DateTime.parse(r['closing_date'] as String) : null,
        dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
        turnaroundTime: r['turnaround_time'] as int?,
        product: r['product'] as String?,
        notes: r['notes'] as String?,
        prospectName: r['prospect_name'] as String?,
        status: r['status'] != null
            ? NcaStatus.values.firstWhere(
                (t) => t.name == (r['status'] as String),
                orElse: () => NcaStatus.followup,
              )
            : null,
        isPriority: r['is_priority'] as bool? ?? false,
        calculatedPriority: r['calculated_priority'] as int?,
        priorityReason: r['priority_reason'] as String?,
        assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
        // New NCA fields
        ageGroup: r['age_group'] as String?,
        gender: r['gender'] as String?,
        maritalStatus: r['marital_status'] as String?,
        occupation: r['occupation'] as String?,
        incomeGroup: r['income_group'] as String?,
        contact: r['contact'] as String?,
        area: r['area'] as String?,
        source: r['source'] as String?,
        sourceDescription: r['source_description'] as String?,
        dependants: r['dependants'] as int?,
        sourcedBy: r['sourced_by'] as String?,
        conversionDate: r['conversion_date'] != null ? DateTime.parse(r['conversion_date'] as String) : null,
        toolsUsed: r['tools_used'] != null ? List<String>.from(r['tools_used'] as List) : null,
      )).toList();
      
      print('BULLETPROOF: Successfully fetched ${ncaEntries.length} NCA entries for user ${currentUser.id} (requested: $limit)');
      return ncaEntries;
    } catch (e) {
      print('Supabase: Error fetching NCA entries with priority columns: $e');
      // If priority columns don't exist, fall back to query without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        final rows = await _client
            .from('nca')
            .select('id,client_id,date,amount,month,process,product_type,task_type,task_description,task_medium,remark,closing_date,due_date,turnaround_time,product,notes,assigned_mfd_user_id,prospect_name,age_group,gender,marital_status,occupation,income_group,contact,area,source,source_description,dependants,sourced_by,conversion_date,tools_used')
            .order('date', ascending: false);
        
        if (rows is! List) return [];
        return rows.map((r) => NCA(
          id: r['id'] as String,
          clientId: r['client_id'] as String,
          date: DateTime.parse(r['date'] as String),
          amount: (r['amount'] ?? 0).toDouble(),
          month: r['month'] as String?,
          process: r['process'] as String?,
          productType: r['product_type'] as String?,
          taskType: r['task_type'] as String?,
          taskDescription: r['task_description'] as String?,
          taskMedium: r['task_medium'] as String?,
          remark: r['remark'] as String?,
          closingDate: r['closing_date'] != null ? DateTime.parse(r['closing_date'] as String) : null,
          dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
          turnaroundTime: r['turnaround_time'] as int?,
          product: r['product'] as String?,
          notes: r['notes'] as String?,
          prospectName: r['prospect_name'] as String?,
          status: null, // Default to null when column doesn't exist
          isPriority: false, // Default to false when column doesn't exist
          calculatedPriority: 50, // Default medium priority
          priorityReason: null,
          assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
          // New NCA fields
          ageGroup: r['age_group'] as String?,
          gender: r['gender'] as String?,
          maritalStatus: r['marital_status'] as String?,
          occupation: r['occupation'] as String?,
          incomeGroup: r['income_group'] as String?,
          contact: r['contact'] as String?,
          area: r['area'] as String?,
          source: r['source'] as String?,
          sourceDescription: r['source_description'] as String?,
          dependants: r['dependants'] as int?,
          sourcedBy: r['sourced_by'] as String?,
          conversionDate: r['conversion_date'] != null ? DateTime.parse(r['conversion_date'] as String) : null,
          toolsUsed: r['tools_used'] != null ? List<String>.from(r['tools_used'] as List) : null,
        )).toList();
      }
      return [];
    }
  }

  Future<String> addNCAEntry(NCA nca) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add NCA entries');
      }
      
      print('BULLETPROOF: Adding NCA entry for client: ${nca.clientId} by user: ${currentUser.id}');
      
      // CRITICAL: Set assigned_mfd_user_id explicitly to ensure sync works
      // Use the value from NCA if provided, otherwise use current user ID
      final assignedUserId = nca.assignedMfdUserId ?? currentUser.id;
      print('BULLETPROOF: Setting assigned_mfd_user_id to: $assignedUserId');
      
      final result = await _client.from('nca').insert({
      'id': nca.id,
      'client_id': nca.clientId,
      'date': nca.date.toIso8601String(),
      'amount': nca.amount,
      'month': nca.month,
      'process': nca.process,
      'product_type': nca.productType,
      'task_type': nca.taskType,
      'task_description': nca.taskDescription,
      'task_medium': nca.taskMedium,
      'remark': nca.remark,
      'closing_date': nca.closingDate?.toIso8601String(),
      'due_date': nca.dueDate?.toIso8601String(),
      'turnaround_time': nca.turnaroundTime,
      'product': nca.product,
      'notes': nca.notes,
        'prospect_name': nca.prospectName,
      'status': nca.status?.name,
      'is_priority': nca.isPriority ?? false,
      'calculated_priority': nca.calculatedPriority ?? 50,
      'priority_reason': nca.priorityReason,
      // New NCA fields
      'age_group': nca.ageGroup,
      'gender': nca.gender,
      'marital_status': nca.maritalStatus,
      'occupation': nca.occupation,
      'income_group': nca.incomeGroup,
      'contact': nca.contact,
      'area': nca.area,
      'source': nca.source,
      'source_description': nca.sourceDescription,
      'dependants': nca.dependants,
      'sourced_by': nca.sourcedBy,
      'conversion_date': nca.conversionDate?.toIso8601String(),
      'tools_used': nca.toolsUsed,
      // CRITICAL: Set assigned_mfd_user_id explicitly for sync to work
      'assigned_mfd_user_id': assignedUserId,
    }).select('id').single();
    
    print('BULLETPROOF: NCA entry added successfully with ID: ${result['id']}');
    return result['id'] as String;
    } catch (e) {
      print('BULLETPROOF: Error adding NCA entry: $e');
      // If priority columns don't exist, fall back to insert without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        final result = await _client.from('nca').insert({
          'id': nca.id,
          'client_id': nca.clientId,
          'date': nca.date.toIso8601String(),
          'amount': nca.amount,
          'month': nca.month,
          'process': nca.process,
          'product_type': nca.productType,
          'task_type': nca.taskType,
          'task_description': nca.taskDescription,
          'task_medium': nca.taskMedium,
          'remark': nca.remark,
          'closing_date': nca.closingDate?.toIso8601String(),
          'due_date': nca.dueDate?.toIso8601String(),
          'turnaround_time': nca.turnaroundTime,
          'product': nca.product,
          'notes': nca.notes,
          'prospect_name': nca.prospectName,
          'status': nca.status?.name,
          // New NCA fields
          'age_group': nca.ageGroup,
          'gender': nca.gender,
          'marital_status': nca.maritalStatus,
          'occupation': nca.occupation,
          'income_group': nca.incomeGroup,
          'contact': nca.contact,
          'area': nca.area,
          'source': nca.source,
          'source_description': nca.sourceDescription,
          'dependants': nca.dependants,
          'sourced_by': nca.sourcedBy,
          'conversion_date': nca.conversionDate?.toIso8601String(),
          'tools_used': nca.toolsUsed,
        }).select('id').single();
        
        print('BULLETPROOF: NCA entry added successfully with ID: ${result['id']} (fallback)');
        return result['id'] as String;
      }
      rethrow;
    }
  }

  Future<void> updateNCAEntry(NCA nca) async {
    // Auto-calc turnaround_time if closing_date present (define outside try-catch)
    int? tatDays;
    if (nca.closingDate != null) {
      tatDays = nca.closingDate!.difference(nca.date).inDays;
      if (tatDays < 0) tatDays = 0;
    }

    try {
      print('Supabase: Updating NCA entry with ID: ${nca.id}');
      print('Supabase: NCA clientId: ${nca.clientId}');
      
      // Verify the NCA entry exists before updating
      final existingEntry = await _client
          .from('nca')
          .select('id, client_id')
          .eq('id', nca.id)
          .maybeSingle();
      
      if (existingEntry == null) {
        throw Exception('NCA entry with ID ${nca.id} not found');
      }
      
      print('Supabase: Found existing NCA entry, proceeding with update');

      // Try with priority columns first
      final result = await _client.from('nca').update({
        'client_id': nca.clientId,
        'date': nca.date.toIso8601String(),
        'amount': nca.amount,
        'month': nca.month,
        'process': nca.process,
        'product_type': nca.productType,
        'task_type': nca.taskType,
        'task_description': nca.taskDescription,
        'task_medium': nca.taskMedium,
        'remark': nca.remark,
        'closing_date': nca.closingDate?.toIso8601String(),
        'due_date': nca.dueDate?.toIso8601String(),
        'turnaround_time': tatDays,
        'product': nca.product,
        'notes': nca.notes,
        'prospect_name': nca.prospectName,
        'status': nca.status?.name,
        'is_priority': nca.isPriority ?? false,
        'calculated_priority': nca.calculatedPriority ?? 50,
        'priority_reason': nca.priorityReason,
        // New NCA fields
        'age_group': nca.ageGroup,
        'gender': nca.gender,
        'marital_status': nca.maritalStatus,
        'occupation': nca.occupation,
        'income_group': nca.incomeGroup,
        'contact': nca.contact,
        'area': nca.area,
        'source': nca.source,
        'source_description': nca.sourceDescription,
        'dependants': nca.dependants,
        'sourced_by': nca.sourcedBy,
        'conversion_date': nca.conversionDate?.toIso8601String(),
        'tools_used': nca.toolsUsed,
      }).eq('id', nca.id).select();
      
      if (result == null || (result is List && result.isEmpty)) {
        throw Exception('NCA update failed - no rows affected');
      }
      
      print('Supabase: Successfully updated NCA entry with ID: ${nca.id}');
      
    } catch (e) {
      print('Supabase: Error updating NCA with priority columns: $e');
      
      // If priority columns don't exist, fall back to update without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        print('Supabase: Falling back to update without priority columns');
        
        final result = await _client.from('nca').update({
          'client_id': nca.clientId,
          'date': nca.date.toIso8601String(),
          'amount': nca.amount,
          'month': nca.month,
          'process': nca.process,
          'product_type': nca.productType,
          'task_type': nca.taskType,
          'task_description': nca.taskDescription,
          'task_medium': nca.taskMedium,
          'remark': nca.remark,
          'closing_date': nca.closingDate?.toIso8601String(),
          'due_date': nca.dueDate?.toIso8601String(),
          'turnaround_time': tatDays,
          'product': nca.product,
          'notes': nca.notes,
          'prospect_name': nca.prospectName,
          'status': nca.status?.name,
          // New NCA fields
          'age_group': nca.ageGroup,
          'gender': nca.gender,
          'marital_status': nca.maritalStatus,
          'occupation': nca.occupation,
          'income_group': nca.incomeGroup,
          'contact': nca.contact,
          'area': nca.area,
          'source': nca.source,
          'source_description': nca.sourceDescription,
          'dependants': nca.dependants,
          'sourced_by': nca.sourcedBy,
          'conversion_date': nca.conversionDate?.toIso8601String(),
          'tools_used': nca.toolsUsed,
        }).eq('id', nca.id).select();
        
        if (result == null || (result is List && result.isEmpty)) {
          throw Exception('NCA update failed - no rows affected');
        }
        
        print('Supabase: Successfully updated NCA entry (fallback) with ID: ${nca.id}');
      } else {
        print('Supabase: Fatal error updating NCA: $e');
        rethrow;
      }
    }
  }

  Future<void> deleteNCAEntry(String ncaId) async {
    await _client.from('nca').delete().eq('id', ncaId);
  }

  /// Verify that an NCA entry was updated correctly
  Future<bool> verifyNCAUpdate(String ncaId, Map<String, dynamic> expectedValues) async {
    try {
      final result = await _client
          .from('nca')
          .select()
          .eq('id', ncaId)
          .single();
      
      if (result == null) {
        print('NCA Verification: Entry not found');
        return false;
      }
      
      // Check key fields
      for (final entry in expectedValues.entries) {
        if (result[entry.key] != entry.value) {
          print('NCA Verification: Field ${entry.key} mismatch. Expected: ${entry.value}, Got: ${result[entry.key]}');
          return false;
        }
      }
      
      print('NCA Verification: All fields match expected values');
      return true;
    } catch (e) {
      print('NCA Verification: Error verifying update: $e');
      return false;
    }
  }

  // ===== EBU CRUD OPERATIONS =====
  
  Future<List<EBU>> getEBUEntries({int limit = 2000, int offset = 0}) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty EBU list');
        return [];
      }
      
      print('BULLETPROOF: Fetching EBU entries for user: ${currentUser.id} (limit: $limit, offset: $offset)...');
      
      List<Map<String, dynamic>> allRows = [];
      int currentOffset = offset;
      const int batchSize = 1000; // Supabase's max per request
      bool hasMore = true;
      
      while (hasMore && allRows.length < limit) {
        final remainingLimit = (limit - allRows.length).clamp(0, batchSize);
        
        // Try with priority columns first
        final rows = await _client
            .from('ebu')
            .select('id,client_id,date,amount,month,process,task_medium,task_sub_type,task_type,task_description,remark,closing_date,due_date,business_opportunity_opened,business_opportunity_type,status,product,notes,is_priority,calculated_priority,priority_reason,assigned_mfd_user_id')
            .order('date', ascending: false)
            .range(currentOffset, currentOffset + remainingLimit - 1);

        if (rows is! List || rows.isEmpty) {
          hasMore = false;
        } else {
          allRows.addAll(rows.cast<Map<String, dynamic>>());
          currentOffset += rows.length;
          
          if (rows.length < remainingLimit) {
            hasMore = false;
          }
        }
      }

      if (allRows.isEmpty) {
        print('Supabase: No EBU rows found, returning empty');
        return [];
      }
      
      final ebuEntries = allRows.map((r) => EBU(
        id: r['id'] as String,
        clientId: r['client_id'] as String,
        date: DateTime.parse(r['date'] as String),
        amount: (r['amount'] ?? 0).toDouble(),
        month: r['month'] as String?,
        process: r['process'] as String?,
        taskMedium: r['task_medium'] as String?,
        taskSubType: r['task_sub_type'] as String?,
        taskType: r['task_type'] as String?,
        taskDescription: r['task_description'] as String?,
        remark: r['remark'] as String?,
        closingDate: r['closing_date'] != null ? DateTime.parse(r['closing_date'] as String) : null,
        dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
        businessOpportunityOpened: r['business_opportunity_opened'] as bool?,
        businessOpportunityType: r['business_opportunity_type'] != null 
            ? BusinessOpportunity.values.firstWhere(
                (t) => t.name == (r['business_opportunity_type'] as String),
                orElse: () => BusinessOpportunity.other,
              )
            : null,
        status: r['status'] != null
            ? EbuStatus.values.firstWhere(
                (t) => t.name == (r['status'] as String),
                orElse: () => EbuStatus.followup,
              )
            : null,
        product: r['product'] as String?,
        notes: r['notes'] as String?,
        isPriority: r['is_priority'] as bool? ?? false,
        calculatedPriority: r['calculated_priority'] as int?,
        priorityReason: r['priority_reason'] as String?,
        assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
      )).toList();
      
      print('BULLETPROOF: Successfully fetched ${ebuEntries.length} EBU entries for user ${currentUser.id} (requested: $limit)');
      return ebuEntries;
    } catch (e) {
      print('Supabase: Error fetching EBU entries with priority columns: $e');
      // If priority columns don't exist, fall back to query without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        final rows = await _client
            .from('ebu')
            .select('id,client_id,date,amount,month,process,task_medium,task_sub_type,task_type,task_description,remark,closing_date,due_date,business_opportunity_opened,business_opportunity_type,status,product,notes,assigned_mfd_user_id')
            .order('date', ascending: false);
        
        if (rows is! List) return [];
        return rows.map((r) => EBU(
          id: r['id'] as String,
          clientId: r['client_id'] as String,
          date: DateTime.parse(r['date'] as String),
          amount: (r['amount'] ?? 0).toDouble(),
          month: r['month'] as String?,
          process: r['process'] as String?,
          taskMedium: r['task_medium'] as String?,
          taskSubType: r['task_sub_type'] as String?,
          taskType: r['task_type'] as String?,
          taskDescription: r['task_description'] as String?,
          remark: r['remark'] as String?,
          closingDate: r['closing_date'] != null ? DateTime.parse(r['closing_date'] as String) : null,
          dueDate: r['closing_date'] != null ? DateTime.parse(r['closing_date'] as String) : null,
          businessOpportunityOpened: r['business_opportunity_opened'] as bool?,
          businessOpportunityType: r['business_opportunity_type'] != null 
              ? BusinessOpportunity.values.firstWhere(
                  (t) => t.name == (r['business_opportunity_type'] as String),
                  orElse: () => BusinessOpportunity.other,
                )
              : null,
          status: r['status'] != null
              ? EbuStatus.values.firstWhere(
                  (t) => t.name == (r['status'] as String),
                  orElse: () => EbuStatus.followup,
                )
              : null,
          product: r['product'] as String?,
          notes: r['notes'] as String?,
          isPriority: false, // Default to false when column doesn't exist
          calculatedPriority: 50, // Default medium priority
          priorityReason: null,
          assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
        )).toList();
      }
      rethrow;
    }
  }

  Future<String> addEBUEntry(EBU ebu) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add EBU entries');
      }
      
      print('BULLETPROOF: Adding EBU entry for client: ${ebu.clientId} by user: ${currentUser.id}');
      
      // Try with priority columns first
      final result = await _client.from('ebu').insert({
        'id': ebu.id,
        'client_id': ebu.clientId,
        'date': ebu.date.toIso8601String(),
        'amount': ebu.amount,
        'month': ebu.month,
        'process': ebu.process,
        'task_medium': ebu.taskMedium,
        'task_sub_type': ebu.taskSubType,
        'task_type': ebu.taskType,
        'task_description': ebu.taskDescription,
        'remark': ebu.remark,
        'closing_date': ebu.closingDate?.toIso8601String(),
        'due_date': ebu.dueDate?.toIso8601String(),
        'business_opportunity_opened': ebu.businessOpportunityOpened,
        'business_opportunity_type': ebu.businessOpportunityType?.name,
        'status': ebu.status?.name,
        'product': ebu.product,
        'notes': ebu.notes,
        'is_priority': ebu.isPriority ?? false,
        'calculated_priority': ebu.calculatedPriority ?? 50,
        'priority_reason': ebu.priorityReason,
        // BULLETPROOF: Let the trigger handle assignment
        // Do NOT set assigned_mfd_user_id here - let the trigger do it
      }).select('id').single();
      
      print('BULLETPROOF: EBU entry added successfully with ID: ${result['id']}');
      return result['id'] as String;
    } catch (e) {
      // If priority columns don't exist, fall back to insert without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        final result = await _client.from('ebu').insert({
          'id': ebu.id,
          'client_id': ebu.clientId,
          'date': ebu.date.toIso8601String(),
          'amount': ebu.amount,
          'month': ebu.month,
          'process': ebu.process,
          'task_medium': ebu.taskMedium,
          'task_sub_type': ebu.taskSubType,
          'task_type': ebu.taskType,
          'task_description': ebu.taskDescription,
          'remark': ebu.remark,
          'closing_date': ebu.closingDate?.toIso8601String(),
          'due_date': ebu.dueDate?.toIso8601String(),
          'business_opportunity_opened': ebu.businessOpportunityOpened,
          'business_opportunity_type': ebu.businessOpportunityType?.name,
          'status': ebu.status?.name,
          'product': ebu.product,
          'notes': ebu.notes,
        }).select('id').single();
        
        print('BULLETPROOF: EBU entry added successfully (fallback) with ID: ${result['id']}');
        return result['id'] as String;
      }
      print('BULLETPROOF: Error adding EBU entry: $e');
      rethrow;
    }
  }

  Future<void> updateEBUEntry(EBU ebu) async {
    try {
      // Try with priority columns first
      await _client.from('ebu').update({
        'client_id': ebu.clientId,
        'date': ebu.date.toIso8601String(),
        'amount': ebu.amount,
        'month': ebu.month,
        'process': ebu.process,
        'task_medium': ebu.taskMedium,
        'task_sub_type': ebu.taskSubType,
        'task_type': ebu.taskType,
        'task_description': ebu.taskDescription,
        'remark': ebu.remark,
        'closing_date': ebu.closingDate?.toIso8601String(),
        'due_date': ebu.dueDate?.toIso8601String(),
        'business_opportunity_opened': ebu.businessOpportunityOpened,
        'business_opportunity_type': ebu.businessOpportunityType?.name,
        'status': ebu.status?.name,
        'product': ebu.product,
        'notes': ebu.notes,
        'is_priority': ebu.isPriority ?? false,
        'calculated_priority': ebu.calculatedPriority ?? 50,
        'priority_reason': ebu.priorityReason,
      }).eq('id', ebu.id);
    } catch (e) {
      // If priority columns don't exist, fall back to update without them
      if (e.toString().contains('is_priority') || e.toString().contains('calculated_priority') || e.toString().contains('42703')) {
        await _client.from('ebu').update({
          'client_id': ebu.clientId,
          'date': ebu.date.toIso8601String(),
          'amount': ebu.amount,
          'month': ebu.month,
          'process': ebu.process,
          'task_medium': ebu.taskMedium,
          'task_sub_type': ebu.taskSubType,
          'task_type': ebu.taskType,
          'task_description': ebu.taskDescription,
          'remark': ebu.remark,
          'closing_date': ebu.closingDate?.toIso8601String(),
          'due_date': ebu.dueDate?.toIso8601String(),
          'business_opportunity_opened': ebu.businessOpportunityOpened,
          'business_opportunity_type': ebu.businessOpportunityType?.name,
          'status': ebu.status?.name,
          'product': ebu.product,
          'notes': ebu.notes,
        }).eq('id', ebu.id);
      } else {
        rethrow;
      }
    }
  }

  Future<void> deleteEBUEntry(String ebuId) async {
    await _client.from('ebu').delete().eq('id', ebuId);
  }

  // ===== TASK CRUD OPERATIONS =====
  
  Future<List<Task>> getAllTasks() async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty task list');
        return [];
      }
      
      print('BULLETPROOF: Fetching tasks for user: ${currentUser.id}');
      
      // Use tasks_new table - that's the actual table name!
      final rows = await _client
          .from('tasks_new')
          .select('id, title, description, due_date, status, priority, is_all_day, is_carried_forward, carried_forward_from_date, created_at, updated_at, assigned_mfd_user_id')
          .order('due_date', ascending: true);

    if (rows is! List) return [];
    return rows.map((r) => Task(
      id: r['id'] as String,
      title: (r['title'] ?? '') as String,
      dueDate: (r['due_date'] ?? '') as String,
      status: TaskStatus.values.firstWhere(
        (s) => s.name == (r['status'] as String? ?? 'pending'),
        orElse: () => TaskStatus.pending,
      ),
      clientName: null, // tasks_new doesn't have client_name
      amount: null, // tasks_new doesn't have amount
      remark: r['description'] as String?, // Map description to remark
      closingDate: null, // tasks_new doesn't have closing_date
      businessOpportunity: null, // tasks_new doesn't have business_opportunity
      priority: TaskPriority.values.firstWhere(
        (p) => p.name.toLowerCase() == ((r['priority'] ?? 'normal') as String).toLowerCase(),
        orElse: () => TaskPriority.p1,
      ),
      assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
      isCompleted: false, // tasks_new uses status instead of is_completed
      completedAt: null,
    )).toList();
    } catch (e) {
      print('BULLETPROOF: Error fetching tasks: $e');
      return [];
    }
  }
  
  Future<String> addTask(Task task, String clientId) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add tasks');
      }
      
      print('BULLETPROOF: Adding task: ${task.title} for client: $clientId by user: ${currentUser.id}');
      
      // BULLETPROOF: Generate unique ID to prevent duplicate key constraint violations
      String uniqueTaskId = task.id;
      try {
        // First, try to insert with the original ID
        final result = await _client.from('tasks_new').insert({
          'id': task.id,
          'title': task.title,
          'description': task.remark, // Map remark to description
          'due_date': task.dueDate,
          'status': task.status.name,
          'priority': task.priority.name.toUpperCase() == 'P0' || task.priority.name.toUpperCase() == 'P1' ? 'priority' : 'normal',
          // Note: 'time' column removed - not present in tasks_new table schema
          'is_all_day': false,
          'assigned_mfd_user_id': currentUser.id, // CRITICAL: Assign to current MFD user
        }).select('id').single();
        
        print('BULLETPROOF: Task added successfully with ID: ${result['id']}');
        return result['id'] as String;
      } catch (e) {
        // If duplicate key error, generate a new unique ID and try again
        if (e.toString().contains('duplicate key value violates unique constraint')) {
          print('BULLETPROOF: Duplicate key detected, generating new unique ID');
          const uuid = Uuid();
          uniqueTaskId = 'task_${uuid.v4()}';
          
          final result = await _client.from('tasks_new').insert({
            'id': uniqueTaskId,
            'title': task.title,
            'description': task.remark, // Map remark to description
            'due_date': task.dueDate,
            'status': task.status.name,
            'priority': task.priority.name.toUpperCase() == 'P0' || task.priority.name.toUpperCase() == 'P1' ? 'priority' : 'normal',
            // Note: 'time' column removed - not present in tasks_new table schema
            'is_all_day': false,
            'assigned_mfd_user_id': currentUser.id, // CRITICAL: Assign to current MFD user
          }).select('id').single();
          
          print('BULLETPROOF: Task added successfully with new unique ID: ${result['id']}');
          return result['id'] as String;
        } else {
          // Re-throw if it's not a duplicate key error
          rethrow;
        }
      }
    } catch (e) {
      print('BULLETPROOF: Error adding task: $e');
      rethrow;
    }
  }

  Future<void> updateTask(Task task) async {
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    final updateData = {
      'title': task.title,
      'due_date': task.dueDate,
      'status': task.status.name,
      'priority': task.priority.name.toUpperCase() == 'P0' || task.priority.name.toUpperCase() == 'P1' ? 'priority' : 'normal',
      'description': task.remark, // Map remark to description field
    };

    // Update in tasks_new table (matching addTask - only include fields that exist in schema)
    await _client
        .from('tasks_new')
        .update(updateData)
        .eq('id', task.id)
        .eq('assigned_mfd_user_id', currentUser.id);
  }

  Future<void> deleteTask(String taskId) async {
    await _client.from('tasks_new').delete().eq('id', taskId);
  }

  // ===== PRIORITY TASKS CRUD OPERATIONS =====
  
  Future<List<PriorityTask>> getAllPriorityTasks() async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty priority task list');
        return [];
      }
      
      print('BULLETPROOF: Fetching priority tasks for user: ${currentUser.id}');
      
      final rows = await _client
          .from('priority_tasks')
          .select('id, title, description, due_date, status, priority, task_type, source_id, client_id, client_name, amount, remark, created_at, updated_at, assigned_mfd_user_id')
          .order('priority', ascending: true)
          .order('created_at', ascending: false);

      if (rows is! List) return [];
      return rows.map((r) => PriorityTask(
        id: r['id'] as String,
        title: (r['title'] ?? '') as String,
        description: r['description'] as String?,
        dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
        status: PriorityTaskStatus.values.firstWhere(
          (s) => s.name == (r['status'] as String),
          orElse: () => PriorityTaskStatus.pending,
        ),
        priority: TaskPriority.values.firstWhere(
          (p) => p.name.toUpperCase() == ((r['priority'] ?? 'P1') as String),
          orElse: () => TaskPriority.p1,
        ),
        taskType: PriorityTaskType.values.firstWhere(
          (t) => t.name == (r['task_type'] as String),
          orElse: () => PriorityTaskType.daily,
        ),
        sourceId: r['source_id'] as String?,
        clientId: r['client_id'] as String?,
        clientName: r['client_name'] as String?,
        amount: (r['amount'] as num?)?.toDouble(),
        remark: r['remark'] as String?,
        createdAt: r['created_at'] != null ? DateTime.parse(r['created_at'] as String) : null,
        updatedAt: r['updated_at'] != null ? DateTime.parse(r['updated_at'] as String) : null,
        assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
      )).toList();
    } catch (e) {
      print('BULLETPROOF: Error fetching priority tasks: $e');
      return [];
    }
  }
  
  Future<String> addPriorityTask(PriorityTask priorityTask) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add priority tasks');
      }
      
      print('BULLETPROOF: Adding priority task: ${priorityTask.title} by user: ${currentUser.id}');
      
      // BULLETPROOF: Generate unique ID to prevent duplicate key constraint violations
      try {
        // First, try to insert with the original ID
        final result = await _client.from('priority_tasks').insert({
          'id': priorityTask.id,
          'title': priorityTask.title,
          'description': priorityTask.description,
          'due_date': priorityTask.dueDate?.toIso8601String().split('T')[0],
          'status': priorityTask.status.name,
          'priority': priorityTask.priority.name.toUpperCase(),
          'task_type': priorityTask.taskType.name,
          'source_id': priorityTask.sourceId,
          'client_id': priorityTask.clientId,
          'client_name': priorityTask.clientName,
          'amount': priorityTask.amount,
          'remark': priorityTask.remark,
          'assigned_mfd_user_id': currentUser.id, // CRITICAL: Assign to current MFD user
        }).select('id').single();
        
        print('BULLETPROOF: Priority task added successfully with ID: ${result['id']}');
        return result['id'] as String;
      } catch (e) {
        // If duplicate key error, generate a new unique ID and try again
        if (e.toString().contains('duplicate key value violates unique constraint')) {
          print('BULLETPROOF: Duplicate key detected for priority task, generating new unique ID');
          const uuid = Uuid();
          final uniqueId = 'priority_task_${uuid.v4()}';
          
          final result = await _client.from('priority_tasks').insert({
            'id': uniqueId,
            'title': priorityTask.title,
            'description': priorityTask.description,
            'due_date': priorityTask.dueDate?.toIso8601String().split('T')[0],
            'status': priorityTask.status.name,
            'priority': priorityTask.priority.name.toUpperCase(),
            'task_type': priorityTask.taskType.name,
            'source_id': priorityTask.sourceId,
            'client_id': priorityTask.clientId,
            'client_name': priorityTask.clientName,
            'amount': priorityTask.amount,
            'remark': priorityTask.remark,
            'assigned_mfd_user_id': currentUser.id, // CRITICAL: Assign to current MFD user
          }).select('id').single();
          
          print('BULLETPROOF: Priority task added successfully with new unique ID: ${result['id']}');
          return result['id'] as String;
        } else {
          // Re-throw if it's not a duplicate key error
          rethrow;
        }
      }
    } catch (e) {
      print('BULLETPROOF: Error adding priority task: $e');
      rethrow;
    }
  }

  Future<void> updatePriorityTask(PriorityTask priorityTask) async {
    await _client.from('priority_tasks').update({
      'title': priorityTask.title,
      'description': priorityTask.description,
      'due_date': priorityTask.dueDate?.toIso8601String().split('T')[0],
      'status': priorityTask.status.name,
      'priority': priorityTask.priority.name.toUpperCase(),
      'task_type': priorityTask.taskType.name,
      'source_id': priorityTask.sourceId,
      'client_id': priorityTask.clientId,
      'client_name': priorityTask.clientName,
      'amount': priorityTask.amount,
      'remark': priorityTask.remark,
    }).eq('id', priorityTask.id);
  }

  Future<void> deletePriorityTask(String priorityTaskId) async {
    await _client.from('priority_tasks').delete().eq('id', priorityTaskId);
  }

  // ===== GOALS CRUD OPERATIONS =====
  
  Future<List<Goal>> getGoals() async {
    final rows = await _client
        .from('goals')
        .select('id,client_id,name,type,target_date,target_amount,current_amount,notes,stage,timeline_group,target_year,parent_goal,icon,monthly_sip,target_age_range')
        .order('target_date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => Goal(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      name: (r['name'] ?? '') as String,
      type: r['type'] != null 
          ? GoalType.values.firstWhere(
              (t) => t.name == (r['type'] as String),
              orElse: () => GoalType.other,
            )
          : GoalType.other,
      targetDate: r['target_date'] != null ? DateTime.parse(r['target_date'] as String) : DateTime.now(),
      targetAmount: (r['target_amount'] ?? 0).toDouble(),
      currentAmount: (r['current_amount'] as num?)?.toDouble(),
      notes: r['notes'] as String?,
      milestones: null, // TODO: Implement milestones if needed
      stage: r['stage'] as String?,
      timelineGroup: r['timeline_group'] as String?,
      targetYear: (r['target_year'] as num?)?.toInt(),
      parentGoal: r['parent_goal'] as String?,
      icon: r['icon'] as String?,
      monthlySip: (r['monthly_sip'] as num?)?.toDouble(),
      targetAgeRange: r['target_age_range'] as String?,
    )).toList();
  }

  Future<List<Goal>> getClientGoals(String clientId) async {
    final rows = await _client
        .from('goals')
        .select('id,client_id,name,type,target_date,target_amount,current_amount,notes,stage,timeline_group,target_year,parent_goal,icon,monthly_sip,target_age_range')
        .eq('client_id', clientId)
        .order('target_date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => Goal(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      name: (r['name'] ?? '') as String,
      type: r['type'] != null 
          ? GoalType.values.firstWhere(
              (t) => t.name == (r['type'] as String),
              orElse: () => GoalType.other,
            )
          : GoalType.other,
      targetDate: r['target_date'] != null ? DateTime.parse(r['target_date'] as String) : DateTime.now(),
      targetAmount: (r['target_amount'] ?? 0).toDouble(),
      currentAmount: (r['current_amount'] as num?)?.toDouble(),
      notes: r['notes'] as String?,
      milestones: null, // TODO: Implement milestones if needed
      stage: r['stage'] as String?,
      timelineGroup: r['timeline_group'] as String?,
      targetYear: (r['target_year'] as num?)?.toInt(),
      parentGoal: r['parent_goal'] as String?,
      icon: r['icon'] as String?,
      monthlySip: (r['monthly_sip'] as num?)?.toDouble(),
      targetAgeRange: r['target_age_range'] as String?,
    )).toList();
  }

  Future<String> addGoal(Goal goal) async {
    final result = await _client.from('goals').insert({
      'id': goal.id,
      'client_id': goal.clientId,
      'name': goal.name,
      'type': goal.type.name,
      'target_date': goal.targetDate.toIso8601String(),
      'target_amount': goal.targetAmount,
      'current_amount': goal.currentAmount,
      'notes': goal.notes,
      'stage': goal.stage,
      'timeline_group': goal.timelineGroup,
      'target_year': goal.targetYear,
      'parent_goal': goal.parentGoal,
      'icon': goal.icon,
      'monthly_sip': goal.monthlySip,
      'target_age_range': goal.targetAgeRange,
    }).select('id').single();
    
    return result['id'] as String;
  }

  Future<void> updateGoal(Goal goal) async {
    await _client.from('goals').update({
      'name': goal.name,
      'type': goal.type.name,
      'target_date': goal.targetDate.toIso8601String(),
      'target_amount': goal.targetAmount,
      'current_amount': goal.currentAmount,
      'notes': goal.notes,
      'stage': goal.stage,
      'timeline_group': goal.timelineGroup,
      'target_year': goal.targetYear,
      'parent_goal': goal.parentGoal,
      'icon': goal.icon,
      'monthly_sip': goal.monthlySip,
      'target_age_range': goal.targetAgeRange,
    }).eq('id', goal.id);
  }

  Future<Goal?> getGoal(String goalId) async {
    try {
      final result = await _client
          .from('goals')
          .select('id,client_id,name,type,target_date,target_amount,current_amount,notes,stage,timeline_group,target_year,parent_goal,icon,monthly_sip,target_age_range')
          .eq('id', goalId)
          .maybeSingle();

      if (result == null) return null;

      return Goal(
        id: result['id'] as String,
        clientId: result['client_id'] as String,
        name: (result['name'] ?? '') as String,
        type: result['type'] != null 
            ? GoalType.values.firstWhere(
                (t) => t.name == (result['type'] as String),
                orElse: () => GoalType.other,
              )
            : GoalType.other,
        targetDate: result['target_date'] != null ? DateTime.parse(result['target_date'] as String) : DateTime.now(),
        targetAmount: (result['target_amount'] ?? 0).toDouble(),
        currentAmount: (result['current_amount'] as num?)?.toDouble(),
        notes: result['notes'] as String?,
        milestones: null, // TODO: Implement milestones if needed
        stage: result['stage'] as String?,
        timelineGroup: result['timeline_group'] as String?,
        targetYear: (result['target_year'] as num?)?.toInt(),
        parentGoal: result['parent_goal'] as String?,
        icon: result['icon'] as String?,
        monthlySip: (result['monthly_sip'] as num?)?.toDouble(),
        targetAgeRange: result['target_age_range'] as String?,
      );
    } catch (e) {
      print('Error getting goal: $e');
      return null;
    }
  }

  Future<void> deleteGoal(String goalId) async {
    await _client.from('goals').delete().eq('id', goalId);
  }

  // ===== MFD GOALS CRUD OPERATIONS =====
  
  Future<List<MfdGoal>> getMfdGoals() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        return [];
      }
      
      final rows = await _client
          .from('mfd_goals')
          .select('id, name, description, category, time_to_execute, target_value, status, assigned_mfd_user_id, created_at, completed_at, notes')
          .eq('assigned_mfd_user_id', currentUser.id)
          .order('time_to_execute', ascending: true);
      
      if (rows is! List) return [];
      return rows.map((r) => MfdGoal(
        id: r['id'] as String,
        name: (r['name'] ?? '') as String,
        description: (r['description'] ?? '') as String,
        category: (r['category'] ?? '') as String,
        timeToExecute: r['time_to_execute'] != null ? DateTime.parse(r['time_to_execute'] as String) : DateTime.now(),
        targetValue: (r['target_value'] as num?)?.toDouble(),
        status: r['status'] != null 
            ? MfdGoalStatus.values.firstWhere(
                (s) => s.name == (r['status'] as String),
                orElse: () => MfdGoalStatus.pending,
              )
            : MfdGoalStatus.pending,
        assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
        createdAt: r['created_at'] != null ? DateTime.parse(r['created_at'] as String) : null,
        completedAt: r['completed_at'] != null ? DateTime.parse(r['completed_at'] as String) : null,
        notes: r['notes'] as String?,
      )).toList();
    } catch (e) {
      print('Error fetching MFD goals: $e');
      return [];
    }
  }
  
  Future<String> addMfdGoal(MfdGoal goal) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to add MFD goals');
      }
      
      final result = await _client.from('mfd_goals').insert({
        'id': goal.id,
        'name': goal.name,
        'description': goal.description,
        'category': goal.category,
        'time_to_execute': goal.timeToExecute.toIso8601String(),
        'target_value': goal.targetValue,
        'status': goal.status.name,
        'assigned_mfd_user_id': currentUser.id,
        'notes': goal.notes,
      }).select('id').single();
      
      return result['id'] as String;
    } catch (e) {
      print('Error adding MFD goal: $e');
      rethrow;
    }
  }
  
  Future<void> updateMfdGoal(MfdGoal goal) async {
    try {
      await _client.from('mfd_goals').update({
        'name': goal.name,
        'description': goal.description,
        'category': goal.category,
        'time_to_execute': goal.timeToExecute.toIso8601String(),
        'target_value': goal.targetValue,
        'status': goal.status.name,
        'notes': goal.notes,
        if (goal.status == MfdGoalStatus.completed && goal.completedAt != null)
          'completed_at': goal.completedAt!.toIso8601String(),
      }).eq('id', goal.id);
    } catch (e) {
      print('Error updating MFD goal: $e');
      rethrow;
    }
  }
  
  Future<void> deleteMfdGoal(String goalId) async {
    try {
      await _client.from('mfd_goals').delete().eq('id', goalId);
    } catch (e) {
      print('Error deleting MFD goal: $e');
      rethrow;
    }
  }
  
  Future<void> completeMfdGoal(String goalId) async {
    try {
      await _client.from('mfd_goals').update({
        'status': MfdGoalStatus.completed.name,
        'completed_at': DateTime.now().toIso8601String(),
      }).eq('id', goalId);
    } catch (e) {
      print('Error completing MFD goal: $e');
      rethrow;
    }
  }

  // ===== INSURANCE CRUD OPERATIONS =====
  
  Future<List<Insurance>> getInsurance() async {
    final rows = await _client
        .from('insurance')
        .select('id,client_id,type,policy_number,premium,premium_frequency,start_date,end_date,sum_assured,company,nominee')
        .order('start_date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => Insurance(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      type: (r['type'] ?? '') as String,
      policyNumber: (r['policy_number'] ?? '') as String,
      premium: (r['premium'] ?? 0).toDouble(),
      premiumFrequency: (r['premium_frequency'] ?? '') as String,
      startDate: DateTime.parse(r['start_date'] as String),
      endDate: DateTime.parse(r['end_date'] as String),
      sumAssured: (r['sum_assured'] ?? 0).toDouble(),
      company: r['company'] as String?,
      nominee: r['nominee'] as String?,
    )).toList();
  }

  Future<List<Insurance>> getClientInsurances(String clientId) async {
    final rows = await _client
        .from('insurance')
        .select('id,client_id,type,policy_number,premium,premium_frequency,start_date,end_date,sum_assured,company,nominee')
        .eq('client_id', clientId)
        .order('start_date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => Insurance(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      type: (r['type'] ?? '') as String,
      policyNumber: (r['policy_number'] ?? '') as String,
      premium: (r['premium'] ?? 0).toDouble(),
      premiumFrequency: (r['premium_frequency'] ?? '') as String,
      startDate: DateTime.parse(r['start_date'] as String),
      endDate: DateTime.parse(r['end_date'] as String),
      sumAssured: (r['sum_assured'] ?? 0).toDouble(),
      company: r['company'] as String?,
      nominee: r['nominee'] as String?,
    )).toList();
  }

  // ===== DAILY TASKS CRUD OPERATIONS =====
  
  Future<List<DailyTask>> getDailyTasks(DateTime date, {bool includeDeleted = false}) async {
    try {
      print('Supabase: Fetching Daily Tasks for date: ${date.toIso8601String().split('T')[0]} (includeDeleted: $includeDeleted)');
      
      // Try to select date_history, but if column doesn't exist, select without it
      var query = _client
          .from('daily_tasks')
          .select('id,title,time,is_completed,notes,priority,carried_forward,due_date,task_date,created_at,updated_at')
          .eq('task_date', date.toIso8601String().split('T')[0]);
      
      // Filter out soft-deleted tasks unless explicitly requested
      if (!includeDeleted) {
        query = query.eq('is_deleted', false);
      }
      
      final rows = await query.order('time', ascending: true);

      if (rows is! List) {
        print('Supabase: Daily Tasks rows is not a List, returning empty');
        return <DailyTask>[];
      }
      
      final dailyTasks = (rows as List).map((r) {
        // Use task_date if due_date is null, otherwise use due_date
        final dateStr = r['due_date'] as String? ?? r['task_date'] as String?;
        final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;
        
        // Handle date_history gracefully - it may not exist in the database yet
        List<Map<String, dynamic>>? dateHistory;
        try {
          if (r.containsKey('date_history') && r['date_history'] != null) {
            final historyData = r['date_history'];
            if (historyData is List) {
              dateHistory = historyData.map((e) => e as Map<String, dynamic>).toList();
            }
          }
        } catch (e) {
          // Column doesn't exist or can't be parsed, set to null
          dateHistory = null;
        }
        
        return DailyTask(
          id: r['id'] as String,
          title: (r['title'] ?? '') as String,
          time: (r['time'] ?? '09:00') as String,
          isCompleted: (r['is_completed'] ?? false) as bool,
          notes: r['notes'] as String?,
          priority: TaskPriority.values.firstWhere(
            (p) => p.index == (r['priority'] ?? 0),
            orElse: () => TaskPriority.p1,
          ),
          carriedForward: (r['carried_forward'] ?? false) as bool,
          dueDate: parsedDate,
          dateHistory: dateHistory,
        );
      }).toList();
      
      print('Supabase: Successfully fetched ${dailyTasks.length} Daily Tasks (filtered by is_deleted = ${!includeDeleted ? "false" : "any"})');
      return dailyTasks;
    } catch (e) {
      print('Supabase: Error fetching Daily Tasks: $e');
      return <DailyTask>[];
    }
  }

  Future<String> addDailyTask(DailyTask task, DateTime date) async {
    try {
      print('Supabase: Adding Daily Task: ${task.title}');
      
      // Get current user ID for RLS
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to add daily tasks');
      }
      
      final result = await _client.from('daily_tasks').insert({
        'id': task.id,
        'title': task.title,
        'time': task.time,
        'is_completed': task.isCompleted,
        'notes': task.notes,
        'priority': task.priority.index,
        'carried_forward': task.carriedForward ?? false,
        'task_date': date.toIso8601String().split('T')[0],
        'due_date': task.dueDate?.toIso8601String().split('T')[0] ?? date.toIso8601String().split('T')[0], // Use task due date or fallback to task date
        'user_id': currentUser.id, // Add user_id for RLS
        'is_deleted': false, // Explicitly set as not deleted
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).select('id').single();
      
      print('Supabase: Successfully added Daily Task with ID: ${result['id']}');
      return result['id'] as String;
    } catch (e) {
      print('Supabase: Error adding Daily Task: $e');
      rethrow;
    }
  }

  Future<void> updateDailyTask(DailyTask task) async {
    try {
      print('Supabase: Updating Daily Task: ${task.id}');
      
      await _client.from('daily_tasks').update({
        'title': task.title,
        'time': task.time,
        'is_completed': task.isCompleted,
        'notes': task.notes,
        'priority': task.priority.index,
        'carried_forward': task.carriedForward ?? false,
        'due_date': task.dueDate?.toIso8601String().split('T')[0],
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', task.id);
      
      print('Supabase: Successfully updated Daily Task: ${task.id}');
    } catch (e) {
      print('Supabase: Error updating Daily Task: $e');
      rethrow;
    }
  }

  Future<void> updateDailyTaskDate(String taskId, DateTime newDate, {bool? carriedForward, bool? resetCompletion, List<Map<String, dynamic>>? dateHistory}) async {
    try {
      print('Supabase: Updating Daily Task date for ID: $taskId to ${newDate.toIso8601String().split('T')[0]}');
      print('Supabase: CRITICAL - Only updating task with ID: $taskId');
      
      final updateData = <String, dynamic>{
        'task_date': newDate.toIso8601String().split('T')[0],
        'due_date': newDate.toIso8601String().split('T')[0], // Also update due_date
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      // Optionally mark as carried forward
      if (carriedForward != null) {
        updateData['carried_forward'] = carriedForward;
      }
      
      // Optionally reset completion status
      if (resetCompletion == true) {
        updateData['is_completed'] = false;
      }
      
      // CRITICAL: Use .eq('id', taskId) to ensure only ONE task is updated
      final result = await _client
          .from('daily_tasks')
          .update(updateData)
          .eq('id', taskId)
          .select();
      
      print('Supabase: Update result for task $taskId: ${result != null ? "SUCCESS" : "FAILED"}');
      if (result != null && result is List) {
        print('Supabase: Updated ${result.length} row(s) (should be 1)');
        if (result.length != 1) {
          print('Supabase: WARNING - Updated ${result.length} rows instead of 1 for task $taskId');
        }
      }
      
      print('Supabase: Successfully updated Daily Task date: $taskId → ${newDate.toIso8601String().split('T')[0]}');
    } catch (e) {
      print('Supabase: Error updating Daily Task date: $e');
      rethrow;
    }
  }

  Future<void> softDeleteDailyTask(String taskId) async {
    try {
      print('Supabase: Soft deleting Daily Task: $taskId');
      
      final now = DateTime.now().toIso8601String();
      final result = await _client
          .from('daily_tasks')
          .update({
            'is_deleted': true,
            'deleted_at': now,
            'updated_at': now,
          })
          .eq('id', taskId)
          .select();
      
      if (result == null || (result is List && result.isEmpty)) {
        print('Supabase WARNING: Soft delete returned empty result - task may not exist or RLS blocking: $taskId');
        throw Exception('Failed to soft delete task - check RLS policies');
      } else {
        print('Supabase: Successfully soft deleted Daily Task: $taskId');
      }
    } catch (e) {
      print('Supabase: Error soft deleting Daily Task: $e');
      rethrow;
    }
  }

  Future<void> restoreDailyTask(String taskId) async {
    try {
      print('Supabase: Restoring Daily Task: $taskId');
      
      final now = DateTime.now().toIso8601String();
      final result = await _client
          .from('daily_tasks')
          .update({
            'is_deleted': false,
            'deleted_at': null,
            'updated_at': now,
          })
          .eq('id', taskId)
          .select();
      
      if (result == null || (result is List && result.isEmpty)) {
        print('Supabase WARNING: Restore returned empty result - task may not exist or RLS blocking: $taskId');
        throw Exception('Failed to restore task - check RLS policies');
      } else {
        print('Supabase: Successfully restored Daily Task: $taskId');
      }
    } catch (e) {
      print('Supabase: Error restoring Daily Task: $e');
      rethrow;
    }
  }

  Future<void> deleteDailyTask(String taskId) async {
    try {
      print('Supabase: Permanently deleting Daily Task: $taskId');
      
      await _client.from('daily_tasks').delete().eq('id', taskId);
      
      print('Supabase: Successfully permanently deleted Daily Task: $taskId');
    } catch (e) {
      print('Supabase: Error permanently deleting Daily Task: $e');
      rethrow;
    }
  }

  Future<List<DailyTask>> getDeletedDailyTasks() async {
    try {
      print('Supabase: Fetching deleted Daily Tasks from recycle bin');
      
      final rows = await _client
          .from('daily_tasks')
          .select('id,title,time,is_completed,notes,priority,carried_forward,task_date,due_date,deleted_at')
          .eq('is_deleted', true)
          .order('deleted_at', ascending: false);

      if (rows is! List) {
        print('Supabase: Deleted Daily Tasks rows is not a List, returning empty');
        return <DailyTask>[];
      }
      
      final deletedTasks = (rows as List).map((r) => DailyTask(
        id: r['id'] as String,
        title: (r['title'] ?? '') as String,
        time: (r['time'] ?? '09:00') as String,
        isCompleted: (r['is_completed'] ?? false) as bool,
        notes: r['notes'] as String?,
        priority: TaskPriority.values.firstWhere(
          (p) => p.index == (r['priority'] ?? 0),
          orElse: () => TaskPriority.p1,
        ),
        carriedForward: (r['carried_forward'] ?? false) as bool,
        dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
      )).toList();
      
      print('Supabase: Successfully fetched ${deletedTasks.length} deleted Daily Tasks');
      return deletedTasks;
    } catch (e) {
      print('Supabase: Error fetching deleted Daily Tasks: $e');
      return <DailyTask>[];
    }
  }

  Future<void> saveDailyTasks(List<DailyTask> tasks, DateTime date) async {
    try {
      print('Supabase: Saving ${tasks.length} Daily Tasks for date: ${date.toIso8601String().split('T')[0]}');
      
      // First, delete existing tasks for this date
      await _client.from('daily_tasks').delete().eq('task_date', date.toIso8601String().split('T')[0]);
      
      // Then insert all tasks
      if (tasks.isNotEmpty) {
        // Get current user ID for RLS
        final currentUser = _client.auth.currentUser;
        if (currentUser == null) {
          throw Exception('User must be authenticated to save daily tasks');
        }
        
        final taskData = tasks.map((task) => {
          'id': task.id,
          'title': task.title,
          'time': task.time,
          'is_completed': task.isCompleted,
          'notes': task.notes,
          'priority': task.priority.index,
          'carried_forward': task.carriedForward ?? false,
          'task_date': date.toIso8601String().split('T')[0],
          'due_date': task.dueDate?.toIso8601String().split('T')[0] ?? date.toIso8601String().split('T')[0], // Use task due date or fallback to task date
          'user_id': currentUser.id, // Add user_id for RLS
          'is_deleted': false, // Explicitly set as not deleted
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        }).toList();
        
        await _client.from('daily_tasks').insert(taskData);
      }
      
      print('Supabase: Successfully saved ${tasks.length} Daily Tasks');
    } catch (e) {
      print('Supabase: Error saving Daily Tasks: $e');
      rethrow;
    }
  }

  // ===== MFD PROFILE OPERATIONS =====
  
  /// Save or update MFD profile
  Future<void> saveMfdProfile(Map<String, dynamic> profileData) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      print('Supabase: Saving MFD profile for user: ${currentUser.id}');

      // Check if profile exists
      final existingProfile = await _client
          .from('mfds')
          .select('id')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (existingProfile != null) {
        // Update existing profile
        await _client
            .from('mfds')
            .update({
              ...profileData,
              'user_id': currentUser.id,
            })
            .eq('user_id', currentUser.id);
        print('Supabase: Updated MFD profile successfully');
      } else {
        // Create new profile
        await _client
            .from('mfds')
            .insert({
              ...profileData,
              'user_id': currentUser.id,
              'created_at': DateTime.now().toIso8601String(),
            });
        print('Supabase: Created new MFD profile successfully');
      }
    } catch (e) {
      print('Supabase: Error saving MFD profile: $e');
      rethrow;
    }
  }

  /// Get MFD profile for current user
  Future<Map<String, dynamic>?> getMfdProfile() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('Supabase: No authenticated user, returning null profile');
        return null;
      }

      print('Supabase: Fetching MFD profile for user: ${currentUser.id}');

      final response = await _client
          .from('mfds')
          .select('*')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (response != null) {
        print('Supabase: Found MFD profile');
        return response;
      } else {
        print('Supabase: No MFD profile found');
        return null;
      }
    } catch (e) {
      print('Supabase: Error fetching MFD profile: $e');
      return null;
    }
  }

  /// Universal profile image upload - works on both Web and Mobile
  Future<String> uploadProfileImage(XFile image) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final fileName = 'profile_${currentUser.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = fileName;

      print('Supabase: Uploading profile image: $filePath');

      // Try to create and use the 'avatars' bucket
      try {
        // First, try to create the bucket if it doesn't exist
        await _createBucketIfNotExists('avatars');
        
        final storage = _client.storage.from('avatars');
        
        if (kIsWeb) {
          // Flutter Web → upload as bytes
          final bytes = await image.readAsBytes();
          await storage.uploadBinary(filePath, bytes);
        } else {
          // Mobile (iOS/Android) → upload as File
          final file = File(image.path);
          await storage.upload(filePath, file);
        }

        // Get public URL
        final publicUrl = storage.getPublicUrl(filePath);
        print('✅ Profile image uploaded successfully to bucket "avatars": $publicUrl');
        return publicUrl;
      } catch (e) {
        print('❌ Failed to upload to storage, falling back to base64: $e');
        
        // Fallback: Convert image to base64 and store in database
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        final dataUrl = 'data:image/jpeg;base64,$base64String';
        
        print('✅ Profile image converted to base64 (${base64String.length} chars)');
        return dataUrl;
      }
    } catch (e) {
      print('❌ Error uploading profile image: $e');
      rethrow;
    }
  }

  /// Create a storage bucket if it doesn't exist
  Future<void> _createBucketIfNotExists(String bucketName) async {
    try {
      // Try to get bucket info to check if it exists
      await _client.storage.from(bucketName).list();
      print('✅ Bucket "$bucketName" already exists');
    } catch (e) {
      print('📦 Bucket "$bucketName" does not exist, attempting to create...');
      try {
        // Note: Bucket creation typically requires admin privileges
        // This is a fallback attempt - in production, buckets should be created via Supabase dashboard
        await _client.storage.createBucket(bucketName, BucketOptions(
          public: true,
          allowedMimeTypes: ['image/jpeg', 'image/png', 'image/gif', 'image/webp'],
          fileSizeLimit: '5242880', // 5MB limit as string
        ));
        print('✅ Successfully created bucket "$bucketName"');
      } catch (createError) {
        print('❌ Failed to create bucket "$bucketName": $createError');
        // Don't rethrow here - let the main upload method handle the fallback
      }
    }
  }

  /// Check if MFD profile is complete
  Future<bool> isMfdProfileComplete() async {
    try {
      final profile = await getMfdProfile();
      if (profile == null) return false;
      
      // Check if all required fields are present (using existing mfds table schema)
      final requiredFields = ['name', 'email', 'phone'];
      for (final field in requiredFields) {
        if (profile[field] == null || profile[field].toString().isEmpty) {
          return false;
        }
      }
      
      // Check if profile is active
      return profile['is_active'] == true;
    } catch (e) {
      print('Supabase: Error checking profile completeness: $e');
      return false;
    }
  }

  // ===== NCA COMPLETION OPERATIONS =====
  
  /// Update NCA completion status
  Future<void> updateNcaCompletion(String ncaId, bool isCompleted) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      print('Supabase: Updating NCA completion status for NCA: $ncaId, completed: $isCompleted');

      final updateData = {
        'status': isCompleted ? 'closed_by_self' : 'active',
        'closing_date': isCompleted ? DateTime.now().toIso8601String() : null,
      };

      await _client
          .from('nca')
          .update(updateData)
          .eq('id', ncaId);

      print('Supabase: Successfully updated NCA completion status');
    } catch (e) {
      print('Supabase: Error updating NCA completion status: $e');
      rethrow;
    }
  }

  // ===== DIARY NOTES CRUD OPERATIONS =====
  
  Future<List<DiaryNote>> getDiaryNotes({bool includeDeleted = false}) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('BULLETPROOF: No authenticated user, returning empty diary notes list');
        return [];
      }
      
      print('Supabase: Fetching Diary Notes for user: ${currentUser.id} (includeDeleted: $includeDeleted)...');
      
      var query = _client
          .from('diary_notes')
          .select('id,title,content,category,created_at,updated_at,tags,is_important,assigned_mfd_user_id')
          .eq('assigned_mfd_user_id', currentUser.id);  // BULLETPROOF: Filter by current user
      
      // Filter by is_deleted flag
      if (includeDeleted) {
        query = query.eq('is_deleted', true);  // Only fetch deleted notes (for recycle bin)
      } else {
        query = query.eq('is_deleted', false);  // Only fetch active notes
      }
      
      final rows = await query.order('created_at', ascending: false);

      if (rows is! List) {
        print('Supabase: Diary Notes rows is not a List, returning empty');
        return <DiaryNote>[];
      }
      
      final diaryNotes = (rows as List).map((r) => DiaryNote(
        id: r['id'] as String,
        title: (r['title'] ?? '') as String,
        content: (r['content'] ?? '') as String,
        category: (r['category'] ?? 'Quick') as String,
        createdAt: DateTime.parse(r['created_at'] as String),
        updatedAt: r['updated_at'] != null ? DateTime.parse(r['updated_at'] as String) : null,
        tags: r['tags'] != null ? List<String>.from(r['tags']) : null,
        isImportant: r['is_important'] as bool?,
      )).toList();
      
      print('Supabase: Successfully fetched ${diaryNotes.length} Diary Notes for MFD: ${currentUser.id}');
      return diaryNotes;
    } catch (e) {
      print('Supabase: Error fetching Diary Notes: $e');
      return <DiaryNote>[];
    }
  }

  Future<String> addDiaryNote(DiaryNote note) async {
    try {
      print('Supabase: Adding Diary Note: ${note.title}');
      
      // Get current user ID from auth
      final userId = _client.auth.currentUser?.id;
      if (userId == null) {
        throw Exception('User not authenticated - cannot add note');
      }
      
      final result = await _client.from('diary_notes').insert({
        'id': note.id,
        'title': note.title,
        'content': note.content,
        'category': note.category,
        'created_at': note.createdAt.toIso8601String(),
        'updated_at': note.updatedAt?.toIso8601String(),
        'tags': note.tags,
        'is_important': note.isImportant ?? false,
        'user_id': userId,  // Add user_id for RLS
        'assigned_mfd_user_id': userId,  // BULLETPROOF: Set assigned_mfd_user_id for proper isolation
        'is_deleted': false,  // Explicitly set as not deleted
        'deleted_at': null,   // No deletion timestamp
      }).select('id').single();
      
      print('Supabase: Successfully added Diary Note with ID: ${result['id']} for user: $userId');
      return result['id'] as String;
    } catch (e) {
      print('Supabase: Error adding Diary Note: $e');
      rethrow;
    }
  }

  Future<void> updateDiaryNote(DiaryNote note) async {
    try {
      print('Supabase: Updating Diary Note: ${note.id}');
      
      await _client.from('diary_notes').update({
        'title': note.title,
        'content': note.content,
        'category': note.category,
        'updated_at': DateTime.now().toIso8601String(),
        'tags': note.tags,
        'is_important': note.isImportant ?? false,
      }).eq('id', note.id);
      
      print('Supabase: Successfully updated Diary Note: ${note.id}');
    } catch (e) {
      print('Supabase: Error updating Diary Note: $e');
      rethrow;
    }
  }

  Future<void> deleteDiaryNote(String noteId) async {
    try {
      print('Supabase: Soft deleting Diary Note with ID: $noteId (setting is_deleted = true, deleted_at = now)');
      
      // Soft delete: Set is_deleted = true and deleted_at = now
      final now = DateTime.now().toIso8601String();
      final result = await _client
          .from('diary_notes')
          .update({
            'is_deleted': true,
            'deleted_at': now,
            'updated_at': now,
          })
          .eq('id', noteId)
          .select();
      
      if (result == null || (result is List && result.isEmpty)) {
        print('Supabase WARNING: Soft delete returned empty result - note may not exist or RLS policy blocking: $noteId');
        print('Supabase: This could be due to:');
        print('  1. Note does not exist');
        print('  2. RLS policy blocking UPDATE (check user_id matches auth.uid())');
        print('  3. Missing user_id column in diary_notes table');
        throw Exception('Failed to soft delete note - check RLS policies and user_id column');
      } else {
        print('Supabase: Successfully soft deleted Diary Note: $noteId. Updated ${(result as List).length} row(s)');
        print('Supabase: Soft deleted data: $result');
      }
    } catch (e) {
      print('Supabase ERROR: Failed to soft delete Diary Note $noteId: $e');
      rethrow;
    }
  }

  // ===== TOUCHPOINTS CRUD OPERATIONS =====
  
  Future<List<Touchpoint>> getTouchpoints({int limit = 1000, int offset = 0}) async {
    try {
      print('Supabase: Fetching Touchpoints (limit: $limit, offset: $offset)...');
      
      final rows = await _client
          .from('touchpoints')
          .select('id,client_id,title,date,type,notes,status,created_at')
          .order('date', ascending: false)
          .range(offset, offset + limit - 1);

      if (rows is! List) {
        print('Supabase: Touchpoint rows is not a List, returning empty');
        return <Touchpoint>[];
      }
      
      final touchpoints = (rows as List).map((r) => Touchpoint(
        id: r['id'] as String,
        clientId: r['client_id'] as String,
        title: (r['title'] ?? '') as String,
        date: DateTime.parse(r['date'] as String),
        type: (r['type'] ?? 'other') as String,
        notes: r['notes'] as String?,
        status: r['status'] != null
            ? TouchpointStatus.values.firstWhere(
                (s) => s.name == (r['status'] as String),
                orElse: () => TouchpointStatus.scheduled,
              )
            : TouchpointStatus.scheduled,
        tags: null, // tags column doesn't exist in database
        assignedMfdUserId: null, // This column doesn't exist in database
        createdAt: r['created_at'] != null ? DateTime.parse(r['created_at'] as String) : null,
        dateHistory: null, // date_history column doesn't exist in database - loaded from cache instead
      )).toList();
      
      print('Supabase: Successfully fetched ${touchpoints.length} Touchpoints');
      return touchpoints;
    } catch (e) {
      print('Supabase: Error fetching Touchpoints: $e');
      return <Touchpoint>[];
    }
  }

  // Alias for getAllTouchpoints
  Future<List<Touchpoint>> getAllTouchpoints() async {
    return getTouchpoints();
  }

  Future<List<Touchpoint>> getClientTouchpoints(String clientId) async {
    final rows = await _client
        .from('touchpoints')
        .select('id,client_id,title,date,type,notes,status,created_at')
        .eq('client_id', clientId)
        .order('date', ascending: false);

    if (rows is! List) return <Touchpoint>[];
    return (rows as List).map((r) => Touchpoint(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      title: (r['title'] ?? '') as String,
      date: DateTime.parse(r['date'] as String),
      type: (r['type'] ?? 'other') as String,
      notes: r['notes'] as String?,
      status: r['status'] != null
          ? TouchpointStatus.values.firstWhere(
              (s) => s.name == (r['status'] as String),
              orElse: () => TouchpointStatus.scheduled,
            )
          : TouchpointStatus.scheduled,
      tags: null, // tags column doesn't exist in database
      createdAt: r['created_at'] != null ? DateTime.parse(r['created_at'] as String) : null,
      dateHistory: null, // date_history column doesn't exist in database - loaded from cache instead
    )).toList();
  }

  // ===== TOUCHPOINT CRUD OPERATIONS =====
  
  Future<String> addTouchpoint(Touchpoint touchpoint) async {
    try {
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('BULLETPROOF: User must be authenticated to add touchpoints');
      }
      
      print('BULLETPROOF: Adding touchpoint: ${touchpoint.title} for client: ${touchpoint.clientId} by user: ${currentUser.id}');
      
      final result = await _client.from('touchpoints').insert({
        'id': touchpoint.id,
        'client_id': touchpoint.clientId,
        'title': touchpoint.title,
        'date': touchpoint.date.toIso8601String(),
        'type': touchpoint.type,
        'notes': touchpoint.notes,
        'status': touchpoint.status?.name,
        // BULLETPROOF: Trigger will set assigned_mfd_user_id = auth.uid()
        // Do NOT set it here to ensure trigger works
      }).select('id').single();
      
      print('BULLETPROOF: Touchpoint added successfully with ID: ${result['id']}');
      return result['id'] as String;
    } catch (e) {
      print('BULLETPROOF: Error adding touchpoint: $e');
      rethrow;
    }
  }

  Future<void> updateTouchpoint(Touchpoint touchpoint) async {
    // Only update fields that exist in the database
    final updateData = <String, dynamic>{
      'title': touchpoint.title,
      'date': touchpoint.date.toIso8601String(),
      'type': touchpoint.type,
      'notes': touchpoint.notes,
      'status': touchpoint.status?.name,
      // date_history column doesn't exist in database - stored in cache instead
      // Don't include updated_at - let the database trigger handle it if it exists
      // 'tags': touchpoint.tags, // tags column doesn't exist in database
    };
    
    await _client.from('touchpoints').update(updateData).eq('id', touchpoint.id);
  }

  Future<void> deleteClientTouchpoint(String clientId, String touchpointId) async {
    await _client.from('touchpoints').delete().eq('id', touchpointId);
  }

  // ===== MEETINGS CRUD OPERATIONS =====
  
  Future<List<Meeting>> getClientMeetings(String clientId) async {
    try {
      final rows = await _client
          .from('meetings')
          .select('id,client_id,summary,date,created_at,notes,assigned_mfd_user_id,source_type,title,raw_transcript,recording_duration,audio_file_path,updated_at')
          .eq('client_id', clientId)
          .order('date', ascending: false);
      
      if (rows is! List || rows.isEmpty) {
        return [];
      }
      
      return rows.map((r) {
        final sourceTypeValue = r['source_type'];
        final sourceType = (sourceTypeValue != null && sourceTypeValue is String)
            ? sourceTypeValue as String
            : 'text';
        
        return Meeting(
          id: r['id'] as String,
          clientId: r['client_id'] as String,
          summary: r['summary'] as String,
          date: DateTime.parse(r['date'] as String),
          createdAt: r['created_at'] == null
              ? DateTime.now()
              : DateTime.parse(r['created_at'] as String),
          notes: r['notes'] as String?,
          assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
          sourceType: sourceType,
          title: r['title'] as String?,
          rawTranscript: r['raw_transcript'] as String?,
          recordingDuration: r['recording_duration'] as int?,
          audioFilePath: r['audio_file_path'] as String?,
          updatedAt: r['updated_at'] != null ? DateTime.parse(r['updated_at'] as String) : null,
        );
      }).toList();
    } catch (e) {
      print('Error fetching meetings: $e');
      return [];
    }
  }
  
  // Legacy method - keeping for backward compatibility
  Future<List<Meeting>> _getClientMeetingsLegacy(String clientId) async {
    try {
      final rows = await _client
          .from('meetings')
          .select('id,client_id,summary,date,created_at,notes,assigned_mfd_user_id,source_type')
          .eq('client_id', clientId)
          .order('date', ascending: false);

      if (rows is! List) return <Meeting>[];
      return (rows as List).map((r) {
        // Safely handle source_type - it might be null, missing, or the column might not exist yet
        String sourceType = 'text'; // Default value
        try {
          final sourceTypeValue = r['source_type'];
          if (sourceTypeValue != null && sourceTypeValue is String && sourceTypeValue.isNotEmpty) {
            sourceType = sourceTypeValue;
          }
        } catch (e) {
          // Column might not exist yet, use default
          print('Warning: Could not read source_type, using default: $e');
        }
        
        return Meeting(
          id: r['id'] as String,
          clientId: r['client_id'] as String,
          summary: (r['summary'] ?? '') as String,
          date: DateTime.parse(r['date'] as String),
          createdAt: r['created_at'] != null
              ? DateTime.parse(r['created_at'] as String)
              : DateTime.now(),
          notes: r['notes'] as String?,
          assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
          sourceType: sourceType,
        );
      }).toList();
    } catch (e) {
      // If source_type column doesn't exist, try without it
      print('Error fetching meetings with source_type, trying without it: $e');
      try {
        final rows = await _client
            .from('meetings')
            .select('id,client_id,summary,date,created_at,notes,assigned_mfd_user_id')
            .eq('client_id', clientId)
            .order('date', ascending: false);

        if (rows is! List) return <Meeting>[];
        return (rows as List).map((r) {
          return Meeting(
            id: r['id'] as String,
            clientId: r['client_id'] as String,
            summary: (r['summary'] ?? '') as String,
            date: DateTime.parse(r['date'] as String),
            createdAt: r['created_at'] != null
                ? DateTime.parse(r['created_at'] as String)
                : DateTime.now(),
            notes: r['notes'] as String?,
            assignedMfdUserId: r['assigned_mfd_user_id'] as String?,
            sourceType: 'text', // Default for old records
          );
        }).toList();
      } catch (e2) {
        print('Error fetching meetings: $e2');
        return <Meeting>[];
      }
    }
  }

  Future<String> addMeeting(Meeting meeting) async {
    try {
      final data = {
        'client_id': meeting.clientId,
        'summary': meeting.summary,
        'date': meeting.date.toIso8601String(),
        'created_at': meeting.createdAt.toIso8601String(),
        'notes': meeting.notes,
        'assigned_mfd_user_id': meeting.assignedMfdUserId,
        'source_type': meeting.sourceType,
        'title': meeting.title,
        'raw_transcript': meeting.rawTranscript,
        'recording_duration': meeting.recordingDuration,
        'audio_file_path': meeting.audioFilePath,
        'updated_at': meeting.updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      };
      
      final result = await _client.from('meetings').insert(data).select('id').single();
      return result['id'] as String;
    } catch (e) {
      print('Error adding meeting: $e');
      rethrow;
    }
  }
  

  Future<void> updateMeeting(Meeting meeting) async {
    try {
      final updateData = <String, dynamic>{
        'summary': meeting.summary,
        'date': meeting.date.toIso8601String(),
        'notes': meeting.notes,
        'assigned_mfd_user_id': meeting.assignedMfdUserId,
        'source_type': meeting.sourceType,
        'title': meeting.title,
        'raw_transcript': meeting.rawTranscript,
        'recording_duration': meeting.recordingDuration,
        'audio_file_path': meeting.audioFilePath,
        'updated_at': meeting.updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      };
      
      await _client.from('meetings').update(updateData).eq('id', meeting.id);
    } catch (e) {
      print('Error updating meeting: $e');
      rethrow;
    }
  }

  Future<void> deleteMeeting(String meetingId) async {
    // First, fetch the meeting data before deleting
    final meetingRow = await _client
        .from('meetings')
        .select('*')
        .eq('id', meetingId)
        .single();
    
    // Add to recycle bin before deleting
    final recycleBinService = RecycleBinService();
    await recycleBinService.addToRecycleBin(
      itemId: meetingId,
      itemType: 'meeting',
      itemName: meetingRow['title'] as String? ?? 
                (meetingRow['summary'] as String? ?? 'Untitled MOM'),
      itemData: meetingRow as Map<String, dynamic>,
      clientId: meetingRow['client_id'] as String?,
    );
    
    // Now delete from meetings table
    await _client.from('meetings').delete().eq('id', meetingId);
  }

  // ===== USED TOOLS CRUD OPERATIONS =====
  
  Future<List<UsedTool>> getUsedTools() async {
    final rows = await _client
        .from('used_tools')
        .select('id,client_id,type,date,notes,results')
        .order('date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => UsedTool(
      id: r['id'] as String,
      clientId: r['client_id'] as String,
      type: _getToolTypeFromDbValue(r['type'] as String?),
      date: DateTime.parse(r['date'] as String),
      notes: r['notes'] as String?,
      results: r['results'] as Map<String, dynamic>?,
    )).toList();
  }

  Future<List<UsedTool>> getClientUsedTools(String clientId) async {
    try {
      print('SupabaseDataService: Getting tools for client: $clientId');
      final rows = await _client
          .from('used_tools')
          .select('id,client_id,type,date,notes,results')
          .eq('client_id', clientId)
          .order('date', ascending: false);

      print('SupabaseDataService: Retrieved ${rows.length} tools for client $clientId');
      if (rows is! List) return [];
      return rows.map((r) => UsedTool(
        id: r['id'] as String,
        clientId: r['client_id'] as String,
        type: _getToolTypeFromDbValue(r['type'] as String?),
        date: DateTime.parse(r['date'] as String),
        notes: r['notes'] as String?,
        results: r['results'] as Map<String, dynamic>?,
      )).toList();
    } catch (e) {
      print('SupabaseDataService: Error getting tools for client $clientId: $e');
      return []; // Return empty list on error
    }
  }

  Future<String> addUsedTool(String clientId, UsedTool usedTool) async {
    try {
      print('SupabaseDataService: Adding tool for client: $clientId, type: ${usedTool.type.name}');
      final result = await _client.from('used_tools').insert({
        'id': usedTool.id,
        'client_id': clientId,
        'type': _getToolTypeJsonValue(usedTool.type),
        'date': usedTool.date.toIso8601String(),
        'notes': usedTool.notes,
        'results': usedTool.results,
      }).select('id');
      
      print('SupabaseDataService: Tool added successfully, result: $result');
      if (result is List && result.isNotEmpty) {
        return result.first['id'] as String;
      }
      return usedTool.id;
    } catch (e) {
      print('SupabaseDataService: Error adding tool: $e');
      throw Exception('Failed to add used tool: $e');
    }
  }

  Future<void> updateUsedTool(UsedTool usedTool) async {
    await _client.from('used_tools').update({
      'type': _getToolTypeJsonValue(usedTool.type),
      'date': usedTool.date.toIso8601String(),
      'notes': usedTool.notes,
      'results': usedTool.results,
    }).eq('id', usedTool.id);
  }

  Future<void> deleteUsedTool(String usedToolId) async {
    await _client.from('used_tools').delete().eq('id', usedToolId);
  }

  // Helper function to convert database tool_type value back to ToolType enum
  ToolType _getToolTypeFromDbValue(String? dbValue) {
    if (dbValue == null) return ToolType.other;
    
    switch (dbValue) {
      case 'risk':
        return ToolType.risk;
      case 'hlv':
        return ToolType.hlv;
      case 'surplus':
        return ToolType.surplus;
      case 'cash_surplus':
        // Could be cashSurplus or retirement (since we map retirement to cash_surplus)
        // We'll default to cashSurplus, but if we need to distinguish, we'd need to check other fields
        return ToolType.cashSurplus;
      case 'child_education':
        return ToolType.childEducation;
      case 'other':
        return ToolType.other;
      default:
        return ToolType.other;
    }
  }

  // Helper function to get the correct JSON value for ToolType
  String _getToolTypeJsonValue(ToolType type) {
    switch (type) {
      case ToolType.risk:
        return 'risk';
      case ToolType.hlv:
        return 'hlv';
      case ToolType.surplus:
        return 'surplus';
      case ToolType.cashSurplus:
        return 'cash_surplus';
      case ToolType.childEducation:
        return 'child_education';
      case ToolType.insurance:
        return 'other'; // Map insurance to 'other' since it's not in DB enum
      case ToolType.retirement:
        return 'cash_surplus'; // Map retirement to 'cash_surplus' since it's a financial planning tool
      case ToolType.other:
        return 'other';
    }
  }

  // ===== NEWSLETTERS CRUD OPERATIONS =====
  
  Future<List<Newsletter>> getNewsletters() async {
    final rows = await _client
        .from('newsletters')
        .select('id,title,date,content,sent,sent_to_client_ids')
        .order('date', ascending: false);

    if (rows is! List) return [];
    return rows.map((r) => Newsletter(
      id: r['id'] as String,
      title: (r['title'] ?? '') as String,
      date: DateTime.parse(r['date'] as String),
      content: (r['content'] ?? '') as String,
      sent: (r['sent'] ?? false) as bool,
      sentToClientIds: r['sent_to_client_ids'] != null 
          ? List<String>.from(r['sent_to_client_ids'] as List)
          : null,
    )).toList();
  }

  // ===== ADMIN METHODS =====
  
  /// Get managed MFDs for the current admin with client and goal data
  Future<List<Map<String, dynamic>>> getManagedMfds() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('ADMIN: No authenticated user');
        return [];
      }

      // Get admin info - only select basic columns that should exist
      final adminResponse = await _client
          .from('mfd_admin_users')
          .select('id, user_id')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (adminResponse == null) {
        print('ADMIN: User is not an admin');
        return [];
      }

      print('ADMIN: Found admin with ID: ${adminResponse['id']}');

      // Get MFDs assigned to this admin
      final assignedMfds = await _client
          .from('mfds')
          .select('id, name, email, phone, address, is_active, client_count, created_at, user_id, assigned_mfd_admin_id')
          .eq('assigned_mfd_admin_id', adminResponse['id']);

      // Get MFDs created by this admin
      final createdMfds = await _client
          .from('mfds')
          .select('id, name, email, phone, address, is_active, client_count, created_at, user_id, created_by_mfd_admin_id')
          .eq('created_by_mfd_admin_id', adminResponse['id']);

      // Combine and deduplicate
      final allMfds = <Map<String, dynamic>>[];
      final seenIds = <String>{};

      for (final mfd in assignedMfds) {
        if (!seenIds.contains(mfd['id'])) {
          allMfds.add(mfd);
          seenIds.add(mfd['id']);
        }
      }

      for (final mfd in createdMfds) {
        if (!seenIds.contains(mfd['id'])) {
          allMfds.add(mfd);
          seenIds.add(mfd['id']);
        }
      }

      print('ADMIN: Found ${allMfds.length} managed MFDs');

      // Enrich each MFD with client and goal data
      for (final mfd in allMfds) {
        final userId = mfd['user_id'] as String?;
        if (userId != null) {
          try {
            // Get clients for this MFD
            final clients = await _client
                .from('clients')
                .select('id, name')
                .eq('assigned_mfd_user_id', userId);

            mfd['clients'] = clients;
            mfd['actual_client_count'] = (clients as List).length;

            // Get goals count for this MFD's clients
            final goals = await _client
                .from('goals')
                .select('id, status, client_id')
                .eq('assigned_mfd_user_id', userId);

            final clientsWithGoals = (goals as List)
                .map((g) => g['client_id'])
                .where((id) => id != null)
                .toSet()
                .length;

            mfd['clients_with_goals'] = clientsWithGoals;
            mfd['total_goals'] = (goals as List).length;
          } catch (e) {
            print('ADMIN: Error fetching data for MFD ${mfd['id']}: $e');
            mfd['clients'] = [];
            mfd['actual_client_count'] = 0;
            mfd['clients_with_goals'] = 0;
            mfd['total_goals'] = 0;
          }
        } else {
          mfd['clients'] = [];
          mfd['actual_client_count'] = 0;
          mfd['clients_with_goals'] = 0;
          mfd['total_goals'] = 0;
        }
      }

      return allMfds;
    } catch (e) {
      print('ADMIN: Error getting managed MFDs: $e');
      return [];
    }
  }

  /// Get admin statistics
  Future<Map<String, dynamic>> getAdminStatistics() async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        return {
          'total_mfds': 0,
          'active_mfds': 0,
          'total_clients': 0,
          'tasks_due': 0,
        };
      }

      // Get admin info - only select basic columns that should exist
      final adminResponse = await _client
          .from('mfd_admin_users')
          .select('id, user_id')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (adminResponse == null) {
        return {
          'total_mfds': 0,
          'active_mfds': 0,
          'total_clients': 0,
          'tasks_due': 0,
        };
      }

      // Get assigned MFDs
      final assignedMfds = await _client
          .from('mfds')
          .select('id, client_count, is_active')
          .eq('assigned_mfd_admin_id', adminResponse['id']);

      // Get created MFDs
      final createdMfds = await _client
          .from('mfds')
          .select('id, client_count, is_active')
          .eq('created_by_mfd_admin_id', adminResponse['id']);

      // Combine and deduplicate
      final allMfdIds = <String>{};
      int totalClients = 0;
      int activeMfds = 0;

      for (final mfd in assignedMfds) {
        if (!allMfdIds.contains(mfd['id'])) {
          allMfdIds.add(mfd['id']);
          totalClients += (mfd['client_count'] ?? 0) as int;
          if (mfd['is_active'] == true) activeMfds++;
        }
      }

      for (final mfd in createdMfds) {
        if (!allMfdIds.contains(mfd['id'])) {
          allMfdIds.add(mfd['id']);
          totalClients += (mfd['client_count'] ?? 0) as int;
          if (mfd['is_active'] == true) activeMfds++;
        }
      }

      return {
        'total_mfds': allMfdIds.length,
        'active_mfds': activeMfds,
        'total_clients': totalClients,
        'tasks_due': 0, // TODO: Calculate actual tasks due
      };
    } catch (e) {
      print('ADMIN: Error getting admin statistics: $e');
      return {
        'total_mfds': 0,
        'active_mfds': 0,
        'total_clients': 0,
        'tasks_due': 0,
      };
    }
  }

  /// Create MFD user account
  Future<Map<String, dynamic>> createMfdUserAccount({
    required String fullName,
    required String email,
    String? phone,
    String? address,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('No authenticated user');
      }

      // Get admin info - only select basic columns that should exist
      final adminResponse = await _client
          .from('mfd_admin_users')
          .select('id, user_id')
          .eq('user_id', currentUser.id)
          .maybeSingle();

      if (adminResponse == null) {
        throw Exception('User is not an admin');
      }

      // Create user in auth.users
      final authResponse = await _client.auth.admin.createUser(
        AdminUserAttributes(
          email: email,
          password: 'TempPassword123!', // TODO: Generate secure password
          emailConfirm: true,
        ),
      );

      if (authResponse.user == null) {
        throw Exception('Failed to create user account');
      }

      // Create MFD profile
      final mfdResponse = await _client
          .from('mfds')
          .insert({
            'user_id': authResponse.user!.id,
            'name': fullName,
            'email': email,
            'phone': phone,
            'address': address,
            'is_active': true,
            'client_count': 0,
            'created_by_mfd_admin_id': adminResponse['id'],
            'assigned_mfd_admin_id': adminResponse['id'],
          })
          .select()
          .single();

      print('ADMIN: Created MFD user: ${mfdResponse['name']}');
      return mfdResponse;
    } catch (e) {
      print('ADMIN: Error creating MFD user account: $e');
      rethrow;
    }
  }

  /// Update MFD profile
  Future<void> updateMfdProfile({
    required String mfdId,
    required String fullName,
    required String email,
    String? phone,
    String? address,
    bool? isActive,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'name': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (isActive != null) {
        updateData['is_active'] = isActive;
      }
      
      await _client
          .from('mfds')
          .update(updateData)
          .eq('id', mfdId);

      print('ADMIN: Updated MFD profile: $mfdId');
    } catch (e) {
      print('ADMIN: Error updating MFD profile: $e');
      rethrow;
    }
  }

  /// Deactivate MFD
  Future<void> deactivateMfd(String mfdId) async {
    try {
      await _client
          .from('mfds')
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', mfdId);

      print('ADMIN: Deactivated MFD: $mfdId');
    } catch (e) {
      print('ADMIN: Error deactivating MFD: $e');
      rethrow;
    }
  }

  /// Get MFD details
  Future<Map<String, dynamic>?> getMfdDetails(String mfdId) async {
    try {
      final response = await _client
          .from('mfds')
          .select('id, name, email, phone, address, is_active, client_count, created_at, assigned_mfd_admin_id, created_by_mfd_admin_id')
          .eq('id', mfdId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('ADMIN: Error getting MFD details: $e');
      return null;
    }
  }

  /// Get MFD timings for current admin
  Future<Map<String, dynamic>?> getMfdTimings() async {
    try {
      // Get admin info
      final adminResponse = await _client
          .from('mfd_admin_users')
          .select('id')
          .eq('user_id', _client.auth.currentUser?.id ?? '')
          .maybeSingle();

      if (adminResponse == null) {
        print('ADMIN_TIMINGS: User is not an admin');
        return null;
      }

      final adminId = adminResponse['id'] as String;

      // Fetch timings for this admin
      final response = await _client
          .from('mfd_timings')
          .select('*')
          .eq('admin_id', adminId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('ADMIN_TIMINGS: Error getting MFD timings: $e');
      return null;
    }
  }

  /// Save MFD timings for current admin
  Future<void> saveMfdTimings({
    required String? openingTime,
    required String? closingTime,
    required String? breakStart,
    required String? breakEnd,
  }) async {
    try {
      // Get admin info
      final adminResponse = await _client
          .from('mfd_admin_users')
          .select('id')
          .eq('user_id', _client.auth.currentUser?.id ?? '')
          .maybeSingle();

      if (adminResponse == null) {
        throw Exception('User is not an admin');
      }

      final adminId = adminResponse['id'] as String;

      // Check if timings already exist
      final existing = await _client
          .from('mfd_timings')
          .select('id')
          .eq('admin_id', adminId)
          .maybeSingle();

      final timingsData = {
        'admin_id': adminId,
        'opening_time': openingTime,
        'closing_time': closingTime,
        'break_start': breakStart,
        'break_end': breakEnd,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (existing != null) {
        // Update existing timings
        await _client
            .from('mfd_timings')
            .update(timingsData)
            .eq('admin_id', adminId);
        print('ADMIN_TIMINGS: Updated MFD timings for admin: $adminId');
      } else {
        // Insert new timings
        timingsData['id'] = const Uuid().v4();
        timingsData['created_at'] = DateTime.now().toIso8601String();
        await _client
            .from('mfd_timings')
            .insert(timingsData);
        print('ADMIN_TIMINGS: Created MFD timings for admin: $adminId');
      }
    } catch (e) {
      print('ADMIN_TIMINGS: Error saving MFD timings: $e');
      rethrow;
    }
  }
}
