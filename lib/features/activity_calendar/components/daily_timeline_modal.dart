import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/activity_event.dart';
import '../state/calendar_controller.dart';
import '../../../data/providers.dart';
import '../../../data/models.dart';

class DailyTimelineModal extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  final List<ActivityEvent> events;
  final Function(ActivityEvent) onEventTap;
  final Function(DateTime, TimeOfDay) onCreateEvent;
  final Function(DateTime)? onDateChanged;
  final Function(ActivityEvent, ActivityStatus)? onStatusChanged; // New callback for status changes

  const DailyTimelineModal({
    super.key,
    required this.selectedDate,
    required this.events,
    required this.onEventTap,
    required this.onCreateEvent,
    this.onDateChanged,
    this.onStatusChanged, // New optional callback
  });

  @override
  ConsumerState<DailyTimelineModal> createState() => _DailyTimelineModalState();
}

class _DailyTimelineModalState extends ConsumerState<DailyTimelineModal> {
  final ScrollController _scrollController = ScrollController();
  bool _hasScrolled = false;
  DateTime? _lastSelectedDate;
  bool _isAllDayTasksExpanded = true; // Collapsible state for all-day tasks
  bool _isHolidaysExpanded = true; // Collapsible state for holidays
  bool _isSummaryCardsExpanded = false; // Collapsible state for summary cards
  // Track which events are completed (for circle toggle)
  final Set<String> _completedEventIds = {};

  @override
  void initState() {
    super.initState();
    _syncCompletedState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(DailyTimelineModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset scroll flag when date changes
    if (oldWidget.selectedDate != widget.selectedDate) {
      _hasScrolled = false;
      _lastSelectedDate = widget.selectedDate;
      // Clear completed state when date changes
      _completedEventIds.clear();
    }
    // Sync completed state from events
    _syncCompletedState();
  }

  void _syncCompletedState() {
    // Update local completed state based on event statuses
    for (final event in widget.events) {
      if (event.status == ActivityStatus.done) {
        _completedEventIds.add(event.id);
      } else {
        _completedEventIds.remove(event.id);
      }
    }
  }

  void _scrollToFirstEvent(List<ActivityEvent> timedEvents) {
    if (_hasScrolled || timedEvents.isEmpty) return;
    
    // Find the earliest event
    final sortedEvents = List<ActivityEvent>.from(timedEvents)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    
    if (sortedEvents.isEmpty) return;
    
    final firstEvent = sortedEvents.first;
    final startMin = _minutesSinceMidnight(firstEvent.startTime);
    final scrollPosition = _minutesToPixels(startMin);
    
    // Account for all-day events section if present
    final allDayHeight = widget.events.where((e) => e.allDay).isNotEmpty ? 120.0 : 0.0;
    final totalScrollOffset = allDayHeight + scrollPosition - 150; // Offset to show event nicely above viewport
    
    // Scroll after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients && !_hasScrolled) {
        _scrollController.animateTo(
          math.max(0, totalScrollOffset),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _hasScrolled = true;
      }
    });
  }

  int _minutesSinceMidnight(DateTime time) {
    return time.hour * 60 + time.minute;
  }

  double _minutesToPixels(int minutes) {
    return GRID_TOP_OFFSET + (minutes - DAY_START_MINUTES) * PX_PER_MINUTE;
  }

  @override
  Widget build(BuildContext context) {
    // Watch calendar state to get updated events
    final calendarState = ref.watch(calendarControllerProvider);
    
    // Use events from calendar state if available, otherwise use passed events
    final currentEvents = calendarState.events.isNotEmpty 
        ? calendarState.events.where((e) => 
            e.startTime.year == widget.selectedDate.year &&
            e.startTime.month == widget.selectedDate.month &&
            e.startTime.day == widget.selectedDate.day
          ).toList()
        : widget.events;
    
    // Separate events by type
    final ebuEvents = currentEvents.where((e) => e.big4Type == Big4Type.ebu).toList();
    final ncaEvents = currentEvents.where((e) => e.big4Type == Big4Type.nca).toList();
    final taskEvents = currentEvents.where((e) => e.big4Type == Big4Type.tasks).toList();
    final touchpointEvents = currentEvents.where((e) => e.big4Type == Big4Type.touchpoints).toList();

    // Count pending items
    final ebuPending = ebuEvents.where((e) => e.status != ActivityStatus.done).length;
    final ncaPending = ncaEvents.where((e) => e.status != ActivityStatus.done).length;
    final taskPending = taskEvents.where((e) => e.status != ActivityStatus.done).length;
    final touchpointPending = touchpointEvents.where((e) => e.status != ActivityStatus.done).length;

    // Separate all-day events from timed events
    final allDayEvents = currentEvents.where((e) => e.allDay).toList();
    final timedEvents = currentEvents.where((e) => !e.allDay).toList();
    
    // Separate holidays from regular all-day tasks
    final holidays = allDayEvents.where((e) => _isHoliday(e)).toList();
    final regularAllDayTasks = allDayEvents.where((e) => !_isHoliday(e)).toList();
    timedEvents.sort((a, b) => a.startTime.compareTo(b.startTime));

    // Auto-scroll to first event
    _scrollToFirstEvent(timedEvents);

    // Calculate week dates (Mon-Sun)
    final weekStart = widget.selectedDate.subtract(Duration(days: widget.selectedDate.weekday - 1));
    final weekDays = List.generate(7, (i) => weekStart.add(Duration(days: i)));

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header with date
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getHeaderText(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF616161)),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            
            // Week view header - MOVED UP, THINNER
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                children: weekDays.map((day) {
                  final isSelected = _isSameDay(day, widget.selectedDate);
                  final isToday = _isToday(day);
                  
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (widget.onDateChanged != null) {
                          widget.onDateChanged!(day);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF1A73E8) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              DateFormat('EEE').format(day).toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : (isToday ? const Color(0xFF1A73E8) : const Color(0xFF5F6368)),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                fontSize: 14,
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

            // Summary cards row - Collapsible
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Column(
                children: [
                  // Collapsible header
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isSummaryCardsExpanded = !_isSummaryCardsExpanded;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Row(
                        children: [
                          const Text(
                            'Summary',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF212121),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            _isSummaryCardsExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: const Color(0xFF616161),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Collapsible content
                  if (_isSummaryCardsExpanded) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Row(
                        children: [
                          Expanded(child: _buildSummaryCard('Business Opportunities', ebuEvents.length, ebuPending, _ebuColors)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard('Prospects/Leads Entries', ncaEvents.length, ncaPending, _ncaColors)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard('Tasks', taskEvents.length, taskPending, _taskColors)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildSummaryCard('Touchpoints', touchpointEvents.length, touchpointPending, _touchpointColors)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Legend section - Always visible
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLegendItem('Business Opportunities', _ebuColors.iconColor),
                  const SizedBox(width: 16),
                  _buildLegendItem('Prospects/Leads', _ncaColors.iconColor),
                  const SizedBox(width: 16),
                  _buildLegendItem('Tasks', _taskColors.iconColor),
                  const SizedBox(width: 16),
                  _buildLegendItem('Touchpoints', _touchpointColors.iconColor),
                ],
              ),
            ),

            // Content area
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Holidays section - Collapsible (shown first)
                    if (holidays.isNotEmpty) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Collapsible header
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isHolidaysExpanded = !_isHolidaysExpanded;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                  children: [
                                    const Text(
                                      'Holiday',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF212121),
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      _isHolidaysExpanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: const Color(0xFF616161),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Collapsible content
                            if (_isHolidaysExpanded) ...[
                              Container(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ...holidays.map((event) => _buildAllDayTaskCard(event)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    
                    // All-day tasks section - Collapsible (shown after holidays)
                    if (regularAllDayTasks.isNotEmpty) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200, width: 1),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Collapsible header
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _isAllDayTasksExpanded = !_isAllDayTasksExpanded;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                  children: [
                                    const Text(
                                      'All Day Tasks',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF212121),
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      _isAllDayTasksExpanded
                                          ? Icons.keyboard_arrow_up
                                          : Icons.keyboard_arrow_down,
                                      color: const Color(0xFF616161),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Collapsible content
                            if (_isAllDayTasksExpanded) ...[
                              Container(
                                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ...regularAllDayTasks.map((event) => _buildAllDayTaskCard(event)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],

                    // Timeline section - redesigned to match reference image
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SingleChildScrollView(
                        child: _buildNewTimeline(timedEvents),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, int total, int pending, _CategoryColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.iconColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.iconColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getIconForType(title),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF212121),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (total == 0)
                      Text(
                        _getEmptyMessage(title),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF616161),
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    else if (pending > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.badgeBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$pending Pending',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF212121),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF5F6368),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeMarkers(List<ActivityEvent> events) {
    // This method is kept for potential future use but not currently called
    if (events.isEmpty) {
      return const SizedBox.shrink();
    }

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

  // Constants for deterministic layout
  static const double DAY_START_MINUTES = 0; // 00:00
  static const double DAY_END_MINUTES = 24 * 60; // 24:00
  static const double PX_PER_MINUTE = 1.5; // Increased spacing for better timeline spread
  static const int ROW_MINOR_STEP = 15; // minor line every 15 minutes
  static const int ROW_MAJOR_STEP = 60; // major line every 60 minutes
  static const double GRID_TOP_OFFSET = 0; // No offset - start from top
  static const double CARD_GAP = 8; // gap between columns in a cluster
  static const double MAX_CARD_RADIUS = 16;

  // Build new timeline matching reference image design
  Widget _buildNewTimeline(List<ActivityEvent> timedEvents) {
    if (timedEvents.isEmpty) {
      return const SizedBox.shrink();
    }

    // Sort events by start time
    final sortedEvents = List<ActivityEvent>.from(timedEvents)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    
    // Group events by exact start time (for side-by-side display)
    final eventsByStartTime = <DateTime, List<ActivityEvent>>{};
    for (final event in sortedEvents) {
      // Round to minutes for grouping
      final startTimeKey = DateTime(
        event.startTime.year,
        event.startTime.month,
        event.startTime.day,
        event.startTime.hour,
        event.startTime.minute,
      );
      eventsByStartTime.putIfAbsent(startTimeKey, () => []).add(event);
    }
    
    // Get unique start times (sorted)
    final uniqueStartTimes = eventsByStartTime.keys.toList()
      ..sort((a, b) => a.compareTo(b));
    
    if (uniqueStartTimes.isEmpty) {
      return const SizedBox.shrink();
    }
    
    // Calculate positions based on actual event times only (no gaps)
    // Use a fixed spacing between events instead of time-based spacing
    final fixedSpacingPerEvent = 120.0; // Fixed spacing between events
    final topPadding = 20.0;
    final bottomPadding = 20.0;
    final totalHeight = (uniqueStartTimes.length * fixedSpacingPerEvent) + topPadding + bottomPadding;
    
    return Container(
      padding: EdgeInsets.only(top: topPadding, bottom: bottomPadding),
      child: SizedBox(
        height: totalHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: Time markers (only actual event times)
            SizedBox(
              width: 80,
              child: Stack(
                children: uniqueStartTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final startTime = entry.value;
                  final eventsAtTime = eventsByStartTime[startTime]!;
                  final hasCompleted = eventsAtTime.any((e) => e.status == ActivityStatus.done);
                  
                  final topPx = topPadding + (index * fixedSpacingPerEvent);
                  
                  return Positioned(
                    top: topPx - 8, // Align with circle center (8 is half of text height)
                    left: 0,
                    child: Text(
                      '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF5F6368),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Center: Blue vertical line with circles and connecting lines to events
            Container(
              width: 40,
              margin: const EdgeInsets.only(right: 16),
              child: Stack(
                children: [
                  // Blue vertical line - aligned with circles, ending at last event
                  Positioned(
                    left: 19, // Center of the 40px width
                    top: topPadding,
                    child: Container(
                      width: 2,
                      height: (uniqueStartTimes.length - 1) * fixedSpacingPerEvent, // End at last event
                      color: const Color(0xFF1A73E8), // Blue color
                    ),
                  ),
                  // Circles on the blue line (only at actual event times) - perfectly aligned and clickable
                  ...uniqueStartTimes.asMap().entries.map((entry) {
                    final index = entry.key;
                    final startTime = entry.value;
                    final eventsAtTime = eventsByStartTime[startTime]!;
                    // Check if any event at this time is completed (using both status and local state)
                    final hasCompleted = eventsAtTime.any((e) => 
                      e.status == ActivityStatus.done || _completedEventIds.contains(e.id)
                    );
                    
                    final topPx = topPadding + (index * fixedSpacingPerEvent);
                    final circleTop = topPx - 8; // Center circle on the line (8 is half of 16)
                    
                    return Positioned(
                      top: circleTop,
                      left: 11, // Center the circle on the blue line (19 - 8 = 11)
                      child: GestureDetector(
                        onTap: () {
                          // Toggle completion status for all events at this time
                          setState(() {
                            for (final event in eventsAtTime) {
                              if (widget.onStatusChanged != null) {
                                final newStatus = hasCompleted 
                                    ? ActivityStatus.open 
                                    : ActivityStatus.done;
                                widget.onStatusChanged!(event, newStatus);
                                
                                // Update local state for immediate UI feedback
                                if (newStatus == ActivityStatus.done) {
                                  _completedEventIds.add(event.id);
                                } else {
                                  _completedEventIds.remove(event.id);
                                }
                              }
                            }
                          });
                        },
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: hasCompleted ? const Color(0xFF1A73E8) : Colors.white,
                            border: Border.all(
                              color: const Color(0xFF1A73E8), // Blue border
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: hasCompleted
                              ? const Icon(
                                  Icons.check,
                                  size: 10,
                                  color: Colors.white, // White checkmark on blue background
                                )
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                  // Horizontal connecting lines from events to the blue line - touching circle circumference only
                  ...uniqueStartTimes.asMap().entries.map((entry) {
                    final index = entry.key;
                    final startTime = entry.value;
                    final topPx = topPadding + (index * fixedSpacingPerEvent);
                    
                    return Positioned(
                      top: topPx - 0.5, // Center the 1px line on the circle center
                      left: 27, // Start from the right edge of the circle (11 + 16 = 27)
                      child: Container(
                        width: 16, // Length of horizontal line
                        height: 1,
                        color: const Color(0xFF1A73E8), // Blue color
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            
            // Right column: Event cards (grouped by start time, side by side)
            Expanded(
              child: Stack(
                children: uniqueStartTimes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final startTime = entry.value;
                  final eventsAtTime = eventsByStartTime[startTime]!;
                  final topPx = topPadding + (index * fixedSpacingPerEvent);
                  
                  return Positioned(
                    top: topPx,
                    left: 0,
                    right: 0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: eventsAtTime.asMap().entries.map((eventEntry) {
                      final eventIndex = eventEntry.key;
                      final event = eventEntry.value;
                      final isCompleted = event.status == ActivityStatus.done;
                      final colors = _getColorsForType(event.big4Type);
                      
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: eventIndex < eventsAtTime.length - 1 ? 8 : 0,
                          ),
                          child: GestureDetector(
                            onTap: () => _showEventDetailsDialog(event),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                              constraints: const BoxConstraints(
                                maxHeight: 40, // Much more compact height
                              ),
                              decoration: BoxDecoration(
                                color: colors.background,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: colors.iconColor.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Title (Event name)
                                  Text(
                                    event.title,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isCompleted 
                                          ? Colors.grey.shade500 
                                          : Colors.grey.shade900,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  // Client name + Tap me hint
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _extractClientName(event.notes),
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w500,
                                            color: isCompleted 
                                                ? Colors.grey.shade500 
                                                : const Color(0xFF1A73E8),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Tap me',
                                        style: TextStyle(
                                          fontSize: 8,
                                          fontStyle: FontStyle.italic,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
      ),
    );
  }

  // Build time grid with major and minor lines - only show hours with activity
  Widget _buildTimeGrid(List<ActivityEvent> timedEvents) {
    // Get unique hours from timed events
    final hoursWithActivity = <int>{};
    for (final event in timedEvents) {
      hoursWithActivity.add(event.startTime.hour);
      // Also include the hour if event spans into it
      if (event.endTime.hour != event.startTime.hour) {
        hoursWithActivity.add(event.endTime.hour);
      }
    }
    
    // If no events, show a minimal grid (just first hour)
    final hoursToShow = hoursWithActivity.isEmpty 
        ? [0] 
        : hoursWithActivity.toList()..sort();
    
    // Calculate total height based on the range of hours shown
    final minHour = hoursToShow.isNotEmpty ? hoursToShow.first : 0;
    final maxHour = hoursToShow.isNotEmpty ? hoursToShow.last + 1 : 24;
    final totalHeight = _minutesToPixels(maxHour * 60) - _minutesToPixels(minHour * 60);
    
    return SizedBox(
      height: totalHeight + GRID_TOP_OFFSET,
      child: CustomPaint(
        painter: TimeGridPainter(
          hours: hoursToShow,
          pxPerMinute: PX_PER_MINUTE,
          gridTopOffset: GRID_TOP_OFFSET,
          rowMinorStep: ROW_MINOR_STEP,
          rowMajorStep: ROW_MAJOR_STEP,
          minHour: minHour,
          maxHour: maxHour,
        ),
        child: Stack(
          children: [
            // Time labels with dots - only for hours with activity
            ...hoursToShow.map((hour) {
              final timeKey = '${hour.toString().padLeft(2, '0')}:00';
              final topPx = _minutesToPixels(hour * 60) - _minutesToPixels(minHour * 60);
              
              return Positioned(
                top: topPx - 7, // Center the dot on the line
                right: 8,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        timeKey,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5F6368),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  // Build timeline with events using absolute positioning - only show times with activity
  Widget _buildTimelineWithEvents(List<ActivityEvent> events) {
    // Get unique hours from events
    final hoursWithActivity = <int>{};
    for (final event in events) {
      hoursWithActivity.add(event.startTime.hour);
      if (event.endTime.hour != event.startTime.hour) {
        hoursWithActivity.add(event.endTime.hour);
      }
    }
    
    // Calculate height based on hours with activity
    final minHour = hoursWithActivity.isEmpty ? 0 : hoursWithActivity.reduce((a, b) => a < b ? a : b);
    final maxHour = hoursWithActivity.isEmpty ? 24 : hoursWithActivity.reduce((a, b) => a > b ? a : b) + 1;
    final totalHeight = _minutesToPixels(maxHour * 60) - _minutesToPixels(minHour * 60);
    
    if (events.isEmpty) {
      return SizedBox(
        height: totalHeight + GRID_TOP_OFFSET,
        child: CustomPaint(
          painter: TimeGridPainter(
            hours: hoursWithActivity.isEmpty ? [0] : hoursWithActivity.toList()..sort(),
            pxPerMinute: PX_PER_MINUTE,
            gridTopOffset: GRID_TOP_OFFSET,
            rowMinorStep: ROW_MINOR_STEP,
            rowMajorStep: ROW_MAJOR_STEP,
            minHour: minHour,
            maxHour: maxHour,
          ),
        ),
      );
    }

    // Sort events by start time
    final sortedEvents = List<ActivityEvent>.from(events)
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return SizedBox(
      height: totalHeight + GRID_TOP_OFFSET,
      child: Stack(
        children: [
          // Grid background - only for hours with activity
          CustomPaint(
            painter: TimeGridPainter(
              hours: hoursWithActivity.toList()..sort(),
              pxPerMinute: PX_PER_MINUTE,
              gridTopOffset: GRID_TOP_OFFSET,
              rowMinorStep: ROW_MINOR_STEP,
              rowMajorStep: ROW_MAJOR_STEP,
              minHour: minHour,
              maxHour: maxHour,
            ),
          ),

          // Events rendered as SEPARATE individual rectangles - SIDE BY SIDE if same time
          ...() {
            final widgets = <Widget>[];
            final cardWidth = 180.0; // Smaller width to fit multiple side by side
            final cardHeight = 70.0; // Increased height to prevent overflow
            final cardSpacing = 4.0; // Gap between boxes
            
            // Group events by exact start time
            final eventsByTime = <int, List<ActivityEvent>>{};
            for (final event in sortedEvents) {
              final startMin = _minutesSinceMidnight(event.startTime);
              if (!eventsByTime.containsKey(startMin)) {
                eventsByTime[startMin] = [];
              }
              eventsByTime[startMin]!.add(event);
            }
            
            // Render events side by side for same time
            for (final entry in eventsByTime.entries) {
              final startMin = entry.key;
              final eventsAtThisTime = entry.value;
              final baseTopPx = _minutesToPixels(startMin) - _minutesToPixels(minHour * 60);
              
              // Calculate width for each card based on how many are at this time
              final availableWidth = 200.0; // Max width for the group
              final cardWidthForGroup = (availableWidth - (eventsAtThisTime.length - 1) * cardSpacing) / eventsAtThisTime.length;
              final actualCardWidth = cardWidthForGroup.clamp(120.0, 200.0); // Min 120px, max 200px
              
              for (int i = 0; i < eventsAtThisTime.length; i++) {
                final event = eventsAtThisTime[i];
                final leftPx = i * (actualCardWidth + cardSpacing);
                final colors = _getColorsForType(event.big4Type);
                final isCompleted = event.status == ActivityStatus.done;

                widgets.add(Positioned(
                  left: leftPx,
                  top: baseTopPx,
                  width: actualCardWidth,
                  height: cardHeight,
                  child: Container(
                    margin: EdgeInsets.only(bottom: cardSpacing),
                    decoration: BoxDecoration(
                      color: colors.iconColor.withOpacity(0.2),
                      border: Border.all(color: colors.iconColor, width: 1),
                      borderRadius: BorderRadius.circular(MAX_CARD_RADIUS),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Radio button inside the card
                        Padding(
                          padding: const EdgeInsets.only(right: 6, top: 2),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                // Toggle completion status
                                if (widget.onStatusChanged != null) {
                                  final newStatus = isCompleted ? ActivityStatus.open : ActivityStatus.done;
                                  widget.onStatusChanged!(event, newStatus);
                                }
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 18,
                                height: 18,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted ? const Color(0xFF4CAF50) : Colors.transparent,
                                  border: Border.all(
                                    color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFFDADCE0),
                                    width: 2,
                                  ),
                                ),
                                child: isCompleted
                                    ? const Icon(
                                        Icons.check,
                                        size: 12,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        // Content
                        Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onEventTap(event),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${DateFormat('HH:mm').format(event.startTime)} - ${DateFormat('HH:mm').format(event.endTime)}',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: isCompleted
                                        ? const Color(0xFF4CAF50)
                                        : colors.iconColor,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Flexible(
                                  child: Text(
                                    event.title,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isCompleted
                                          ? const Color(0xFF616161)
                                          : const Color(0xFF212121),
                                      decoration: isCompleted
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ));
              }
            }
            
            return widgets;
          }(),
        ],
      ),
    );
  }

  // Build event card widget
  Widget _buildEventCard(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;
    final startTime = DateFormat('HH:mm').format(event.startTime);
    final endTime = DateFormat('HH:mm').format(event.endTime);
    final timeRange = '$startTime - $endTime';
    final colors = _getColorsForType(event.big4Type);

    return GestureDetector(
      onTap: () => widget.onEventTap(event),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(MAX_CARD_RADIUS),
          border: Border.all(
            color: colors.iconColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Radio button inside the card
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _buildRadioButton(event),
            ),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Time range
                  Text(
                    timeRange,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? const Color(0xFF4CAF50)
                          : colors.iconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Title
                  Text(
                    event.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? const Color(0xFF616161)
                          : const Color(0xFF212121),
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioButton(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // Toggle completion status
          if (widget.onStatusChanged != null) {
            final newStatus = isCompleted ? ActivityStatus.open : ActivityStatus.done;
            widget.onStatusChanged!(event, newStatus);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted ? const Color(0xFF4CAF50) : Colors.transparent,
            border: Border.all(
              color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFFDADCE0),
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
      ),
    );
  }

  Widget _buildActivityCardCompact(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;
    final startTime = DateFormat('HH:mm').format(event.startTime);
    final endTime = DateFormat('HH:mm').format(event.endTime);
    final timeRange = '$startTime - $endTime';
    final colors = _getColorsForType(event.big4Type);

    return GestureDetector(
      onTap: () => widget.onEventTap(event),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colors.iconColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Radio button inside the card
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _buildRadioButton(event),
            ),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Time range
                  Text(
                    timeRange,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? const Color(0xFF4CAF50)
                          : colors.iconColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Title
                  Text(
                    event.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isCompleted
                          ? const Color(0xFF616161)
                          : const Color(0xFF212121),
                      decoration: isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to identify holidays
  bool _isHoliday(ActivityEvent event) {
    final title = event.title.toLowerCase();
    
    // Only check for whole word matches or word boundaries
    final holidayKeywords = [
      'jayanti', 'festival', 'holiday', 'puja', 'diwali', 
      'dussehra', 'eid', 'christmas', 'new year', 'independence',
      'republic', 'gandhi', 'holi', 'navratri', 'raksha bandhan',
      'guru nanak', 'mahavir', 'buddha', 'ambedkar'
    ];
    
    // Check for word boundaries to avoid false matches like "day" in "friday"
    for (final keyword in holidayKeywords) {
      if (RegExp(r'\b' + keyword + r'\b').hasMatch(title)) {
        return true;
      }
    }
    
    // Special check for "day" - must be part of specific holiday phrases
    if (RegExp(r'\b(independence|republic|gandhi|childrens?|teachers?|mothers?|fathers?) day\b').hasMatch(title)) {
      return true;
    }
    
    return false;
  }

  Widget _buildAllDayTaskCard(ActivityEvent event) {
    final isCompleted = event.status == ActivityStatus.done;
    final colors = _getColorsForType(event.big4Type);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: () => _showEventDetailsDialog(event),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colors.iconColor.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Completion indicator (functional)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    // Toggle completion status
                    if (widget.onStatusChanged != null) {
                      final newStatus = isCompleted ? ActivityStatus.open : ActivityStatus.done;
                      widget.onStatusChanged!(event, newStatus);
                    }
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted ? const Color(0xFF4CAF50) : Colors.transparent,
                      border: Border.all(
                        color: isCompleted ? const Color(0xFF4CAF50) : const Color(0xFFDADCE0),
                        width: 2,
                      ),
                    ),
                    child: isCompleted
                        ? const Icon(
                            Icons.check,
                            size: 12,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title
                    Text(
                      event.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isCompleted
                            ? const Color(0xFF616161)
                            : const Color(0xFF212121),
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Client name
                    Text(
                      _extractClientName(event.notes),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: isCompleted 
                            ? Colors.grey.shade500 
                            : const Color(0xFF1A73E8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getHeaderText() {
    final now = DateTime.now();
    if (_isSameDay(widget.selectedDate, now)) {
      return '${DateFormat('MMM').format(widget.selectedDate)}, Today';
    } else {
      return '${DateFormat('MMM').format(widget.selectedDate)}, ${DateFormat('d').format(widget.selectedDate)}';
    }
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

  IconData _getIconForType(String type) {
    switch (type) {
      case 'Business Opportunities':
        return Icons.bar_chart;
      case 'NCA Entries':
      case 'Prospects/Leads Entries':
        return Icons.person_add;
      case 'Tasks':
        return Icons.check_circle;
      case 'Touchpoints':
        return Icons.handshake;
      default:
        return Icons.event;
    }
  }

  String _getEmptyMessage(String type) {
    switch (type) {
      case 'Business Opportunities':
        return 'No business opportunities scheduled for this date';
      case 'NCA Entries':
      case 'Prospects/Leads Entries':
        return 'No Prospects/Leads entries scheduled for this date';
      case 'Tasks':
        return 'No tasks scheduled for this date';
      case 'Touchpoints':
        return 'No touchpoints scheduled for this date';
      default:
        return 'No entries scheduled';
    }
  }

  _CategoryColors _getColorsForType(Big4Type type) {
    switch (type) {
      case Big4Type.ebu:
        return _ebuColors;
      case Big4Type.nca:
        return _ncaColors;
      case Big4Type.tasks:
        return _taskColors;
      case Big4Type.touchpoints:
        return _touchpointColors;
    }
  }

  /// Extract client name from notes field
  /// Format: AMOUNT:₹{amount}|CLIENT:{clientName}
  String _extractClientName(String? notes) {
    if (notes == null || notes.isEmpty) return 'N/A';
    
    final parts = notes.split('|');
    for (final part in parts) {
      if (part.startsWith('CLIENT:')) {
        return part.substring('CLIENT:'.length).trim();
      }
    }
    
    // Fallback: if notes don't follow the format, show the notes as-is
    return notes;
  }

  void _showEventDetailsDialog(ActivityEvent event) {
    final colors = _getColorsForType(event.big4Type);
    final isCompleted = event.status == ActivityStatus.done;
    
    // Parse notes to extract amount and client name
    // Format: AMOUNT:₹{amount}|CLIENT:{clientName}
    String? amountText;
    String? clientName;
    
    if (event.notes != null && event.notes!.isNotEmpty) {
      final parts = event.notes!.split('|');
      for (final part in parts) {
        if (part.startsWith('AMOUNT:')) {
          amountText = part.substring('AMOUNT:'.length).trim();
        } else if (part.startsWith('CLIENT:')) {
          clientName = part.substring('CLIENT:'.length).trim();
        }
      }
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.iconColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForType(event.big4Type.name),
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                event.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Type', _getTypeName(event.big4Type)),
              _buildDetailRow('Description', event.title),
              if (event.big4Type == Big4Type.ebu || event.big4Type == Big4Type.nca)
                _buildDetailRow('Amount', amountText ?? 'Available in original record'),
              _buildDetailRow('Client Name', clientName ?? 'N/A'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.yellow.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.orange.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap the circle on the timeline to mark as ${isCompleted ? "pending" : "completed"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (widget.onStatusChanged != null)
            ElevatedButton(
              onPressed: () {
                final newStatus = isCompleted ? ActivityStatus.open : ActivityStatus.done;
                widget.onStatusChanged!(event, newStatus);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isCompleted ? Colors.orange : Colors.green,
              ),
              child: Text(isCompleted ? 'Mark Pending' : 'Mark Completed'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF5F6368),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF212121),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeName(Big4Type type) {
    switch (type) {
      case Big4Type.ebu:
        return 'Business Opportunity';
      case Big4Type.nca:
        return 'Prospect/Lead';
      case Big4Type.tasks:
        return 'Task';
      case Big4Type.touchpoints:
        return 'Touchpoint';
    }
  }
}

// Color definitions matching the image exactly
class _CategoryColors {
  final Color background;
  final Color iconColor;
  final Color badgeBackground;

  const _CategoryColors({
    required this.background,
    required this.iconColor,
    required this.badgeBackground,
  });
}

const _ebuColors = _CategoryColors(
  background: Color(0xFFFFFBE6), // Light yellow/cream
  iconColor: Color(0xFFFBC02D), // Gold/amber
  badgeBackground: Color(0xFFFFECB3), // Lighter gold/yellow
);

const _ncaColors = _CategoryColors(
  background: Color(0xFFE0F2F1), // Light teal/mint
  iconColor: Color(0xFF00897B), // Dark teal/green
  badgeBackground: Color(0xFFB2DFDB), // Lighter teal
);

const _taskColors = _CategoryColors(
  background: Color(0xFFEDE7F6), // Light lavender/pale purple
  iconColor: Color(0xFF673AB7), // Deep purple
  badgeBackground: Color(0xFFD1C4E9), // Lighter purple
);

const _touchpointColors = _CategoryColors(
  background: Color(0xFFE8F5E9), // Very light green
  iconColor: Color(0xFF4CAF50), // Green
  badgeBackground: Color(0xFFC8E6C9), // Lighter green
);

// Custom painter for time grid with major and minor lines
class TimeGridPainter extends CustomPainter {
  final List<int> hours;
  final double pxPerMinute;
  final double gridTopOffset;
  final int rowMinorStep;
  final int rowMajorStep;
  final int minHour;
  final int maxHour;

  TimeGridPainter({
    required this.hours,
    required this.pxPerMinute,
    required this.gridTopOffset,
    required this.rowMinorStep,
    required this.rowMajorStep,
    this.minHour = 0,
    this.maxHour = 24,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintMinor = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final paintMajor = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw vertical timeline line - BLUE COLORED
    final lineX = 55.0;
    final paintTimeline = Paint()
      ..color = const Color(0xFF1A73E8) // Blue color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(
      Offset(lineX, 0),
      Offset(lineX, size.height),
      paintTimeline,
    );

    // Draw horizontal lines only for the range of hours with activity
    final startMinutes = minHour * 60;
    final endMinutes = maxHour * 60;
    
    for (int minutes = startMinutes; minutes <= endMinutes; minutes += rowMinorStep) {
      final y = gridTopOffset + (minutes - startMinutes) * pxPerMinute;
      if (y > size.height) break;
      
      final isMajor = minutes % rowMajorStep == 0;
      final paint = isMajor ? paintMajor : paintMinor;
      
      // Draw horizontal line connecting to the blue timeline
      canvas.drawLine(
        Offset(lineX, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(TimeGridPainter oldDelegate) {
    return oldDelegate.hours.length != hours.length ||
        oldDelegate.pxPerMinute != pxPerMinute ||
        oldDelegate.gridTopOffset != gridTopOffset ||
        oldDelegate.minHour != minHour ||
        oldDelegate.maxHour != maxHour;
  }
}

