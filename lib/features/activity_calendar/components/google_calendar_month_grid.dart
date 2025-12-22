import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/activity_event.dart';
import '../../../data/providers.dart';
import '../../../data/models.dart';

class GoogleCalendarMonthGrid extends ConsumerStatefulWidget {
  final DateTime selectedDate;
  final List<ActivityEvent> events;
  final Function(ActivityEvent) onEventTap;
  final Function(DateTime) onDateSelected;
  final Function(DateTime)? onCreateEvent;
  final Function(DateTime)? onDayTap; // New callback for day tap

  const GoogleCalendarMonthGrid({
    super.key,
    required this.selectedDate,
    required this.events,
    required this.onEventTap,
    required this.onDateSelected,
    this.onCreateEvent,
    this.onDayTap, // New optional callback
  });

  @override
  ConsumerState<GoogleCalendarMonthGrid> createState() => _GoogleCalendarMonthGridState();
}

class _GoogleCalendarMonthGridState extends ConsumerState<GoogleCalendarMonthGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Auto-scroll to today's row after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToToday();
    });
  }

  void _scrollToToday() {
    if (!_scrollController.hasClients) return;
    
    final today = DateTime.now();
    // Only scroll if today is in the current month
    if (today.month != widget.selectedDate.month || today.year != widget.selectedDate.year) {
      return;
    }
    
    // Calculate which row today falls in (0-based)
    final monthStart = DateTime(widget.selectedDate.year, widget.selectedDate.month, 1);
    final firstDayOfWeek = monthStart.weekday % 7;
    final daysSinceStart = today.day - 1 + firstDayOfWeek;
    final todayRow = daysSinceStart ~/ 7;
    
    // Calculate scroll position (each row is 1/6 of the grid height)
    // We want to center today's row, so scroll to position where today's row is in the middle
    if (todayRow > 0 && _scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final targetPosition = (todayRow / 6) * maxScroll;
      
      _scrollController.animateTo(
        targetPosition.clamp(0.0, maxScroll),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate month start and end
    final monthStart = DateTime(widget.selectedDate.year, widget.selectedDate.month, 1);
    final monthEnd = DateTime(widget.selectedDate.year, widget.selectedDate.month + 1, 0);
    
    // Calculate first day of week for the month (Sunday = 0)
    final firstDayOfWeek = monthStart.weekday % 7;
    
    // Generate all days to display (including days from previous/next month)
    final days = <DateTime>[];
    
    // Add days from previous month to fill the first week
    for (int i = firstDayOfWeek - 1; i >= 0; i--) {
      days.add(monthStart.subtract(Duration(days: i + 1)));
    }
    
    // Add all days of current month
    for (int i = 1; i <= monthEnd.day; i++) {
      days.add(DateTime(widget.selectedDate.year, widget.selectedDate.month, i));
    }
    
    // Add days from next month to fill the last week (total 42 days = 6 weeks)
    final remainingDays = 42 - days.length;
    for (int i = 1; i <= remainingDays; i++) {
      days.add(DateTime(widget.selectedDate.year, widget.selectedDate.month + 1, i));
    }

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Day labels (S, M, T, W, T, F, S)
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
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Center(
                      child: Text(
                        DateFormat('EEE').format(DateTime(2024, 1, 7 + i)).substring(0, 1),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5F6368),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Month grid
          Expanded(
            child: GridView.builder(
              controller: _scrollController,
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
                crossAxisSpacing: 0,
                mainAxisSpacing: 0,
              ),
              itemCount: days.length,
              itemBuilder: (context, index) {
                final day = days[index];
                return _buildDayCell(context, day, widget.selectedDate);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime day, DateTime selectedDate) {
    final isCurrentMonth = day.month == selectedDate.month;
    final isToday = _isToday(day);
    final isSelected = _isSameDay(day, selectedDate);
    
    // Get events for this day
    final dayEvents = widget.events.where((e) {
      final eventDate = e.startTime;
      return eventDate.year == day.year &&
          eventDate.month == day.month &&
          eventDate.day == day.day;
    }).toList();
    
    // Debug logging for holidays
    if (dayEvents.any((e) => e.id.startsWith('holiday_'))) {
      print('DEBUG MonthGrid: Day ${day.day}/${day.month}/${day.year} has ${dayEvents.where((e) => e.id.startsWith('holiday_')).length} holidays');
    }
    
    final allDayEvents = dayEvents.where((e) => e.allDay).toList();
    final timedEvents = dayEvents.where((e) => !e.allDay).toList();

    return GestureDetector(
      onTap: () {
        print('DEBUG: Date tapped: ${day.day}/${day.month}/${day.year}');
        print('DEBUG: Day events count: ${dayEvents.length}');
        // If onDayTap callback is provided, use it to switch to day view
        if (widget.onDayTap != null) {
          widget.onDayTap!(day);
        } else {
          // Fallback to showing summary dialog
          if (context.mounted) {
            print('DEBUG: Showing summary dialog for ${day.day}/${day.month}/${day.year}');
            _showDateSummaryDialog(context, day, dayEvents);
          } else {
            print('DEBUG: Context not mounted, cannot show dialog');
          }
        }
      },
      onLongPress: widget.onCreateEvent != null
          ? () => widget.onCreateEvent!(day)
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: const Color(0xFFDADCE0),
            width: 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date number
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: Container(
                width: 28,
                height: 28,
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
                      fontSize: 13,
                      fontWeight: isToday || isSelected ? FontWeight.w500 : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (isToday
                              ? const Color(0xFF1A73E8)
                              : (isCurrentMonth
                                  ? const Color(0xFF202124)
                                  : const Color(0xFF9AA0A6))),
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
              ),
            ),
            
            // Events
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Color-coded Big 4 indicators (dots)
                    if (dayEvents.isNotEmpty)
                      Row(
                        children: [
                          // Tasks indicator
                          if (dayEvents.any((e) => e.big4Type == Big4Type.tasks && !e.id.startsWith('holiday_')))
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF5A4FF3),
                                shape: BoxShape.circle,
                              ),
                            ),
                          // NCA indicator
                          if (dayEvents.any((e) => e.big4Type == Big4Type.nca))
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4285F4),
                                shape: BoxShape.circle,
                              ),
                            ),
                          // EBU indicator
                          if (dayEvents.any((e) => e.big4Type == Big4Type.ebu))
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF34A853),
                                shape: BoxShape.circle,
                              ),
                            ),
                          // Touchpoints indicator
                          if (dayEvents.any((e) => e.big4Type == Big4Type.touchpoints))
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6584),
                                shape: BoxShape.circle,
                              ),
                            ),
                          // Holiday indicator
                          if (dayEvents.any((e) => e.id.startsWith('holiday_')))
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEA4335),
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                    
                    // All-day events (show first 2)
                    ...allDayEvents.take(2).map((e) => _buildMonthEventChip(e, true)),
                    if (allDayEvents.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(left: 2, top: 1),
                        child: Text(
                          '+${allDayEvents.length - 2} more',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF5F6368),
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ),
                    
                    // Timed events (show first 2)
                    ...timedEvents.take(2).map((e) => _buildMonthEventChip(e, false)),
                    if (timedEvents.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(left: 2, top: 1),
                        child: Text(
                          '+${timedEvents.length - 2} more',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF5F6368),
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ),
                    
                    // Show total count if there are more events
                    if (dayEvents.length > 4)
                      Padding(
                        padding: const EdgeInsets.only(left: 2, top: 1),
                        child: Text(
                          '${dayEvents.length} events',
                          style: const TextStyle(
                            fontSize: 9,
                            color: Color(0xFF9AA0A6),
                            fontFamily: 'Roboto',
                          ),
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

  Widget _buildMonthEventChip(ActivityEvent event, bool isAllDay) {
    final isHoliday = event.id.startsWith('holiday_');
    
    return GestureDetector(
      onTap: () => widget.onEventTap(event),
      child: Container(
        margin: const EdgeInsets.only(bottom: 1),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: isHoliday
              ? const Color(0xFFEA4335).withValues(alpha: 0.15)
              : _getColorForType(event.big4Type).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 3,
              height: 10,
              decoration: BoxDecoration(
                color: isHoliday
                    ? const Color(0xFFEA4335)
                    : _getColorForType(event.big4Type),
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                event.title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: isHoliday
                      ? const Color(0xFFEA4335)
                      : _getColorForType(event.big4Type),
                  fontFamily: 'Roboto',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isToday(DateTime day) {
    final now = DateTime.now();
    return day.year == now.year &&
        day.month == now.month &&
        day.day == now.day;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Color _getColorForType(Big4Type type) {
    switch (type) {
      case Big4Type.tasks:
        return const Color(0xFF5A4FF3); // Purple
      case Big4Type.nca:
        return const Color(0xFF4285F4); // Blue
      case Big4Type.ebu:
        return const Color(0xFF34A853); // Green
      case Big4Type.touchpoints:
        return const Color(0xFFFF6584); // Pink
    }
  }

  String _getBig4TypeLabel(Big4Type type) {
    switch (type) {
      case Big4Type.tasks:
        return 'Tasks';
      case Big4Type.nca:
        return 'NCA';
      case Big4Type.ebu:
        return 'EBU';
      case Big4Type.touchpoints:
        return 'Touchpoints';
    }
  }

  void _showDateSummaryDialog(
    BuildContext context,
    DateTime date,
    List<ActivityEvent> dayEvents,
  ) async {
    // Save original selected date to restore later
    final originalSelectedDate = ref.read(selectedDateProvider);
    
    // Load actual Big 4 data for this date
    final normalizedDate = DateTime(date.year, date.month, date.day);
    
    // Temporarily set selected date to get providers for this date
    ref.read(selectedDateProvider.notifier).state = normalizedDate;
    
    // Wait a bit for providers to update
    await Future.delayed(const Duration(milliseconds: 200));
    
    // Get all Big 4 items for this date - properly await AsyncValue
    final tasksAsync = ref.read(tasksBySelectedDateProvider);
    final touchpointsAsync = ref.read(touchpointsBySelectedDateProvider);
    final ebuAsync = ref.read(ebuBySelectedDateProvider);
    final ncaAsync = ref.read(ncaBySelectedDateProvider);
    
    // Wait for all providers and extract data
    final tasks = await tasksAsync.when(
      data: (data) => Future.value(data),
      loading: () => Future.value(<Task>[]),
      error: (_, __) => Future.value(<Task>[]),
    );
    
    final touchpoints = await touchpointsAsync.when(
      data: (data) => Future.value(data),
      loading: () => Future.value(<Touchpoint>[]),
      error: (_, __) => Future.value(<Touchpoint>[]),
    );
    
    final ebus = await ebuAsync.when(
      data: (data) => Future.value(data),
      loading: () => Future.value(<EBU>[]),
      error: (_, __) => Future.value(<EBU>[]),
    );
    
    final ncas = await ncaAsync.when(
      data: (data) => Future.value(data),
      loading: () => Future.value(<NCA>[]),
      error: (_, __) => Future.value(<NCA>[]),
    );
    
    // Restore original selected date
    if (originalSelectedDate != null) {
      ref.read(selectedDateProvider.notifier).state = originalSelectedDate;
    }
    
    // Group events by Big 4 type
    final tasksEvents = dayEvents.where((e) => e.big4Type == Big4Type.tasks && !e.id.startsWith('holiday_')).toList();
    final ncaEvents = dayEvents.where((e) => e.big4Type == Big4Type.nca).toList();
    final ebuEvents = dayEvents.where((e) => e.big4Type == Big4Type.ebu).toList();
    final touchpointEvents = dayEvents.where((e) => e.big4Type == Big4Type.touchpoints).toList();
    final holidays = dayEvents.where((e) => e.id.startsWith('holiday_')).toList();
    
    if (!context.mounted) {
      print('DEBUG: Context not mounted, returning');
      return;
    }
    
    print('DEBUG: Showing date summary dialog for ${date.day}/${date.month}/${date.year}');
    print('DEBUG: Tasks: ${tasks.length}, NCA: ${ncas.length}, EBU: ${ebus.length}, Touchpoints: ${touchpoints.length}');
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A73E8),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, MMMM dd, yyyy').format(date),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${tasks.length + tasksEvents.length + ncas.length + ncaEvents.length + ebus.length + ebuEvents.length + touchpoints.length + touchpointEvents.length + holidays.length} total activities',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(dialogContext),
                    ),
                  ],
                ),
              ),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary counts
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildSummaryChip('Tasks', tasks.length + tasksEvents.length, const Color(0xFF5A4FF3)),
                            _buildSummaryChip('NCA', ncas.length + ncaEvents.length, const Color(0xFF4285F4)),
                            _buildSummaryChip('EBU', ebus.length + ebuEvents.length, const Color(0xFF34A853)),
                            _buildSummaryChip('Touchpoints', touchpoints.length + touchpointEvents.length, const Color(0xFFFF6584)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // Holidays
                      if (holidays.isNotEmpty) ...[
                        _buildBig4Section(
                          'Holidays',
                          Icons.celebration,
                          const Color(0xFFEA4335),
                          holidays.map((e) => e.title).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Tasks
                      if (tasks.isNotEmpty || tasksEvents.isNotEmpty) ...[
                        _buildBig4Section(
                          'Tasks',
                          Icons.task_alt,
                          const Color(0xFF5A4FF3),
                          [
                            ...tasks.map((t) => t.title),
                            ...tasksEvents.map((e) => e.title),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // NCA
                      if (ncas.isNotEmpty || ncaEvents.isNotEmpty) ...[
                        _buildBig4Section(
                          'Prospects/Leads',
                          Icons.person_add,
                          const Color(0xFF4285F4),
                          [
                            ...ncas.map((n) => n.prospectName ?? 'Prospects/Leads Entry'),
                            ...ncaEvents.map((e) => e.title),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // EBU
                      if (ebus.isNotEmpty || ebuEvents.isNotEmpty) ...[
                        _buildBig4Section(
                          'EBU',
                          Icons.analytics,
                          const Color(0xFF34A853),
                          [
                            ...ebus.map((e) => e.taskDescription ?? 'EBU Entry'),
                            ...ebuEvents.map((e) => e.title),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Touchpoints
                      if (touchpoints.isNotEmpty || touchpointEvents.isNotEmpty) ...[
                        _buildBig4Section(
                          'Touchpoints',
                          Icons.handshake,
                          const Color(0xFFFF6584),
                          [
                            ...touchpoints.map((t) => t.title),
                            ...touchpointEvents.map((e) => e.title),
                          ],
                        ),
                      ],
                      
                      // Empty state
                      if (tasks.isEmpty && ncas.isEmpty && ebus.isEmpty && touchpoints.isEmpty && 
                          tasksEvents.isEmpty && ncaEvents.isEmpty && ebuEvents.isEmpty && 
                          touchpointEvents.isEmpty && holidays.isEmpty) ...[
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(40.0),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.event_busy,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No activities scheduled',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'This day is free',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              
              // Footer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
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

  Widget _buildSummaryChip(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildBig4Section(String title, IconData icon, Color color, List<String> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '$title (${items.length})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Items
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6, right: 12),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        item,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

