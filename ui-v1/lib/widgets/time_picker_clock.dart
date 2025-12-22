import 'package:flutter/material.dart';

class TimePickerClock extends StatefulWidget {
  const TimePickerClock({
    super.key,
    this.initialTime,
    this.label,
    required this.isAllDay,
    required this.onTimeChanged,
    required this.onAllDayChanged,
  });

  final TimeOfDay? initialTime;
  final String? label;
  final bool isAllDay;
  final ValueChanged<TimeOfDay?> onTimeChanged;
  final ValueChanged<bool> onAllDayChanged;

  @override
  State<TimePickerClock> createState() => _TimePickerClockState();
}

class _TimePickerClockState extends State<TimePickerClock> {
  late TimeOfDay? _selectedTime;
  late bool _isAllDay;

  @override
  void initState() {
    super.initState();
    _selectedTime = widget.initialTime;
    _isAllDay = widget.isAllDay;
  }

  @override
  void didUpdateWidget(covariant TimePickerClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTime != widget.initialTime) {
      _selectedTime = widget.initialTime;
    }
    if (oldWidget.isAllDay != widget.isAllDay) {
      _isAllDay = widget.isAllDay;
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      initialEntryMode: TimePickerEntryMode.dial, // Dial mode: select hour, then minutes
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );

    if (!mounted || picked == null) return;

    setState(() => _selectedTime = picked);
    widget.onTimeChanged(picked);
  }

  void _toggleAllDay(bool? value) {
    final bool newValue = value ?? false;
    setState(() {
      _isAllDay = newValue;
      if (newValue) {
        _selectedTime = null;
        widget.onTimeChanged(null);
      }
    });
    widget.onAllDayChanged(newValue);
  }

  String _formattedTime(BuildContext context) {
    if (_isAllDay) {
      return 'All day';
    }

    if (_selectedTime == null) {
      return 'Please set time';
    }
    final hour = _selectedTime!.hour.toString().padLeft(2, '0');
    final minute = _selectedTime!.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelText = widget.label ?? 'Time';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CheckboxListTile(
          value: _isAllDay,
          onChanged: _toggleAllDay,
          contentPadding: EdgeInsets.zero,
          dense: true,
          title: const Text(
            'All Day',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text('Blocks the entire day and disables time selection'),
        ),
        const SizedBox(height: 12),
        Opacity(
          opacity: _isAllDay ? 0.5 : 1,
          child: IgnorePointer(
            ignoring: _isAllDay,
            child: OutlinedButton.icon(
              onPressed: _pickTime,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.access_time),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    labelText,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formattedTime(context),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

