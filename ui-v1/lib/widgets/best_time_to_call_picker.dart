import 'package:flutter/material.dart';

/// Widget for selecting best time to call
/// Options: Morning, Afternoon, Evening, or Custom time
class BestTimeToCallPicker extends StatefulWidget {
  const BestTimeToCallPicker({
    super.key,
    this.initialValue,
    this.onChanged,
  });

  /// Initial value: "morning", "afternoon", "evening", or "HH:mm" for custom time
  final String? initialValue;
  final ValueChanged<String?>? onChanged;

  @override
  State<BestTimeToCallPicker> createState() => _BestTimeToCallPickerState();
}

class _BestTimeToCallPickerState extends State<BestTimeToCallPicker> {
  String? _selectedOption;
  TimeOfDay? _customTime;

  @override
  void initState() {
    super.initState();
    _loadInitialValue();
  }

  void _loadInitialValue() {
    if (widget.initialValue == null) {
      _selectedOption = null;
      return;
    }

    final value = widget.initialValue!.toLowerCase();
    if (value == 'morning' || value == 'afternoon' || value == 'evening') {
      _selectedOption = value;
    } else {
      // Custom time in HH:mm format
      try {
        final parts = value.split(':');
        if (parts.length == 2) {
          _customTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
          _selectedOption = 'custom';
        }
      } catch (e) {
        _selectedOption = null;
      }
    }
  }

  void _onOptionChanged(String? option) {
    setState(() {
      _selectedOption = option;
      if (option != 'custom') {
        _customTime = null;
      }
      _notifyChanged();
    });
  }

  Future<void> _pickCustomTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _customTime ?? TimeOfDay.now(),
      initialEntryMode: TimePickerEntryMode.dial,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child!,
        );
      },
    );

    if (!mounted || picked == null) return;

    setState(() {
      _customTime = picked;
      _selectedOption = 'custom';
      _notifyChanged();
    });
  }

  void _notifyChanged() {
    if (widget.onChanged == null) return;

    if (_selectedOption == null) {
      widget.onChanged!(null);
    } else if (_selectedOption == 'custom') {
      if (_customTime != null) {
        final timeStr = '${_customTime!.hour.toString().padLeft(2, '0')}:${_customTime!.minute.toString().padLeft(2, '0')}';
        widget.onChanged!(timeStr);
      } else {
        widget.onChanged!(null);
      }
    } else {
      widget.onChanged!(_selectedOption);
    }
  }

  String _getDisplayText() {
    switch (_selectedOption) {
      case 'morning':
        return 'Morning (9:00 AM - 12:00 PM)';
      case 'afternoon':
        return 'Afternoon (12:00 PM - 5:00 PM)';
      case 'evening':
        return 'Evening (5:00 PM - 8:00 PM)';
      case 'custom':
        if (_customTime != null) {
          return _customTime!.format(context);
        }
        return 'Custom Time';
      default:
        return 'Select best time to call';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Best Time to Call',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _selectedOption,
          decoration: InputDecoration(
            labelText: 'Preferred Time',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          items: const [
            DropdownMenuItem(value: 'morning', child: Text('Morning (9:00 AM - 12:00 PM)')),
            DropdownMenuItem(value: 'afternoon', child: Text('Afternoon (12:00 PM - 5:00 PM)')),
            DropdownMenuItem(value: 'evening', child: Text('Evening (5:00 PM - 8:00 PM)')),
            DropdownMenuItem(value: 'custom', child: Text('Custom Time')),
          ],
          onChanged: (value) {
            if (value == 'custom') {
              _pickCustomTime();
            } else {
              _onOptionChanged(value);
            }
          },
        ),
        if (_selectedOption == 'custom') ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickCustomTime,
            icon: const Icon(Icons.access_time),
            label: Text(
              _customTime != null
                  ? 'Selected: ${_customTime!.format(context)}'
                  : 'Pick Custom Time',
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
        if (_selectedOption != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _selectedOption = null;
                _customTime = null;
                _notifyChanged();
              });
            },
            icon: const Icon(Icons.clear, size: 18),
            label: const Text('Clear selection'),
          ),
        ],
      ],
    );
  }
}




















