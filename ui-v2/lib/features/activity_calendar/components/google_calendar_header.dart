import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../state/calendar_controller.dart';

class GoogleCalendarHeader extends StatelessWidget {
  final DateTime selectedDate;
  final CalendarView currentView;
  final Function(DateTime) onDateChanged;
  final Function(CalendarView) onViewChanged;

  const GoogleCalendarHeader({
    super.key,
    required this.selectedDate,
    required this.currentView,
    required this.onDateChanged,
    required this.onViewChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFDADCE0), width: 1),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          
          // Today button
          TextButton(
            onPressed: () => onDateChanged(DateTime.now()),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            child: const Text(
              'Today',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A73E8),
                fontFamily: 'Google Sans',
              ),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Navigation arrows
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 20, color: Color(0xFF5F6368)),
            onPressed: () => _navigateDate(-1),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 20, color: Color(0xFF5F6368)),
            onPressed: () => _navigateDate(1),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          
          const SizedBox(width: 16),
          
          // Date display
          Text(
            _getDateLabel(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              color: Color(0xFF202124),
              fontFamily: 'Google Sans',
              letterSpacing: 0,
            ),
          ),
          
          const Spacer(),
          
          // View selector
          _buildViewSelector(),
          
          const SizedBox(width: 16),
          
          // Right side icons
          IconButton(
            icon: const Icon(Icons.search, size: 20, color: Color(0xFF5F6368)),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 20, color: Color(0xFF5F6368)),
            onPressed: () {},
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildViewSelector() {
    return PopupMenuButton<CalendarView>(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDADCE0)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _getViewLabel(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF202124),
                fontFamily: 'Google Sans',
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 20, color: Color(0xFF5F6368)),
          ],
        ),
      ),
      onSelected: onViewChanged,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: CalendarView.day,
          child: Text('Day', style: TextStyle(fontSize: 14, fontFamily: 'Google Sans')),
        ),
        const PopupMenuItem(
          value: CalendarView.week,
          child: Text('Week', style: TextStyle(fontSize: 14, fontFamily: 'Google Sans')),
        ),
        const PopupMenuItem(
          value: CalendarView.month,
          child: Text('Month', style: TextStyle(fontSize: 14, fontFamily: 'Google Sans')),
        ),
      ],
    );
  }

  String _getDateLabel() {
    switch (currentView) {
      case CalendarView.day:
        return DateFormat('EEEE, MMMM d').format(selectedDate);
      case CalendarView.week:
        final weekStart = selectedDate.subtract(
          Duration(days: selectedDate.weekday % 7),
        );
        final weekEnd = weekStart.add(const Duration(days: 6));
        return '${DateFormat('MMM d').format(weekStart)} - ${DateFormat('MMM d, y').format(weekEnd)}';
      case CalendarView.month:
        return DateFormat('MMMM y').format(selectedDate);
    }
  }

  String _getViewLabel() {
    switch (currentView) {
      case CalendarView.day:
        return 'Day';
      case CalendarView.week:
        return 'Week';
      case CalendarView.month:
        return 'Month';
    }
  }

  void _navigateDate(int direction) {
    DateTime newDate;
    switch (currentView) {
      case CalendarView.day:
        newDate = selectedDate.add(Duration(days: direction));
        break;
      case CalendarView.week:
        newDate = selectedDate.add(Duration(days: direction * 7));
        break;
      case CalendarView.month:
        newDate = DateTime(selectedDate.year, selectedDate.month + direction, 1);
        break;
    }
    onDateChanged(newDate);
  }
}
