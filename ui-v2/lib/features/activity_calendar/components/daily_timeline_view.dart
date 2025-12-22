import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity_event.dart';

class DailyTimelineView extends StatelessWidget {
  final DateTime selectedDate;
  final List<ActivityEvent> events;
  final Function(ActivityEvent) onEventTap;
  final Function(DateTime, TimeOfDay) onCreateEvent;
  final Function(DateTime)? onDateChanged; // New callback for date change

  const DailyTimelineView({
    super.key,
    required this.selectedDate,
    required this.events,
    required this.onEventTap,
    required this.onCreateEvent,
    this.onDateChanged, // New optional callback
  });

  // Helper method to identify holidays
  bool _isHoliday(ActivityEvent event) {
    final title = event.title.toLowerCase();
    final holidayKeywords = [
      'jayanti', 'day', 'festival', 'holiday', 'puja', 'diwali', 
      'dussehra', 'eid', 'christmas', 'new year', 'independence',
      'republic', 'gandhi', 'independence day', 'republic day'
    ];
    return holidayKeywords.any((keyword) => title.contains(keyword));
  }

  @override
  Widget build(BuildContext context) {
    // Separate all-day events from timed events
    final allDayEvents = events.where((e) => e.allDay).toList();
    final timedEvents = events.where((e) => !e.allDay).toList();
    
    // Separate holidays from regular all-day tasks
    final holidays = allDayEvents.where((e) => _isHoliday(e)).toList();
    final regularAllDayTasks = allDayEvents.where((e) => !_isHoliday(e)).toList();

    // Sort timed events by start time
    timedEvents.sort((a, b) => a.startTime.compareTo(b.startTime));

    // Calculate week dates (Mon-Sun)
    final weekStart = selectedDate.subtract(Duration(days: selectedDate.weekday - 1));
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    return Column(
      children: [
        // Header: Month and "Today" or selected day
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE8EAED), width: 1),
            ),
          ),
          child: Row(
            children: [
              Text(
                _getHeaderText(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF202124),
                ),
              ),
            ],
          ),
        ),

        // Week view header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFE8EAED), width: 1),
            ),
          ),
          child: Row(
            children: weekDays.map((day) {
              final isSelected = _isSameDay(day, selectedDate);
              final isToday = _isToday(day);
              
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    // Allow parent to handle date change if callback provided
                    if (onDateChanged != null) {
                      onDateChanged!(day);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1A73E8) : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormat('EEE').format(day).toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? const Color(0xFF1A73E8) : const Color(0xFF5F6368)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: isSelected || isToday ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected
                                ? Colors.white
                                : (isToday ? const Color(0xFF1A73E8) : const Color(0xFF202124)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        // Holidays section (shown first)
        if (holidays.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE8EAED), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Holiday',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF202124),
                  ),
                ),
                const SizedBox(height: 8),
                ...holidays.map((event) => _buildAllDayTaskCard(event)),
              ],
            ),
          ),
        
        // All-day tasks section (shown after holidays)
        if (regularAllDayTasks.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F9FA),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE8EAED), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'All Day Tasks',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF202124),
                  ),
                ),
                const SizedBox(height: 8),
                ...regularAllDayTasks.map((event) => _buildAllDayTaskCard(event)),
              ],
            ),
          ),

        // Timeline section
        Expanded(
          child: Container(
            color: Colors.white,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time markers column
                SizedBox(
                  width: 80,
                  child: _buildTimeMarkers(timedEvents),
                ),

                // Activities column
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          ...timedEvents.map((event) => _buildActivityCard(event)),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getHeaderText() {
    final now = DateTime.now();
    if (_isSameDay(selectedDate, now)) {
      return '${DateFormat('MMM').format(selectedDate)}, Today';
    } else {
      return '${DateFormat('MMM').format(selectedDate)}, ${DateFormat('d').format(selectedDate)}';
    }
  }

  Widget _buildTimeMarkers(List<ActivityEvent> events) {
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

    // Get unique hours from events and sort them
    final hours = <int>{};
    for (final event in events) {
      hours.add(event.startTime.hour);
      if (event.endTime.hour != event.startTime.hour) {
        hours.add(event.endTime.hour);
      }
    }

    final sortedHours = hours.toList()..sort();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: sortedHours.map((hour) {
          // Find the first event at this hour to align with
          final firstEventAtHour = events.firstWhere(
            (e) => e.startTime.hour == hour,
            orElse: () => events.first,
          );
          
          return Padding(
            padding: const EdgeInsets.only(right: 12, bottom: 16),
            child: Text(
              _formatHour(hour),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5F6368),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActivityCard(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;
    final startTime = DateFormat('HH:mm').format(event.startTime);
    final endTime = DateFormat('HH:mm').format(event.endTime);
    final timeRange = '$startTime - $endTime';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Completion indicator
          Container(
            margin: const EdgeInsets.only(top: 4, right: 12),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? const Color(0xFF34A853) : Colors.transparent,
              border: Border.all(
                color: isCompleted ? const Color(0xFF34A853) : const Color(0xFFDADCE0),
                width: 2,
              ),
            ),
            child: isCompleted
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: Colors.white,
                  )
                : null,
          ),

          // Activity card
          Expanded(
            child: GestureDetector(
              onTap: () => onEventTap(event),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFE8EAED),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time range
                    Text(
                      timeRange,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isCompleted
                            ? const Color(0xFF34A853)
                            : const Color(0xFF5F6368),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Title
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isCompleted
                            ? const Color(0xFF5F6368)
                            : const Color(0xFF202124),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    // Notes if available
                    if (event.notes != null && event.notes!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        event.notes!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5F6368),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    // Type badge
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getColorForType(event.big4Type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getTypeLabel(event.big4Type),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: _getColorForType(event.big4Type),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllDayTaskCard(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE8EAED),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Completion indicator
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? const Color(0xFF34A853) : Colors.transparent,
                border: Border.all(
                  color: isCompleted ? const Color(0xFF34A853) : const Color(0xFFDADCE0),
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            // Title
            Expanded(
              child: Text(
                event.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isCompleted
                      ? const Color(0xFF5F6368)
                      : const Color(0xFF202124),
                  decoration: isCompleted
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                ),
              ),
            ),
            // Type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getColorForType(event.big4Type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getTypeLabel(event.big4Type),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: _getColorForType(event.big4Type),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatHour(int hour) {
    return '${hour.toString().padLeft(2, '0')}:00';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return _isSameDay(day, now);
  }

  Color _getColorForType(Big4Type type) {
    switch (type) {
      case Big4Type.ebu:
        return const Color(0xFFFBC02D); // Gold/amber
      case Big4Type.nca:
        return const Color(0xFF00897B); // Dark teal/green
      case Big4Type.tasks:
        return const Color(0xFF673AB7); // Deep purple
      case Big4Type.touchpoints:
        return const Color(0xFF4CAF50); // Green
    }
  }

  String _getTypeLabel(Big4Type type) {
    switch (type) {
      case Big4Type.tasks:
        return 'Task';
      case Big4Type.nca:
        return 'NCA';
      case Big4Type.ebu:
        return 'EBU';
      case Big4Type.touchpoints:
        return 'Touchpoint';
    }
  }
}

