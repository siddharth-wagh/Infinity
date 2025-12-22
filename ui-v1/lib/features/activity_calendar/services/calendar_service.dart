import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import '../models/activity_event.dart';
import 'big4_calendar_service.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../services/supabase_data_service.dart';

class CalendarService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Big4CalendarService _big4Service = Big4CalendarService();

  /// Get events for a date range (includes Big4 events and activity_events)
  Future<List<ActivityEvent>> getEvents({
    required DateTime start,
    required DateTime end,
    Big4Type? big4Type,
    ActivityStatus? status,
    Ref? ref,
  }) async {
    final allEvents = <ActivityEvent>[];

    try {
      // Get Big4 events (Tasks, NCA, EBU, Touchpoints, Holidays)
      if (ref != null) {
        print('DEBUG: Fetching Big4 events (including holidays) for range: $start to $end');
        final big4Events = await _big4Service.getBig4Events(
          start: start,
          end: end,
          ref: ref,
        );
        print('DEBUG: Got ${big4Events.length} Big4 events');
        allEvents.addAll(big4Events);
      } else {
        print('DEBUG: WARNING - No ref provided, Big4 events (including holidays) will not be loaded!');
      }

      // Get activity_events from database (using 'events' table)
      var query = _supabase
          .from('events')
          .select()
          .gte('start_time', start.toIso8601String())
          .lte('start_time', end.toIso8601String());

      if (big4Type != null) {
        query = query.eq('big4_type', big4Type.name);
      }

      if (status != null) {
        query = query.eq('status', status.name);
      }

      final response = await query.order('start_time');
      final dbEvents = (response as List)
          .map((json) => ActivityEvent.fromJson(json))
          .toList();
      allEvents.addAll(dbEvents);

      // Filter by type and status if specified
      var filteredEvents = allEvents;
      if (big4Type != null) {
        filteredEvents = filteredEvents.where((e) => e.big4Type == big4Type).toList();
      }
      if (status != null) {
        filteredEvents = filteredEvents.where((e) => e.status == status).toList();
      }

      // Sort by start time
      filteredEvents.sort((a, b) => a.startTime.compareTo(b.startTime));

      return filteredEvents;
    } catch (e) {
      print('Error fetching events: $e');
      return [];
    }
  }

  /// Create a new event
  Future<ActivityEvent> createEvent({
    required String title,
    required Big4Type big4Type,
    required DateTime startTime,
    required DateTime endTime,
    bool allDay = false,
    String? notes,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');

    final response = await _supabase.from('events').insert({
      'title': title,
      'big4_type': big4Type.name,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'all_day': allDay,
      'status': 'open',
      'notes': notes,
      'created_by': userId,
    }).select().single();

    return ActivityEvent.fromJson(response);
  }

  /// Update an event
  Future<ActivityEvent> updateEvent({
    required String eventId,
    String? title,
    Big4Type? big4Type,
    DateTime? startTime,
    DateTime? endTime,
    bool? allDay,
    ActivityStatus? status,
    String? notes,
    Ref? ref,
  }) async {
    // Handle Big4 events (Tasks, NCA, EBU, Touchpoints)
    if (eventId.startsWith('task_')) {
      return await _updateTaskEvent(eventId, status, ref);
    } else if (eventId.startsWith('nca_')) {
      return await _updateNCAEvent(eventId, status, ref);
    } else if (eventId.startsWith('ebu_')) {
      return await _updateEBUEvent(eventId, status, ref);
    } else if (eventId.startsWith('touchpoint_')) {
      return await _updateTouchpointEvent(eventId, status, ref);
    } else if (eventId.startsWith('holiday_')) {
      // Holidays cannot be updated
      throw Exception('Cannot update holiday events');
    }

    // Handle regular events from 'events' table
    final updates = <String, dynamic>{};
    if (title != null) updates['title'] = title;
    if (big4Type != null) updates['big4_type'] = big4Type.name;
    if (startTime != null) updates['start_time'] = startTime.toIso8601String();
    if (endTime != null) updates['end_time'] = endTime.toIso8601String();
    if (allDay != null) updates['all_day'] = allDay;
    if (status != null) updates['status'] = status.name;
    if (notes != null) updates['notes'] = notes;

    final response = await _supabase
        .from('events')
        .update(updates)
        .eq('id', eventId)
        .select()
        .single();

    return ActivityEvent.fromJson(response);
  }

  /// Update task event status
  Future<ActivityEvent> _updateTaskEvent(String eventId, ActivityStatus? status, Ref? ref) async {
    if (status == null || ref == null) {
      throw Exception('Status and ref are required for task updates');
    }

    final taskId = eventId.replaceFirst('task_', '');
    final dataService = SupabaseDataService();
    
    // Get the task to find its source
    final allTasks = await dataService.getAllTasks();
    final task = allTasks.firstWhere((t) => t.id == taskId, orElse: () => throw Exception('Task not found'));
    
    // Update task completion status
    final isCompleted = status == ActivityStatus.done;
    
    // Check if it's from tasks_new table (has assignedMfdUserId) or daily_tasks
    if (task.assignedMfdUserId != null) {
      // Update in tasks_new table
      await _supabase
          .from('tasks_new')
          .update({
            'is_completed': isCompleted,
            'status': isCompleted ? 'completed' : 'pending',
            'completed_at': isCompleted ? DateTime.now().toIso8601String() : null,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', taskId);
    } else {
      // Update in daily_tasks table
      await _supabase
          .from('daily_tasks')
          .update({
            'is_completed': isCompleted,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', taskId);
    }

    // Invalidate providers to refresh data
    ref.invalidate(dailyScheduleProvider);

    // Return updated event (will be reloaded by controller)
    final taskDate = DateTime.tryParse(task.dueDate) ?? DateTime.now();
    return ActivityEvent(
      id: eventId,
      title: task.title,
      big4Type: Big4Type.tasks,
      startTime: DateTime(taskDate.year, taskDate.month, taskDate.day, 9, 0),
      endTime: DateTime(taskDate.year, taskDate.month, taskDate.day, 10, 0),
      allDay: false,
      status: status,
      notes: task.clientName ?? '',
      createdBy: task.assignedMfdUserId ?? 'unknown',
      createdAt: taskDate,
      updatedAt: DateTime.now(),
    );
  }

  /// Update NCA event status
  Future<ActivityEvent> _updateNCAEvent(String eventId, ActivityStatus? status, Ref? ref) async {
    if (status == null || ref == null) {
      throw Exception('Status and ref are required for NCA updates');
    }

    final ncaId = eventId.replaceFirst('nca_', '');
    
    // Update NCA status in database
    final isCompleted = status == ActivityStatus.done;
    await _supabase
        .from('nca')
        .update({
          'status': isCompleted ? 'completed' : 'open',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', ncaId);

    // Invalidate providers to refresh data
    ref.invalidate(ncaEntriesProvider);
    ref.invalidate(ncaBySelectedDateProvider);

    // Return updated event (will be reloaded by controller)
    final ncaAsync = ref.read(ncaEntriesProvider);
    final ncas = await ncaAsync.when(
      data: (ncas) => ncas,
      loading: () => <NCA>[],
      error: (_, __) => <NCA>[],
    );
    final nca = ncas.firstWhere((n) => n.id == ncaId, orElse: () => throw Exception('NCA not found'));
    final ncaDate = (nca.dueDate ?? nca.date).toLocal();
    
    return ActivityEvent(
      id: eventId,
      title: nca.prospectName ?? 'NCA',
      big4Type: Big4Type.nca,
      startTime: DateTime(ncaDate.year, ncaDate.month, ncaDate.day, 10, 0),
      endTime: DateTime(ncaDate.year, ncaDate.month, ncaDate.day, 11, 0),
      allDay: false,
      status: status,
      notes: nca.productType ?? '',
      createdBy: nca.assignedMfdUserId ?? 'unknown',
      createdAt: ncaDate,
      updatedAt: DateTime.now(),
    );
  }

  /// Update EBU event status
  Future<ActivityEvent> _updateEBUEvent(String eventId, ActivityStatus? status, Ref? ref) async {
    if (status == null || ref == null) {
      throw Exception('Status and ref are required for EBU updates');
    }

    final ebuId = eventId.replaceFirst('ebu_', '');
    
    // Update EBU status in database
    final isCompleted = status == ActivityStatus.done;
    await _supabase
        .from('ebu')
        .update({
          'status': isCompleted ? 'completed' : 'open',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', ebuId);

    // Invalidate providers to refresh data (matching accordion behavior)
    ref.invalidate(ebuEntriesProvider);
    ref.invalidate(ebuBySelectedDateProvider);
    // Force immediate refresh to update UI
    ref.refresh(ebuEntriesProvider);
    ref.refresh(ebuBySelectedDateProvider);

    // Return updated event (will be reloaded by controller)
    final ebuAsync = ref.read(ebuEntriesProvider);
    final ebus = await ebuAsync.when(
      data: (ebus) => ebus,
      loading: () => <EBU>[],
      error: (_, __) => <EBU>[],
    );
    final ebu = ebus.firstWhere((e) => e.id == ebuId, orElse: () => throw Exception('EBU not found'));
    final ebuDate = (ebu.dueDate ?? ebu.date).toLocal();
    
    return ActivityEvent(
      id: eventId,
      title: ebu.taskDescription ?? 'EBU',
      big4Type: Big4Type.ebu,
      startTime: DateTime(ebuDate.year, ebuDate.month, ebuDate.day, 11, 0),
      endTime: DateTime(ebuDate.year, ebuDate.month, ebuDate.day, 12, 0),
      allDay: false,
      status: status,
      notes: ebu.remark ?? '',
      createdBy: ebu.assignedMfdUserId ?? 'unknown',
      createdAt: ebuDate,
      updatedAt: DateTime.now(),
    );
  }

  /// Update Touchpoint event status
  Future<ActivityEvent> _updateTouchpointEvent(String eventId, ActivityStatus? status, Ref? ref) async {
    if (status == null || ref == null) {
      throw Exception('Status and ref are required for Touchpoint updates');
    }

    final touchpointId = eventId.replaceFirst('touchpoint_', '');
    
    // Update Touchpoint status in database
    final isCompleted = status == ActivityStatus.done;
    await _supabase
        .from('touchpoints')
        .update({
          'status': isCompleted ? 'completed' : 'open',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', touchpointId);

    // Invalidate providers to refresh data (matching accordion behavior)
    ref.invalidate(touchpointsProvider);
    ref.invalidate(touchpointsBySelectedDateProvider);
    
    // Get touchpoint to invalidate client-specific provider
    final touchpointsAsync = ref.read(touchpointsProvider);
    final touchpoints = await touchpointsAsync.when(
      data: (touchpoints) => touchpoints,
      loading: () => <Touchpoint>[],
      error: (_, __) => <Touchpoint>[],
    );
    final touchpoint = touchpoints.firstWhere((t) => t.id == touchpointId, orElse: () => throw Exception('Touchpoint not found'));
    ref.invalidate(clientTouchpointsProvider(touchpoint.clientId));

    // Return updated event (will be reloaded by controller)
    final tpDate = touchpoint.date.toLocal();
    
    return ActivityEvent(
      id: eventId,
      title: touchpoint.type ?? 'Touchpoint',
      big4Type: Big4Type.touchpoints,
      startTime: DateTime(tpDate.year, tpDate.month, tpDate.day, 14, 0),
      endTime: DateTime(tpDate.year, tpDate.month, tpDate.day, 15, 0),
      allDay: false,
      status: status,
      notes: touchpoint.notes ?? '',
      createdBy: touchpoint.assignedMfdUserId ?? 'unknown',
      createdAt: tpDate,
      updatedAt: DateTime.now(),
    );
  }

  /// Delete an event
  Future<void> deleteEvent(String eventId) async {
    await _supabase.from('events').delete().eq('id', eventId);
  }

  /// Get Big 4 summary for a date
  Future<Map<Big4Type, Map<String, int>>> getBig4Summary(DateTime date, {Ref? ref}) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));

    final events = await getEvents(start: start, end: end, ref: ref);

    final summary = <Big4Type, Map<String, int>>{};
    for (var type in Big4Type.values) {
      final typeEvents = events.where((e) => e.big4Type == type).toList();
      summary[type] = {
        'all_day': typeEvents.where((e) => e.allDay).length,
        'timed': typeEvents.where((e) => !e.allDay).length,
        'overdue': typeEvents
            .where((e) =>
                e.status == ActivityStatus.open &&
                e.endTime.isBefore(DateTime.now()))
            .length,
      };
    }

    return summary;
  }

  /// Get upcoming events
  Future<List<ActivityEvent>> getUpcomingEvents({int limit = 5, Ref? ref}) async {
    final now = DateTime.now();
    final events = await getEvents(
      start: now,
      end: now.add(const Duration(days: 30)),
      status: ActivityStatus.open,
      ref: ref,
    );
    return events.take(limit).toList();
  }
}
