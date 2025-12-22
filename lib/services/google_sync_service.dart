import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as gdrive;
import 'package:googleapis/sheets/v4.dart' as gsheets;
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Google Drive/Sheets sync for Clients and Goals.
///
/// IMPORTANT ASSUMPTION:
/// We use a Google Spreadsheet stored in Drive (title: "ClientDatabase")
/// instead of a raw XLSX file so we can support two-way sync and change
/// polling. The sheet can be exported as XLSX from Drive if needed.
///
/// This service:
/// - Signs in with Google using Drive+Sheets scopes
/// - Ensures a spreadsheet exists and stores its fileId in Supabase
/// - Pushes app data → sheet (clients/goals)
/// - Pulls sheet → app by polling Drive file modifiedTime
/// - Records last_sync_at in Supabase table `sync_status`
class GoogleSyncService {
  GoogleSyncService._();
  static final GoogleSyncService instance = GoogleSyncService._();

  static const _spreadsheetTitle = 'ClientDatabase';
  // Scopes: Drive file-level access and Sheets read/write.
  static const _scopes = <String>[
    gdrive.DriveApi.driveFileScope,
    gsheets.SheetsApi.spreadsheetsScope,
  ];

  GoogleSignIn? _googleSignIn;
  GoogleSignInAccount? _account;
  http.Client? _authClient;

  gdrive.DriveApi? _drive;
  gsheets.SheetsApi? _sheets;

  String? _spreadsheetId;
  DateTime? _lastSheetModifiedAt;

  // Poll timer for Sheet → App changes
  Timer? _pollTimer;
  // Debounce for App → Sheet pushes
  Timer? _debouncePushTimer;
  // Supabase realtime channels
  RealtimeChannel? _clientsChannel;
  RealtimeChannel? _goalsChannel;

  // Public observable sync state
  final ValueNotifier<DateTime?> lastSyncedAt = ValueNotifier<DateTime?>(null);
  final ValueNotifier<bool> isSyncing = ValueNotifier<bool>(false);

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<void> initialize() async {
    _googleSignIn ??= GoogleSignIn(
      scopes: _scopes,
    );
    _account = _googleSignIn!.currentUser ?? await _googleSignIn!.signInSilently();
    if (_account == null) {
      // Will sign-in on demand
      return;
    }
    await _prepareApis();
    await _ensureSpreadsheet();
    await _loadLastSync();
    _startPolling();
    _attachRealtime();
  }

  Future<void> signIn() async {
    _googleSignIn ??= GoogleSignIn(scopes: _scopes);
    _account = await _googleSignIn!.signIn();
    if (_account == null) {
      throw Exception('Google sign-in aborted');
    }
    await _prepareApis();
    await _ensureSpreadsheet();
    await _loadLastSync();
    _startPolling();
    _attachRealtime();
  }

  Future<void> signOut() async {
    await _googleSignIn?.disconnect();
    _account = null;
    _authClient?.close();
    _authClient = null;
    _drive = null;
    _sheets = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    try {
      await _clientsChannel?.unsubscribe();
      await _goalsChannel?.unsubscribe();
    } catch (_) {}
    _clientsChannel = null;
    _goalsChannel = null;
  }

  Future<void> _prepareApis() async {
    if (_account == null) return;
    final headers = await _account!.authHeaders;
    _authClient = _GoogleAuthClient(headers);
    _drive = gdrive.DriveApi(_authClient!);
    _sheets = gsheets.SheetsApi(_authClient!);
  }

  /// Ensure a Google Spreadsheet named [_spreadsheetTitle] exists.
  /// Cache its spreadsheetId in Supabase `sync_status`.
  Future<void> _ensureSpreadsheet() async {
    _spreadsheetId = await _getStoredSpreadsheetId();
    if (_spreadsheetId != null) {
      // Validate it still exists
      try {
        await _drive!.files.get(_spreadsheetId!, $fields: 'id, name, modifiedTime, mimeType');
        return;
      } catch (_) {
        // Not found -> recreate
      }
    }

    // Try to find by name in Drive
    final q = "name='$_spreadsheetTitle' and mimeType='application/vnd.google-apps.spreadsheet' and trashed=false";
    final list = await _drive!.files.list(q: q, $fields: 'files(id, name, modifiedTime)');
    if (list.files != null && list.files!.isNotEmpty) {
      final f = list.files!.first;
      _spreadsheetId = f.id;
    } else {
      // Create a new spreadsheet
      final created = await _sheets!.spreadsheets.create(
        gsheets.Spreadsheet(
          properties: gsheets.SpreadsheetProperties(title: _spreadsheetTitle),
          sheets: [
            gsheets.Sheet(properties: gsheets.SheetProperties(title: 'Clients')),
            gsheets.Sheet(properties: gsheets.SheetProperties(title: 'Goals')),
          ],
        ),
      );
      _spreadsheetId = created.spreadsheetId;
    }
    await _storeSpreadsheetId(_spreadsheetId!);
  }

  /// Public entry to trigger a sync now (both directions).
  Future<void> syncNow() async {
    await initializeIfNeeded();
    await _twoWaySync();
  }

  Future<void> initializeIfNeeded() async {
    if (_sheets == null || _drive == null || _spreadsheetId == null) {
      if (_account == null) {
        await signIn();
      } else {
        await _prepareApis();
        await _ensureSpreadsheet();
      }
    }
  }

  /// Debounced push for app-side changes (App → Sheet).
  void triggerDebouncedPush() {
    _debouncePushTimer?.cancel();
    _debouncePushTimer = Timer(const Duration(seconds: 2), () async {
      await initializeIfNeeded();
      await _pushAppToSheet();
    });
  }

  /// Start polling Drive modifiedTime to detect Sheet → App changes.
  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      try {
        await _detectSheetChangesAndPull();
      } catch (_) {}
    });
  }

  /// Start Supabase realtime subscriptions to trigger App → Sheet pushes.
  void _startRealtimeSubscriptions() {
    if (_clientsChannel != null || _goalsChannel != null) return;
    
    final client = _supabase;
    
    // Subscribe to clients table changes
    _clientsChannel = client
        .channel('google_sync_clients')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'clients',
          callback: (_) {
            triggerDebouncedPush();
          },
        )
        .subscribe();
    
    // Subscribe to goals table changes
    _goalsChannel = client
        .channel('google_sync_goals')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'goals',
          callback: (_) {
            triggerDebouncedPush();
          },
        )
        .subscribe();
  }

  void _attachRealtime() {
    try {
      _clientsChannel ??= _supabase
          .channel('public:clients')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'clients',
            callback: (payload) {
              triggerDebouncedPush();
            },
          )
          .subscribe();
    } catch (_) {}
    try {
      _goalsChannel ??= _supabase
          .channel('public:goals')
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'goals',
            callback: (payload) {
              triggerDebouncedPush();
            },
          )
          .subscribe();
    } catch (_) {}
  }

  Future<void> _twoWaySync() async {
    if (isSyncing.value) return;
    isSyncing.value = true;
    try {
      await _pushAppToSheet();
      await _detectSheetChangesAndPull(force: true);
      final now = DateTime.now();
      lastSyncedAt.value = now;
      await _setLastSync(now);
    } finally {
      isSyncing.value = false;
    }
  }

  /// Fetch clients/goals from Supabase and write to the Sheets.
  Future<void> _pushAppToSheet() async {
    if (_spreadsheetId == null) return;
    // Load data from Supabase
    final clients = await _supabase.from('clients').select('*');
    List<Map<String, dynamic>> goals = [];
    try {
      goals = await _supabase.from('goals').select('*');
    } catch (_) {
      // Optional table
    }

    // Build values
    final clientHeaders = ['id', 'name', 'age', 'risk_profile', 'email', 'phone'];
    final clientRows = <List<Object?>>[
      clientHeaders,
      ...clients.map((c) => [
            c['id'] ?? '',
            c['name'] ?? '',
            c['age'] ?? '',
            c['riskProfile'] ?? c['risk_profile'] ?? '',
            c['email'] ?? '',
            c['phone'] ?? '',
          ]),
    ];

    final goalHeaders = ['id', 'client_id', 'title', 'amount', 'target_date', 'status'];
    final goalRows = <List<Object?>>[
      goalHeaders,
      ...goals.map((g) => [
            g['id'] ?? '',
            g['client_id'] ?? g['clientId'] ?? '',
            g['title'] ?? '',
            g['amount'] ?? '',
            g['target_date'] ?? g['targetDate'] ?? '',
            g['status'] ?? '',
          ]),
    ];

    // Clear ranges and write new values
    final batch = gsheets.BatchUpdateValuesRequest(
      valueInputOption: 'RAW',
      data: [
        gsheets.ValueRange(range: 'Clients!A1', values: clientRows),
        gsheets.ValueRange(range: 'Goals!A1', values: goalRows),
      ],
    );
    await _sheets!.spreadsheets.values.batchUpdate(batch, _spreadsheetId!);
  }

  /// Pull updates from Sheets → App when Drive modifiedTime changed.
  Future<void> _detectSheetChangesAndPull({bool force = false}) async {
    if (_spreadsheetId == null) return;
    final fileResponse = await _drive!.files.get(_spreadsheetId!, $fields: 'id, modifiedTime');
    final file = fileResponse as gdrive.File;
    DateTime? modified;
    if (file.modifiedTime != null) {
      // modifiedTime is a String in RFC 3339 format
      final modifiedTimeStr = file.modifiedTime.toString();
      modified = DateTime.tryParse(modifiedTimeStr)?.toLocal();
    }
    if (!force && modified != null && _lastSheetModifiedAt != null) {
      if (!modified.isAfter(_lastSheetModifiedAt!)) {
        return; // No change
      }
    }
    _lastSheetModifiedAt = modified ?? DateTime.now();

    // Read values
    final clientResp = await _sheets!.spreadsheets.values.get(_spreadsheetId!, 'Clients');
    final goalResp = await _sheets!.spreadsheets.values.get(_spreadsheetId!, 'Goals');

    await _applySheetToApp(clientResp.values, goalResp.values);

    final now = DateTime.now();
    lastSyncedAt.value = now;
    await _setLastSync(now);
  }

  /// Merge sheet rows into Supabase tables (idempotent upserts).
  Future<void> _applySheetToApp(List<List<Object?>>? clientsTable, List<List<Object?>>? goalsTable) async {
    // Clients
    if (clientsTable != null && clientsTable.isNotEmpty) {
      final headers = clientsTable.first.map((e) => (e ?? '').toString()).toList();
      final idIdx = headers.indexOf('id');
      for (var i = 1; i < clientsTable.length; i++) {
        final row = clientsTable[i];
        if (row.isEmpty || idIdx < 0) continue;
        final id = (row[idIdx] ?? '').toString();
        if (id.isEmpty) continue;
        final data = <String, dynamic>{};
        for (var c = 0; c < headers.length && c < row.length; c++) {
          final key = headers[c];
          final value = row[c];
          switch (key) {
            case 'risk_profile':
              data['risk_profile'] = value;
              break;
            default:
              data[key] = value;
          }
        }
        await _supabase.from('clients').upsert(data, onConflict: 'id');
      }
    }

    // Goals
    if (goalsTable != null && goalsTable.isNotEmpty) {
      final headers = goalsTable.first.map((e) => (e ?? '').toString()).toList();
      final idIdx = headers.indexOf('id');
      for (var i = 1; i < goalsTable.length; i++) {
        final row = goalsTable[i];
        if (row.isEmpty || idIdx < 0) continue;
        final id = (row[idIdx] ?? '').toString();
        if (id.isEmpty) continue;
        final data = <String, dynamic>{};
        for (var c = 0; c < headers.length && c < row.length; c++) {
          final key = headers[c];
          final value = row[c];
          switch (key) {
            case 'client_id':
              data['client_id'] = value;
              break;
            case 'target_date':
              data['target_date'] = value;
              break;
            default:
              data[key] = value;
          }
        }
        await _supabase.from('goals').upsert(data, onConflict: 'id');
      }
    }
  }

  Future<void> _setLastSync(DateTime when) async {
    await _supabase.from('sync_status').upsert({
      'id': 'google_drive_client_db',
      'last_sync_at': when.toIso8601String(),
      'spreadsheet_id': _spreadsheetId,
    });
  }

  Future<void> _loadLastSync() async {
    try {
      final resp = await _supabase.from('sync_status').select().eq('id', 'google_drive_client_db').maybeSingle();
      if (resp != null) {
        final ts = resp['last_sync_at'] as String?;
        final ss = resp['spreadsheet_id'] as String?;
        if (ts != null) {
          lastSyncedAt.value = DateTime.tryParse(ts)?.toLocal();
        }
        if (ss != null && (ss as String).isNotEmpty) {
          _spreadsheetId = ss;
        }
      }
    } catch (_) {}
  }

  Future<String?> _getStoredSpreadsheetId() async {
    try {
      final resp = await _supabase.from('sync_status').select('spreadsheet_id').eq('id', 'google_drive_client_db').maybeSingle();
      return resp?['spreadsheet_id'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> _storeSpreadsheetId(String id) async {
    await _supabase.from('sync_status').upsert({
      'id': 'google_drive_client_db',
      'spreadsheet_id': id,
    });
  }
}

/// Minimal auth client that injects Google OAuth headers.
class _GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final IOClient _client = IOClient();
  _GoogleAuthClient(this._headers);
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}



