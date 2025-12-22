import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../data/models.dart';

class RecycleBinService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get all deleted items in the recycle bin
  Future<List<RecycleBinItem>> getRecycleBinItems() async {
    try {
      // Fetch from recycle_bin table (for other items like tasks, clients, etc.)
      final response = await _client
          .from('recycle_bin')
          .select('*')
          .neq('item_type', 'note')  // Exclude notes (they're now in diary_notes with is_deleted = true)
          .order('deleted_at', ascending: false);

      final recycleBinItems = (response as List).map((data) => RecycleBinItem.fromJson(data)).toList();
      
      // Also fetch deleted notes from diary_notes table
      print('RecycleBinService: Fetching deleted notes from diary_notes (is_deleted = true)...');
      
      // BULLETPROOF: Check if user is authenticated
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        print('RecycleBinService: No authenticated user, skipping deleted notes');
      } else {
        final deletedNotesResponse = await _client
            .from('diary_notes')
            .select('*')
            .eq('is_deleted', true)
            .eq('assigned_mfd_user_id', currentUser.id)  // BULLETPROOF: Filter by current user
            .order('updated_at', ascending: false);  // Use updated_at since that's when it was deleted
      
        print('RecycleBinService: Found ${(deletedNotesResponse as List).length} deleted notes');
        
        // Convert deleted notes to RecycleBinItem format
        for (var noteData in (deletedNotesResponse as List)) {
          print('RecycleBinService: Processing deleted note: ${noteData['title']} (ID: ${noteData['id']})');
          final deletedAt = DateTime.parse(noteData['updated_at'] as String);
          recycleBinItems.add(RecycleBinItem(
            id: 'note_${noteData['id']}',  // Unique ID for recycle bin display
            itemId: noteData['id'] as String,
            itemType: 'note',
            itemName: (noteData['title'] as String).isEmpty 
                ? (noteData['content'] as String).substring(0, (noteData['content'] as String).length > 50 ? 50 : (noteData['content'] as String).length)
                : noteData['title'] as String,
            itemData: {
              'id': noteData['id'],
              'title': noteData['title'],
              'content': noteData['content'],
              'category': noteData['category'],
              'createdAt': noteData['created_at'],
              'updatedAt': noteData['updated_at'],
              'tags': noteData['tags'],
              'isImportant': noteData['is_important'],
            },
            clientId: null,
            deletedAt: deletedAt,
            autoDeleteAt: deletedAt.add(const Duration(days: 30)),  // Auto-delete after 30 days
            isImportant: noteData['is_important'] as bool? ?? false,
          ));
        }
      }
      
      // Sort all items by deletion time
      recycleBinItems.sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
      
      return recycleBinItems;
    } catch (e) {
      print('Error fetching recycle bin items: $e');
      return [];
    }
  }

  /// Add an item to the recycle bin (soft delete)
  Future<void> addToRecycleBin({
    required String itemId,
    required String itemType,
    required String itemName,
    required Map<String, dynamic> itemData,
    String? clientId,
    bool isImportant = false,
  }) async {
    try {
      print('RecycleBinService: Adding to recycle bin - ID: $itemId, Type: $itemType, Name: "$itemName"');
      print('RecycleBinService: Item data keys: ${itemData.keys.join(", ")}');
      
      final result = await _client.from('recycle_bin').insert({
        'item_id': itemId,
        'item_type': itemType,
        'item_name': itemName,
        'item_data': itemData,
        'client_id': clientId,
        'is_important': isImportant,
        'deleted_at': DateTime.now().toIso8601String(),
        'auto_delete_at': DateTime.now().add(const Duration(days: 45)).toIso8601String(),
      }).select();
      
      print('RecycleBinService: Successfully added to recycle bin. Result: $result');
    } catch (e) {
      print('RecycleBinService ERROR adding item to recycle bin: $e');
      rethrow;
    }
  }

  /// Restore an item from the recycle bin
  Future<void> restoreItem(String itemId) async {
    try {
      print('RecycleBinService: Starting restore for item: $itemId');
      
      // Check if this is a note (notes are stored directly in diary_notes with is_deleted flag)
      // Notes have IDs that are timestamps (numeric strings)
      // First, try to restore as a note directly from diary_notes
      final noteCheck = await _client
          .from('diary_notes')
          .select('id, title, is_deleted')
          .eq('id', itemId)
          .eq('is_deleted', true)
          .maybeSingle();
      
      if (noteCheck != null) {
        print('RecycleBinService: Item is a NOTE, restoring from diary_notes...');
        // This is a note, restore it using soft delete flag
        await _client
            .from('diary_notes')
            .update({
              'is_deleted': false,
              'deleted_at': null,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', itemId);
        print('RecycleBinService: Note restored successfully (set is_deleted = false)');
        return; // Done - notes don't need recycle_bin table cleanup
      }
      
      // Not a note, handle other item types from recycle_bin table
      print('RecycleBinService: Item is not a note, fetching from recycle_bin table...');
      final response = await _client
          .from('recycle_bin')
          .select('*')
          .eq('item_id', itemId)
          .order('deleted_at', ascending: false)
          .limit(1)
          .single();

      final item = RecycleBinItem.fromJson(response);
      print('RecycleBinService: Found item type: ${item.itemType}');
      
      // Restore based on item type
      switch (item.itemType) {
        case 'client':
          await _restoreClient(item);
          break;
        case 'goal':
          await _restoreGoal(item);
          break;
        case 'task':
          await _restoreTask(item);
          break;
        case 'touchpoint':
          await _restoreTouchpoint(item);
          break;
        case 'nca':
          await _restoreNCA(item);
          break;
        case 'ebu':
          await _restoreEBU(item);
          break;
        case 'meeting':
          await _restoreMeeting(item);
          break;
        case 'note':
          // Shouldn't reach here, but handle just in case
          await _restoreNote(item);
          break;
      }

      // Remove ALL entries with this item_id from recycle bin (in case of duplicates)
      print('RecycleBinService: Removing all entries for item $itemId from recycle_bin table...');
      final deleteResult = await _client.from('recycle_bin').delete().eq('item_id', itemId).select();
      print('RecycleBinService: Successfully removed ${(deleteResult as List).length} entry(ies) from recycle bin');
    } catch (e) {
      print('RecycleBinService ERROR during restore: $e');
      rethrow;
    }
  }

  /// Permanently delete an item from recycle bin
  Future<void> permanentlyDeleteItem(String itemId) async {
    try {
      print('RecycleBinService: Permanently deleting item: $itemId');
      
      // Check if this is a note (stored in diary_notes with is_deleted flag)
      final noteCheck = await _client
          .from('diary_notes')
          .select('id, title')
          .eq('id', itemId)
          .eq('is_deleted', true)
          .maybeSingle();
      
      if (noteCheck != null) {
        print('RecycleBinService: Item is a NOTE, permanently deleting from diary_notes...');
        // This is a note - permanently delete it from diary_notes table
        final result = await _client
            .from('diary_notes')
            .delete()
            .eq('id', itemId)
            .select();
        print('RecycleBinService: Note permanently deleted. Rows deleted: ${(result as List).length}');
        return;
      }
      
      // Not a note - delete from recycle_bin table (for other item types)
      print('RecycleBinService: Item is not a note, deleting from recycle_bin table...');
      final result = await _client
          .from('recycle_bin')
          .delete()
          .eq('item_id', itemId)
          .select();
      print('RecycleBinService: Item permanently deleted from recycle_bin. Rows deleted: ${(result as List).length}');
    } catch (e) {
      print('RecycleBinService ERROR permanently deleting item: $e');
      rethrow;
    }
  }

  /// Empty the entire recycle bin
  Future<void> emptyRecycleBin() async {
    try {
      print('RecycleBinService: Emptying recycle bin...');
      
      // Step 1: Delete all notes with is_deleted = true from diary_notes
      // Use NOT .select() to avoid any potential issues with returning deleted data
      print('RecycleBinService: Deleting all soft-deleted notes from diary_notes...');
      try {
        await _client
            .from('diary_notes')
            .delete()
            .eq('is_deleted', true);
        print('RecycleBinService: Deleted soft-deleted notes from diary_notes successfully');
      } catch (e) {
        print('RecycleBinService: Error deleting notes: $e');
        // Try alternative approach - get IDs first, then delete one by one
        print('RecycleBinService: Trying alternative deletion approach...');
        final notesToDelete = await _client
            .from('diary_notes')
            .select('id')
            .eq('is_deleted', true);
        
        print('RecycleBinService: Found ${(notesToDelete as List).length} notes to delete');
        for (var note in notesToDelete) {
          try {
            await _client
                .from('diary_notes')
                .delete()
                .eq('id', note['id']);
            print('RecycleBinService: Deleted note ${note['id']}');
          } catch (deleteError) {
            print('RecycleBinService: Failed to delete note ${note['id']}: $deleteError');
          }
        }
      }
      
      // Step 2: Delete all items from recycle_bin table (for other item types)
      print('RecycleBinService: Deleting all items from recycle_bin table...');
      try {
        await _client
            .from('recycle_bin')
            .delete()
            .gte('id', 0);
        print('RecycleBinService: Deleted items from recycle_bin successfully');
      } catch (e) {
        print('RecycleBinService: Error deleting from recycle_bin: $e');
      }
      
      print('RecycleBinService: Recycle bin emptied successfully');
    } catch (e) {
      print('RecycleBinService ERROR emptying recycle bin: $e');
      rethrow;
    }
  }

  /// Auto-cleanup items older than 45 days
  Future<void> autoCleanup() async {
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 45));
      
      await _client
          .from('recycle_bin')
          .delete()
          .lt('deleted_at', cutoffDate.toIso8601String());
          
      print('🧹 Auto-cleanup completed: Removed items older than 45 days');
    } catch (e) {
      print('Error during auto-cleanup: $e');
    }
  }

  /// Get count of items in recycle bin
  Future<int> getRecycleBinCount() async {
    try {
      // Count items from recycle_bin table (for non-note items)
      final binResponse = await _client
          .from('recycle_bin')
          .select('id')
          .neq('item_type', 'note');  // Exclude notes
      
      final binCount = (binResponse as List).length;
      
      // Count deleted notes from diary_notes table
      final notesResponse = await _client
          .from('diary_notes')
          .select('id')
          .eq('is_deleted', true);
      
      final notesCount = (notesResponse as List).length;
      
      final totalCount = binCount + notesCount;
      print('RecycleBinService: Total count = $totalCount (bin: $binCount, notes: $notesCount)');
      
      return totalCount;
    } catch (e) {
      print('RecycleBinService ERROR getting recycle bin count: $e');
      return 0;
    }
  }

  // Private helper methods for restoring different item types
  Future<void> _restoreClient(RecycleBinItem item) async {
    try {
      print('Restoring client: ${item.itemName}');
      // Ensure assigned_mfd_user_id is set for RLS policy compliance
      final clientData = Map<String, dynamic>.from(item.itemData);
      if (clientData['assigned_mfd_user_id'] == null) {
        final currentUser = _client.auth.currentUser;
        if (currentUser != null) {
          clientData['assigned_mfd_user_id'] = currentUser.id;
        }
      }
      await _client.from('clients').insert(clientData);
      print('Client restored successfully');
    } catch (e) {
      print('Error restoring client: $e');
      rethrow;
    }
  }

  Future<void> _restoreGoal(RecycleBinItem item) async {
    try {
      print('Restoring goal: ${item.itemName}');
      await _client.from('goals').insert(item.itemData);
      print('Goal restored successfully');
    } catch (e) {
      print('Error restoring goal: $e');
      rethrow;
    }
  }

  Future<void> _restoreTask(RecycleBinItem item) async {
    try {
      print('Restoring task: ${item.itemName}');
      
      // Get current user for assignment
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to restore tasks');
      }
      
      // If the task came from Daily Planner, restore it into daily_tasks for its original date
      if (item.itemData.containsKey('taskDate')) {
        final dateStr = item.itemData['taskDate'] as String;
        final title = (item.itemData['title'] ?? item.itemName) as String;
        final notes = item.itemData['notes'] as String?;
        final priorityName = (item.itemData['priority'] ?? 'P1').toString();
        final priorityIndex = {
          'P0': 0,
          'P1': 1,
          'P2': 2,
          'P3': 3,
        }[priorityName] ?? 1;
        final isCompleted = (item.itemData['isCompleted'] ?? false) as bool;
        final time = (item.itemData['time'] ?? '09:00') as String;

        // Get current user for RLS
        final currentUser = _client.auth.currentUser;
        if (currentUser == null) {
          throw Exception('User must be authenticated to restore tasks');
        }

        final dailyTaskRow = {
          'id': item.itemId,
          'title': title,
          'time': time,
          'is_completed': isCompleted,
          'notes': notes,
          'priority': priorityIndex,
          'carried_forward': (item.itemData['carriedForward'] ?? false) as bool,
          'task_date': dateStr,
          'due_date': dateStr, // Use the same date as task_date for restoration
          'user_id': currentUser.id, // Add user_id for RLS
          'is_deleted': false, // Explicitly set as not deleted
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        };

        print('Daily task data to restore: $dailyTaskRow');
        await _client.from('daily_tasks').upsert(dailyTaskRow);
        print('Daily task restored successfully');
        return;
      }

      // Otherwise treat as general Task (tasks_new)
      DateTime? parseDueDate(dynamic v) {
        if (v == null) return null;
        if (v is DateTime) return v;
        if (v is String) {
          // Accept ISO8601 or 'YYYY-MM-DD'
          final simple = RegExp(r'^\d{4}-\d{2}-\d{2}$');
          if (simple.hasMatch(v)) {
            final p = v.split('-');
            return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
          }
          return DateTime.tryParse(v);
        }
        return null;
      }

      final parsedDue = parseDueDate(item.itemData['dueDate']);
      final dueDateStr = parsedDue != null
          ? parsedDue.toIso8601String().split('T')[0]
          : (item.itemData['dueDate'] ?? '');

      final taskData = {
        'id': item.itemId,
        'title': item.itemData['title'] ?? item.itemName,
        'description': item.itemData['remark'] ?? item.itemData['notes'] ?? '', // Map remark/notes to description
        'due_date': dueDateStr,
        'status': item.itemData['status'] ?? 'pending',
        'priority': (item.itemData['priority'] ?? 'normal').toString().toUpperCase() == 'P0' || 
                   (item.itemData['priority'] ?? 'normal').toString().toUpperCase() == 'P1' 
                   ? 'priority' : 'normal',
        // Prefer original assignment if present, otherwise assign to current user
        'assigned_mfd_user_id': item.itemData['assignedMfdUserId'] ?? currentUser.id,
      };
      
      print('Task data to restore: $taskData');
      // Use upsert to avoid conflicts if the ID still exists
      await _client.from('tasks_new').upsert(taskData);
      print('Task restored successfully');
    } catch (e) {
      print('Error restoring task: $e');
      rethrow;
    }
  }

  Future<void> _restoreTouchpoint(RecycleBinItem item) async {
    try {
      print('Restoring touchpoint: ${item.itemName}');
      
      // Transform the data to ensure proper format
      final touchpointData = Map<String, dynamic>.from(item.itemData);
      
      // Parse date if it's a string
      if (touchpointData['date'] is String) {
        touchpointData['date'] = DateTime.parse(touchpointData['date']).toIso8601String();
      }
      
      // Remove fields that don't exist in the database schema
      touchpointData.remove('assignedMfdUserId'); // This column doesn't exist
      touchpointData.remove('tags'); // This column doesn't exist
      
      // Generate a new unique ID to avoid conflicts with existing touchpoints
      final newId = 'touchpoint_${DateTime.now().millisecondsSinceEpoch}_${(DateTime.now().microsecond % 1000).toString().padLeft(3, '0')}';
      
      // Ensure we only include fields that exist in the touchpoints table
      final cleanData = <String, dynamic>{};
      final allowedFields = ['id', 'client_id', 'title', 'date', 'type', 'notes', 'status'];
      
      for (final field in allowedFields) {
        if (touchpointData.containsKey(field)) {
          cleanData[field] = touchpointData[field];
        }
      }
      
      // Use the new unique ID
      cleanData['id'] = newId;
      
      // Ensure client_id is present (required field)
      if (!cleanData.containsKey('client_id') || cleanData['client_id'] == null) {
        // Try to get client_id from the original data (camelCase to snake_case mapping)
        if (touchpointData.containsKey('clientId')) {
          cleanData['client_id'] = touchpointData['clientId'];
        } else {
          throw Exception('client_id is required for touchpoint restoration but not found in data');
        }
      }
      
      // Validate that we have all required fields
      if (cleanData['client_id'] == null || cleanData['client_id'].toString().isEmpty) {
        throw Exception('client_id cannot be null or empty for touchpoint restoration');
      }
      
      print('Touchpoint data to restore: $cleanData');
      await _client.from('touchpoints').insert(cleanData);
      print('Touchpoint restored successfully with new ID: $newId');
    } catch (e) {
      print('Error restoring touchpoint: $e');
      rethrow;
    }
  }

  Future<void> _restoreNCA(RecycleBinItem item) async {
    try {
      print('Restoring NCA: ${item.itemName}');
      
      // Transform the data to ensure proper format and convert field names to database format
      final ncaData = Map<String, dynamic>.from(item.itemData);
      
      // Convert camelCase field names to snake_case for database
      final dbData = <String, dynamic>{};
      
      // Map Flutter model fields to database column names
      if (ncaData['id'] != null) dbData['id'] = ncaData['id'];
      if (ncaData['clientId'] != null) dbData['client_id'] = ncaData['clientId'];
      if (ncaData['date'] != null) {
        dbData['date'] = ncaData['date'] is String 
          ? DateTime.parse(ncaData['date']).toIso8601String()
          : ncaData['date'];
      }
      if (ncaData['amount'] != null) dbData['amount'] = ncaData['amount'];
      if (ncaData['month'] != null) dbData['month'] = ncaData['month'];
      if (ncaData['process'] != null) dbData['process'] = ncaData['process'];
      if (ncaData['productType'] != null) dbData['product_type'] = ncaData['productType'];
      if (ncaData['taskType'] != null) dbData['task_type'] = ncaData['taskType'];
      if (ncaData['taskDescription'] != null) dbData['task_description'] = ncaData['taskDescription'];
      if (ncaData['taskMedium'] != null) dbData['task_medium'] = ncaData['taskMedium'];
      if (ncaData['remark'] != null) dbData['remark'] = ncaData['remark'];
      if (ncaData['closingDate'] != null) {
        dbData['closing_date'] = ncaData['closingDate'] is String 
          ? DateTime.parse(ncaData['closingDate']).toIso8601String()
          : ncaData['closingDate'];
      }
      if (ncaData['dueDate'] != null) {
        dbData['due_date'] = ncaData['dueDate'] is String 
          ? DateTime.parse(ncaData['dueDate']).toIso8601String()
          : ncaData['dueDate'];
      }
      if (ncaData['turnaroundTime'] != null) dbData['turnaround_time'] = ncaData['turnaroundTime'];
      if (ncaData['product'] != null) dbData['product'] = ncaData['product'];
      if (ncaData['notes'] != null) dbData['notes'] = ncaData['notes'];
      if (ncaData['status'] != null) dbData['status'] = ncaData['status'];
      if (ncaData['isPriority'] != null) dbData['is_priority'] = ncaData['isPriority'];
      if (ncaData['calculatedPriority'] != null) dbData['calculated_priority'] = ncaData['calculatedPriority'];
      if (ncaData['priorityReason'] != null) dbData['priority_reason'] = ncaData['priorityReason'];
      if (ncaData['assignedMfdUserId'] != null) dbData['assigned_mfd_user_id'] = ncaData['assignedMfdUserId'];
      if (ncaData['prospectName'] != null) dbData['prospect_name'] = ncaData['prospectName'];
      if (ncaData['ageGroup'] != null) dbData['age_group'] = ncaData['ageGroup'];
      if (ncaData['gender'] != null) dbData['gender'] = ncaData['gender'];
      if (ncaData['maritalStatus'] != null) dbData['marital_status'] = ncaData['maritalStatus'];
      if (ncaData['occupation'] != null) dbData['occupation'] = ncaData['occupation'];
      if (ncaData['incomeGroup'] != null) dbData['income_group'] = ncaData['incomeGroup'];
      if (ncaData['contact'] != null) dbData['contact'] = ncaData['contact'];
      if (ncaData['area'] != null) dbData['area'] = ncaData['area'];
      if (ncaData['source'] != null) dbData['source'] = ncaData['source'];
      if (ncaData['sourceDescription'] != null) dbData['source_description'] = ncaData['sourceDescription'];
      if (ncaData['conversionDate'] != null) {
        dbData['conversion_date'] = ncaData['conversionDate'] is String 
          ? DateTime.parse(ncaData['conversionDate']).toIso8601String()
          : ncaData['conversionDate'];
      }
      if (ncaData['toolsUsed'] != null) dbData['tools_used'] = ncaData['toolsUsed'];
      
      print('NCA data to restore: $dbData');
      await _client.from('nca').insert(dbData);
      print('NCA restored successfully');
    } catch (e) {
      print('Error restoring NCA: $e');
      rethrow;
    }
  }

  Future<void> _restoreEBU(RecycleBinItem item) async {
    try {
      print('Restoring EBU: ${item.itemName}');
      
      // Transform the data to ensure proper format and convert field names to database format
      final ebuData = Map<String, dynamic>.from(item.itemData);
      
      // Convert camelCase field names to snake_case for database
      final dbData = <String, dynamic>{};
      
      // Map Flutter model fields to database column names
      if (ebuData['id'] != null) dbData['id'] = ebuData['id'];
      if (ebuData['clientId'] != null) dbData['client_id'] = ebuData['clientId'];
      if (ebuData['date'] != null) {
        dbData['date'] = ebuData['date'] is String 
          ? DateTime.parse(ebuData['date']).toIso8601String()
          : ebuData['date'];
      }
      if (ebuData['amount'] != null) dbData['amount'] = ebuData['amount'];
      if (ebuData['month'] != null) dbData['month'] = ebuData['month'];
      if (ebuData['process'] != null) dbData['process'] = ebuData['process'];
      if (ebuData['taskMedium'] != null) dbData['task_medium'] = ebuData['taskMedium'];
      if (ebuData['taskSubType'] != null) dbData['task_sub_type'] = ebuData['taskSubType'];
      if (ebuData['taskType'] != null) dbData['task_type'] = ebuData['taskType'];
      if (ebuData['taskDescription'] != null) dbData['task_description'] = ebuData['taskDescription'];
      if (ebuData['remark'] != null) dbData['remark'] = ebuData['remark'];
      if (ebuData['closingDate'] != null) {
        dbData['closing_date'] = ebuData['closingDate'] is String 
          ? DateTime.parse(ebuData['closingDate']).toIso8601String()
          : ebuData['closingDate'];
      }
      if (ebuData['dueDate'] != null) {
        dbData['due_date'] = ebuData['dueDate'] is String 
          ? DateTime.parse(ebuData['dueDate']).toIso8601String()
          : ebuData['dueDate'];
      }
      if (ebuData['businessOpportunityOpened'] != null) dbData['business_opportunity_opened'] = ebuData['businessOpportunityOpened'];
      if (ebuData['businessOpportunityType'] != null) dbData['business_opportunity_type'] = ebuData['businessOpportunityType'];
      if (ebuData['status'] != null) dbData['status'] = ebuData['status'];
      if (ebuData['product'] != null) dbData['product'] = ebuData['product'];
      if (ebuData['notes'] != null) dbData['notes'] = ebuData['notes'];
      if (ebuData['toolsUsed'] != null) dbData['tools_used'] = ebuData['toolsUsed'];
      if (ebuData['calculatedPriority'] != null) dbData['calculated_priority'] = ebuData['calculatedPriority'];
      if (ebuData['priorityReason'] != null) dbData['priority_reason'] = ebuData['priorityReason'];
      if (ebuData['isPriority'] != null) dbData['is_priority'] = ebuData['isPriority'];
      if (ebuData['assignedMfdUserId'] != null) dbData['assigned_mfd_user_id'] = ebuData['assignedMfdUserId'];
      
      print('EBU data to restore: $dbData');
      await _client.from('ebu').insert(dbData);
      print('EBU restored successfully');
    } catch (e) {
      print('Error restoring EBU: $e');
      rethrow;
    }
  }

  Future<void> _restoreMeeting(RecycleBinItem item) async {
    try {
      print('Restoring meeting: ${item.itemName}');
      
      // Transform the data to ensure proper format
      final meetingData = Map<String, dynamic>.from(item.itemData);
      
      // Ensure date fields are properly formatted
      if (meetingData['date'] is String) {
        meetingData['date'] = DateTime.parse(meetingData['date']).toIso8601String();
      }
      if (meetingData['created_at'] != null && meetingData['created_at'] is String) {
        meetingData['created_at'] = DateTime.parse(meetingData['created_at']).toIso8601String();
      }
      if (meetingData['updated_at'] != null && meetingData['updated_at'] is String) {
        meetingData['updated_at'] = DateTime.parse(meetingData['updated_at']).toIso8601String();
      }
      
      // Ensure required fields are present
      if (meetingData['client_id'] == null && meetingData['clientId'] != null) {
        meetingData['client_id'] = meetingData['clientId'];
      }
      
      // Use upsert to restore the meeting (in case ID conflicts)
      await _client.from('meetings').upsert(meetingData);
      print('Meeting restored successfully');
    } catch (e) {
      print('Error restoring meeting: $e');
      rethrow;
    }
  }

  Future<void> _restoreNote(RecycleBinItem item) async {
    try {
      print('Restoring note: ${item.itemName}');
      
      final noteData = Map<String, dynamic>.from(item.itemData);
      final noteId = noteData['id'] as String;
      
      print('Setting is_deleted = false for note ID: $noteId');
      
      // Soft restore: Set is_deleted = false and clear deleted_at
      final result = await _client
          .from('diary_notes')
          .update({
            'is_deleted': false,
            'deleted_at': null,  // Clear the deletion timestamp
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', noteId)
          .select();
      
      if (result == null || (result is List && result.isEmpty)) {
        print('WARNING: Restore update returned empty - note may not exist in diary_notes');
        print('Attempting full restore with upsert...');
        
        // Fallback: If note doesn't exist, restore it completely
        final dbData = <String, dynamic>{};
        
        if (noteData['id'] != null) dbData['id'] = noteData['id'];
        if (noteData['title'] != null) dbData['title'] = noteData['title'];
        if (noteData['content'] != null) dbData['content'] = noteData['content'];
        if (noteData['category'] != null) dbData['category'] = noteData['category'];
        if (noteData['createdAt'] != null) {
          dbData['created_at'] = noteData['createdAt'] is String 
            ? DateTime.parse(noteData['createdAt']).toIso8601String()
            : noteData['createdAt'];
        }
        if (noteData['updatedAt'] != null) {
          dbData['updated_at'] = noteData['updatedAt'] is String 
            ? DateTime.parse(noteData['updatedAt']).toIso8601String()
            : noteData['updatedAt'];
        }
        if (noteData['tags'] != null) dbData['tags'] = noteData['tags'];
        if (noteData['isImportant'] != null) dbData['is_important'] = noteData['isImportant'];
        dbData['is_deleted'] = false; // Ensure it's marked as not deleted
        
        print('Full restore data: $dbData');
        await _client.from('diary_notes').upsert(dbData, onConflict: 'id');
      }
      
      print('Note restored successfully (is_deleted = false)');
    } catch (e) {
      print('Error restoring note: $e');
      rethrow;
    }
  }
}

class RecycleBinItem {
  final String id;
  final String itemId;
  final String itemType;
  final String itemName;
  final Map<String, dynamic> itemData;
  final String? clientId;
  final bool isImportant;
  final DateTime deletedAt;
  final DateTime autoDeleteAt;

  RecycleBinItem({
    required this.id,
    required this.itemId,
    required this.itemType,
    required this.itemName,
    required this.itemData,
    this.clientId,
    this.isImportant = false,
    required this.deletedAt,
    required this.autoDeleteAt,
  });

  factory RecycleBinItem.fromJson(Map<String, dynamic> json) {
    return RecycleBinItem(
      id: json['id'].toString(), // Convert int to String
      itemId: json['item_id'] as String,
      itemType: json['item_type'] as String,
      itemName: json['item_name'] as String,
      itemData: json['item_data'] as Map<String, dynamic>,
      clientId: json['client_id'] as String?,
      isImportant: json['is_important'] as bool? ?? false,
      deletedAt: DateTime.parse(json['deleted_at'] as String),
      autoDeleteAt: DateTime.parse(json['auto_delete_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'item_id': itemId,
      'item_type': itemType,
      'item_name': itemName,
      'item_data': itemData,
      'client_id': clientId,
      'is_important': isImportant,
      'deleted_at': deletedAt.toIso8601String(),
      'auto_delete_at': autoDeleteAt.toIso8601String(),
    };
  }
}

