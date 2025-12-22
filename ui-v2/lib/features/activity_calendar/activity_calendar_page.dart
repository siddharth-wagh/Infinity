import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'state/calendar_controller.dart';
import 'components/google_calendar_header.dart';
import 'components/google_calendar_sidebar.dart';
import 'components/google_calendar_week_grid.dart';
import 'components/google_calendar_month_grid.dart';
import 'components/daily_timeline_view.dart';
import 'components/daily_timeline_modal.dart';
import 'components/event_creation_modal.dart';
import 'models/activity_event.dart';
import '../../data/providers.dart';

class ActivityCalendarPage extends ConsumerStatefulWidget {
  const ActivityCalendarPage({super.key});

  @override
  ConsumerState<ActivityCalendarPage> createState() =>
      _ActivityCalendarPageState();
}

class _ActivityCalendarPageState extends ConsumerState<ActivityCalendarPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(calendarControllerProvider.notifier).initialize();
      // Auto-scroll to current time (7 AM - 1 hour before work start)
      _scrollToCurrentTime();
    });
  }

  void _scrollToCurrentTime() {
    // Wait for the calendar to build, then scroll
    Future.delayed(const Duration(milliseconds: 500), () {
      if (_scrollController.hasClients) {
        final now = DateTime.now();
        // Scroll to 7 AM (or current hour - 1, whichever is earlier)
        final targetHour = now.hour > 7 ? now.hour - 1 : 7;
        final scrollPosition = targetHour * 60.0; // 60px per hour
        
        _scrollController.animateTo(
          scrollPosition,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(calendarControllerProvider);
    final controller = ref.read(calendarControllerProvider.notifier);

    // Watch Big 4 providers to refresh calendar when they change
    // Watch dailyScheduleProvider for tasks
    ref.listen(dailyScheduleProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadEvents();
      });
    });
    
    ref.listen(touchpointsProvider, (previous, next) {
      // Refresh calendar when touchpoints change
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadEvents();
      });
    });
    
    ref.listen(ebuEntriesProvider, (previous, next) {
      // Refresh calendar when EBU changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadEvents();
      });
    });
    
    ref.listen(ncaEntriesProvider, (previous, next) {
      // Refresh calendar when NCA changes
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.loadEvents();
      });
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Google Calendar Header
          GoogleCalendarHeader(
            selectedDate: state.selectedDate,
            currentView: state.currentView,
            onDateChanged: (date) {
              controller.setSelectedDate(date);
            },
            onViewChanged: (view) {
              controller.setView(view);
            },
          ),

          // Main Content Area
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Sidebar
                GoogleCalendarSidebar(
                  selectedDate: state.selectedDate,
                  onDateSelected: (date) {
                    controller.setSelectedDate(date);
                  },
                ),

                // Main Calendar Grid
                Expanded(
                  child: _buildCalendarView(state, controller),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarView(CalendarState state, CalendarController controller) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF1A73E8),
        ),
      );
    }

    if (state.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: Color(0xFF9AA0A6),
            ),
            const SizedBox(height: 16),
            Text(
              state.errorMessage!,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF5F6368),
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      );
    }

    switch (state.currentView) {
      case CalendarView.day:
        return _buildDayView(state, controller);
      case CalendarView.week:
        return GoogleCalendarWeekGrid(
          selectedDate: state.selectedDate,
          events: state.events,
          scrollController: _scrollController,
          onEventTap: (event) => _handleEventTap(event, controller),
          onCreateEvent: (date, time) {
            showDialog(
              context: context,
              builder: (context) => EventCreationModal(
                initialDate: date,
                initialTime: time,
              ),
            );
          },
        );
      case CalendarView.month:
        return _buildMonthView(state, controller);
    }
  }

  Widget _buildDayView(CalendarState state, CalendarController controller) {
    // Filter events for selected day
    final dayEvents = state.events.where((e) {
      final eventDate = e.startTime;
      return eventDate.year == state.selectedDate.year &&
          eventDate.month == state.selectedDate.month &&
          eventDate.day == state.selectedDate.day;
    }).toList();

    // Show modal instead of inline view
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: true,
          builder: (context) => DailyTimelineModal(
            selectedDate: state.selectedDate,
            events: dayEvents,
            onEventTap: (event) {
              Navigator.of(context).pop();
              _handleEventTap(event, controller);
            },
            onStatusChanged: (event, newStatus) async {
              // Update event status with snackbar feedback matching accordion behavior
              await _handleStatusChange(event, newStatus, controller);
            },
            onDateChanged: (date) {
              Navigator.of(context).pop();
              controller.setSelectedDate(date);
            },
            onCreateEvent: (date, time) {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                builder: (ctx) => EventCreationModal(
                  initialDate: date,
                  initialTime: time,
                ),
              );
            },
          ),
        );
      }
    });

    // Return a placeholder or the week grid
    return GoogleCalendarWeekGrid(
      selectedDate: state.selectedDate,
      events: dayEvents,
      scrollController: _scrollController,
      onEventTap: (event) => _handleEventTap(event, controller),
      onCreateEvent: (date, time) {
        showDialog(
          context: context,
          builder: (context) => EventCreationModal(
            initialDate: date,
            initialTime: time,
          ),
        );
      },
    );
  }

  Widget _buildMonthView(CalendarState state, CalendarController controller) {
    return GoogleCalendarMonthGrid(
      selectedDate: state.selectedDate,
      events: state.events,
      onEventTap: (event) => _handleEventTap(event, controller),
      onDateSelected: (date) {
        controller.setSelectedDate(date);
      },
      onDayTap: (date) {
        // Show modal when a day is clicked
        controller.setSelectedDate(date);
        // Filter events for selected day
        final dayEvents = state.events.where((e) {
          final eventDate = e.startTime;
          return eventDate.year == date.year &&
              eventDate.month == date.month &&
              eventDate.day == date.day;
        }).toList();
        
        showDialog(
          context: context,
          barrierDismissible: true,
          builder: (context) => DailyTimelineModal(
            selectedDate: date,
            events: dayEvents,
            onEventTap: (event) {
              Navigator.of(context).pop();
              _handleEventTap(event, controller);
            },
            onDateChanged: (newDate) {
              Navigator.of(context).pop();
              controller.setSelectedDate(newDate);
              // Show modal for new date
              final newDayEvents = state.events.where((e) {
                final eventDate = e.startTime;
                return eventDate.year == newDate.year &&
                    eventDate.month == newDate.month &&
                    eventDate.day == newDate.day;
              }).toList();
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (ctx) => DailyTimelineModal(
                  selectedDate: newDate,
                  events: newDayEvents,
                  onEventTap: (event) {
                    Navigator.of(ctx).pop();
                    _handleEventTap(event, controller);
                  },
                  onStatusChanged: (event, newStatus) async {
                    // Update event status with snackbar feedback matching accordion behavior
                    await _handleStatusChange(event, newStatus, controller);
                  },
                  onDateChanged: (date) {
                    Navigator.of(ctx).pop();
                    controller.setSelectedDate(date);
                  },
                  onCreateEvent: (date, time) {
                    Navigator.of(ctx).pop();
                    showDialog(
                      context: context,
                      builder: (ctx2) => EventCreationModal(
                        initialDate: date,
                        initialTime: time,
                      ),
                    );
                  },
                ),
              );
            },
            onCreateEvent: (date, time) {
              Navigator.of(context).pop();
              showDialog(
                context: context,
                builder: (ctx) => EventCreationModal(
                  initialDate: date,
                  initialTime: time,
                ),
              );
            },
          ),
        );
      },
      onCreateEvent: (date) {
        // Show event creation modal for the selected date
        showDialog(
          context: context,
          builder: (context) => EventCreationModal(
            initialDate: date,
            initialTime: const TimeOfDay(hour: 9, minute: 0),
          ),
        );
      },
    );
  }

  Future<void> _handleStatusChange(
    ActivityEvent event,
    ActivityStatus newStatus,
    CalendarController controller,
  ) async {
    try {
      // Update event status
      await controller.updateEvent(
        eventId: event.id,
        status: newStatus,
      );

      // Show success message matching accordion behavior
      if (mounted) {
        final isCompleted = newStatus == ActivityStatus.done;
        String message;
        switch (event.big4Type) {
          case Big4Type.tasks:
            message = isCompleted ? 'Task completed!' : 'Task marked as pending';
            break;
          case Big4Type.nca:
            message = isCompleted ? 'NCA marked as completed!' : 'NCA reopened!';
            break;
          case Big4Type.ebu:
            message = isCompleted ? 'EBU marked as completed!' : 'EBU reopened successfully!';
            break;
          case Big4Type.touchpoints:
            message = isCompleted ? 'Touchpoint marked as completed!' : 'Touchpoint reopened!';
            break;
          default:
            message = isCompleted ? 'Activity completed!' : 'Activity reopened!';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: isCompleted ? Colors.green : Colors.blue,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Show error message matching accordion behavior
      if (mounted) {
        String errorMessage;
        switch (event.big4Type) {
          case Big4Type.tasks:
            errorMessage = 'Error updating task: $e';
            break;
          case Big4Type.nca:
            errorMessage = 'Error updating NCA: $e';
            break;
          case Big4Type.ebu:
            errorMessage = 'Error updating EBU: $e';
            break;
          case Big4Type.touchpoints:
            errorMessage = 'Error updating touchpoint: $e';
            break;
          default:
            errorMessage = 'Error updating activity: $e';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _handleEventTap(ActivityEvent event, CalendarController controller) {
    // Show event details or edit dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${event.big4Type.name}'),
            Text('Status: ${event.status.name}'),
            if (event.notes != null) Text('Notes: ${event.notes}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (event.status == ActivityStatus.open)
            TextButton(
              onPressed: () {
                controller.updateEvent(
                  eventId: event.id,
                  status: ActivityStatus.done,
                );
                Navigator.pop(context);
              },
              child: const Text('Mark Done'),
            ),
          TextButton(
            onPressed: () {
              controller.deleteEvent(event.id);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
