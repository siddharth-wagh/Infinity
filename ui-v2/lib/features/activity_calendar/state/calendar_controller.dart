import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/activity_event.dart';
import '../services/calendar_service.dart';

enum CalendarView {
  day,
  week,
  month,
}

@immutable
class CalendarState {
  final CalendarView currentView;
  final DateTime selectedDate;
  final List<ActivityEvent> events;
  final Map<Big4Type, Map<String, int>> big4Summary;
  final List<ActivityEvent> upcomingEvents;
  final bool isLoading;
  final String? errorMessage;

  const CalendarState({
    required this.currentView,
    required this.selectedDate,
    required this.events,
    required this.big4Summary,
    required this.upcomingEvents,
    required this.isLoading,
    this.errorMessage,
  });

  CalendarState copyWith({
    CalendarView? currentView,
    DateTime? selectedDate,
    List<ActivityEvent>? events,
    Map<Big4Type, Map<String, int>>? big4Summary,
    List<ActivityEvent>? upcomingEvents,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CalendarState(
      currentView: currentView ?? this.currentView,
      selectedDate: selectedDate ?? this.selectedDate,
      events: events ?? this.events,
      big4Summary: big4Summary ?? this.big4Summary,
      upcomingEvents: upcomingEvents ?? this.upcomingEvents,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class CalendarController extends Notifier<CalendarState> {
  final CalendarService _calendarService = CalendarService();

  @override
  CalendarState build() {
    return CalendarState(
      currentView: CalendarView.week, // Default to week view for better focus on today
      selectedDate: DateTime.now(),
      events: [],
      big4Summary: {},
      upcomingEvents: [],
      isLoading: false,
    );
  }

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);
    try {
      await loadEvents();
      await loadSummary();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadEvents() async {
    state = state.copyWith(isLoading: true);
    try {
      DateTime start;
      DateTime end;

      switch (state.currentView) {
        case CalendarView.day:
          start = DateTime(
            state.selectedDate.year,
            state.selectedDate.month,
            state.selectedDate.day,
          );
          end = start.add(const Duration(days: 1));
          break;
        case CalendarView.week:
          // Week starts on Sunday
          final weekStart = state.selectedDate.subtract(
            Duration(days: state.selectedDate.weekday % 7),
          );
          start = DateTime(weekStart.year, weekStart.month, weekStart.day);
          end = start.add(const Duration(days: 7));
          break;
        case CalendarView.month:
          // For month view, include the full visible range (6 weeks = 42 days)
          // This includes days from previous and next month that are visible in the grid
          final monthStart = DateTime(
            state.selectedDate.year,
            state.selectedDate.month,
            1,
          );
          final monthEnd = DateTime(
            state.selectedDate.year,
            state.selectedDate.month + 1,
            0,
          );
          // Calculate first day of week for the month (Sunday = 0)
          final firstDayOfWeek = monthStart.weekday % 7;
          // Start from the first visible day (may be from previous month)
          start = monthStart.subtract(Duration(days: firstDayOfWeek));
          // End at the last visible day (6 weeks = 42 days from start)
          end = start.add(const Duration(days: 42));
          break;
      }

      // Get ref from the notifier context
      final ref = this.ref;
      print('DEBUG CalendarController: Loading events for range: $start to $end');
      
      // Load events in parallel where possible
      final events = await _calendarService.getEvents(
        start: start,
        end: end,
        ref: ref,
      );
      
      print('DEBUG CalendarController: Loaded ${events.length} total events');
      final holidayCount = events.where((e) => e.id.startsWith('holiday_')).length;
      print('DEBUG CalendarController: Found $holidayCount holidays in events');
      
      state = state.copyWith(events: events, isLoading: false);
    } catch (e) {
      print('DEBUG CalendarController: Error loading events: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> loadSummary() async {
    try {
      final ref = this.ref;
      final summary = await _calendarService.getBig4Summary(state.selectedDate, ref: ref);
      final upcoming = await _calendarService.getUpcomingEvents(ref: ref);
      state = state.copyWith(
        big4Summary: summary,
        upcomingEvents: upcoming,
      );
    } catch (e) {
      // Ignore summary errors
    }
  }

  void setView(CalendarView view) {
    state = state.copyWith(currentView: view);
    loadEvents();
  }

  void setSelectedDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
    loadEvents();
  }

  Future<void> createEvent({
    required String title,
    required Big4Type big4Type,
    required DateTime startTime,
    required DateTime endTime,
    bool allDay = false,
    String? notes,
  }) async {
    try {
      await _calendarService.createEvent(
        title: title,
        big4Type: big4Type,
        startTime: startTime,
        endTime: endTime,
        allDay: allDay,
        notes: notes,
      );
      await loadEvents();
      await loadSummary();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> updateEvent({
    required String eventId,
    String? title,
    Big4Type? big4Type,
    DateTime? startTime,
    DateTime? endTime,
    bool? allDay,
    ActivityStatus? status,
    String? notes,
  }) async {
    try {
      await _calendarService.updateEvent(
        eventId: eventId,
        title: title,
        big4Type: big4Type,
        startTime: startTime,
        endTime: endTime,
        allDay: allDay,
        status: status,
        notes: notes,
        ref: this.ref,
      );
      await loadEvents();
      await loadSummary();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  Future<void> deleteEvent(String eventId) async {
    try {
      await _calendarService.deleteEvent(eventId);
      await loadEvents();
      await loadSummary();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final calendarControllerProvider =
    NotifierProvider<CalendarController, CalendarState>(
  CalendarController.new,
);
