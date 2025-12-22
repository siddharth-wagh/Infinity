import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/providers.dart';

class SevenDayDatePicker extends ConsumerStatefulWidget {
  final Function(DateTime)? onDateSelected;
  
  const SevenDayDatePicker({
    Key? key,
    this.onDateSelected,
  }) : super(key: key);

  @override
  ConsumerState<SevenDayDatePicker> createState() => _SevenDayDatePickerState();
}

class _SevenDayDatePickerState extends ConsumerState<SevenDayDatePicker> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Scroll listener - no longer updates month/year since it's derived from selectedDate
    // This is kept for potential future scroll-based features
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Always derive month/year directly from selectedDate - no state variable needed
    final currentMonthYear = DateFormat('MMMM yyyy').format(selectedDate);
    
    // Generate dates: 30 days before today and 90 days after today (total 121 days)
    // Index 30 will be today
    final dates = List.generate(121, (index) => today.subtract(Duration(days: 30 - index)));
    
    return Container(
      height: 170, // Increased to accommodate Today label
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Month/Year Header with Navigation Arrows
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Left Arrow - Previous Month
                IconButton(
                  onPressed: () {
                    // Navigate to previous month
                    final currentSelectedDate = ref.read(selectedDateProvider);
                    final previousMonth = DateTime(
                      currentSelectedDate.year,
                      currentSelectedDate.month - 1,
                      1,
                    );
                    // Set to first day of previous month, or keep same day if possible
                    final targetDay = currentSelectedDate.day;
                    final lastDayOfPrevMonth = DateTime(
                      previousMonth.year,
                      previousMonth.month + 1,
                      0,
                    ).day;
                    final newDate = DateTime(
                      previousMonth.year,
                      previousMonth.month,
                      targetDay > lastDayOfPrevMonth ? lastDayOfPrevMonth : targetDay,
                    );
                    
                    // Update selectedDateProvider immediately so header updates instantly
                    ref.read(selectedDateProvider.notifier).state = newDate;
                    
                    // Scroll immediately for instant visual feedback
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final daysDifference = newDate.difference(today).inDays;
                    final itemWidth = 82.0;
                    final targetIndex = 30 + daysDifference; // 30 is today's index
                    final targetOffset = targetIndex * itemWidth;
                    
                    if (_scrollController.hasClients) {
                      // Use jumpTo for instant positioning
                      _scrollController.jumpTo(
                        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
                      );
                    }
                    
                    // Load schedule asynchronously (non-blocking)
                    Future.microtask(() {
                      ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(newDate);
                    });
                    
                    widget.onDateSelected?.call(newDate);
                  },
                  icon: Icon(
                    Icons.chevron_left,
                    color: Color(0xFF1E3A8A),
                    size: 24,
                  ),
                  tooltip: 'Previous Month',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                // Month/Year Display
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_month, 
                      color: Color(0xFF1E3A8A), 
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      currentMonthYear,
                      style: TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                // Right Arrow - Next Month
                IconButton(
                  onPressed: () {
                    // Navigate to next month
                    final currentSelectedDate = ref.read(selectedDateProvider);
                    final nextMonth = DateTime(
                      currentSelectedDate.year,
                      currentSelectedDate.month + 1,
                      1,
                    );
                    // Set to same day of next month, or last day if not possible
                    final targetDay = currentSelectedDate.day;
                    final lastDayOfNextMonth = DateTime(
                      nextMonth.year,
                      nextMonth.month + 1,
                      0,
                    ).day;
                    final newDate = DateTime(
                      nextMonth.year,
                      nextMonth.month,
                      targetDay > lastDayOfNextMonth ? lastDayOfNextMonth : targetDay,
                    );
                    
                    // Update selectedDateProvider immediately so header updates instantly
                    ref.read(selectedDateProvider.notifier).state = newDate;
                    
                    // Scroll immediately for instant visual feedback
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final daysDifference = newDate.difference(today).inDays;
                    final itemWidth = 82.0;
                    final targetIndex = 30 + daysDifference; // 30 is today's index
                    final targetOffset = targetIndex * itemWidth;
                    
                    if (_scrollController.hasClients) {
                      // Use jumpTo for instant positioning
                      _scrollController.jumpTo(
                        targetOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
                      );
                    }
                    
                    // Load schedule asynchronously (non-blocking)
                    Future.microtask(() {
                      ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(newDate);
                    });
                    
                    widget.onDateSelected?.call(newDate);
                  },
                  icon: Icon(
                    Icons.chevron_right,
                    color: Color(0xFF1E3A8A),
                    size: 24,
                  ),
                  tooltip: 'Next Month',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          
          // Horizontal Date Scroller - Enhanced with better spacing
          Expanded(
            child: Builder(
              builder: (context) {
                // Ensure we scroll to today on first build
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients && _scrollController.offset == 0) {
                    final itemWidth = 82.0;
                    final todayIndex = 30; // Today is at index 30
                    _scrollController.jumpTo(todayIndex * itemWidth);
                  }
                });
                return ListView.builder(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  itemCount: dates.length,
                  itemBuilder: (context, index) {
                final date = dates[index];
                final isSelected = _isSameDay(date, selectedDate);
                final isToday = _isSameDay(date, today);
                
                return GestureDetector(
                  onTap: () {
                    // Update the selected date provider immediately
                    ref.read(selectedDateProvider.notifier).state = date;
                    
                    // Load schedule asynchronously to avoid blocking UI
                    Future.microtask(() {
                      ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(date);
                    });
                    
                    // Call the callback if provided
                    widget.onDateSelected?.call(date);
                  },
                  child: Container(
                    width: 70, // Fixed width for consistency
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    decoration: BoxDecoration(
                      gradient: isToday
                          ? LinearGradient(
                              colors: [
                                Color(0xFFFF6B35),
                                Color(0xFFFF8C42),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : isSelected
                              ? LinearGradient(
                                  colors: [
                                    Color(0xFF1E3A8A),
                                    Color(0xFF2563EB),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                      color: isToday || isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isToday || isSelected
                            ? Colors.transparent
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                      boxShadow: isToday || isSelected
                          ? [
                              BoxShadow(
                                color: (isToday ? Color(0xFFFF6B35) : Color(0xFF1E3A8A))
                                    .withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Day name (Mon, Tue, etc.) - Fixed size
                        Text(
                          DateFormat('EEE').format(date),
                          style: TextStyle(
                            color: isToday || isSelected
                                ? Colors.white
                                : Color(0xFF64748B),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            height: 1.2,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 6),
                        // Day number - Fixed size
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: isToday || isSelected
                                ? Colors.white
                                : Color(0xFF1E3A8A),
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            height: 1.0,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ),
                        const SizedBox(height: 4),
                        // Month abbreviation - Fixed size
                        Text(
                          DateFormat('MMM').format(date),
                          style: TextStyle(
                            color: isToday || isSelected
                                ? Colors.white.withOpacity(0.9)
                                : Color(0xFF64748B),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            height: 1.0,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                        ),
                        if (isToday) ...[
                          const SizedBox(height: 3),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Today',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.visible,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

