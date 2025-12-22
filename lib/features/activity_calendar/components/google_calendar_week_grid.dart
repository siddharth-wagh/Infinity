import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/activity_event.dart';

class GoogleCalendarWeekGrid extends StatelessWidget {
  final DateTime selectedDate;
  final List<ActivityEvent> events;
  final ScrollController scrollController;
  final Function(ActivityEvent) onEventTap;
  final Function(DateTime, TimeOfDay) onCreateEvent;

  const GoogleCalendarWeekGrid({
    super.key,
    required this.selectedDate,
    required this.events,
    required this.scrollController,
    required this.onEventTap,
    required this.onCreateEvent,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate week start (Sunday)
    final weekStart = selectedDate.subtract(Duration(days: selectedDate.weekday % 7));
    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    final allDayEvents = events.where((e) => e.allDay).toList();
    final timedEvents = events.where((e) => !e.allDay).toList();

    return Column(
      children: [
        // Day headers
        Container(
          height: 64,
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Color(0xFFDADCE0), width: 1),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 60), // Time column width
              ...days.map((day) => Expanded(
                    child: _buildDayHeader(day),
                  )),
            ],
          ),
        ),

        // All-day events strip
        if (allDayEvents.isNotEmpty)
          Container(
            height: 32,
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFDADCE0), width: 1),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 60,
                  child: Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Text(
                      'All-day',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF5F6368),
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    children: days.map((day) {
                      final dayEvents = allDayEvents.where((e) {
                        final eventDate = e.startTime;
                        return eventDate.year == day.year &&
                            eventDate.month == day.month &&
                            eventDate.day == day.day;
                      }).toList();

                      return Expanded(
                        child: Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              right: BorderSide(color: Color(0xFFDADCE0), width: 1),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: dayEvents.map((e) => _buildAllDayEvent(e)).toList(),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

        // Time grid
        Expanded(
          child: Container(
            color: Colors.white,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Time labels column
                SizedBox(
                  width: 60,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SizedBox(
                      height: 1440.0, // 24 hours * 60px
                      child: Column(
                        children: List.generate(24, (index) {
                          return SizedBox(
                            height: 60.0, // 60px per hour
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8, top: 2),
                              child: Text(
                                _formatHour(index),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF5F6368),
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // Day columns
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: SizedBox(
                      height: 1440.0, // 24 hours * 60px
                      child: Row(
                        children: days.map((day) {
                          final dayEvents = timedEvents.where((e) {
                            final eventDate = e.startTime;
                            return eventDate.year == day.year &&
                                eventDate.month == day.month &&
                                eventDate.day == day.day;
                          }).toList();

                          return Expanded(
                            child: GestureDetector(
                              onTapDown: (details) {
                                final localY = details.localPosition.dy;
                                final hour = (localY / 60).floor();
                                final minute = ((localY % 60) / 60 * 60).floor();
                                onCreateEvent(day, TimeOfDay(hour: hour, minute: minute));
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  border: Border(
                                    right: BorderSide(color: Color(0xFFDADCE0), width: 1),
                                  ),
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    _buildTimeGridLines(),
                                    ...dayEvents.map((e) => _buildTimedEvent(e, day)),
                                    if (_isToday(day)) _buildCurrentTimeIndicator(),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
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

  Widget _buildDayHeader(DateTime day) {
    final isToday = _isToday(day);
    final isSelected = day.year == selectedDate.year &&
        day.month == selectedDate.month &&
        day.day == selectedDate.day;

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          right: BorderSide(color: Color(0xFFDADCE0), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat('EEE').format(day).toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isToday ? const Color(0xFF1A73E8) : const Color(0xFF5F6368),
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF1A73E8)
                  : (isToday ? const Color(0xFFE8F0FE) : Colors.transparent),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isToday || isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: isSelected
                      ? Colors.white
                      : (isToday
                          ? const Color(0xFF1A73E8)
                          : const Color(0xFF202124)),
                  fontFamily: 'Roboto',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllDayEvent(ActivityEvent event) {
    final isHoliday = event.id.startsWith('holiday_');
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isHoliday
            ? const Color(0xFFEA4335).withValues(alpha: 0.15)
            : _getColorForType(event.big4Type).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(3),
        border: Border(
          left: BorderSide(
            color: isHoliday
                ? const Color(0xFFEA4335)
                : _getColorForType(event.big4Type),
            width: 3,
          ),
        ),
      ),
      child: Text(
        event.title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: isHoliday
              ? const Color(0xFFEA4335)
              : _getColorForType(event.big4Type),
          fontFamily: 'Roboto',
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildTimedEvent(ActivityEvent event, DateTime day) {
    final start = event.startTime;
    final end = event.endTime;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final duration = endMinutes - startMinutes;
    // 60px per hour = 1px per minute
    final top = startMinutes.toDouble();
    final height = duration.clamp(30.0, 1440.0).toDouble(); // Minimum 30px, max 24 hours

    final isHoliday = event.id.startsWith('holiday_');

    return Positioned(
      left: 2.0,
      right: 2.0,
      top: top,
      height: height,
      child: GestureDetector(
        onTap: () => onEventTap(event),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isHoliday
                ? const Color(0xFFEA4335).withValues(alpha: 0.1)
                : _getColorForType(event.big4Type).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(2),
            border: Border(
              left: BorderSide(
                color: isHoliday
                    ? const Color(0xFFEA4335)
                    : _getColorForType(event.big4Type),
                width: 3,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateFormat('h:mm a').format(start),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: isHoliday
                      ? const Color(0xFFEA4335)
                      : _getColorForType(event.big4Type),
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  event.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: isHoliday
                        ? const Color(0xFFEA4335)
                        : _getColorForType(event.big4Type),
                    fontFamily: 'Roboto',
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentTimeIndicator() {
    final now = DateTime.now();
    final minutes = now.hour * 60 + now.minute;
    final top = minutes.toDouble();

    return Positioned(
      left: -6.0,
      right: 0.0,
      top: top,
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Color(0xFFEA4335),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Container(
              height: 2,
              color: const Color(0xFFEA4335),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeGridLines() {
    return CustomPaint(
      size: Size.infinite,
      painter: _TimeGridPainter(),
    );
  }

  String _formatHour(int hour) {
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year &&
        day.month == now.month &&
        day.day == now.day;
  }

  Color _getColorForType(Big4Type type) {
    switch (type) {
      case Big4Type.tasks:
        return const Color(0xFF5A4FF3);
      case Big4Type.nca:
        return const Color(0xFF4285F4);
      case Big4Type.ebu:
        return const Color(0xFF34A853);
      case Big4Type.touchpoints:
        return const Color(0xFFFF6584);
    }
  }
}

class _TimeGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final hourPaint = Paint()
      ..color = const Color(0xFFDADCE0)
      ..strokeWidth = 1;

    final halfHourPaint = Paint()
      ..color = const Color(0xFFE8EAED)
      ..strokeWidth = 0.5;

    // Draw hour lines (60px per hour)
    for (int hour = 0; hour < 24; hour++) {
      final y = hour * 60.0;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        hourPaint,
      );

      // Draw half-hour lines (30px offset)
      if (hour < 23) {
        canvas.drawLine(
          Offset(0, y + 30),
          Offset(size.width, y + 30),
          halfHourPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TimeGridPainter oldDelegate) => false;
}
