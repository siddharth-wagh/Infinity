import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide DateUtils;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';
import '../services/firestore_service.dart';
import '../services/mock_firestore_service.dart';
import '../services/supabase_data_service.dart';
import '../services/goal_reminder_service.dart';
import '../services/auth_service.dart';
import '../services/daily_task_service.dart';
import '../services/date_history_cache.dart';
import '../services/recycle_bin_service.dart';
import '../services/admin_dashboard_analytics_service.dart';
import '../services/segmentation_service.dart';
import '../services/goal_info_service.dart';
import '../services/client_completion_service.dart';
import '../services/resources_service.dart';
import '../services/centralization_service.dart';
import '../services/google_sheets_auto_sync_service.dart';
import '../config.dart';
import '../shared/date_utils.dart' show DateUtils;
import '../providers/filter_provider.dart';
import 'providers/language_provider.dart';
import 'providers/currency_provider.dart';

// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  // Always use mock service for UI-only mode
  if (AppConfig.useMockData) {
    return MockFirestoreService();
  }
  // If Supabase is configured, use it; otherwise fallback to existing service
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    return FirestoreService(); // This will be overridden by individual providers
  }
  return FirestoreService();
});

// Supabase data service provider
final supabaseDataServiceProvider = Provider<SupabaseDataService>((ref) {
  return SupabaseDataService();
});

// Goal Info Service provider
final goalInfoServiceProvider = Provider<GoalInfoService>((ref) {
  return GoalInfoService();
});

// Resources Service provider
final resourcesServiceProvider = Provider<ResourcesService>((ref) {
  return ResourcesService();
});

// Centralization Service provider
final centralizationServiceProvider = Provider<CentralizationService>((ref) {
  return CentralizationService();
});

// Centralization Status provider (refreshes every 15 minutes)
final centralizationStatusProvider = StreamProvider<Map<String, dynamic>>((ref) async* {
  final service = ref.watch(centralizationServiceProvider);
  
  // Emit initial status immediately
  yield await service.getCentralizationStatus();
  
  // Then emit every 15 minutes
  await for (final _ in Stream.periodic(const Duration(minutes: 15))) {
    yield await service.getCentralizationStatus();
  }
});

// Quick Links Provider
final quickLinksProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final service = ref.watch(resourcesServiceProvider);
    return await service.getQuickLinks();
  } catch (e) {
    print('QUICK_LINKS_PROVIDER: Error: $e');
    return [];
  }
});

// Knowledge Resources Provider
final knowledgeResourcesProvider = FutureProvider.family<List<Map<String, dynamic>>, Map<String, String?>>((ref, filters) async {
  try {
    final service = ref.watch(resourcesServiceProvider);
    return await service.getKnowledgeResources(
      category: filters['category'],
      searchQuery: filters['search'],
    );
  } catch (e) {
    print('KNOWLEDGE_RESOURCES_PROVIDER: Error: $e');
    return [];
  }
});

// MFD Admin providers
final managedMfdsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  try {
    final supabaseService = ref.watch(supabaseDataServiceProvider);
    return await supabaseService.getManagedMfds();
  } catch (e) {
    print('MANAGED_MFDS_PROVIDER: Error fetching managed MFDs: $e');
    return [];
  }
});

final adminStatisticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  try {
    final supabaseService = ref.watch(supabaseDataServiceProvider);
    return await supabaseService.getAdminStatistics();
  } catch (e) {
    print('ADMIN_STATS_PROVIDER: Error fetching admin statistics: $e');
    return {
      'total_mfds': 0,
      'active_mfds': 0,
      'total_clients': 0,
      'total_tasks': 0,
    };
  }
});

// MFD Timings Provider
final mfdTimingsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  try {
    final supabaseService = ref.watch(supabaseDataServiceProvider);
    return await supabaseService.getMfdTimings();
  } catch (e) {
    print('MFD_TIMINGS_PROVIDER: Error fetching MFD timings: $e');
    return null;
  }
});

// Admin Dashboard Analytics Provider
final adminDashboardAnalyticsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, adminId) async {
  try {
    final analyticsService = AdminDashboardAnalyticsService();
    return await analyticsService.fetchAdminDashboardAnalytics(adminId);
  } catch (e) {
    print('ADMIN_ANALYTICS_PROVIDER: Error fetching analytics: $e');
    return {
      'today_tasks': 0,
      'today_tasks_completed': 0,
      'today_tasks_percentage': 0.0,
      'avg_turnaround': 0.0,
      'total_goals': 0,
      'not_reached_goals': 0,
      'total_clients': 0,
      'clients_with_goals': 0,
      'late_touchpoints': 0,
      'late_tasks': 0,
      'total_mfds': 0,
    };
  }
});

// Admin Authentication State Provider
// This provider checks if the current user is an admin by querying mfd_admin_users table
final adminAuthStateProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  try {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    
    if (user == null) {
      print('ADMIN_AUTH_STATE: No authenticated user');
      return null;
    }
    
    // Make provider depend on user ID to ensure it refreshes when user changes
    ref.watch(currentUserProvider);
    
    print('ADMIN_AUTH_STATE: Checking admin status for user ${user.id}');
    
    // Query admin_users table to check if user is an admin
    final adminResponse = await supabase
        .from('mfd_admin_users')
        .select('id, admin_name, admin_role, is_active, admin_email, admin_company')
        .eq('user_id', user.id)
        .eq('is_active', true)
        .maybeSingle();
    
    print('ADMIN_AUTH_STATE: Query result: $adminResponse');
    
    if (adminResponse == null) {
      print('ADMIN_AUTH_STATE: User not found in admin_users table');
      return null;
    }
    
    print('ADMIN_AUTH_STATE: User is admin - ${adminResponse['admin_name']}');
    return adminResponse;
  } catch (e) {
    print('ADMIN_AUTH_STATE: Error checking admin status: $e');
    // If provider fails, try direct database check as fallback
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      if (user != null) {
        print('ADMIN_AUTH_STATE: Trying fallback direct database check...');
        final fallbackResponse = await supabase
            .from('mfd_admin_users')
            .select('id, admin_name, admin_role, is_active, admin_email, admin_company')
            .eq('user_id', user.id)
            .eq('is_active', true)
            .maybeSingle();
        
        print('ADMIN_AUTH_STATE: Fallback result: $fallbackResponse');
        return fallbackResponse;
      }
    } catch (fallbackError) {
      print('ADMIN_AUTH_STATE: Fallback also failed: $fallbackError');
    }
    return null;
  }
});

// Admin Authentication Check Provider (boolean)
final isAdminProvider = FutureProvider<bool>((ref) async {
  final adminState = await ref.watch(adminAuthStateProvider.future);
  return adminState != null;
});

// MFD Authentication State Provider
// This provider checks if the current user is an MFD by querying mfds table
final mfdAuthStateProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  try {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    
    if (user == null) {
      print('MFD_AUTH_STATE: No authenticated user');
      return null;
    }
    
    // Make provider depend on user ID to ensure it refreshes when user changes
    ref.watch(currentUserProvider);
    
    print('MFD_AUTH_STATE: Checking MFD status for user ${user.id}');
    
    // Query mfds table to check if user is an MFD
    // IMPORTANT: Include user_id because clients.assigned_mfd_user_id references mfds.user_id
    final mfdResponse = await supabase
        .from('mfds')
        .select('id, user_id, name, email, phone, address, is_active')
        .eq('user_id', user.id)
        .eq('is_active', true)
        .maybeSingle();
    
    if (mfdResponse == null) {
      print('MFD_AUTH_STATE: User not found in mfds table');
      return null;
    }
    
    print('MFD_AUTH_STATE: User is MFD - ${mfdResponse['name']}, user_id: ${mfdResponse['user_id']}');
    return mfdResponse;
  } catch (e) {
    print('MFD_AUTH_STATE: Error checking MFD status: $e');
    return null;
  }
});

// MFD Authentication Check Provider (boolean)
final isMfdProvider = FutureProvider<bool>((ref) async {
  final mfdState = await ref.watch(mfdAuthStateProvider.future);
  return mfdState != null;
});

// ===== READ PROVIDERS =====

// Cache for better performance
final Map<String, dynamic> _dataCache = {};
final Map<String, DateTime> _cacheTimestamps = {};
const Duration _cacheExpiry = Duration(minutes: 5);

// Helper function to get cached data or fetch fresh
Future<T> _getCachedData<T>(String key, Future<T> Function() fetchFunction) async {
  final now = DateTime.now();
  final cacheTime = _cacheTimestamps[key];
  
  if (cacheTime != null && now.difference(cacheTime) < _cacheExpiry && _dataCache.containsKey(key)) {
    print('Providers: Using cached data for $key');
    return _dataCache[key] as T;
  }
  
  print('Providers: Fetching fresh data for $key');
  final data = await fetchFunction();
  _dataCache[key] = data;
  _cacheTimestamps[key] = now;
  return data;
}

// Function to invalidate cache
void invalidateCache([String? key]) {
  if (key != null) {
    _dataCache.remove(key);
    _cacheTimestamps.remove(key);
    print('Providers: Cache invalidated for $key');
  } else {
    _dataCache.clear();
    _cacheTimestamps.clear();
    print('Providers: All cache invalidated');
  }
}

// Loading state provider
final loadingStateProvider = StateNotifierProvider<LoadingStateNotifier, Map<String, bool>>((ref) {
  return LoadingStateNotifier();
});

class LoadingStateNotifier extends StateNotifier<Map<String, bool>> {
  LoadingStateNotifier() : super({});

  void setLoading(String key, bool isLoading) {
    state = {...state, key: isLoading};
  }

  bool isLoading(String key) => state[key] ?? false;
}

final clientsProvider = FutureProvider<List<Client>>((ref) async {
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: clientsProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      print('Providers: Attempting to fetch from Supabase...');
      final svc = SupabaseDataService();
      final clients = await svc.getClients();
      
      print('Providers: Successfully fetched ${clients.length} clients from Supabase');
      return clients; // Return empty list if no clients - this is normal
    } catch (e) {
      print('Providers: Supabase failed with error: $e, falling back to mock data');
      // Fallback to mock data only on actual errors
      final firestoreService = ref.read(firestoreServiceProvider);
      return firestoreService.getClients();
    }
  }
  
  print('Providers: Using mock data (Firestore)');
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClients();
});

// Incomplete clients count provider
final incompleteClientsCountProvider = FutureProvider<int>((ref) async {
  try {
    final clients = await ref.watch(clientsProvider.future);
    int incompleteCount = 0;
    
    for (final client in clients) {
      if (ClientCompletionService.isIncomplete(client)) {
        incompleteCount++;
      }
    }
    
    return incompleteCount;
  } catch (e) {
    print('INCOMPLETE_CLIENTS_PROVIDER: Error calculating incomplete clients: $e');
    return 0;
  }
});

final ncaEntriesProvider = FutureProvider<List<NCA>>((ref) async {
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: ncaEntriesProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  // BULLETPROOF: Don't use cache - always fetch fresh data for proper isolation
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      print('Providers: Fetching NCA entries from Supabase...');
      final svc = ref.read(supabaseDataServiceProvider);
      final entries = await svc.getNCAEntries(limit: 100);
      // Filter out converted NCAs (those with conversionDate set)
      final filteredEntries = entries.where((nca) {
        final isConverted = nca.conversionDate != null;
        if (isConverted) {
          print('Providers: Filtering out converted NCA ${nca.id} (conversionDate: ${nca.conversionDate})');
        }
        return !isConverted;
      }).toList();
      print('Providers: Successfully fetched ${entries.length} NCA entries, ${filteredEntries.length} after filtering converted ones');
      return filteredEntries;
    } catch (e) {
      print('Providers: Error fetching NCA entries: $e, falling back to mock data');
      final firestoreService = ref.read(firestoreServiceProvider);
      final entries = await firestoreService.getNCAEntries();
      // Filter out converted NCAs
      return entries.where((nca) => nca.conversionDate == null).toList();
    }
  }
  print('Providers: Using mock NCA data (Firestore)');
  final firestoreService = ref.read(firestoreServiceProvider);
  final entries = await firestoreService.getNCAEntries();
  // Filter out converted NCAs
  return entries.where((nca) => nca.conversionDate == null).toList();
});

final ebuEntriesProvider = FutureProvider<List<EBU>>((ref) async {
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: ebuEntriesProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  // BULLETPROOF: Don't use cache - always fetch fresh data for proper isolation
  List<EBU> entries;
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      print('Providers: Fetching EBU entries from Supabase...');
      final svc = SupabaseDataService();
      entries = await svc.getEBUEntries(limit: 100);
      print('Providers: Successfully fetched ${entries.length} EBU entries');
    } catch (e) {
      print('Providers: Error fetching EBU entries: $e, falling back to mock data');
      final firestoreService = ref.read(firestoreServiceProvider);
      entries = await firestoreService.getEBUEntries();
    }
  } else {
    print('Providers: Using mock EBU data (Firestore)');
    final firestoreService = ref.read(firestoreServiceProvider);
    entries = await firestoreService.getEBUEntries();
  }
  
  // Merge with local storage priority data
  return _mergeWithLocalPriorityData(entries);
});

// Helper function to merge EBU entries with local storage priority and status data
Future<List<EBU>> _mergeWithLocalPriorityData(List<EBU> entries) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final updatedEntries = <EBU>[];
    
  for (final entry in entries) {
      final priorityKey = 'ebu_priority_${entry.id}';
      final statusKey = 'ebu_status_${entry.id}';
      
      // Prefer database value; only fall back to local storage if DB is null
      final localPriority = prefs.getBool(priorityKey);
      final mergedIsPriority = entry.isPriority ?? localPriority ?? false;
      
      final statusString = prefs.getString(statusKey);
      
      // Parse status if it exists in local storage
      EbuStatus? localStatus;
      if (statusString != null) {
        try {
          localStatus = EbuStatus.values.firstWhere(
            (status) => status.toString().split('.').last == statusString,
          );
        } catch (e) {
          // If parsing fails, keep original status
          localStatus = entry.status;
        }
      }
      
      // For status, prioritize database status over local storage
      // Only use local status if database status is null
      final finalStatus = entry.status ?? localStatus;
      
      updatedEntries.add(entry.copyWith(
        isPriority: mergedIsPriority,
        status: finalStatus,
      ));
    }
    
    return updatedEntries;
  } catch (e) {
    // If SharedPreferences fails, return original entries
    return entries;
  }
}

// ===== CRUD PROVIDERS =====

// Client CRUD
final addClientProvider = FutureProvider.family<String, Client>((ref, client) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addClient(client);
    // Trigger auto-sync immediately after adding client (don't wait for Realtime)
    print('⚡⚡⚡ New client added - triggering INSTANT sync to Google Sheets...');
    await GoogleSheetsAutoSyncService().onClientsModified();
    print('✅✅✅ New client sync to Google Sheets completed!');
    return id;
  }
  throw UnimplementedError('Client creation not supported in mock mode');
});

final updateClientProvider = FutureProvider.family<void, Client>((ref, client) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    
    // 🔒 CRITICAL: Mark local edit FIRST to block Realtime callbacks from reverting
    GoogleSheetsAutoSyncService().markLocalEdit();
    
    print('💾 Updating client in database: ${client.id} - SIP: ${client.sipAmount}');
    await svc.updateClient(client);
    print('✅ Client updated in database successfully');
    
    // Small delay to ensure database commit is complete
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Invalidate clients to refresh the list
    ref.invalidate(clientsProvider);
    
    // Trigger auto-sync immediately after updating client (don't wait for Realtime)
    print('⚡⚡⚡ Client updated - triggering INSTANT sync to Google Sheets...');
    print('⚡ Client ID: ${client.id}, SIP Amount: ${client.sipAmount}');
    
    try {
      await GoogleSheetsAutoSyncService().onClientsModified();
      print('✅✅✅ Client sync to Google Sheets completed!');
    } catch (e, stackTrace) {
      print('❌❌❌ ERROR: Client sync to Google Sheets failed!');
      print('❌ Error: $e');
      print('❌ Stack trace: $stackTrace');
      // Don't throw - allow the update to succeed even if sync fails
    }
  } else {
    throw UnimplementedError('Client update not supported in mock mode');
  }
});

final deleteClientProvider = FutureProvider.family<void, String>((ref, clientId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Try to get client data before deletion for recycle bin
    // If this fails due to schema issues, we'll still proceed with deletion
    try {
      final client = await svc.getClient(clientId);
      if (client != null) {
        // Add to recycle bin before deleting
        try {
          await recycleBinService.addToRecycleBin(
            itemId: clientId,
            itemType: 'client',
            itemName: client.name,
            itemData: client.toJson(),
            clientId: clientId,
          );
        } catch (e) {
          print('BULLETPROOF: Could not add client to recycle bin: $e');
          // Continue with deletion even if recycle bin fails
        }
      }
    } catch (e) {
      print('BULLETPROOF: Could not fetch client data before deletion (may have schema issues): $e');
      // Continue with deletion anyway - the client will still be deleted
    }
    
    // Delete the client
    await svc.deleteClient(clientId);
    // Invalidate clients to refresh the list
    ref.invalidate(clientsProvider);
    // Trigger auto-sync after deleting client
    GoogleSheetsAutoSyncService().onClientsModified();
  } else {
    throw UnimplementedError('Client deletion not supported in mock mode');
  }
});

// NCA CRUD
final addNCAProvider = FutureProvider.family<String, NCA>((ref, nca) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addNCAEntry(nca);
    ref.invalidate(ncaEntriesProvider);
    
    // CRITICAL: Schedule auto-sync immediately (unawaited)
    print('⚡ AUTO-SYNC TRIGGERED: NCA added, scheduling sync...');
    _scheduleNCAAutoSync();
    
    return id;
  }
  throw UnimplementedError('NCA creation not supported in mock mode');
});

// Helper function to schedule auto-sync
void _scheduleNCAAutoSync() {
  print('⚡ Scheduling auto-sync in 1.5 seconds...');
  Future.delayed(const Duration(milliseconds: 1500), () async {
    print('⚡ AUTO-SYNC EXECUTING NOW: Syncing NCA to Google Sheets...');
    try {
      final success = await GoogleSheetsAutoSyncService().syncNCAToSheets(silent: true);
      if (success) {
        print('⚡ AUTO-SYNC COMPLETE: NCA synced successfully!');
      } else {
        print('⚡ AUTO-SYNC FAILED: Sync returned false');
      }
    } catch (e) {
      print('⚡ AUTO-SYNC ERROR: $e');
    }
  });
}

final updateNCAProvider = FutureProvider.family<void, NCA>((ref, nca) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateNCAEntry(nca);
    ref.invalidate(ncaEntriesProvider);
    
    // CRITICAL: Schedule auto-sync immediately
    print('⚡ AUTO-SYNC TRIGGERED: NCA updated, scheduling sync...');
    _scheduleNCAAutoSync();
  } else {
    throw UnimplementedError('NCA update not supported in mock mode');
  }
});

final deleteNCAProvider = FutureProvider.family<void, String>((ref, ncaId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Get NCA data before deletion
    final ncaEntries = await svc.getNCAEntries();
    final nca = ncaEntries.firstWhere((n) => n.id == ncaId, orElse: () => throw Exception('NCA entry not found'));
    
    // Check if NCA is scheduled for today (important)
    final today = DateTime.now();
    final ncaDate = DateTime(nca.date.year, nca.date.month, nca.date.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    final isImportant = ncaDate.isAtSameMomentAs(todayDate);
    
    // Add to recycle bin before deleting
    await recycleBinService.addToRecycleBin(
      itemId: ncaId,
      itemType: 'nca',
      itemName: nca.prospectName != null 
        ? '${nca.prospectName} (Prospect)'
        : (nca.taskType != null && nca.taskDescription != null 
          ? '${nca.taskType} - ${nca.taskDescription}'
          : 'NCA Entry - ${DateFormat('MMM dd, yyyy').format(nca.date)}'),
      itemData: {
        'id': nca.id,
        'clientId': nca.clientId,
        'date': nca.date.toIso8601String(),
        'amount': nca.amount,
        'month': nca.month,
        'process': nca.process,
        'productType': nca.productType,
        'taskType': nca.taskType,
        'taskDescription': nca.taskDescription,
        'taskMedium': nca.taskMedium,
        'remark': nca.remark,
        'closingDate': nca.closingDate?.toIso8601String(),
        'dueDate': nca.dueDate?.toIso8601String(),
        'turnaroundTime': nca.turnaroundTime,
        'product': nca.product,
        'notes': nca.notes,
        'prospectName': nca.prospectName,
        'status': nca.status?.name,
        'isPriority': nca.isPriority,
        'calculatedPriority': nca.calculatedPriority,
        'priorityReason': nca.priorityReason,
        'assignedMfdUserId': nca.assignedMfdUserId,
      },
      clientId: nca.clientId,
      isImportant: isImportant,
    );
    
    await svc.deleteNCAEntry(ncaId);
    ref.invalidate(ncaEntriesProvider);
    
    // CRITICAL: Schedule auto-sync immediately
    print('⚡ AUTO-SYNC TRIGGERED: NCA deleted, scheduling sync...');
    _scheduleNCAAutoSync();
  } else {
    throw UnimplementedError('NCA deletion not supported in mock mode');
  }
});

// EBU CRUD
final addEBUProvider = FutureProvider.family<String, EBU>((ref, ebu) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    print('DEBUG: addEBUProvider - Creating EBU with date: ${ebu.date}, dueDate: ${ebu.dueDate}');
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addEBUEntry(ebu);
    print('DEBUG: addEBUProvider - EBU created with ID: $id');
    // Invalidate EBU entries to refresh the list
    ref.invalidate(ebuEntriesProvider);
    ref.invalidate(ebuBySelectedDateProvider);
    print('DEBUG: addEBUProvider - Invalidated providers');
    return id;
  }
  throw UnimplementedError('EBU creation not supported in mock mode');
});

final updateEBUProvider = FutureProvider.family<void, EBU>((ref, ebu) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateEBUEntry(ebu);
    // Invalidate EBU entries to refresh the list
    ref.invalidate(ebuEntriesProvider);
    ref.invalidate(ebuBySelectedDateProvider);
  } else {
    throw UnimplementedError('EBU update not supported in mock mode');
  }
});

final deleteEBUProvider = FutureProvider.family<void, String>((ref, ebuId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Get EBU data before deletion
    final ebuEntries = await svc.getEBUEntries();
    final ebu = ebuEntries.firstWhere((e) => e.id == ebuId, orElse: () => throw Exception('EBU entry not found'));
    
    // Check if EBU is scheduled for today (important)
    final today = DateTime.now();
    final ebuDate = DateTime(ebu.date.year, ebu.date.month, ebu.date.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    final isImportant = ebuDate.isAtSameMomentAs(todayDate);
    
    // Add to recycle bin before deleting
    await recycleBinService.addToRecycleBin(
      itemId: ebuId,
      itemType: 'ebu',
      itemName: (ebu.taskType != null && ebu.taskDescription != null 
        ? '${ebu.taskType} - ${ebu.taskDescription}'
        : 'EBU Entry - ${DateFormat('MMM dd, yyyy').format(ebu.date)}'),
      itemData: {
        'id': ebu.id,
        'clientId': ebu.clientId,
        'date': ebu.date.toIso8601String(),
        'amount': ebu.amount,
        'month': ebu.month,
        'process': ebu.process,
        'taskMedium': ebu.taskMedium,
        'taskSubType': ebu.taskSubType,
        'taskType': ebu.taskType,
        'taskDescription': ebu.taskDescription,
        'remark': ebu.remark,
        'closingDate': ebu.closingDate?.toIso8601String(),
        'dueDate': ebu.dueDate?.toIso8601String(),
        'businessOpportunityOpened': ebu.businessOpportunityOpened,
        'businessOpportunityType': ebu.businessOpportunityType?.name,
        'status': ebu.status?.name,
        'product': ebu.product,
        'notes': ebu.notes,
        'isPriority': ebu.isPriority,
        'calculatedPriority': ebu.calculatedPriority,
        'priorityReason': ebu.priorityReason,
        'assignedMfdUserId': ebu.assignedMfdUserId,
      },
      clientId: ebu.clientId,
      isImportant: isImportant,
    );
    
    await svc.deleteEBUEntry(ebuId);
    // Invalidate EBU entries to refresh the list
    ref.invalidate(ebuEntriesProvider);
    ref.invalidate(ebuBySelectedDateProvider);
  } else {
    throw UnimplementedError('EBU deletion not supported in mock mode');
  }
});

// Task CRUD
final addTaskProvider = FutureProvider.family<String, ({Task task, String clientId})>((ref, params) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addTask(params.task, params.clientId);
    // Invalidate clients to refresh the list (since tasks are part of client data)
    ref.invalidate(clientsProvider);
    return id;
  }
  throw UnimplementedError('Task creation not supported in mock mode');
});

final updateTaskProvider = FutureProvider.family<void, Task>((ref, task) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateTask(task);
    // Invalidate clients to refresh the list
    ref.invalidate(clientsProvider);
  } else {
    throw UnimplementedError('Task update not supported in mock mode');
  }
});

final deleteTaskProvider = FutureProvider.family<void, String>((ref, taskId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Get task data before deletion
    final tasks = await svc.getAllTasks();
    final task = tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));
    
    // Check if task is due today (important)
    final today = DateTime.now();
    final taskDueDate = DateTime.tryParse(task.dueDate);
    final isImportant = taskDueDate != null && 
        DateTime(taskDueDate.year, taskDueDate.month, taskDueDate.day) == 
        DateTime(today.year, today.month, today.day);
    
    // Add to recycle bin before deleting
    await recycleBinService.addToRecycleBin(
      itemId: taskId,
      itemType: 'task',
      itemName: task.title,
      itemData: {
        'id': task.id,
        'title': task.title,
        'dueDate': task.dueDate,
        'status': task.status.name,
        'priority': task.priority.name,
        'remark': task.remark,
        'assignedMfdUserId': task.assignedMfdUserId,
      },
      clientId: null, // Tasks don't have clientId in the current structure
      isImportant: isImportant,
    );
    
    await svc.deleteTask(taskId);
    // Invalidate clients to refresh the list
    ref.invalidate(clientsProvider);
  } else {
    throw UnimplementedError('Task deletion not supported in mock mode');
  }
});

// Touchpoint CRUD
final addTouchpointProvider = FutureProvider.family<String, ({String clientId, Touchpoint touchpoint})>((ref, params) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.addTouchpoint(params.touchpoint);
    // Invalidate client touchpoints to refresh the list
    ref.invalidate(clientTouchpointsProvider(params.clientId));
    return params.touchpoint.id;
  } else {
    throw UnimplementedError('Touchpoint creation not supported in mock mode');
  }
});

final updateTouchpointProvider = FutureProvider.family<void, Touchpoint>((ref, touchpoint) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateTouchpoint(touchpoint);
    // Invalidate client touchpoints to refresh the list
    ref.invalidate(clientTouchpointsProvider(touchpoint.clientId));
  } else {
    throw UnimplementedError('Touchpoint update not supported in mock mode');
  }
});

final deleteTouchpointProvider = FutureProvider.family<void, ({String clientId, String touchpointId})>((ref, params) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Get touchpoint data before deletion
    final touchpoints = await svc.getClientTouchpoints(params.clientId);
    final touchpoint = touchpoints.firstWhere((t) => t.id == params.touchpointId, orElse: () => throw Exception('Touchpoint not found'));
    
    // Check if touchpoint already exists in recycle bin to avoid duplicates
    final existingRecycleItems = await recycleBinService.getRecycleBinItems();
    final alreadyInRecycleBin = existingRecycleItems.any((item) => item.itemId == params.touchpointId);
    
    if (alreadyInRecycleBin) {
      print('Touchpoint ${params.touchpointId} is already in recycle bin, skipping duplicate addition');
      // Still delete from database but don't add to recycle bin again
      await svc.deleteClientTouchpoint(params.clientId, params.touchpointId);
      return;
    }
    
    // Check if touchpoint is scheduled for today (important)
    final today = DateTime.now();
    final touchpointDate = DateTime(touchpoint.date.year, touchpoint.date.month, touchpoint.date.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    final isImportant = touchpointDate.isAtSameMomentAs(todayDate);
    
    // Add to recycle bin before deleting
    await recycleBinService.addToRecycleBin(
      itemId: params.touchpointId,
      itemType: 'touchpoint',
      itemName: touchpoint.title,
      itemData: {
        'id': touchpoint.id,
        'clientId': touchpoint.clientId,
        'title': touchpoint.title,
        'date': touchpoint.date.toIso8601String(),
        'type': touchpoint.type,
        'notes': touchpoint.notes,
        'status': touchpoint.status?.name,
        'tags': touchpoint.tags,
        'assignedMfdUserId': touchpoint.assignedMfdUserId,
      },
      clientId: params.clientId,
      isImportant: isImportant,
    );
    
    await svc.deleteClientTouchpoint(params.clientId, params.touchpointId);
    // Invalidate client touchpoints to refresh the list
    ref.invalidate(clientTouchpointsProvider(params.clientId));
  } else {
    throw UnimplementedError('Touchpoint deletion not supported in mock mode');
  }
});

// Goal CRUD
final addGoalProvider = FutureProvider.family<String, Goal>((ref, goal) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addGoal(goal);
    // Invalidate goals to refresh the list
    ref.invalidate(goalsProvider);
    ref.invalidate(clientGoalsProvider(goal.clientId));
    // FIXED: Also invalidate clientsProvider so Goal Reminders card updates
    ref.invalidate(clientsProvider);
    return id;
  }
  throw UnimplementedError('Goal creation not supported in mock mode');
});

final updateGoalProvider = FutureProvider.family<void, Goal>((ref, goal) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateGoal(goal);
    // Invalidate goals to refresh the list
    ref.invalidate(goalsProvider);
    ref.invalidate(clientGoalsProvider(goal.clientId));
    // FIXED: Also invalidate clientsProvider so Goal Reminders card updates
    ref.invalidate(clientsProvider);
  } else {
    throw UnimplementedError('Goal update not supported in mock mode');
  }
});

final deleteGoalProvider = FutureProvider.family<void, String>((ref, goalId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final recycleBinService = RecycleBinService();
    
    // Get goal data before deletion
    final goal = await svc.getGoal(goalId);
    if (goal != null) {
      // Add to recycle bin before deleting
      await recycleBinService.addToRecycleBin(
        itemId: goalId,
        itemType: 'goal',
        itemName: goal.name,
        itemData: goal.toJson(),
        clientId: goal.clientId,
      );
    }
    
    await svc.deleteGoal(goalId);
    // Invalidate goals to refresh the list
    ref.invalidate(goalsProvider);
    // FIXED: Also invalidate clientsProvider so Goal Reminders card updates
    ref.invalidate(clientsProvider);
    // Note: We can't invalidate clientGoalsProvider here since we don't have the clientId
    // The UI will need to handle this manually
  } else {
    throw UnimplementedError('Goal deletion not supported in mock mode');
  }
});

// MFD Goals CRUD
final mfdGoalsProvider = FutureProvider<List<MfdGoal>>((ref) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    return svc.getMfdGoals();
  }
  return [];
});

final addMfdGoalProvider = FutureProvider.family<String, MfdGoal>((ref, goal) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addMfdGoal(goal);
    ref.invalidate(mfdGoalsProvider);
    return id;
  }
  throw UnimplementedError('MFD Goal creation not supported in mock mode');
});

final updateMfdGoalProvider = FutureProvider.family<void, MfdGoal>((ref, goal) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateMfdGoal(goal);
    ref.invalidate(mfdGoalsProvider);
  } else {
    throw UnimplementedError('MFD Goal update not supported in mock mode');
  }
});

final deleteMfdGoalProvider = FutureProvider.family<void, String>((ref, goalId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.deleteMfdGoal(goalId);
    ref.invalidate(mfdGoalsProvider);
  } else {
    throw UnimplementedError('MFD Goal deletion not supported in mock mode');
  }
});

final completeMfdGoalProvider = FutureProvider.family<void, String>((ref, goalId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.completeMfdGoal(goalId);
    ref.invalidate(mfdGoalsProvider);
  } else {
    throw UnimplementedError('MFD Goal completion not supported in mock mode');
  }
});

// ===== LEGACY PROVIDERS (keeping for compatibility) =====

final goalsProvider = FutureProvider<List<Goal>>((ref) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = SupabaseDataService();
    return svc.getGoals();
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getGoals();
});

final insuranceProvider = FutureProvider<List<Insurance>>((ref) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = SupabaseDataService();
    return svc.getInsurance();
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getInsurance();
});

final touchpointsProvider = FutureProvider<List<Touchpoint>>((ref) async {
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: touchpointsProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  // BULLETPROOF: Don't use cache - always fetch fresh data for proper isolation
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      print('Providers: Fetching Touchpoints from Supabase...');
      final svc = SupabaseDataService();
      final touchpoints = await svc.getTouchpoints(limit: 100);
      print('Providers: Successfully fetched ${touchpoints.length} Touchpoints');
      return touchpoints;
    } catch (e) {
      print('Providers: Error fetching Touchpoints: $e, falling back to mock data');
      final firestoreService = ref.read(firestoreServiceProvider);
      return firestoreService.getTouchpoints();
    }
  }
  print('Providers: Using mock Touchpoint data (Firestore)');
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getTouchpoints();
});

// Diary Notes Provider - Enhanced with MFD isolation
final diaryNotesProvider = StateNotifierProvider<DiaryNotesNotifier, List<DiaryNote>>((ref) {
  final notifier = DiaryNotesNotifier(ref);
  
  // Watch authentication state to trigger refresh when MFD changes
  ref.listen<AsyncValue<AuthState>>(authStateProvider, (previous, next) {
    next.whenData((authState) {
      final previousUserId = previous?.value?.session?.user?.id;
      final currentUserId = authState.session?.user?.id;
      
      if (previousUserId != currentUserId) {
        if (currentUserId == null) {
          // User logged out
          print('DiaryNotesProvider: MFD logged out, clearing diary notes cache');
          notifier.clearNotesForLogout();
        } else {
          // User changed or logged in
          print('DiaryNotesProvider: MFD changed, invalidating diary notes cache');
          notifier.refreshForCurrentMFD(); // Reload notes for new MFD
        }
      }
    });
  });
  
  return notifier;
});

// Recycle Bin Refresh Trigger - used to notify UI when recycle bin needs to refresh
final recycleBinRefreshProvider = StateProvider<int>((ref) => 0);

// Daily Schedule Provider - auto-loads when selected date changes
final dailyScheduleProvider = StateNotifierProvider<DailyScheduleNotifier, DailySchedule?>((ref) {
  final notifier = DailyScheduleNotifier(ref);
  
  // Watch selected date and auto-reload schedule when it changes
  ref.listen<DateTime>(selectedDateProvider, (previous, next) {
    if (previous != next) {
      print('DEBUG: Selected date changed from $previous to $next - reloading schedule');
      notifier.loadScheduleForDate(next);
    }
  });
  
  return notifier;
});

// Reminders Provider
final remindersProvider = StateNotifierProvider<RemindersNotifier, List<Reminder>>((ref) {
  return RemindersNotifier();
});

final usedToolsProvider = FutureProvider<List<UsedTool>>((ref) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = SupabaseDataService();
    return svc.getUsedTools();
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getUsedTools();
});

final newslettersProvider = FutureProvider<List<Newsletter>>((ref) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = SupabaseDataService();
    return svc.getNewsletters();
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getNewsletters();
});

// ===== HELPER PROVIDERS =====

// Selected client provider (by ID)
final selectedClientProvider = Provider.family<Client?, String>((ref, clientId) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      print('selectedClientProvider: Looking for clientId: $clientId');
      print('selectedClientProvider: Available client IDs: ${clients.map((c) => c.id).toList()}');
      try {
        final client = clients.firstWhere((client) => client.id == clientId);
        print('selectedClientProvider: Found client: ${client.name}');
        return client;
      } catch (e) {
        print('selectedClientProvider: Client not found, error: $e');
        return null; // Client not found
      }
    },
    loading: () {
      print('selectedClientProvider: Loading clients...');
      return null;
    },
    error: (error, stack) {
      print('selectedClientProvider: Error loading clients: $error');
      return null;
    },
  );
});

// Helper provider to get clients by risk profile
final clientsByRiskProfileProvider = Provider.family<List<Client>, String>((ref, riskProfile) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) => clients.where((client) => client.riskProfile.toLowerCase() == riskProfile.toLowerCase()).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for total AUM across all clients
final totalAumProvider = Provider<double>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      double totalAum = 0.0;
      for (final client in clients) {
        if (client.netWorthHistory.isNotEmpty) {
          totalAum += client.netWorthHistory.last.value;
        }
      }
      return totalAum;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Provider for pending tasks count across all clients
final pendingTasksCountProvider = Provider<int>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      int pendingCount = 0;
      for (final client in clients) {
        pendingCount += client.tasks.where((task) => task.status == TaskStatus.pending).length;
      }
      return pendingCount;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for overdue tasks count across all clients
final overdueTasksCountProvider = Provider<int>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      int overdueCount = 0;
      final now = DateTime.now();
      for (final client in clients) {
        overdueCount += client.tasks.where((task) {
          try {
            final dueDate = DateTime.parse(task.dueDate);
            return task.status == TaskStatus.pending && dueDate.isBefore(now);
          } catch (e) {
            return false; // Invalid date format
          }
        }).length;
      }
      return overdueCount;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for client goals
final clientGoalsProvider = FutureProvider.family<List<Goal>, String>((ref, clientId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider); // FIXED: Use consistent service instance
    return svc.getClientGoals(clientId);
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientGoals(clientId);
});

// Provider for client touchpoints
final clientTouchpointsProvider = FutureProvider.family<List<Touchpoint>, String>((ref, clientId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider); // FIXED: Use consistent service instance
    return svc.getClientTouchpoints(clientId);
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientTouchpoints(clientId);
});

// Meeting CRUD
final addMeetingProvider = FutureProvider.family<String, Meeting>((ref, meeting) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final id = await svc.addMeeting(meeting);
    ref.invalidate(clientMeetingsProvider(meeting.clientId));
    return id;
  } else {
    throw UnimplementedError('Meeting creation not supported in mock mode');
  }
});

final updateMeetingProvider = FutureProvider.family<void, Meeting>((ref, meeting) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.updateMeeting(meeting);
    ref.invalidate(clientMeetingsProvider(meeting.clientId));
  } else {
    throw UnimplementedError('Meeting update not supported in mock mode');
  }
});

final deleteMeetingProvider = FutureProvider.family<void, ({String clientId, String meetingId})>((ref, params) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    await svc.deleteMeeting(params.meetingId);
    ref.invalidate(clientMeetingsProvider(params.clientId));
  } else {
    throw UnimplementedError('Meeting deletion not supported in mock mode');
  }
});

final clientMeetingsProvider = FutureProvider.family<List<Meeting>, String>((ref, clientId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    return svc.getClientMeetings(clientId);
  } else {
    // For now, return empty list in mock mode
    return [];
  }
});

// Provider for client insurances
final clientInsurancesProvider = FutureProvider.family<List<Insurance>, String>((ref, clientId) async {
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider); // FIXED: Use consistent service instance
    return svc.getClientInsurances(clientId);
  }
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientInsurances(clientId);
});

// Provider for client used tools
final clientUsedToolsProvider = FutureProvider.family<List<UsedTool>, String>((ref, clientId) async {
  print('clientUsedToolsProvider: Getting tools for client: $clientId');
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    print('clientUsedToolsProvider: Using Supabase service');
    final svc = ref.read(supabaseDataServiceProvider); // FIXED: Use consistent service instance
    final tools = await svc.getClientUsedTools(clientId);
    print('clientUsedToolsProvider: Retrieved ${tools.length} tools from Supabase');
    return tools;
  }
  print('clientUsedToolsProvider: Using Firestore service');
  final firestoreService = ref.read(firestoreServiceProvider);
  final tools = await firestoreService.getClientUsedTools(clientId);
  print('clientUsedToolsProvider: Retrieved ${tools.length} tools from Firestore');
  return tools;
});

// Provider for priority tasks
final priorityTasksProvider = FutureProvider<List<PriorityTask>>((ref) async {
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: priorityTasksProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    final svc = ref.read(supabaseDataServiceProvider);
    final priorityTasks = await svc.getAllPriorityTasks();
    print('Providers: Retrieved ${priorityTasks.length} priority tasks from Supabase');
    return priorityTasks;
  } else {
    // Fallback to empty list for mock mode
    return <PriorityTask>[];
  }
});

// ===== DATE-SCOPED SCHEDULE PROVIDERS =====

// Selected date provider (normalized to local midnight)
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// Tasks filtered by selected date
final tasksBySelectedDateProvider = FutureProvider<List<Task>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: tasksBySelectedDateProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    // Fetch all tasks directly from database for the selected date
    final svc = ref.read(supabaseDataServiceProvider);
    final allTasks = await svc.getAllTasks();
    
    DateTime? _parseTaskDate(String s) {
      // Handle 'YYYY-MM-DD' as local date to avoid TZ shifts
      final simple = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      if (simple.hasMatch(s)) {
        final parts = s.split('-');
        final y = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        final d = int.tryParse(parts[2]);
        if (y != null && m != null && d != null) return DateTime(y, m, d);
      }
      // Also accept ISO8601 and convert to local date-only
      final parsed = DateTime.tryParse(s);
      if (parsed == null) return null;
      return DateTime(parsed.year, parsed.month, parsed.day);
    }
    
    // Filter tasks by selected date
    final filteredTasks = allTasks.where((task) {
      final dt = _parseTaskDate(task.dueDate);
      if (dt == null) return false;
      return DateUtils.isSameLocalDay(dt, selectedDate);
    }).toList();
    
    // Sort by due date/time
    filteredTasks.sort((a, b) {
      final ad = DateTime.tryParse(a.dueDate) ?? selectedDate;
      final bd = DateTime.tryParse(b.dueDate) ?? selectedDate;
      return ad.compareTo(bd);
    });
    
    return filteredTasks;
  } else {
    // Fallback to client tasks for mock mode
    final clients = ref.watch(clientsProvider).maybeWhen(
      data: (c) => c, 
      orElse: () => const <Client>[]
    );
    
    final list = <Task>[];
    
    for (final client in clients) {
      for (final task in client.tasks) {
        final dt = DateTime.tryParse(task.dueDate);
        if (dt == null) continue;
        
        // Use DateUtils for consistent date comparison
        if (DateUtils.isSameLocalDay(dt, selectedDate)) {
          list.add(task);
        }
      }
    }
    
    // Sort by due date/time
    list.sort((a, b) {
      final ad = DateTime.tryParse(a.dueDate) ?? selectedDate;
      final bd = DateTime.tryParse(b.dueDate) ?? selectedDate;
      return ad.compareTo(bd);
    });
    
    return list;
  }
});

// Reminders filtered by selected date
final remindersBySelectedDateProvider = Provider<List<Reminder>>((ref) {
  final reminders = ref.watch(remindersProvider);
  final selectedDate = ref.watch(selectedDateProvider);
  
  return reminders.where((reminder) {
    return DateUtils.isSameLocalDay(reminder.date, selectedDate);
  }).toList()
    ..sort((a, b) => a.date.compareTo(b.date));
});

// Touchpoints filtered by selected date
final touchpointsBySelectedDateProvider = FutureProvider<List<Touchpoint>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: touchpointsBySelectedDateProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      final svc = ref.read(supabaseDataServiceProvider);
      final allTouchpoints = await svc.getAllTouchpoints();
      
      // Filter touchpoints by selected date AND current user
      print('🔍 Touchpoint Debug - Current user ID: ${currentUser?.id}');
      print('🔍 Touchpoint Debug - Total touchpoints: ${allTouchpoints.length}');
      
      final filteredTouchpoints = allTouchpoints.where((touchpoint) {
        final isToday = DateUtils.isSameLocalDay(touchpoint.date, selectedDate);
        final isAssignedToUser = touchpoint.assignedMfdUserId == currentUser?.id;
        
        print('🔍 Touchpoint ${touchpoint.id}: assignedMfdUserId=${touchpoint.assignedMfdUserId}, isToday=$isToday, isAssignedToUser=$isAssignedToUser');
        
        // TEMPORARY FIX: Show all touchpoints for today, regardless of user assignment
        // This will show touchpoints created via quick add until we fix the database issue
        return isToday;
      }).toList();
      
      // Sort by date/time
      filteredTouchpoints.sort((a, b) => a.date.compareTo(b.date));
      
      print('TouchpointsByDate: Found ${filteredTouchpoints.length} touchpoints for $selectedDate');
      return filteredTouchpoints;
    } catch (e) {
      print('TouchpointsByDate: Error fetching touchpoints: $e');
      return [];
    }
  } else {
    // Fallback to client touchpoints for mock mode
    final clients = ref.watch(clientsProvider).maybeWhen(
      data: (c) => c, 
      orElse: () => const <Client>[]
    );
    
    final list = <Touchpoint>[];
    
    for (final client in clients) {
      if (client.touchpoints != null) {
        for (final touchpoint in client.touchpoints!) {
          if (DateUtils.isSameLocalDay(touchpoint.date, selectedDate)) {
            list.add(touchpoint);
          }
        }
      }
    }
    
    // Sort by date/time
    list.sort((a, b) => a.date.compareTo(b.date));
    
    return list;
  }
});

// EBU entries filtered by selected date
final ebuBySelectedDateProvider = FutureProvider<List<EBU>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: ebuBySelectedDateProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}, selectedDate: $selectedDate');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      final svc = ref.read(supabaseDataServiceProvider);
      final allEbu = await svc.getEBUEntries();
      
      // Filter EBU entries by selected date (normalize to local time)
      final filteredEbu = allEbu.where((ebu) {
        final rawDate = ebu.dueDate ?? ebu.date;
        final localDate = rawDate.toLocal();
        
        // Create normalized dates for comparison (ignore time)
        final ebuDate = DateTime(localDate.year, localDate.month, localDate.day);
        final selectedDateNormalized = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
        
        // Try multiple comparison methods to ensure we catch the match
        final isMatch = ebuDate.isAtSameMomentAs(selectedDateNormalized) || 
                        DateUtils.isSameLocalDay(localDate, selectedDate) ||
                        (ebuDate.year == selectedDate.year && 
                         ebuDate.month == selectedDate.month && 
                         ebuDate.day == selectedDate.day);
        print('EBU Filter Debug: ${ebu.id} - dueDate: ${ebu.dueDate}, date: ${ebu.date}, rawDate: $rawDate, localDate: $localDate, ebuDate: $ebuDate, selectedDate: $selectedDate, selectedDateNormalized: $selectedDateNormalized, isMatch: $isMatch');
        return isMatch;
      }).toList();
      
      // Sort by (normalized) date/time
      filteredEbu.sort((a, b) {
        final ad = (a.dueDate ?? a.date).toLocal();
        final bd = (b.dueDate ?? b.date).toLocal();
        return ad.compareTo(bd);
      });
      
      print('EbuByDate: Found ${filteredEbu.length} EBU entries for $selectedDate');
      return filteredEbu;
    } catch (e) {
      print('EbuByDate: Error fetching EBU entries: $e');
      return [];
    }
  } else {
    // Mock mode - return empty list for now
    return <EBU>[];
  }
});

// NCA entries filtered by selected date
final ncaBySelectedDateProvider = FutureProvider<List<NCA>>((ref) async {
  final selectedDate = ref.watch(selectedDateProvider);
  
  // Watch authentication state to trigger refresh when user changes
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  print('Providers: ncaBySelectedDateProvider triggered - auth state: ${authState.when(
    data: (state) => state.session?.user?.id ?? 'no user',
    loading: () => 'loading',
    error: (_, __) => 'error'
  )}');
  print('NcaByDate: Selected date: $selectedDate');
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      final svc = ref.read(supabaseDataServiceProvider);
      final allNca = await svc.getNCAEntries();
      
      // Filter NCA entries by selected date (normalize to local time)
      print('NcaByDate: Total NCA entries found: ${allNca.length}');
      for (final nca in allNca) {
        print('NcaByDate: NCA ${nca.id} - date: ${nca.date}, dueDate: ${nca.dueDate}, clientId: ${nca.clientId}');
      }
      
      final filteredNca = allNca.where((nca) {
        // Exclude NCAs that have been converted to clients (have conversionDate set)
        if (nca.conversionDate != null) {
          return false;
        }
        final rawDate = nca.dueDate ?? nca.date;
        final localDate = rawDate.toLocal();
        final matches = DateUtils.isSameLocalDay(localDate, selectedDate);
        print('NcaByDate: NCA ${nca.id} - dateToCheck: $localDate, selectedDate: $selectedDate, matches: $matches');
        return matches;
      }).toList();
      
      // Sort by (normalized) date/time
      filteredNca.sort((a, b) {
        final ad = (a.dueDate ?? a.date).toLocal();
        final bd = (b.dueDate ?? b.date).toLocal();
        return ad.compareTo(bd);
      });
      
      print('NcaByDate: Found ${filteredNca.length} NCA entries for $selectedDate');
      return filteredNca;
    } catch (e) {
      print('NcaByDate: Error fetching NCA entries: $e');
      return [];
    }
  } else {
    // Mock mode - return empty list for now
    return <NCA>[];
  }
});

// Activities count provider for a specific date - watches all activity providers for real-time updates
final activitiesForDateProvider = FutureProvider.family<Map<String, int>, DateTime>((ref, date) async {
  // Watch all activity providers to trigger real-time updates
  // Note: We need ALL activities, not filtered by selected date
  final ebuAsync = ref.watch(ebuEntriesProvider);
  final ncaAsync = ref.watch(ncaEntriesProvider);
  
  // Watch tasks provider to trigger updates when tasks change
  // Using priorityTasksProvider as a trigger since it watches tasks
  final tasksAsync = ref.watch(priorityTasksProvider);
  
  // Watch touchpoints provider for real-time updates
  final touchpointsAsync = ref.watch(touchpointsProvider);
  
  // Helper function to check if two dates are the same day
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  // Helper to parse task date
  DateTime? _parseTaskDate(String s) {
    final simple = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (simple.hasMatch(s)) {
      final parts = s.split('-');
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }
    final parsed = DateTime.tryParse(s);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
  
  // Get all activities and filter by date
  final dataService = ref.read(supabaseDataServiceProvider);
  
  // Get all tasks (not just selected date)
  final allTasks = await dataService.getAllTasks();
  final tasks = allTasks.where((task) {
    final taskDate = _parseTaskDate(task.dueDate);
    return taskDate != null && _isSameDay(taskDate, date);
  }).toList();
  
  // Get EBU entries
  final allEBU = await ebuAsync.when(
    data: (list) => list,
    loading: () => <EBU>[],
    error: (_, __) => <EBU>[],
  );
  final ebu = allEBU.where((ebu) {
    return _isSameDay(ebu.date, date);
  }).toList();
  
  // Get NCA entries
  final allNCA = await ncaAsync.when(
    data: (list) => list,
    loading: () => <NCA>[],
    error: (_, __) => <NCA>[],
  );
  final nca = allNCA.where((nca) {
    // Exclude NCAs that have been converted to clients (have conversionDate set)
    if (nca.conversionDate != null) {
      return false;
    }
    final ncaDate = nca.dueDate ?? nca.date;
    final localDate = ncaDate.toLocal();
    return _isSameDay(localDate, date);
  }).toList();
  
  // Get touchpoints from provider (watches for real-time updates)
  final allTouchpoints = await touchpointsAsync.when(
    data: (list) => list,
    loading: () => <Touchpoint>[],
    error: (_, __) => <Touchpoint>[],
  );
  final touchpoints = allTouchpoints.where((touchpoint) {
    return _isSameDay(touchpoint.date, date);
  }).toList();
  
  return {
    'tasks': tasks.length,
    'ebu': ebu.length,
    'nca': nca.length,
    'touchpoints': touchpoints.length,
  };
});

// ===== DATE PERSISTENCE FUNCTIONS =====

Future<void> persistSelectedDate(DateTime date) async {
  // Note: This would require shared_preferences package
  // For now, we'll implement the structure without the actual persistence
  // TODO: Add shared_preferences dependency and implement actual persistence
  debugPrint('Selected date would be persisted: ${date.toIso8601String()}');
}

Future<DateTime?> restoreSelectedDate() async {
  // Note: This would require shared_preferences package
  // For now, return null to use current date
  // TODO: Add shared_preferences dependency and implement actual restoration
  return null;
}

// ===== GOAL REMINDER PROVIDERS =====

final goalReminderServiceProvider = Provider<GoalReminderService>((ref) {
  return GoalReminderService();
});

final dueGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.fetchDueReminders();
});

final overdueGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.getOverdueReminders();
});

final upcomingGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.getUpcomingReminders();
});

final milestoneGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.getRemindersByCategory('milestone');
});

final deadlineGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.getRemindersByCategory('deadline');
});

final allGoalRemindersProvider = FutureProvider<List<GoalReminder>>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  // Combine all reminders
  final due = await service.fetchDueReminders();
  final overdue = await service.getOverdueReminders();
  final upcoming = await service.getUpcomingReminders();
  
  final allReminders = <GoalReminder>[];
  allReminders.addAll(due);
  allReminders.addAll(overdue);
  allReminders.addAll(upcoming);
  
  // Remove duplicates based on id
  final uniqueReminders = <int, GoalReminder>{};
  for (final reminder in allReminders) {
    uniqueReminders[reminder.id] = reminder;
  }
  
  return uniqueReminders.values.toList()
    ..sort((a, b) => a.remindAt.compareTo(b.remindAt));
});

final goalReminderStatsProvider = FutureProvider<GoalReminderStats>((ref) async {
  final service = ref.read(goalReminderServiceProvider);
  return service.getReminderStats();
});

// ===== STATE NOTIFIERS =====

class DiaryNotesNotifier extends StateNotifier<List<DiaryNote>> {
  final Ref? _ref;
  
  DiaryNotesNotifier(this._ref) : super([]) {
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        final notes = await supabaseService.getDiaryNotes();
        state = notes;
        print('DiaryNotesNotifier: Loaded ${notes.length} notes for current MFD from database');
        
        // BULLETPROOF: Log current user for debugging
        print('DiaryNotesNotifier: Notes loaded successfully for current MFD');
      }
    } catch (e) {
      print('DiaryNotesNotifier: Error loading notes: $e');
      // Keep empty state on error
    }
  }

  Future<void> addNote(DiaryNote note) async {
    try {
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.addDiaryNote(note);
        print('DiaryNotesNotifier: Added note to database: ${note.title}');
      }
      state = [...state, note];
    } catch (e) {
      print('DiaryNotesNotifier: Error adding note: $e');
      // Still add to state even if database fails
      state = [...state, note];
    }
  }

  Future<void> updateNote(DiaryNote note) async {
    try {
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.updateDiaryNote(note);
        print('DiaryNotesNotifier: Updated note in database: ${note.id}');
      }
      state = state.map((n) => n.id == note.id ? note : n).toList();
    } catch (e) {
      print('DiaryNotesNotifier: Error updating note: $e');
      // Still update state even if database fails
      state = state.map((n) => n.id == note.id ? note : n).toList();
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      // Get the note before deleting
      final note = state.firstWhere((n) => n.id == noteId, orElse: () => throw Exception('Note not found'));
      
      print('DiaryNotesNotifier: Starting SOFT delete for note: $noteId (${note.title})');
      
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        // Soft delete: Just set is_deleted = true in diary_notes table
        // No need to add to recycle_bin table anymore
        print('DiaryNotesNotifier: Setting is_deleted = true for note...');
        final supabaseService = SupabaseDataService();
        await supabaseService.deleteDiaryNote(noteId); // This now does soft delete
        print('DiaryNotesNotifier: Note soft deleted from database successfully');
      }
      
      // Update local state only after successful database operation
      print('DiaryNotesNotifier: Updating local state...');
      state = state.where((n) => n.id != noteId).toList();
      print('DiaryNotesNotifier: Soft delete complete. Remaining active notes: ${state.length}');
      
      // Trigger recycle bin refresh
      if (_ref != null) {
        print('DiaryNotesNotifier: Triggering recycle bin refresh...');
        _ref!.read(recycleBinRefreshProvider.notifier).state++;
      }
    } catch (e) {
      print('DiaryNotesNotifier: ERROR during soft delete: $e');
      print('DiaryNotesNotifier: Stack trace: ${StackTrace.current}');
      rethrow; // Don't remove from state if database operation failed
    }
  }

  Future<void> toggleImportant(String noteId) async {
    final note = state.firstWhere((n) => n.id == noteId);
    final updatedNote = note.copyWith(isImportant: !(note.isImportant ?? false));
    await updateNote(updatedNote);
  }

  /// BULLETPROOF: Force refresh notes when MFD changes
  Future<void> refreshForCurrentMFD() async {
    print('DiaryNotesNotifier: Force refreshing notes for current MFD...');
    await _loadNotes();
  }

  /// BULLETPROOF: Clear notes when MFD logs out
  void clearNotesForLogout() {
    print('DiaryNotesNotifier: Clearing notes due to MFD logout');
    state = [];
  }
}

class DailyScheduleNotifier extends StateNotifier<DailySchedule?> {
  final Ref? _ref;
  
  DailyScheduleNotifier(this._ref) : super(null);

  void setSchedule(DailySchedule schedule) {
    state = schedule;
  }

  void setScheduleForDate(DateTime date) {
    // Create a new schedule for the specific date
    final schedule = DailySchedule(
      id: 'schedule_${date.toIso8601String()}',
      date: date,
      tasks: [],
      dailyNotes: '',
      completedTasks: 0,
      totalTasks: 0,
    );
    state = schedule;
  }

  Future<void> loadScheduleForDate(DateTime date) async {
    print('DEBUG: Loading schedule for date: ${date.toIso8601String().split('T')[0]}');
    
    // CRITICAL: Normalize the date to only year, month, day (remove time component)
    final normalizedDate = DateTime(date.year, date.month, date.day);
    
    // Load existing tasks for the SPECIFIC date only
    final dailyTaskService = DailyTaskService();
    final existingTasks = await dailyTaskService.getDailyTasks(normalizedDate);
    
    print('DEBUG: Loaded ${existingTasks.length} tasks for date ${normalizedDate.toIso8601String().split('T')[0]}');
    
    // CRITICAL: Filter tasks to ensure they match the exact date
    // Since getDailyTasks already filters by task_date in database, all tasks should match
    // But we'll double-check using dueDate for safety
    final tasksForDate = existingTasks.where((task) {
      // Use dueDate if available, otherwise assume task matches the queried date
      if (task.dueDate != null) {
        final normalizedTaskDate = DateTime(task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
        return normalizedTaskDate.year == normalizedDate.year &&
               normalizedTaskDate.month == normalizedDate.month &&
               normalizedTaskDate.day == normalizedDate.day;
      }
      // If no dueDate, assume it matches (database query already filtered by task_date)
      return true;
    }).toList();
    
    print('DEBUG: Filtered to ${tasksForDate.length} tasks matching exact date');
    
    // Load date_history from cache and merge with tasks
    final tasksWithHistory = await Future.wait(tasksForDate.map((task) async {
      final cachedHistory = await DateHistoryCache.loadDateHistory(task.id);
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        return task.copyWith(dateHistory: cachedHistory);
      }
      return task;
    }));
    
    final schedule = DailySchedule(
      id: 'schedule_${normalizedDate.toIso8601String()}',
      date: normalizedDate,
      tasks: tasksWithHistory,
      dailyNotes: '',
      completedTasks: tasksWithHistory.where((t) => t.isCompleted).length,
      totalTasks: tasksWithHistory.length,
    );
    
    print('DEBUG: Setting schedule state with ${schedule.tasks.length} tasks for date ${normalizedDate.toIso8601String().split('T')[0]}');
    state = schedule;
  }

  void addTask(DailyTask task) {
    if (state != null) {
      final updatedTasks = [...state!.tasks, task];
      final updatedSchedule = state!.copyWith(
        tasks: updatedTasks,
        totalTasks: updatedTasks.length,
        completedTasks: updatedTasks.where((t) => t.isCompleted).length,
      );
      state = updatedSchedule;
      // Persist in background; UI stays instant
      _saveTasks();
    }
  }

  void _saveTasks() {
    if (state != null) {
      final dailyTaskService = DailyTaskService();
      dailyTaskService.saveDailyTasks(state!.tasks, state!.date);
    }
  }

  void _deleteTaskFromDatabase(String taskId) {
    // Delete individual task from database without affecting other tasks
    if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
      final supabaseService = SupabaseDataService();
      supabaseService.deleteDailyTask(taskId).catchError((e) {
        print('ERROR: Failed to delete task from database: $e');
      });
    } else {
      // For local storage, we still need to save the updated task list
      _saveTasks();
    }
  }

  void updateTask(DailyTask task) {
    if (state != null) {
      final updatedTasks = state!.tasks.map((t) => t.id == task.id ? task : t).toList();
      final updatedSchedule = state!.copyWith(
        tasks: updatedTasks,
        completedTasks: updatedTasks.where((t) => t.isCompleted).length,
      );
      state = updatedSchedule;
      _saveTasks();
      
      // Invalidate tasksBySelectedDateProvider for Task Accordion sync
      if (_ref != null) {
        Future.microtask(() {
          _ref!.invalidate(tasksBySelectedDateProvider);
        });
      }
    }
  }

  void deleteTask(String taskId) {
    if (state != null) {
      print('DEBUG: deleteTask called for ID: $taskId, current task count: ${state!.tasks.length}');
      
      // Find the task to get its details before deletion
      final taskToDelete = state!.tasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));
      
      final updatedTasks = state!.tasks.where((t) => t.id != taskId).toList();
      print('DEBUG: After removal, task count: ${updatedTasks.length}');
      
      final updatedSchedule = state!.copyWith(
        tasks: updatedTasks,
        totalTasks: updatedTasks.length,
        completedTasks: updatedTasks.where((t) => t.isCompleted).length,
      );
      state = updatedSchedule;
      
      // Delete individual task from database instead of saving all tasks
      _deleteTaskFromDatabase(taskId);
      
      // Invalidate tasksBySelectedDateProvider for Task Accordion sync
      if (_ref != null) {
        Future.microtask(() {
          _ref!.invalidate(tasksBySelectedDateProvider);
        });
      }
      
      print('DEBUG: Task deletion completed, new state has ${updatedSchedule.tasks.length} tasks');
    }
  }

  void toggleTaskCompletion(String taskId) {
    print('=== TOGGLE TASK COMPLETION START ===');
    print('DEBUG: toggleTaskCompletion called with taskId: $taskId');
    
    if (state != null) {
      print('DEBUG: State is not null, has ${state!.tasks.length} tasks');
      print('DEBUG: Current tasks: ${state!.tasks.map((t) => '${t.title}:${t.isCompleted}').toList()}');

      // Find the task first
      final taskIndex = state!.tasks.indexWhere((t) => t.id == taskId);
      print('DEBUG: Task index found: $taskIndex');
      
      if (taskIndex == -1) {
        print('DEBUG: Task not found with ID: $taskId');
        print('DEBUG: Available task IDs: ${state!.tasks.map((t) => t.id).toList()}');
        print('=== TOGGLE TASK COMPLETION END (TASK NOT FOUND) ===');
        return;
      }
      
      final currentTask = state!.tasks[taskIndex];
      final newCompletedState = !currentTask.isCompleted;
      
      print('DEBUG: Task ${currentTask.title} changing from ${currentTask.isCompleted} to $newCompletedState');
      
      // Create updated task
      final updatedTask = currentTask.copyWith(isCompleted: newCompletedState);
      print('DEBUG: Updated task created: ${updatedTask.title}:${updatedTask.isCompleted}');
      
      // Create new tasks list
      final updatedTasks = List<DailyTask>.from(state!.tasks);
      updatedTasks[taskIndex] = updatedTask;
      print('DEBUG: Updated tasks list created with ${updatedTasks.length} tasks');
      
      // Create updated schedule
      final updatedSchedule = state!.copyWith(
        tasks: updatedTasks,
        completedTasks: updatedTasks.where((t) => t.isCompleted).length,
      );
      print('DEBUG: Updated schedule created with ${updatedSchedule.completedTasks} completed tasks');
      
      // Force state update - CRITICAL: This must happen immediately
      print('DEBUG: Setting new state...');
      state = updatedSchedule;
      print('DEBUG: State set successfully');
      
      print('DEBUG: Final state has ${state!.tasks.length} tasks');
      print('DEBUG: Final tasks: ${state!.tasks.map((t) => '${t.title}:${t.isCompleted}').toList()}');
      
      // Save tasks asynchronously to avoid blocking
      print('DEBUG: Scheduling _saveTasks...');
      Future.microtask(() => _saveTasks());
      
      // Update database asynchronously
      print('DEBUG: Scheduling _updateDatabaseTaskStatus...');
      Future.microtask(() => _updateDatabaseTaskStatus(taskId, newCompletedState));
      
      // CRITICAL: Invalidate tasksBySelectedDateProvider so Task Accordion refreshes
      if (_ref != null) {
        Future.microtask(() {
          _ref!.invalidate(tasksBySelectedDateProvider);
          print('DEBUG: Invalidated tasksBySelectedDateProvider for sync');
        });
      }
      
      print('=== TOGGLE TASK COMPLETION END (SUCCESS) ===');
    } else {
      print('DEBUG: State is null, cannot toggle task completion');
      print('=== TOGGLE TASK COMPLETION END (STATE NULL) ===');
    }
  }
  
  // Alternative method for unlimited toggles
  void forceToggleTaskCompletion(String taskId) {
    if (state != null) {
      print('DEBUG: FORCE toggling task completion for ID: $taskId');
      
      // Create a completely new state to force rebuild
      final updatedTasks = state!.tasks.map((task) {
        if (task.id == taskId) {
          final newTask = task.copyWith(isCompleted: !task.isCompleted);
          print('DEBUG: Toggled ${task.title} from ${task.isCompleted} to ${newTask.isCompleted}');
          return newTask;
        }
        return task;
      }).toList();
      
      final newSchedule = DailySchedule(
        id: state!.id,
        date: state!.date,
        tasks: updatedTasks,
        dailyNotes: state!.dailyNotes,
        completedTasks: updatedTasks.where((t) => t.isCompleted).length,
        totalTasks: updatedTasks.length,
      );
      
      // Force complete state replacement
      state = newSchedule;
      
      print('DEBUG: FORCE toggle completed - new state: ${updatedTasks.map((t) => '${t.title}:${t.isCompleted}').toList()}');
    }
  }
  
  void _updateDatabaseTaskStatus(String taskId, bool isCompleted) async {
    try {
      print('DEBUG: Updating database task $taskId to completed: $isCompleted');
      
      // Create a Task object with updated status
      final task = Task(
        id: taskId,
        title: '', // Will be filled by the service
        dueDate: DateTime.now().toIso8601String().split('T')[0],
        status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
        priority: TaskPriority.p1, // Default priority
      );
      
      // Update the task in the database
      final supabaseService = SupabaseDataService();
      await supabaseService.updateTask(task);
      print('DEBUG: Successfully updated database task $taskId to completed: $isCompleted');
    } catch (e) {
      print('ERROR: Failed to update database task status: $e');
      // Don't let database errors affect the UI state
      // The UI state should remain consistent regardless of database issues
    }
  }

  void updateDailyNotes(String notes) {
    if (state != null) {
      state = state!.copyWith(dailyNotes: notes);
    }
  }

  Future<void> addTaskToDate(DailyTask task, DateTime date) async {
    try {
      print('DEBUG: addTaskToDate called for task "${task.title}" to date ${date.toIso8601String().split('T')[0]}');
      
      // Use Supabase directly to add this single task (don't delete existing tasks for that date)
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.addDailyTask(task, date);
        print('DEBUG: Task "${task.title}" added to date ${date.toIso8601String().split('T')[0]} via Supabase');
      } else {
        // Fallback: use DailyTaskService for local storage
        final dailyTaskService = DailyTaskService();
        final existingTasks = await dailyTaskService.getDailyTasks(date);
        existingTasks.add(task);
        await dailyTaskService.saveDailyTasks(existingTasks, date);
        print('DEBUG: Task "${task.title}" added to date ${date.toIso8601String().split('T')[0]} via SharedPreferences');
      }
      
      // CRITICAL: Always reload the schedule for the target date to ensure UI shows the new task
      // This ensures tasks appear in accordion even if state was null before
      await loadScheduleForDate(date);
      print('DEBUG: Schedule reloaded for date ${date.toIso8601String().split('T')[0]} to show new task');
    } catch (e) {
      print('ERROR: Failed to add task to date: $e');
      rethrow;
    }
  }

  void removeTask(String taskId) {
    print('DEBUG: removeTask called for ID: $taskId');
    deleteTask(taskId);
  }

  Future<void> moveTaskToDate(String taskId, DateTime newDate, {bool carriedForward = false, bool resetCompletion = true, List<Map<String, dynamic>>? dateHistory}) async {
    try {
      print('DEBUG: Moving task $taskId to date ${newDate.toIso8601String().split('T')[0]}');
      
      // Update in Supabase first
      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.updateDailyTaskDate(
          taskId, 
          newDate, 
          carriedForward: carriedForward,
          resetCompletion: resetCompletion,
          dateHistory: dateHistory,
        );
        print('DEBUG: Task date updated in database');
      }
      
      // Update local state: remove from current date WITHOUT deleting from database
      if (state != null) {
        print('DEBUG: CRITICAL - Removing task $taskId from current date state');
        print('DEBUG: Current state has ${state!.tasks.length} tasks');
        print('DEBUG: Task IDs in state: ${state!.tasks.map((t) => t.id).toList()}');
        
        // Find the specific task by ID
        final taskIndex = state!.tasks.indexWhere((t) => t.id == taskId);
        
        if (taskIndex == -1) {
          print('DEBUG: WARNING - Task $taskId not found in current state');
          print('DEBUG: This might be because the task is already on a different date');
          // Don't throw error, just continue - task might already be moved
        } else {
          final task = state!.tasks[taskIndex];
          print('DEBUG: Found task "${task.title}" at index $taskIndex');
          
          // Remove ONLY this specific task from current date's list
          final updatedTasks = List<DailyTask>.from(state!.tasks);
          updatedTasks.removeAt(taskIndex); // Remove by index to ensure exact match
          
          print('DEBUG: Removed task $taskId. Remaining tasks: ${updatedTasks.length}');
          print('DEBUG: Remaining task IDs: ${updatedTasks.map((t) => t.id).toList()}');
          
          final updatedSchedule = state!.copyWith(
            tasks: updatedTasks,
            totalTasks: updatedTasks.length,
            completedTasks: updatedTasks.where((t) => t.isCompleted).length,
          );
          state = updatedSchedule;
          print('DEBUG: Task removed from current date state (without database deletion)');
          
          // If the new date is the same as current state date, add it back with updated properties
          if (_isSameDay(state!.date, newDate)) {
            final updatedTask = DailyTask(
              id: task.id,
              title: task.title,
              time: task.time,
              isCompleted: resetCompletion ? false : task.isCompleted,
              notes: task.notes,
              priority: task.priority,
              carriedForward: carriedForward,
              dueDate: newDate,
              dateHistory: dateHistory, // Store in memory for revert
            );
            updatedTasks.add(updatedTask);
            state = state!.copyWith(tasks: updatedTasks);
            print('DEBUG: Task re-added to current date with updated properties');
          }
        }
      }
      
      print('DEBUG: Task move complete');
    } catch (e) {
      print('ERROR: Failed to move task to date: $e');
      rethrow;
    }
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && 
           date1.month == date2.month && 
           date1.day == date2.day;
  }
}

class RemindersNotifier extends StateNotifier<List<Reminder>> {
  RemindersNotifier() : super([]);

  void addReminder(Reminder reminder) {
    state = [...state, reminder];
  }

  void updateReminder(Reminder reminder) {
    state = state.map((r) => r.id == reminder.id ? reminder : r).toList();
  }

  void deleteReminder(String reminderId) {
    state = state.where((r) => r.id != reminderId).toList();
  }

  void toggleReminderCompletion(String reminderId) {
    state = state.map((r) {
      if (r.id == reminderId) {
        return r.copyWith(isCompleted: !r.isCompleted);
      }
      return r;
    }).toList();
  }

  List<Reminder> getRemindersForDate(DateTime date) {
    return state.where((reminder) {
      return reminder.date.year == date.year &&
             reminder.date.month == date.month &&
             reminder.date.day == date.day;
    }).toList();
  }

  List<Reminder> getPriorityReminders() {
    return state.where((reminder) => !reminder.isCompleted).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }
}

// Provider for clients without goals mapped
final clientsWithoutGoalsProvider = Provider<List<Client>>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      return clients.where((client) {
        // Check if client has no goals or empty goals list
        return client.goals == null || client.goals!.isEmpty;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for clients without goals count
final clientsWithoutGoalsCountProvider = Provider<int>((ref) {
  final clientsWithoutGoals = ref.watch(clientsWithoutGoalsProvider);
  return clientsWithoutGoals.length;
});

// Provider for clients filtered by touchpoint dates
final clientsByTouchpointFilterProvider = Provider.family<List<Client>, String>((ref, filterType) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      final now = DateTime.now();
      DateTime cutoffDate;
      
      switch (filterType) {
        case '1_month':
          cutoffDate = now.subtract(const Duration(days: 30));
          break;
        case '3_months':
          cutoffDate = now.subtract(const Duration(days: 90));
          break;
        case '6_months':
          cutoffDate = now.subtract(const Duration(days: 180));
          break;
        case '1_year':
          cutoffDate = now.subtract(const Duration(days: 365));
          break;
        case '2_years':
          cutoffDate = now.subtract(const Duration(days: 730));
          break;
        default:
          return [];
      }
      
      return clients.where((client) {
        // If client has no touchpoints, include them (they haven't had any touchpoints)
        if (client.touchpoints == null || client.touchpoints!.isEmpty) {
          return true;
        }
        
        // Find the most recent touchpoint
        final mostRecentTouchpoint = client.touchpoints!
            .reduce((a, b) => a.date.isAfter(b.date) ? a : b);
        
        // Check if the most recent touchpoint is before the cutoff date
        return mostRecentTouchpoint.date.isBefore(cutoffDate);
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// ===== FILTER PROVIDERS =====

// Helper function to apply all filters to clients list
List<Client> _applyAllFilters(List<Client> clients, FilterState filters) {
  
  final filteredClients = clients.where((client) {
    // Skip the system prospect client unless explicitly requested
    if (client.id.startsWith('system_prospect_client') && !filters.showProspectClients) {
      return false;
    }
    
    try {
      // Apply search filter with alphabetical/prefix matching
      final matchesSearch = filters.searchQuery.isEmpty ||
          (client.name.isNotEmpty && client.name.toLowerCase().startsWith(filters.searchQuery.toLowerCase())) ||
          (client.email != null && client.email!.isNotEmpty && client.email!.toLowerCase().startsWith(filters.searchQuery.toLowerCase()));
      
      // Apply risk profile filter with null safety and case-insensitive matching
      final matchesRiskProfile = filters.selectedRiskProfile == 'All' ||
          (client.riskProfile.isNotEmpty && 
           client.riskProfile.toLowerCase().trim() == filters.selectedRiskProfile.toLowerCase().trim());
      
      // Age range with bounds checking
      final matchesAge = client.age >= filters.ageRange.start && client.age <= filters.ageRange.end;
      
      // SIP range filtering
      final clientSip = client.sipAmount ?? 0;
      final matchesSip = clientSip >= (filters.sipRange.start * 1000) && clientSip <= (filters.sipRange.end * 1000);
      
      // AUM range filtering
      final clientAum = client.aum ?? 0;
      final matchesAum = clientAum >= (filters.aumRange.start * 100000) && clientAum <= (filters.aumRange.end * 100000);
      
      // Area/source filters with null safety and case-insensitive comparison
      final matchesArea = filters.selectedArea == 'All' || 
          (client.area?.trim().toLowerCase() ?? 'n/a') == filters.selectedArea.toLowerCase();
      final matchesSource = filters.selectedSource == 'All' || 
          (client.source?.trim().toLowerCase() ?? 'n/a') == filters.selectedSource.toLowerCase();
      final matchesSourcedBy = filters.selectedSourcedBy == 'All' || 
          (client.sourcedBy?.trim().toLowerCase() ?? 'n/a') == filters.selectedSourcedBy.toLowerCase();
      
      // Touchpoint filter
      final matchesTouchpoint = _matchesTouchpointFilter(client, filters);
      
      // Advanced Profile Filters
      final matchesSegmentation = _matchesSegmentationFilter(client, filters);
      final matchesOccupation = _matchesOccupationFilter(client, filters);
      
      // Goals filter
      final matchesGoals = !filters.showOnlyClientsWithoutGoals || 
          (client.goals == null || client.goals!.isEmpty);
      
      // Ratio filters (80/20)
      final matchesSipRatio = _matchesSipRatioFilter(client, filters, clients);
      final matchesAumRatio = _matchesAumRatioFilter(client, filters, clients);

      // Client flag filters
      final matchesZeroSip = !filters.showZeroSipClients || (client.zeroSip == true);
      final matchesZeroAum = !filters.showZeroAumClients || (client.zeroAum == true);
      final matchesNoGoals = !filters.showNoGoalsClients || (client.noGoals == true);
      
      final allMatch = matchesSearch && matchesRiskProfile && matchesAge && matchesSip && matchesAum && 
             matchesArea && matchesSource && matchesSourcedBy && matchesTouchpoint && 
             matchesSegmentation && matchesOccupation && matchesGoals && matchesSipRatio && matchesAumRatio &&
             matchesZeroSip && matchesZeroAum && matchesNoGoals;
      
      
      return allMatch;
    } catch (e) {
      print('🔍 FILTER ERROR for ${client.name}: $e');
      // Handle any filter errors gracefully - include client in results
      return true;
    }
  }).toList();
  
  return filteredClients;
}

// Helper function to check touchpoint filter
bool _matchesTouchpointFilter(Client client, FilterState filters) {
  if (filters.selectedTouchpointFilter == 'All') return true;
  
  final touchpoints = client.touchpoints ?? [];
  if (touchpoints.isEmpty) return filters.selectedTouchpointFilter == 'All';
  
  final latestTouchpoint = touchpoints.reduce((a, b) => 
      (a.createdAt?.isAfter(b.createdAt ?? DateTime.now()) ?? false) ? a : b);
  final now = DateTime.now();
  final latestDate = latestTouchpoint.createdAt ?? now;
  final difference = now.difference(latestDate);
  
  switch (filters.selectedTouchpointFilter) {
    case 'This Month':
      return difference.inDays <= 30;
    case '3 Months':
      return difference.inDays <= 90;
    case '6 Months':
      return difference.inDays <= 180;
    default:
      return true;
  }
}

// Helper function to check segmentation filter
bool _matchesSegmentationFilter(Client client, FilterState filters) {
  if (filters.selectedSegmentations.isEmpty) return true;
  
  // Use the original SegmentationService to get client segments
  return SegmentationService.clientMatchesSegments(client, filters.selectedSegmentations);
}

// Helper function to check occupation filter
bool _matchesOccupationFilter(Client client, FilterState filters) {
  if (filters.selectedOccupations.isEmpty) return true;
  
  final clientOccupation = client.occupation?.toLowerCase().trim() ?? '';
  return filters.selectedOccupations.any((occupation) => 
      clientOccupation == occupation.toLowerCase().trim());
}

// Helper function to check SIP ratio filter (80/20)
bool _matchesSipRatioFilter(Client client, FilterState filters, List<Client> allClients) {
  if (filters.sipRatioFilter == 'All') return true;
  
  // Get all clients with valid SIP amounts
  final clientsWithSip = allClients.where((c) => c.sipAmount != null && c.sipAmount! > 0).toList();
  if (clientsWithSip.isEmpty) return true;
  
  // Sort by SIP amount (descending)
  clientsWithSip.sort((a, b) => (b.sipAmount ?? 0).compareTo(a.sipAmount ?? 0));
  
  // Calculate 20% threshold
  final top20Count = (clientsWithSip.length * 0.2).ceil();
  final top20Threshold = clientsWithSip[top20Count - 1].sipAmount ?? 0;
  
  final clientSip = client.sipAmount ?? 0;
  
  switch (filters.sipRatioFilter) {
    case 'Top20':
      return clientSip >= top20Threshold;
    case 'Rest80':
      return clientSip < top20Threshold;
    default:
      return true;
  }
}

// Helper function to check AUM ratio filter (80/20)
bool _matchesAumRatioFilter(Client client, FilterState filters, List<Client> allClients) {
  if (filters.aumRatioFilter == 'All') return true;
  
  // Get all clients with valid AUM amounts
  final clientsWithAum = allClients.where((c) => c.aum != null && c.aum! > 0).toList();
  if (clientsWithAum.isEmpty) return true;
  
  // Sort by AUM amount (descending)
  clientsWithAum.sort((a, b) => (b.aum ?? 0).compareTo(a.aum ?? 0));
  
  // Calculate 20% threshold
  final top20Count = (clientsWithAum.length * 0.2).ceil();
  final top20Threshold = clientsWithAum[top20Count - 1].aum ?? 0;
  
  final clientAum = client.aum ?? 0;
  
  switch (filters.aumRatioFilter) {
    case 'Top20':
      return clientAum >= top20Threshold;
    case 'Rest80':
      return clientAum < top20Threshold;
    default:
      return true;
  }
}

// Provider for filtered clients based on current filter state
final filteredClientsProvider = Provider<List<Client>>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  final filters = ref.watch(filterProvider);
  
  return clientsAsync.when(
    data: (clients) => _applyAllFilters(clients, filters),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for MFD profile
final mfdProfileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  
  if (!isAuthenticated) return null;
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      return await supabaseService.getMfdProfile();
    } catch (e) {
      print('Providers: Error fetching MFD profile: $e');
      return null;
    }
  }
  
  // Fallback to auth service for non-Supabase setups
  final authService = ref.watch(authServiceProvider);
  return await authService.fetchMfdProfile();
});

// Provider to check if MFD profile is complete
final mfdProfileCompleteProvider = FutureProvider<bool>((ref) async {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  
  if (!isAuthenticated) return false;
  
  if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      return await supabaseService.isMfdProfileComplete();
    } catch (e) {
      print('Providers: Error checking profile completeness: $e');
      return false;
    }
  }
  
  return false;
});

// ===== ASSIGNED ADMIN PROVIDER =====

final assignedAdminProvider = FutureProvider.autoDispose.family<AdminInfo?, String>((ref, mfdUserId) async {
  try {
    final supabase = Supabase.instance.client;

    print('ASSIGNED_ADMIN_PROVIDER: Fetching assigned admin for MFD user: $mfdUserId');

    // Step 1: Get assigned_admin_id from mfds table
    final mfdRow = await supabase
        .from('mfds')
        .select('assigned_admin_id')
        .eq('user_id', mfdUserId)
        .maybeSingle();

    print('ASSIGNED_ADMIN_PROVIDER: MFD row result: $mfdRow');

    if (mfdRow == null) return null;

    final assignedAdminId = (mfdRow['assigned_admin_id'] as String?)?.trim();
    if (assignedAdminId == null || assignedAdminId.isEmpty) return null;

    print('ASSIGNED_ADMIN_PROVIDER: Assigned admin ID: $assignedAdminId');

    // Step 2: Match by id (NOT user_id) - Use service role to bypass RLS
    final adminRow = await supabase
        .from('mfd_admin_users')
        .select('id, admin_name, admin_email')
        .eq('id', assignedAdminId)
        .maybeSingle();

    print('ASSIGNED_ADMIN_PROVIDER: Admin row result: $adminRow');

    if (adminRow == null) {
      print('ASSIGNED_ADMIN_PROVIDER: No admin found for assigned_admin_id: $assignedAdminId');
      return null;
    }

    final adminInfo = AdminInfo.fromMap({
      'id': adminRow['id'],
      'admin_name': adminRow['admin_name'],
    });

    print('ASSIGNED_ADMIN_PROVIDER: Returning admin info: ${adminInfo.name}');
    return adminInfo;
  } catch (e) {
    print('ASSIGNED_ADMIN_PROVIDER: Error fetching assigned admin: $e');
    return null;
  }
});

// ===== NCA CARD STATE MANAGEMENT =====

// NCA Card State Model
class NcaCardState {
  final bool isCompleted;
  final DateTime lastUpdated;
  final String? error;

  const NcaCardState({
    required this.isCompleted,
    required this.lastUpdated,
    this.error,
  });

  NcaCardState copyWith({
    bool? isCompleted,
    DateTime? lastUpdated,
    String? error,
  }) {
    return NcaCardState(
      isCompleted: isCompleted ?? this.isCompleted,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      error: error ?? this.error,
    );
  }
}

// NCA Card State Notifier
class NcaCardStateNotifier extends StateNotifier<Map<String, NcaCardState>> {
  NcaCardStateNotifier() : super({});

  // Get state for a specific NCA card
  NcaCardState getNcaCardState(String ncaId) {
    return state[ncaId] ?? NcaCardState(
      isCompleted: false,
      lastUpdated: DateTime.now(),
    );
  }

  // Update completion state for a specific NCA
  void updateNcaCompletion(String ncaId, bool isCompleted) {
    state = {
      ...state,
      ncaId: NcaCardState(
        isCompleted: isCompleted,
        lastUpdated: DateTime.now(),
      ),
    };
  }

  // Set error state for a specific NCA
  void setNcaError(String ncaId, String error) {
    final currentState = getNcaCardState(ncaId);
    state = {
      ...state,
      ncaId: currentState.copyWith(error: error),
    };
  }

  // Clear error for a specific NCA
  void clearNcaError(String ncaId) {
    final currentState = getNcaCardState(ncaId);
    state = {
      ...state,
      ncaId: currentState.copyWith(error: null),
    };
  }

  // Reset all states
  void reset() {
    state = {};
  }
}

// NCA Card State Provider
final ncaCardStateProvider = StateNotifierProvider<NcaCardStateNotifier, Map<String, NcaCardState>>((ref) {
  return NcaCardStateNotifier();
});

// Individual NCA Card State Provider
final ncaCardProvider = Provider.family<NcaCardState, String>((ref, ncaId) {
  final ncaCardStates = ref.watch(ncaCardStateProvider);
  return ncaCardStates[ncaId] ?? NcaCardState(
    isCompleted: false,
    lastUpdated: DateTime.now(),
  );
});

// Profile Image Provider - stores the current profile image URL persistently
final profileImageProvider = StateNotifierProvider<ProfileImageNotifier, String?>((ref) {
  return ProfileImageNotifier();
});

class ProfileImageNotifier extends StateNotifier<String?> {
  ProfileImageNotifier() : super(null) {
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final imageUrl = prefs.getString('profile_image_url');
      if (imageUrl != null) {
        state = imageUrl;
        print('DEBUG: Loaded persistent profile image: $imageUrl');
      }
    } catch (e) {
      print('Error loading persistent profile image: $e');
    }
  }

  Future<void> setProfileImage(String imageUrl) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_url', imageUrl);
      state = imageUrl;
      print('DEBUG: Saved persistent profile image: $imageUrl');
    } catch (e) {
      print('Error saving persistent profile image: $e');
    }
  }

  Future<void> clearProfileImage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('profile_image_url');
      state = null;
      print('DEBUG: Cleared persistent profile image');
    } catch (e) {
      print('Error clearing persistent profile image: $e');
    }
  }
}
// Voice Task Assistant Provider
final voiceTaskAssistantProvider = StateNotifierProvider<VoiceTaskAssistantNotifier, VoiceTaskAssistantState>((ref) {
  return VoiceTaskAssistantNotifier();
});

class VoiceTaskAssistantState {
  final bool isListening;
  final bool isSpeaking;
  final String recognizedText;
  final String lastError;

  VoiceTaskAssistantState({
    this.isListening = false,
    this.isSpeaking = false,
    this.recognizedText = '',
    this.lastError = '',
  });

  VoiceTaskAssistantState copyWith({
    bool? isListening,
    bool? isSpeaking,
    String? recognizedText,
    String? lastError,
  }) {
    return VoiceTaskAssistantState(
      isListening: isListening ?? this.isListening,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      recognizedText: recognizedText ?? this.recognizedText,
      lastError: lastError ?? this.lastError,
    );
  }
}

class VoiceTaskAssistantNotifier extends StateNotifier<VoiceTaskAssistantState> {
  VoiceTaskAssistantNotifier() : super(VoiceTaskAssistantState());

  // Placeholder methods for now
  Future<void> startVoiceTaskCreation(BuildContext context, {String? initialIntent}) async {
    // TODO: Implement when voice assistant is ready
  }

  Future<void> cancelVoiceTaskCreation() async {
    // TODO: Implement when voice assistant is ready
  }
}

