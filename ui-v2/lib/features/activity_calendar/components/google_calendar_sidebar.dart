import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../state/calendar_controller.dart';
import '../models/activity_event.dart';
import 'event_creation_modal.dart';

class GoogleCalendarSidebar extends ConsumerWidget {
  final DateTime selectedDate;
  final Function(DateTime) onDateSelected;

  const GoogleCalendarSidebar({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarControllerProvider);

    return Container(
      width: 256,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFDADCE0), width: 1),
        ),
      ),
      child: Column(
        children: [
          // Create button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const EventCreationModal(),
                  );
                },
                icon: const Icon(Icons.add, size: 20, color: Colors.white),
                label: const Text(
                  'Create',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    fontFamily: 'Google Sans',
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A73E8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
          ),

          // Mini calendar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildMiniCalendar(context),
          ),

          const Divider(height: 32, thickness: 1, color: Color(0xFFDADCE0)),

          // My calendars section
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSectionHeader('My calendars'),
                const SizedBox(height: 8),
                _buildCalendarCheckbox('Tasks', Big4Type.tasks, state, ref),
                _buildCalendarCheckbox('Prospects/Leads', Big4Type.nca, state, ref),
                _buildCalendarCheckbox('Business Opportunities', Big4Type.ebu, state, ref),
                _buildCalendarCheckbox('Touchpoints', Big4Type.touchpoints, state, ref),
                
                const SizedBox(height: 24),
                
                _buildSectionHeader('Other calendars'),
                const SizedBox(height: 8),
                _buildCalendarCheckbox('Birthdays', null, state, ref, isOther: true),
                _buildCalendarCheckbox('Holidays in India', null, state, ref, isOther: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniCalendar(BuildContext context) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final lastDayOfMonth = DateTime(selectedDate.year, selectedDate.month + 1, 0);
    final firstDayOfWeek = firstDayOfMonth.weekday % 7;

    // Generate calendar days
    final days = <DateTime>[];
    for (int i = firstDayOfWeek - 1; i >= 0; i--) {
      days.add(firstDayOfMonth.subtract(Duration(days: i + 1)));
    }
    for (int i = 1; i <= lastDayOfMonth.day; i++) {
      days.add(DateTime(selectedDate.year, selectedDate.month, i));
    }
    final remainingDays = 42 - days.length;
    for (int i = 1; i <= remainingDays; i++) {
      days.add(DateTime(selectedDate.year, selectedDate.month + 1, i));
    }

    return Column(
      children: [
        // Month header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM y').format(selectedDate),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF202124),
                  fontFamily: 'Google Sans',
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, size: 18, color: Color(0xFF5F6368)),
                    onPressed: () {
                      final prevMonth = DateTime(selectedDate.year, selectedDate.month - 1, 1);
                      onDateSelected(prevMonth);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, size: 18, color: Color(0xFF5F6368)),
                    onPressed: () {
                      final nextMonth = DateTime(selectedDate.year, selectedDate.month + 1, 1);
                      onDateSelected(nextMonth);
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Day labels
        const Row(
          children: [
            Expanded(child: Center(child: Text('S', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('M', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('T', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('W', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('T', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('F', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
            Expanded(child: Center(child: Text('S', style: TextStyle(fontSize: 11, color: Color(0xFF5F6368), fontFamily: 'Roboto')))),
          ],
        ),

        const SizedBox(height: 4),

        // Calendar grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1,
            crossAxisSpacing: 0,
            mainAxisSpacing: 0,
          ),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            final isCurrentMonth = day.month == selectedDate.month;
            final isToday = day.year == now.year &&
                day.month == now.month &&
                day.day == now.day;
            final isSelected = day.year == selectedDate.year &&
                day.month == selectedDate.month &&
                day.day == selectedDate.day;

            return GestureDetector(
              onTap: () => onDateSelected(day),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF1A73E8)
                      : (isToday
                          ? const Color(0xFFE8F0FE)
                          : Colors.transparent),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday || isSelected
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (isCurrentMonth
                              ? const Color(0xFF202124)
                              : const Color(0xFF9AA0A6)),
                      fontFamily: 'Roboto',
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF5F6368),
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }

  Widget _buildCalendarCheckbox(
    String label,
    Big4Type? type,
    CalendarState state,
    WidgetRef ref, {
    bool isOther = false,
  }) {
    final isChecked = true; // TODO: Implement visibility toggle

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: Checkbox(
              value: isChecked,
              onChanged: (value) {
                // Toggle calendar visibility
              },
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              side: BorderSide(
                color: _getColorForType(type) ?? const Color(0xFF9AA0A6),
                width: 2,
              ),
              activeColor: _getColorForType(type) ?? const Color(0xFF9AA0A6),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _getColorForType(type) ?? const Color(0xFF9AA0A6),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: Color(0xFF202124),
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color? _getColorForType(Big4Type? type) {
    if (type == null) return const Color(0xFF9AA0A6);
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
