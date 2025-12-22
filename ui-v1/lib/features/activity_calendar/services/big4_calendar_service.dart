import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod/riverpod.dart';
import 'package:intl/intl.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../services/supabase_data_service.dart';
import '../../../services/daily_task_service.dart';
import '../models/activity_event.dart';

class Big4CalendarService {

  /// Get Indian holidays for a year
  List<DateTime> _getIndianHolidays(int year) {
    final holidays = <DateTime>[];

    // Fixed date holidays (national)
    holidays.add(DateTime(year, 1, 26)); // Republic Day
    holidays.add(DateTime(year, 8, 15)); // Independence Day
    holidays.add(DateTime(year, 10, 2)); // Gandhi Jayanti
    holidays.add(DateTime(year, 12, 25)); // Christmas

    // Year-specific holidays for 2025
    if (year == 2025) {
      // January
      holidays.add(DateTime(2025, 1, 14)); // Makar Sankranti
      
      // February
      holidays.add(DateTime(2025, 2, 19)); // Chhatrapati Shivaji Maharaj Jayanti
      holidays.add(DateTime(2025, 2, 26)); // Mahashivratri
      
      // March
      holidays.add(DateTime(2025, 3, 14)); // Holi (2nd Day / Dhuleti)
      holidays.add(DateTime(2025, 3, 30)); // Gudi Padwa
      holidays.add(DateTime(2025, 3, 31)); // Id-ul-Fitr (Ramzan-Id)
      
      // April
      holidays.add(DateTime(2025, 4, 6)); // Ram Navami
      holidays.add(DateTime(2025, 4, 10)); // Mahavir Jayanti
      holidays.add(DateTime(2025, 4, 14)); // Dr B. R. Ambedkar Jayanti
      holidays.add(DateTime(2025, 4, 18)); // Good Friday
      
      // May
      holidays.add(DateTime(2025, 5, 1)); // Maharashtra Day / May Day
      holidays.add(DateTime(2025, 5, 12)); // Buddha Purnima
      
      // June
      holidays.add(DateTime(2025, 6, 7)); // Bakrid / Id-ul-Adha
      
      // July
      holidays.add(DateTime(2025, 7, 6)); // Muharram
      
      // August
      holidays.add(DateTime(2025, 8, 9)); // Raksha Bandhan
      holidays.add(DateTime(2025, 8, 16)); // Janmashtami
      holidays.add(DateTime(2025, 8, 27)); // Ganesh Chaturthi
      
      // September
      holidays.add(DateTime(2025, 9, 5)); // Eid-e-Milad (Milad-un-Nabi)
      
      // October
      holidays.add(DateTime(2025, 10, 2)); // Dussehra (Vijaya Dashami) - same as Gandhi Jayanti
      holidays.add(DateTime(2025, 10, 20)); // Diwali (Amavasya / Laxmi Puja)
      holidays.add(DateTime(2025, 10, 21)); // Diwali (Bali Pratipada)
      holidays.add(DateTime(2025, 10, 22)); // Vikram Samvat New Year
      
      // November
      holidays.add(DateTime(2025, 11, 5)); // Guru Nanak Jayanti
    } else if (year == 2024) {
      // Keep 2024 holidays for backward compatibility
      holidays.add(DateTime(2024, 3, 25)); // Holi
      holidays.add(DateTime(2024, 4, 11)); // Eid
      holidays.add(DateTime(2024, 6, 17)); // Eid al-Adha
      holidays.add(DateTime(2024, 8, 19)); // Raksha Bandhan
      holidays.add(DateTime(2024, 8, 26)); // Janmashtami
      holidays.add(DateTime(2024, 9, 7)); // Ganesh Chaturthi
      holidays.add(DateTime(2024, 10, 3)); // Navratri start
      holidays.add(DateTime(2024, 10, 12)); // Dussehra
      holidays.add(DateTime(2024, 10, 31)); // Diwali
      holidays.add(DateTime(2024, 11, 1)); // Diwali (continued)
    }

    return holidays;
  }

  String _getHolidayName(DateTime date) {
    final year = date.year;
    final month = date.month;
    final day = date.day;

    // Map dates to holiday names
    if (year == 2025) {
      switch (month) {
        case 1:
          if (day == 14) return 'Makar Sankranti';
          if (day == 26) return 'Republic Day';
          break;
        case 2:
          if (day == 19) return 'Chhatrapati Shivaji Maharaj Jayanti';
          if (day == 26) return 'Mahashivratri';
          break;
        case 3:
          if (day == 14) return 'Holi';
          if (day == 30) return 'Gudi Padwa';
          if (day == 31) return 'Id-ul-Fitr';
          break;
        case 4:
          if (day == 6) return 'Ram Navami';
          if (day == 10) return 'Mahavir Jayanti';
          if (day == 14) return 'Dr B. R. Ambedkar Jayanti';
          if (day == 18) return 'Good Friday';
          break;
        case 5:
          if (day == 1) return 'Maharashtra Day';
          if (day == 12) return 'Buddha Purnima';
          break;
        case 6:
          if (day == 7) return 'Bakrid / Id-ul-Adha';
          break;
        case 7:
          if (day == 6) return 'Muharram';
          break;
        case 8:
          if (day == 9) return 'Raksha Bandhan';
          if (day == 15) return 'Independence Day';
          if (day == 16) return 'Janmashtami';
          if (day == 27) return 'Ganesh Chaturthi';
          break;
        case 9:
          if (day == 5) return 'Eid-e-Milad';
          break;
        case 10:
          if (day == 2) return 'Dussehra';
          if (day == 20) return 'Diwali';
          if (day == 21) return 'Diwali';
          if (day == 22) return 'Vikram Samvat New Year';
          break;
        case 11:
          if (day == 5) return 'Guru Nanak Jayanti';
          break;
        case 12:
          if (day == 25) return 'Christmas';
          break;
      }
    } else if (year == 2024) {
      // 2024 holidays
      switch (month) {
        case 1:
          if (day == 26) return 'Republic Day';
          break;
        case 3:
          if (day == 25) return 'Holi';
          break;
        case 4:
          if (day == 11) return 'Eid';
          break;
        case 6:
          if (day == 17) return 'Eid al-Adha';
          break;
        case 8:
          if (day == 15) return 'Independence Day';
          if (day == 19) return 'Raksha Bandhan';
          if (day == 26) return 'Janmashtami';
          break;
        case 9:
          if (day == 7) return 'Ganesh Chaturthi';
          break;
        case 10:
          if (day == 2) return 'Gandhi Jayanti';
          if (day == 3) return 'Navratri';
          if (day == 12) return 'Dussehra';
          if (day == 31) return 'Diwali';
          break;
        case 11:
          if (day == 1) return 'Diwali';
          break;
        case 12:
          if (day == 25) return 'Christmas';
          break;
      }
    }

    // Fallback for fixed national holidays
    if (day == 26 && month == 1) return 'Republic Day';
    if (day == 15 && month == 8) return 'Independence Day';
    if (day == 2 && month == 10) return 'Gandhi Jayanti';
    if (day == 25 && month == 12) return 'Christmas';

    return 'Holiday';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Parse time string (HH:mm) and return hour and minute
  (int hour, int minute)? _parseTime(String? timeString) {
    if (timeString == null || timeString.isEmpty) return null;
    final parts = timeString.split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return (hour, minute);
  }

  /// Create DateTime with time from model or default time
  DateTime _createDateTimeWithTime(DateTime date, String? timeString, bool isAllDay, int defaultHour, int defaultMinute) {
    if (isAllDay) {
      return DateTime(date.year, date.month, date.day, 0, 0);
    }
    final time = _parseTime(timeString);
    if (time != null) {
      return DateTime(date.year, date.month, date.day, time.$1, time.$2);
    }
    return DateTime(date.year, date.month, date.day, defaultHour, defaultMinute);
  }

  /// Get all Big 4 events (Tasks, NCA, EBU, Touchpoints) and Holidays for a date range
  Future<List<ActivityEvent>> getBig4Events({
    required DateTime start,
    required DateTime end,
    required Ref ref,
  }) async {
    final events = <ActivityEvent>[];

    try {
      // Get holidays in range
      final holidays = <DateTime>[];
      for (int year = start.year; year <= end.year; year++) {
        holidays.addAll(_getIndianHolidays(year));
      }
      final holidaysInRange = holidays.where((h) {
        final normalizedHoliday = DateTime(h.year, h.month, h.day);
        final normalizedStart = DateTime(start.year, start.month, start.day);
        final normalizedEnd = DateTime(end.year, end.month, end.day);
        // Include holidays that fall within the date range (inclusive)
        return normalizedHoliday.isAtSameMomentAs(normalizedStart) ||
            normalizedHoliday.isAtSameMomentAs(normalizedEnd) ||
            (normalizedHoliday.isAfter(normalizedStart) &&
             normalizedHoliday.isBefore(normalizedEnd.add(const Duration(days: 1))));
      }).toList();

      // Convert holidays to ActivityEvents
      print('DEBUG: Found ${holidaysInRange.length} holidays in range');
      for (final holiday in holidaysInRange) {
        final holidayName = _getHolidayName(holiday);
        print('DEBUG: Adding holiday: $holidayName on ${holiday.year}-${holiday.month}-${holiday.day}');
        events.add(ActivityEvent(
          id: 'holiday_${holiday.toIso8601String()}',
          title: holidayName,
          big4Type: Big4Type.tasks, // Use tasks type for holidays (will be styled differently)
          startTime: DateTime(holiday.year, holiday.month, holiday.day, 0, 0),
          endTime: DateTime(holiday.year, holiday.month, holiday.day, 23, 59),
          allDay: true,
          status: ActivityStatus.open,
          notes: 'Public Holiday',
          createdBy: 'system',
          createdAt: holiday,
          updatedAt: holiday,
        ));
      }
      print('DEBUG Big4CalendarService: Total events after adding holidays: ${events.length}');

      // Get all Tasks from tasks table (faster - single query)
      final dataService = SupabaseDataService();
      final allTasks = await dataService.getAllTasks();
      
      // Also get tasks from daily_tasks table - only for the visible date range
      // This is slower, so we'll do it in parallel with other operations
      final dailyTaskService = DailyTaskService();
      final allDailyTasks = <DailyTask>[];
      
      // Only load daily_tasks if the date range is reasonable (not too many days)
      final daysInRange = end.difference(start).inDays;
      if (daysInRange <= 50) {
        try {
          // Load daily tasks in parallel batches to speed up
          final dailyTaskFutures = <Future<List<DailyTask>>>[];
          for (var date = start; date.isBefore(end); date = date.add(const Duration(days: 1))) {
            dailyTaskFutures.add(dailyTaskService.getDailyTasks(date));
          }
          // Wait for all daily task queries in parallel
          final dailyTaskResults = await Future.wait(dailyTaskFutures);
          for (final result in dailyTaskResults) {
            allDailyTasks.addAll(result);
          }
        } catch (e) {
          print('Error loading daily tasks for calendar: $e');
        }
      }
      
      // Combine both task sources and filter by date range
      final allTaskIds = <String>{};
      final combinedTasks = <Task>[];
      
      // Add tasks from getAllTasks
      for (final task in allTasks) {
        if (!allTaskIds.contains(task.id)) {
          combinedTasks.add(task);
          allTaskIds.add(task.id);
        }
      }
      
      // Convert DailyTasks to Tasks and add them
      for (final dailyTask in allDailyTasks) {
        if (!allTaskIds.contains(dailyTask.id)) {
          final taskDate = dailyTask.dueDate ?? DateTime.now();
          combinedTasks.add(Task(
            id: dailyTask.id,
            title: dailyTask.title,
            dueDate: DateFormat('yyyy-MM-dd').format(taskDate),
            status: dailyTask.isCompleted ? TaskStatus.completed : TaskStatus.pending,
            remark: dailyTask.notes,
            priority: dailyTask.priority,
            isCompleted: dailyTask.isCompleted,
            completedAt: null,
            dateHistory: dailyTask.dateHistory,
          ));
          allTaskIds.add(dailyTask.id);
        }
      }
      
      final tasksInRange = combinedTasks.where((task) {
        final taskDate = DateTime.tryParse(task.dueDate);
        if (taskDate == null) return false;
        final normalizedDate = DateTime(taskDate.year, taskDate.month, taskDate.day);
        final normalizedStart = DateTime(start.year, start.month, start.day);
        final normalizedEnd = DateTime(end.year, end.month, end.day);
        return normalizedDate.isAtSameMomentAs(normalizedStart) ||
            (normalizedDate.isAfter(normalizedStart) && normalizedDate.isBefore(normalizedEnd.add(const Duration(days: 1))));
      }).toList();

      for (final task in tasksInRange) {
        final taskDate = DateTime.tryParse(task.dueDate) ?? DateTime.now();
        final startTime = DateTime(taskDate.year, taskDate.month, taskDate.day, 9, 0);
        final endTime = startTime.add(const Duration(hours: 1));

        events.add(ActivityEvent(
          id: 'task_${task.id}',
          title: task.title,
          big4Type: Big4Type.tasks,
          startTime: startTime,
          endTime: endTime,
          allDay: false,
          status: task.isCompleted
              ? ActivityStatus.done
              : (taskDate.isBefore(DateTime.now()) ? ActivityStatus.open : ActivityStatus.open),
          notes: task.clientName ?? '',
          createdBy: task.assignedMfdUserId ?? 'unknown',
          createdAt: taskDate,
          updatedAt: taskDate,
        ));
      }
      print('DEBUG Big4CalendarService: Added ${tasksInRange.length} task events. Total events: ${events.length}');

      // Get all NCA entries (unfiltered) and filter by date range
      final ncaAsync = ref.read(ncaEntriesProvider);
      final allNcas = await ncaAsync.when(
        data: (ncas) => Future.value(ncas),
        loading: () => Future.value(<NCA>[]),
        error: (_, __) => Future.value(<NCA>[]),
      );

      final ncasInRange = allNcas.where((nca) {
        // Exclude converted NCAs
        if (nca.conversionDate != null) return false;
        final ncaDate = (nca.dueDate ?? nca.date).toLocal();
        final normalizedDate = DateTime(ncaDate.year, ncaDate.month, ncaDate.day);
        final normalizedStart = DateTime(start.year, start.month, start.day);
        final normalizedEnd = DateTime(end.year, end.month, end.day);
        return normalizedDate.isAtSameMomentAs(normalizedStart) ||
            (normalizedDate.isAfter(normalizedStart) && normalizedDate.isBefore(normalizedEnd.add(const Duration(days: 1))));
      }).toList();

      for (final nca in ncasInRange) {
        final ncaDate = (nca.dueDate ?? nca.date).toLocal();
        final startTime = _createDateTimeWithTime(ncaDate, nca.time, nca.isAllDay, 10, 0);
        final endTime = nca.isAllDay ? startTime : startTime.add(const Duration(hours: 1));

        // Store amount and client info in notes field in a parseable format
        // Format: AMOUNT:₹{amount}|CLIENT:{prospectName}
        final notesData = 'AMOUNT:₹${nca.amount.toStringAsFixed(0)}|CLIENT:${nca.prospectName ?? 'N/A'}';

        events.add(ActivityEvent(
          id: 'nca_${nca.id}',
          title: nca.prospectName ?? 'NCA',
          big4Type: Big4Type.nca,
          startTime: startTime,
          endTime: endTime,
          allDay: nca.isAllDay,
          status: ActivityStatus.open,
          notes: notesData,
          createdBy: nca.assignedMfdUserId ?? 'unknown',
          createdAt: ncaDate,
          updatedAt: ncaDate,
        ));
      }

      // Get all EBU entries - don't wait if loading
      final ebuAsync = ref.read(ebuEntriesProvider);
      final allEbus = await ebuAsync.when(
        data: (ebus) => Future.value(ebus),
        loading: () => Future.value(<EBU>[]), // Don't wait, return empty
        error: (_, __) => Future.value(<EBU>[]),
      );

      // Get all clients to map clientId to clientName for EBUs
      final clientsAsync = ref.read(clientsProvider);
      final allClients = await clientsAsync.when(
        data: (clients) => Future.value(clients),
        loading: () => Future.value(<Client>[]),
        error: (_, __) => Future.value(<Client>[]),
      );
      
      // Create a clientId -> clientName map
      final clientNameMap = {for (var client in allClients) client.id: client.name};

      final ebusInRange = allEbus.where((ebu) {
        final ebuDate = (ebu.dueDate ?? ebu.date).toLocal();
        final normalizedDate = DateTime(ebuDate.year, ebuDate.month, ebuDate.day);
        final normalizedStart = DateTime(start.year, start.month, start.day);
        final normalizedEnd = DateTime(end.year, end.month, end.day);
        return normalizedDate.isAtSameMomentAs(normalizedStart) ||
            (normalizedDate.isAfter(normalizedStart) && normalizedDate.isBefore(normalizedEnd.add(const Duration(days: 1))));
      }).toList();

      for (final ebu in ebusInRange) {
        final ebuDate = (ebu.dueDate ?? ebu.date).toLocal();
        final startTime = _createDateTimeWithTime(ebuDate, ebu.time, ebu.isAllDay, 11, 0);
        final endTime = ebu.isAllDay ? startTime : startTime.add(const Duration(hours: 1));

        // Store amount and client info in notes field in a parseable format
        // Format: AMOUNT:₹{amount}|CLIENT:{clientName}
        final clientName = clientNameMap[ebu.clientId] ?? 'N/A';
        final notesData = 'AMOUNT:₹${ebu.amount.toStringAsFixed(0)}|CLIENT:$clientName';

        events.add(ActivityEvent(
          id: 'ebu_${ebu.id}',
          title: ebu.taskDescription ?? 'EBU',
          big4Type: Big4Type.ebu,
          startTime: startTime,
          endTime: endTime,
          allDay: ebu.isAllDay,
          status: ActivityStatus.open,
          notes: notesData,
          createdBy: ebu.assignedMfdUserId ?? 'unknown',
          createdAt: ebuDate,
          updatedAt: ebuDate,
        ));
      }

      // Get all Touchpoints - don't wait if loading
      final touchpointsAsync = ref.read(touchpointsProvider);
      final allTouchpoints = await touchpointsAsync.when(
        data: (touchpoints) => Future.value(touchpoints),
        loading: () => Future.value(<Touchpoint>[]), // Don't wait, return empty
        error: (_, __) => Future.value(<Touchpoint>[]),
      );

      final touchpointsInRange = allTouchpoints.where((tp) {
        final tpDate = tp.date.toLocal();
        final normalizedDate = DateTime(tpDate.year, tpDate.month, tpDate.day);
        final normalizedStart = DateTime(start.year, start.month, start.day);
        final normalizedEnd = DateTime(end.year, end.month, end.day);
        return normalizedDate.isAtSameMomentAs(normalizedStart) ||
            (normalizedDate.isAfter(normalizedStart) && normalizedDate.isBefore(normalizedEnd.add(const Duration(days: 1))));
      }).toList();

      for (final tp in touchpointsInRange) {
        final tpDate = tp.date.toLocal();
        final startTime = _createDateTimeWithTime(tpDate, tp.time, tp.isAllDay, 14, 0);
        final endTime = tp.isAllDay ? startTime : startTime.add(const Duration(hours: 1));

        events.add(ActivityEvent(
          id: 'touchpoint_${tp.id}',
          title: tp.title,
          big4Type: Big4Type.touchpoints,
          startTime: startTime,
          endTime: endTime,
          allDay: tp.isAllDay,
          status: ActivityStatus.open,
          notes: tp.notes ?? '',
          createdBy: tp.assignedMfdUserId ?? 'unknown',
          createdAt: tpDate,
          updatedAt: tpDate,
        ));
      }
      print('DEBUG Big4CalendarService: Added ${touchpointsInRange.length} touchpoint events. Total events: ${events.length}');
    } catch (e) {
      print('Error fetching Big4 events: $e');
    }

    print('DEBUG Big4CalendarService: FINAL - Returning ${events.length} total events');
    return events;
  }
}

