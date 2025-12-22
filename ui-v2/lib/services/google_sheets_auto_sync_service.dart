import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';

/// Service to automatically sync clients bidirectionally with Google Sheets
/// Uses Supabase Realtime for instant updates when changes occur
class GoogleSheetsAutoSyncService {
  static final GoogleSheetsAutoSyncService _instance = GoogleSheetsAutoSyncService._internal();
  factory GoogleSheetsAutoSyncService() => _instance;
  GoogleSheetsAutoSyncService._internal();

  Timer? _periodicSyncTimer;
  RealtimeChannel? _clientsChannel; // Realtime subscription for client changes
  RealtimeChannel? _ncaChannel; // Realtime subscription for NCA changes
  bool _isSyncing = false;
  bool _isSyncingNCA = false; // Separate flag for NCA sync to avoid blocking
  DateTime? _lastSyncTime;
  bool _isAppActive = true; // Track if app is in foreground
  DateTime? _lastPushSyncTime; // Track when we last pushed to sheets (to prevent pull sync conflicts)
  bool _isPullingFromSheets = false; // Flag to prevent push sync when we're pulling from sheets
  DateTime? _lastLocalEditTime; // Track when we last made a local edit (to block ALL syncs temporarily)
  static const int _editCooldownSeconds = 10; // Block all syncs for 10 seconds after local edit
  
  // Callback to refresh providers after changes
  void Function()? _onPullSyncComplete;
  
  /// Check if we're in edit cooldown (blocks all sync operations)
  bool get _isInEditCooldown {
    if (_lastLocalEditTime == null) return false;
    final elapsed = DateTime.now().difference(_lastLocalEditTime!).inSeconds;
    return elapsed < _editCooldownSeconds;
  }
  
  /// Mark that a local edit just happened - blocks all syncs temporarily
  void markLocalEdit() {
    _lastLocalEditTime = DateTime.now();
    print('🔒 Local edit marked - blocking ALL syncs for $_editCooldownSeconds seconds to prevent reverts');
  }
  
  /// Set callback to refresh providers after changes
  void setPullSyncCallback(void Function() callback) {
    _onPullSyncComplete = callback;
    print('✅ Pull sync callback registered');
  }
  
  static const String _lastSyncKey = 'google_sheets_last_sync_time';
  static const String _autoSyncEnabledKey = 'google_sheets_auto_sync_enabled';
  
  /// Initialize auto-sync service
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final autoSyncEnabled = prefs.getBool(_autoSyncEnabledKey) ?? true; // Default to enabled
    
    if (autoSyncEnabled) {
      await startAutoSync();
    }
    
    // Load last sync time
    final lastSyncMillis = prefs.getInt(_lastSyncKey);
    if (lastSyncMillis != null) {
      _lastSyncTime = DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
    }
    
    // Set up Realtime subscription for instant updates
    _setupRealtimeSubscription();
  }
  
  /// Set up Supabase Realtime subscription to listen for client changes
  void _setupRealtimeSubscription() {
    try {
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        print('⚠️ Cannot set up Realtime: User not logged in');
        return;
      }
      
      // Subscribe to client changes for this user only
      _clientsChannel = supabaseClient
          .channel('clients_changes_${currentUser.id}')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'clients',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              // Don't trigger ANY sync if we're in edit cooldown (prevents reverts!)
              if (_isInEditCooldown) {
                print('🔒 Realtime UPDATE ignored - in edit cooldown to prevent revert');
                return;
              }
              // Don't trigger push sync if we're currently pulling from sheets (prevents sync loops)
              if (_isPullingFromSheets) {
                print('⏸️ Realtime: Client updated from sheet pull - skipping push sync to prevent loop');
                return;
              }
              
              print('🔔🔔🔔 Realtime: Client updated in database - triggering push sync to Google Sheets');
              print('🔔 Payload: ${payload.toString()}');
              // Sync immediately when client is updated
              // Use unawaited to not block the callback
              onClientsModified().catchError((error) {
                print('❌ Error in onClientsModified from Realtime: $error');
              });
              // DON'T call _onPullSyncComplete here - it can cause stale data refresh
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'clients',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              // Don't trigger ANY sync if we're in edit cooldown (prevents reverts!)
              if (_isInEditCooldown) {
                print('🔒 Realtime INSERT ignored - in edit cooldown to prevent revert');
                return;
              }
              // Don't trigger push sync if we're currently pulling from sheets (prevents sync loops)
              if (_isPullingFromSheets) {
                print('⏸️ Realtime: New client added from sheet pull - skipping push sync to prevent loop');
                return;
              }
              
              print('🔔 Realtime: New client added - syncing to Google Sheets immediately');
              // Sync immediately when client is created
              onClientsModified();
              // DON'T call _onPullSyncComplete here - it can cause stale data refresh
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.delete,
            schema: 'public',
            table: 'clients',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              // Don't trigger ANY sync if we're in edit cooldown
              if (_isInEditCooldown) {
                print('🔒 Realtime DELETE ignored - in edit cooldown');
                return;
              }
              print('🔔 Realtime: Client deleted - syncing to Google Sheets immediately');
              // Sync immediately when client is deleted
              onClientsModified();
              // Also refresh UI
              _onPullSyncComplete?.call();
            },
          )
          .subscribe();
      
      // Subscribe to NCA changes for this user only
      _ncaChannel = supabaseClient
          .channel('nca_changes_${currentUser.id}')
          .onPostgresChanges(
            event: PostgresChangeEvent.update,
            schema: 'public',
            table: 'nca',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              if (_isInEditCooldown) {
                print('🔒 Realtime NCA UPDATE ignored - in edit cooldown');
                return;
              }
              print('🔔 Realtime: NCA updated in database - syncing to Google Sheets immediately');
              onNCAModified();
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'nca',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              if (_isInEditCooldown) {
                print('🔒 Realtime NCA INSERT ignored - in edit cooldown');
                return;
              }
              print('🔔 Realtime: New NCA added - syncing to Google Sheets immediately');
              onNCAModified();
            },
          )
          .onPostgresChanges(
            event: PostgresChangeEvent.delete,
            schema: 'public',
            table: 'nca',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'assigned_mfd_user_id',
              value: currentUser.id,
            ),
            callback: (payload) {
              if (_isInEditCooldown) {
                print('🔒 Realtime NCA DELETE ignored - in edit cooldown');
                return;
              }
              print('🔔 Realtime: NCA deleted - syncing to Google Sheets immediately');
              onNCAModified();
            },
          )
          .subscribe();
      
      print('✅ Realtime subscription set up for instant client and NCA updates');
    } catch (e) {
      print('⚠️ Failed to set up Realtime subscription: $e');
    }
  }
  
  /// Start automatic syncing (bidirectional)
  /// Note: Pull sync is now handled by Realtime subscriptions for instant updates
  Future<void> startAutoSync() async {
    if (_periodicSyncTimer != null) {
      return; // Already running
    }
    
    // Push to sheets immediately on startup (after a short delay)
    Future.delayed(const Duration(seconds: 2), () {
      syncToSheets(silent: true);
      syncNCAToSheets(silent: true); // Also sync NCA
      syncClientProfileToSheets(silent: true); // Also sync Client Profile
    });
    
    // Initial pull from sheets on startup
    Future.delayed(const Duration(seconds: 5), () {
      syncFromSheets(silent: true);
      syncNCAFromSheets(silent: true); // Also pull NCA
      syncClientProfileFromSheets(silent: true); // Also pull Client Profile
    });
    
    // Periodic pull from sheets every 30 seconds (reduced frequency to prevent conflicts)
    // Skip pull sync if we just pushed to sheets (within last 15 seconds)
    Timer.periodic(const Duration(seconds: 30), (timer) {
      // Check if we recently pushed to sheets - if so, skip pull to avoid conflicts
      if (_lastPushSyncTime != null) {
        final timeSincePush = DateTime.now().difference(_lastPushSyncTime!);
        if (timeSincePush.inSeconds < 15) {
          print('⏸️ Skipping pull sync - app just pushed to sheets ${timeSincePush.inSeconds}s ago (cooldown active)');
          return;
        }
      }
      
      syncFromSheets(silent: true);
      syncNCAFromSheets(silent: true);
      syncClientProfileFromSheets(silent: true); // Also pull Client Profile
    });
    
    // Push to sheets every hour (both clients and NCA) - backup sync
    _periodicSyncTimer = Timer.periodic(const Duration(hours: 1), (timer) {
      syncToSheets(silent: true);
      syncNCAToSheets(silent: true); // Also sync NCA every hour
      syncClientProfileToSheets(silent: true); // Also sync Client Profile every hour
    });
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSyncEnabledKey, true);
    
    print('✅ Google Sheets auto-sync started (push every hour, instant updates via Realtime)');
  }
  
  /// Stop automatic syncing
  Future<void> stopAutoSync() async {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = null;
    
    // Unsubscribe from Realtime
    await _clientsChannel?.unsubscribe();
    _clientsChannel = null;
    await _ncaChannel?.unsubscribe();
    _ncaChannel = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSyncEnabledKey, false);
    
    print('⏸️ Google Sheets auto-sync stopped');
  }
  
  /// Check if auto-sync is enabled
  Future<bool> isAutoSyncEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoSyncEnabledKey) ?? true;
  }
  
  /// Sync clients to Google Sheets
  /// [silent] - If true, won't show errors to user (for background sync)
  Future<bool> syncToSheets({bool silent = false}) async {
    if (_isSyncing) {
      print('⏳ Auto-sync already in progress, skipping...');
      return false;
    }
    
    try {
      _isSyncing = true;
      
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot auto-sync: User not logged in');
        return false;
      }
      
      print('🔄 Starting auto-sync to Google Sheets...');
      
      // Check if user has a linked sheet
      // Use limit(1).single() to handle cases where multiple MFD profiles exist
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
      
      if (mfdProfileResponse == null) {
        if (!silent) print('⚠️ Cannot auto-sync: MFD profile not found');
        return false;
      }
      
      final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
      
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
      
      if (registryResponse == null) {
        if (!silent) print('⚠️ Cannot auto-sync: No active Google Sheet linked');
        return false;
      }
      
      final registry = registryResponse as Map<String, dynamic>;
      print('✅ Found linked sheet: ${registry['sheet_id']}');
      
      // Sync to sheets
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          if (!silent) print('⚠️ Cannot auto-sync: Session expired');
          return false;
        }
      }
      
      print('📤 Calling sync_to_sheets function...');
      final response = await supabaseClient.functions.invoke(
        'sync_to_sheets',
        body: <String, dynamic>{},
      );
      
      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        _lastSyncTime = DateTime.now();
        
        // Save last sync time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_lastSyncKey, _lastSyncTime!.millisecondsSinceEpoch);
        
        print('✅ Auto-sync successful: ${data['clients_count'] ?? 0} clients synced to Google Sheets');
        
        return true;
      } else {
        print('❌ Auto-sync failed: ${response.data?['error'] ?? 'Unknown error'}');
        return false;
      }
    } catch (e) {
      print('❌ Auto-sync error: $e');
      return false;
    } finally {
      _isSyncing = false;
    }
  }
  
  /// Sync clients FROM Google Sheets (pull changes)
  /// Note: This is called periodically, but Realtime handles instant updates
  /// [silent] - If true, won't show errors to user (for background sync)
  Future<bool> syncFromSheets({bool silent = false}) async {
    try {
      // 🔒 Block pull sync during edit cooldown to prevent reverting local changes
      if (_isInEditCooldown) {
        print('🔒 Skipping pull sync - in edit cooldown to prevent revert');
        return false;
      }
      
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot pull sync: User not logged in');
        return false;
      }
      
      print('🔄 Starting pull sync from Google Sheets...');
      
      // Check if user has a linked sheet
      // Use limit(1).single() to handle cases where multiple MFD profiles exist
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
      
      if (mfdProfileResponse == null) {
        if (!silent) print('⚠️ Cannot pull sync: MFD profile not found');
        return false;
      }
      
      final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
      
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
      
      if (registryResponse == null) {
        if (!silent) print('⚠️ Cannot pull sync: No active Google Sheet linked');
        return false;
      }
      
      final registry = registryResponse as Map<String, dynamic>;
      print('✅ Found linked sheet: ${registry['sheet_id']}');
      
      // Pull from sheets
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          if (!silent) print('⚠️ Cannot pull sync: Session expired');
          return false;
        }
      }
      
      print('📥 Calling sync_from_sheets_client_profile function (legacy clients sync)...');
      final response = await supabaseClient.functions.invoke(
        'sync_from_sheets_client_profile',
        body: <String, dynamic>{},
      );
      
      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        final updated = data['clients_updated'] ?? data['updated'] ?? 0;
        final created = data['clients_created'] ?? data['created'] ?? 0;
        
        print('✅ Pull sync successful: $updated updated, $created created from Google Sheets');
        // Note: Realtime subscription will automatically refresh UI when changes occur
        
        return true;
      } else {
        print('❌ Pull sync failed: ${response.data?['error'] ?? 'Unknown error'}');
        return false;
      }
    } catch (e) {
      print('❌ Pull sync error: $e');
      return false;
    }
  }
  
  /// Get last sync time
  DateTime? getLastSyncTime() => _lastSyncTime;
  
  /// Sync when app comes to foreground
  Future<void> onAppForeground() async {
    final autoSyncEnabled = await isAutoSyncEnabled();
    if (!autoSyncEnabled) return;
    
    // Push if last sync was more than 30 minutes ago
    if (_lastSyncTime == null || 
        DateTime.now().difference(_lastSyncTime!) > const Duration(minutes: 30)) {
      print('📱 App foregrounded, pushing to Google Sheets...');
      await syncToSheets(silent: true);
      await syncNCAToSheets(silent: true); // Also sync NCA
      await syncClientProfileToSheets(silent: true); // Also sync Client Profile
    }
    
    // Pull immediately when app comes to foreground
    print('📱 App foregrounded, pulling from Google Sheets...');
    await syncFromSheets(silent: true);
    await syncNCAFromSheets(silent: true); // Also pull NCA
    await syncClientProfileFromSheets(silent: true); // Also pull Client Profile
  }
  
  /// Sync all existing NCAs to Google Sheets (useful for initial sync)
  Future<bool> syncAllNCAToSheets({bool silent = false}) async {
    print('🔄 Syncing all existing NCAs to Google Sheets...');
    return await syncNCAToSheets(silent: silent);
  }
  
  /// Called when app goes to background (no longer needed with Realtime)
  void onAppBackground() {
    // Realtime continues to work in background, no action needed
  }
  
  /// Sync when clients are modified
  Future<void> onClientsModified() async {
    final autoSyncEnabled = await isAutoSyncEnabled();
    if (!autoSyncEnabled) {
      print('⚠️ Auto-sync is disabled - skipping push to Google Sheets');
      return;
    }
    
    // Sync immediately when clients are modified (no debounce)
    print('📝📝📝 Clients modified, syncing to Google Sheets immediately...');
    print('📝 Step 1: Syncing general clients...');
    final generalSyncResult = await syncToSheets(silent: true);
    print('📝 General sync result: $generalSyncResult');
    
    print('📝 Step 2: Syncing Client Profile...');
    final clientProfileSyncResult = await syncClientProfileToSheets(silent: true);
    print('📝 Client Profile sync result: $clientProfileSyncResult');
    
    if (clientProfileSyncResult) {
      print('✅✅✅ SUCCESS: Client Profile synced to Google Sheets!');
    } else {
      print('❌❌❌ FAILED: Client Profile sync to Google Sheets failed!');
    }
    
    // Mark that we just pushed to sheets - prevent pull sync for 15 seconds to avoid conflicts
    _lastPushSyncTime = DateTime.now();
    print('⏸️ Cooldown: Will skip pull sync for 15 seconds to prevent conflicts');
  }
  
  /// Sync when NCA records are modified
  /// Called automatically via Realtime subscription or manually
  Future<void> onNCAModified() async {
    print('🔔 onNCAModified() called - checking auto-sync status...');
    final autoSyncEnabled = await isAutoSyncEnabled();
    if (!autoSyncEnabled) {
      print('⏸️ Auto-sync disabled, skipping NCA sync');
      print('💡 TIP: Enable auto-sync in Profile → Google Sheets Sync settings');
      return;
    }
    
    print('✅ Auto-sync is enabled, proceeding with sync...');
    
    // Sync immediately when NCA records are modified (no debounce, no delay)
    print('📝 NCA modified, syncing to Google Sheets immediately (real-time)...');
    print('🔄 Calling syncNCAToSheets() now...');
    
    // Await the sync to ensure it completes and log the result
    try {
      final success = await syncNCAToSheets(silent: true);
      if (success) {
        print('✅ NCA sync completed successfully!');
      } else {
        print('⚠️ NCA sync returned false - check logs above for details');
        print('⚠️ This might mean:');
        print('   - No NCAs found for this user');
        print('   - assigned_mfd_user_id mismatch');
        print('   - Edge Function error');
      }
    } catch (error, stackTrace) {
      print('❌ Error in NCA sync: $error');
      print('❌ Stack trace: $stackTrace');
    }
  }
  
  /// Sync NCA to Google Sheets
  Future<bool> syncNCAToSheets({bool silent = false}) async {
    if (_isSyncingNCA) {
      print('⏳ NCA sync already in progress, skipping...');
      return false;
    }
    
    try {
      _isSyncingNCA = true;
      
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot sync NCA: User not logged in');
        return false;
      }
      
      print('🚀🚀🚀 PUSH SYNC: Starting NCA sync TO Google Sheets (app → sheets)...');
      print('🚀 This is PUSH sync - data goes FROM app TO sheets');
      
      // Check if user has a linked sheet
      // Use limit(1).single() to handle cases where multiple MFD profiles exist
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
      
      if (mfdProfileResponse == null) {
        if (!silent) print('⚠️ Cannot sync NCA: MFD profile not found');
        return false;
      }
      
      final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
      
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
      
      if (registryResponse == null) {
        if (!silent) print('⚠️ Cannot sync NCA: No active Google Sheet linked');
        return false;
      }
      
      final registry = registryResponse as Map<String, dynamic>;
      print('✅ Found linked sheet: ${registry['sheet_id']}');
      
      // Sync to sheets
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          if (!silent) print('⚠️ Cannot sync NCA: Session expired');
          return false;
        }
      }
      
      print('📤 Calling sync_to_sheets function for NCA...');
      print('📤 Request body: {module: nca}');
      print('📤 User ID: ${currentUser.id}');
      print('📤 MFD ID: ${mfdProfile['id']}');
      print('📤 Sheet ID: ${registry['sheet_id']}');
      
      final response = await supabaseClient.functions.invoke(
        'sync_to_sheets',
        body: <String, dynamic>{
          'module': 'nca',
        },
      );
      
      print('📥 Response status: ${response.status}');
      print('📥 Response data: ${response.data}');
      
      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        final ncaCount = data['nca_count'] ?? 0;
        
        // Verify we actually got data
        if (ncaCount == 0) {
          print('⚠️⚠️⚠️ CRITICAL: NCA sync returned success but 0 entries! ⚠️⚠️⚠️');
          print('⚠️ This could mean:');
          print('   1. No NCAs exist for this user');
          print('   2. NCAs exist but assigned_mfd_user_id does not match');
          print('   3. Edge Function query is incorrect');
          print('⚠️ User ID: ${currentUser.id}');
          print('⚠️ MFD ID: ${mfdProfile['id']}');
          print('⚠️ Check Edge Function logs in Supabase Dashboard for details');
          
          // Check if there's a warning in the response
          if (data.containsKey('warning')) {
            print('⚠️ Edge Function warning: ${data['warning']}');
            return false; // Return false if there's a warning
          }
          
          // CRITICAL: Return false if 0 entries - this is likely an error
          print('❌ Returning false because 0 entries were synced');
          return false;
        }
        
        _lastSyncTime = DateTime.now();
        
        // Save last sync time
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_lastSyncKey, _lastSyncTime!.millisecondsSinceEpoch);
        
        print('✅✅✅ PUSH SYNC SUCCESS: $ncaCount NCA entries synced TO Google Sheets!');
        print('✅ Data successfully pushed FROM app TO sheets');
        print('📊 Sync details: ${data.toString()}');
        print('📋 Sheet ID: ${data['sheet_id']}, Sheet Name: ${data['sheet_name']}');
        print('✅ Check your Google Sheet "NCA" tab - entries should be there now!');
        
        return true;
      } else {
        final errorData = response.data as Map<String, dynamic>?;
        final errorMsg = errorData?['error'] ?? errorData?['details'] ?? 'Unknown error';
        print('❌ NCA sync failed: $errorMsg');
        print('❌ Full error response: ${response.data}');
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ NCA sync error: $e');
      print('❌ Stack trace: $stackTrace');
      if (!silent) {
        print('❌ Full error details: ${e.toString()}');
      }
      return false;
    } finally {
      _isSyncingNCA = false;
    }
  }
  
  /// Sync NCA FROM Google Sheets (pull changes)
  Future<bool> syncNCAFromSheets({bool silent = false}) async {
    try {
      // 🔒 Block pull sync during edit cooldown to prevent reverting local changes
      if (_isInEditCooldown) {
        print('🔒 Skipping NCA pull sync - in edit cooldown to prevent revert');
        return false;
      }
      
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot pull sync NCA: User not logged in');
        return false;
      }
      
      print('🔽🔽🔽 PULL SYNC: Starting NCA pull FROM Google Sheets (Sheets → App)...');
      print('🔽 This reads data FROM Google Sheet and updates the app database');
      
      // Check if user has a linked sheet
      // Use limit(1).single() to handle cases where multiple MFD profiles exist
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
      
      if (mfdProfileResponse == null) {
        if (!silent) print('⚠️ Cannot pull sync NCA: MFD profile not found');
        return false;
      }
      
      final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
      
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
      
      if (registryResponse == null) {
        if (!silent) print('⚠️ Cannot pull sync NCA: No active Google Sheet linked');
        return false;
      }
      
      final registry = registryResponse as Map<String, dynamic>;
      print('✅ Found linked sheet: ${registry['sheet_id']}');
      
      // Pull from sheets
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          if (!silent) print('⚠️ Cannot pull sync NCA: Session expired');
          return false;
        }
      }
      
      print('📥 Calling sync_from_sheets_nca function...');
      final response = await supabaseClient.functions.invoke(
        'sync_from_sheets_nca',
        body: <String, dynamic>{},
      );
      
      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        final updated = data['nca_updated'] ?? data['updated'] ?? 0;
        final created = data['nca_created'] ?? data['created'] ?? 0;
        
        // Always trigger UI refresh, even if 0 changes (to be safe)
        if (updated == 0 && created == 0) {
          // No changes, but still return true
        } else {
          print('✅✅✅ PULL SYNC SUCCESS: $updated updated, $created created from Google Sheets!');
        }
        
        // CRITICAL: Always refresh UI after pull sync
        print('🔄 Auto-refreshing NCA providers to show changes...');
        _onPullSyncComplete?.call();
        
        return true;
      } else {
        final errorData = response.data as Map<String, dynamic>?;
        final errorMsg = errorData?['error'] ?? errorData?['details'] ?? 'Unknown error';
        print('❌ NCA pull sync failed: $errorMsg');
        print('❌ Response status: ${response.status}');
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ NCA pull sync error: $e');
      print('❌ Error type: ${e.runtimeType}');
      if (e.toString().contains('Network connection lost') || e.toString().contains('500')) {
        print('⚠️ Network error detected - this might be a temporary issue');
        print('⚠️ The sync will retry automatically on next periodic sync');
      }
      return false;
    }
  }
  
  /// Manually trigger pull sync from Google Sheets
  /// Useful for forcing an immediate refresh
  Future<bool> triggerPullSync() async {
    print('🔄 Manually triggering pull sync from Google Sheets...');
    return await syncFromSheets(silent: false);
  }
  
  /// Sync Client Profile to Google Sheets
  Future<bool> syncClientProfileToSheets({bool silent = false}) async {
    try {
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot sync Client Profile: User not logged in');
        return false;
      }
      
      print('🚀🚀🚀 PUSH SYNC: Starting Client Profile sync TO Google Sheets (app → sheets)...');
      
      // Check if user has a linked sheet
      // Use limit(1).single() to handle cases where multiple MFD profiles exist
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
      
      if (mfdProfileResponse == null) {
        if (!silent) print('⚠️ Cannot sync Client Profile: MFD profile not found');
        return false;
      }
      
      final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
      
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
      
      if (registryResponse == null) {
        if (!silent) print('⚠️ Cannot sync Client Profile: No active Google Sheet linked');
        return false;
      }
      
      final registry = registryResponse as Map<String, dynamic>;
      print('✅ Found linked sheet: ${registry['sheet_id']}');
      
      // Sync to sheets
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          if (!silent) print('⚠️ Cannot sync Client Profile: Session expired');
          return false;
        }
      }
      
      print('📤 Calling sync_to_sheets function for Client Profile...');
      print('📤 Request body: module=client_profile');
      
      try {
        final response = await supabaseClient.functions.invoke(
          'sync_to_sheets',
          body: <String, dynamic>{
            'module': 'client_profile',
          },
        );
        
        print('📤 Response status: ${response.status}');
        print('📤 Response data: ${response.data}');
        
        if (response.status == 200) {
          final data = response.data as Map<String, dynamic>;
          final clientCount = data['clients_count'] ?? data['client_profile_count'] ?? 0;
          
          print('✅✅✅ PUSH SYNC SUCCESS: $clientCount Client Profile entries synced TO Google Sheets!');
          print('✅ Sheet ID: ${data['sheet_id'] ?? 'unknown'}');
          print('✅ Sheet Name: ${data['sheet_name'] ?? 'Client Profile'}');
          return true;
        } else {
          final errorData = response.data as Map<String, dynamic>?;
          final errorMsg = errorData?['error'] ?? errorData?['details'] ?? errorData?['message'] ?? 'Unknown error';
          print('❌❌❌ Client Profile sync failed!');
          print('❌ Status code: ${response.status}');
          print('❌ Error message: $errorMsg');
          print('❌ Full error data: $errorData');
          return false;
        }
      } catch (e, stackTrace) {
        print('❌❌❌ Exception during Client Profile sync!');
        print('❌ Error: $e');
        print('❌ Stack trace: $stackTrace');
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ Client Profile sync error: $e');
      print('❌ Stack trace: $stackTrace');
      return false;
    }
  }
  
  /// Sync Client Profile FROM Google Sheets (pull changes)
  Future<bool> syncClientProfileFromSheets({bool silent = false}) async {
    try {
      // 🔒 Block pull sync during edit cooldown to prevent reverting local changes
      if (_isInEditCooldown) {
        print('🔒 Skipping Client Profile pull sync - in edit cooldown to prevent revert');
        return false;
      }
      
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      
      if (currentUser == null) {
        if (!silent) print('⚠️ Cannot pull sync Client Profile: User not logged in');
        return false;
      }
      
      print('🔽🔽🔽 PULL SYNC: Starting Client Profile pull FROM Google Sheets (Sheets → App)...');
      
      // Set flag to prevent push sync during pull (prevents sync loops)
      _isPullingFromSheets = true;
      
      try {
        // Check if user has a linked sheet
        // Use limit(1).single() to handle cases where multiple MFD profiles exist
        final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id, email, google_sheets_enabled, google_sheets_id')
          .eq('email', currentUser.email!)  // Match by email to get the right MFD
          .eq('google_sheets_enabled', true)
          .maybeSingle();
        
        if (mfdProfileResponse == null) {
          if (!silent) print('⚠️ Cannot pull sync Client Profile: MFD profile not found');
          _isPullingFromSheets = false;
          return false;
        }
        
        final mfdProfile = mfdProfileResponse as Map<String, dynamic>;
        
        final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();
        
        if (registryResponse == null) {
          if (!silent) print('⚠️ Cannot pull sync Client Profile: No active Google Sheet linked');
          _isPullingFromSheets = false;
          return false;
        }
        
        final registry = registryResponse as Map<String, dynamic>;
        print('✅ Found linked sheet: ${registry['sheet_id']}');
        
        // Pull from sheets
        var session = supabaseClient.auth.currentSession;
        if (session == null) {
          final refreshedSession = await supabaseClient.auth.refreshSession();
          session = refreshedSession.session;
          if (session == null) {
            if (!silent) print('⚠️ Cannot pull sync Client Profile: Session expired');
            _isPullingFromSheets = false;
            return false;
          }
        }
        
        print('📥 Calling sync_from_sheets_client_profile function...');
        try {
          final response = await supabaseClient.functions.invoke(
            'sync_from_sheets_client_profile',
            body: <String, dynamic>{},
          ).timeout(
            const Duration(seconds: 120), // 2 minute timeout
            onTimeout: () {
              throw TimeoutException('Sync function timed out after 120 seconds');
            },
          );
          
          print('📥 Response status: ${response.status}');
          print('📥 Response data type: ${response.data.runtimeType}');
          
          if (response.status == 200) {
            final data = response.data as Map<String, dynamic>;
            final updated = data['clients_updated'] ?? data['client_profile_updated'] ?? data['updated'] ?? 0;
            final created = data['clients_created'] ?? data['client_profile_created'] ?? data['created'] ?? 0;
            
            print('✅✅✅ PULL SYNC SUCCESS: $updated updated, $created created from Google Sheets!');
            
            // Trigger UI refresh
            _onPullSyncComplete?.call();
            
            return true;
          } else {
            final errorData = response.data as Map<String, dynamic>?;
            final errorMsg = errorData?['error'] ?? errorData?['details'] ?? errorData?['message'] ?? 'Unknown error';
            print('❌ Client Profile pull sync failed: Status ${response.status}, Error: $errorMsg');
            print('❌ Full error response: ${response.data}');
            return false;
          }
        } on TimeoutException catch (e) {
          print('❌ Client Profile sync timed out: $e');
          print('⚠️ This might be due to a large dataset. The sync will retry automatically.');
          return false;
        } catch (e, stackTrace) {
          print('❌ Error calling sync_from_sheets function: $e');
          print('❌ Error type: ${e.runtimeType}');
          print('❌ Stack trace: $stackTrace');
          // Don't rethrow - return false to allow retry
          return false;
        }
      } finally {
        // Always clear the flag after pull sync completes (with a small delay to let Realtime events settle)
        Future.delayed(const Duration(seconds: 2), () {
          _isPullingFromSheets = false;
          print('✅ Pull sync flag cleared - push sync re-enabled');
        });
      }
    } catch (e, stackTrace) {
      print('❌ Client Profile pull sync error: $e');
      print('❌ Stack trace: $stackTrace');
      // Clear flag on error too
      _isPullingFromSheets = false;
      return false;
    }
  }
  
  /// Dispose resources
  void dispose() {
    _periodicSyncTimer?.cancel();
    _periodicSyncTimer = null;
    _clientsChannel?.unsubscribe();
    _clientsChannel = null;
    _ncaChannel?.unsubscribe();
    _ncaChannel = null;
  }
}

