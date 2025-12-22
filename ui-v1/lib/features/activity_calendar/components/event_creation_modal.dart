import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/activity_event.dart';
import '../state/calendar_controller.dart';

class EventCreationModal extends ConsumerStatefulWidget {
  final DateTime? initialDate;
  final TimeOfDay? initialTime;
  final Big4Type? initialType;

  const EventCreationModal({
    super.key,
    this.initialDate,
    this.initialTime,
    this.initialType,
  });

  @override
  ConsumerState<EventCreationModal> createState() => _EventCreationModalState();
}

class _EventCreationModalState extends ConsumerState<EventCreationModal> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _selectedDate;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late Big4Type _selectedType;
  bool _allDay = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _startTime = widget.initialTime ?? TimeOfDay.now();
    _endTime = TimeOfDay(
      hour: _startTime.hour,
      minute: (_startTime.minute + 30) % 60,
    );
    _selectedType = widget.initialType ?? Big4Type.tasks;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFDADCE0), width: 1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Create Event',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF202124),
                        fontFamily: 'Google Sans',
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF5F6368)),
                    onPressed: () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    TextField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F6368),
                          fontFamily: 'Roboto',
                        ),
                        border: OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF1A73E8)),
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Roboto',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Big 4 Type selector
                    Text(
                      'Category',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF202124),
                        fontFamily: 'Roboto',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: Big4Type.values.map((type) {
                        final isSelected = _selectedType == type;
                        return ChoiceChip(
                          label: Text(_getTypeLabel(type)),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedType = type);
                            }
                          },
                          selectedColor: _getColorForType(type).withOpacity(0.2),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? _getColorForType(type)
                                : const Color(0xFF5F6368),
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            fontFamily: 'Roboto',
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? _getColorForType(type)
                                : const Color(0xFFDADCE0),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // Date picker
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _selectedDate,
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                setState(() => _selectedDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date',
                                labelStyle: TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF5F6368),
                                  fontFamily: 'Roboto',
                                ),
                                border: OutlineInputBorder(),
                                suffixIcon: Icon(Icons.calendar_today, size: 20),
                              ),
                              child: Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // All-day toggle
                    Row(
                      children: [
                        Checkbox(
                          value: _allDay,
                          onChanged: (value) {
                            setState(() => _allDay = value ?? false);
                          },
                        ),
                        const Text(
                          'All-day',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),

                    if (!_allDay) ...[
                      const SizedBox(height: 16),
                      // Time pickers
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: _startTime,
                                  builder: (BuildContext context, Widget? child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                                      child: child!,
                                    );
                                  },
                                );
                                if (time != null) {
                                  setState(() => _startTime = time);
                                }
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Start time',
                                  labelStyle: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF5F6368),
                                    fontFamily: 'Roboto',
                                  ),
                                  border: OutlineInputBorder(),
                                  suffixIcon: Icon(Icons.access_time, size: 20),
                                ),
                                child: Text(
                                  _startTime.format(context),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: _endTime,
                                  builder: (BuildContext context, Widget? child) {
                                    return MediaQuery(
                                      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                                      child: child!,
                                    );
                                  },
                                );
                                if (time != null) {
                                  setState(() => _endTime = time);
                                }
                              },
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'End time',
                                  labelStyle: TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF5F6368),
                                    fontFamily: 'Roboto',
                                  ),
                                  border: OutlineInputBorder(),
                                  suffixIcon: Icon(Icons.access_time, size: 20),
                                ),
                                child: Text(
                                  _endTime.format(context),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Notes
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (optional)',
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5F6368),
                          fontFamily: 'Roboto',
                        ),
                        border: OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF1A73E8)),
                        ),
                      ),
                      maxLines: 3,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFDADCE0), width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1A73E8),
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A73E8),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSave() {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title')),
      );
      return;
    }

    final startDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _allDay ? 0 : _startTime.hour,
      _allDay ? 0 : _startTime.minute,
    );

    final endDateTime = _allDay
        ? startDateTime.add(const Duration(days: 1))
        : DateTime(
            _selectedDate.year,
            _selectedDate.month,
            _selectedDate.day,
            _endTime.hour,
            _endTime.minute,
          );

    ref.read(calendarControllerProvider.notifier).createEvent(
          title: _titleController.text.trim(),
          big4Type: _selectedType,
          startTime: startDateTime,
          endTime: endDateTime,
          allDay: _allDay,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );

    Navigator.of(context).pop();
  }

  String _getTypeLabel(Big4Type type) {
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

















