import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/date_utils.dart' as CustomDateUtils;
import '../../shared/uppercase_text_formatter.dart';
import '../../widgets/time_picker_clock.dart';

class TouchpointsScreen extends ConsumerStatefulWidget {
  final String clientId;

  const TouchpointsScreen({super.key, required this.clientId});

  @override
  ConsumerState<TouchpointsScreen> createState() => _TouchpointsScreenState();
}

class _TouchpointsScreenState extends ConsumerState<TouchpointsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _tagsController = TextEditingController();
  DateTime? _selectedDate;
  String _selectedChannel = 'call';
  TouchpointStatus _selectedStatus = TouchpointStatus.scheduled;
  int _entriesAdded = 0;
  // Time fields
  TimeOfDay? _selectedTime;
  bool _isAllDay = false;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _showAddTouchpointDialog() {
    _entriesAdded = 0; // Reset counter when opening new dialog
    _titleController.clear();
    _notesController.clear();
    _tagsController.clear();
    _selectedDate = DateTime.now();
    _selectedChannel = 'call';
    _selectedStatus = TouchpointStatus.scheduled;
    _selectedTime = null;
    _isAllDay = false;

    showDialog(
      context: context,
      builder: (context) => _buildTouchpointDialog(),
    );
  }

  void _showEditTouchpointDialog(Touchpoint touchpoint) {
    _titleController.text = touchpoint.title;
    _notesController.text = touchpoint.notes ?? '';
    _tagsController.text = (touchpoint.tags ?? []).join(', ');
    _selectedDate = touchpoint.date;
    _selectedChannel = touchpoint.type;
    _selectedStatus = touchpoint.status ?? TouchpointStatus.scheduled;
    // Populate time fields
    _isAllDay = touchpoint.isAllDay;
    if (touchpoint.time != null && !_isAllDay) {
      final timeParts = touchpoint.time!.split(':');
      if (timeParts.length == 2) {
        _selectedTime = TimeOfDay(
          hour: int.tryParse(timeParts[0]) ?? 0,
          minute: int.tryParse(timeParts[1]) ?? 0,
        );
      }
    } else {
      _selectedTime = null;
    }

    showDialog(
      context: context,
      builder: (context) => _buildTouchpointDialog(touchpoint: touchpoint),
    );
  }

  Future<void> _saveTouchpoint({bool keepDialogOpen = false, Touchpoint? touchpoint}) async {
    if (_formKey.currentState!.validate() && _selectedDate != null) {
      final firestoreService = ref.read(firestoreServiceProvider);
      
      // Format time
      String? formattedTime;
      if (_selectedTime != null && !_isAllDay) {
        final hour = _selectedTime!.hour.toString().padLeft(2, '0');
        final minute = _selectedTime!.minute.toString().padLeft(2, '0');
        formattedTime = '$hour:$minute';
      }
      
      if (touchpoint == null) {
        // Add new touchpoint using Supabase
        try {
          final supabaseService = ref.read(supabaseDataServiceProvider);
          final newTouchpoint = Touchpoint(
            id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}',
            clientId: widget.clientId,
            title: _titleController.text,
            date: _selectedDate!,
            type: _selectedChannel,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            status: _selectedStatus,
            tags: _tagsController.text.isEmpty ? null : _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
            // Time fields
            time: formattedTime,
            isAllDay: _isAllDay,
          );
          
          await supabaseService.addTouchpoint(newTouchpoint);
          
          // Increment counter before showing message
          if (keepDialogOpen) {
            _entriesAdded++;
          }
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Touchpoint added successfully${keepDialogOpen ? ' ($_entriesAdded entries added)' : ''}'),
                backgroundColor: Colors.green,
              ),
            );
          }
          
          // Refresh the touchpoints list
          ref.invalidate(clientTouchpointsProvider(widget.clientId));
          ref.invalidate(touchpointsProvider);
          
          if (keepDialogOpen) {
            _resetFormForNextEntry();
            return;
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error creating touchpoint: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      } else {
        // Update existing touchpoint using Supabase
        try {
          final supabaseService = ref.read(supabaseDataServiceProvider);
          final updatedTouchpoint = touchpoint.copyWith(
            title: _titleController.text,
            date: _selectedDate!,
            type: _selectedChannel,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            status: _selectedStatus,
            tags: _tagsController.text.isEmpty ? null : _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
            // Time fields
            time: formattedTime,
            isAllDay: _isAllDay,
          );
          
          await supabaseService.updateTouchpoint(updatedTouchpoint);
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Touchpoint updated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
          
          // Refresh the touchpoints list
          ref.invalidate(clientTouchpointsProvider(widget.clientId));
          ref.invalidate(touchpointsProvider);
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error updating touchpoint: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
      }
      
      if (mounted) {
        Navigator.of(context).pop();
        ref.invalidate(clientTouchpointsProvider(widget.clientId));
      }
    }
  }

  void _resetFormForNextEntry() {
    setState(() {
      _formKey.currentState?.reset();
      
      // Reset controllers
      _titleController.clear();
      _notesController.clear();
      _tagsController.clear();
      
      // Reset selection state
      _selectedDate = DateTime.now();
      _selectedChannel = 'call';
      _selectedStatus = TouchpointStatus.scheduled;
      _selectedTime = null;
      _isAllDay = false;
    });
  }

  Widget _buildTouchpointDialog({Touchpoint? touchpoint}) {
    return StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(touchpoint == null 
            ? (_entriesAdded > 0 ? 'Add Touchpoint (${_entriesAdded} added)' : 'Add Touchpoint')
            : 'Edit Touchpoint'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
                inputFormatters: [
                  UppercaseTextFormatter(),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedChannel,
                decoration: const InputDecoration(
                  labelText: 'Channel',
                  border: OutlineInputBorder(),
                ),
                items: ['call', 'email', 'meeting', 'other', 'birthday'].map((channel) {
                  return DropdownMenuItem(
                    value: channel,
                    child: Text(channel.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    _selectedChannel = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags (comma-separated)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., follow-up, portfolio review, urgent',
                ),
                maxLength: 200,
                inputFormatters: [UppercaseTextFormatter()],
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setDialogState(() {
                      _selectedDate = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedDate != null
                        ? DateFormat('MMM dd, yyyy').format(_selectedDate!)
                        : 'Select Date',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Time picker
              TimePickerClock(
                label: 'Time (Optional)',
                initialTime: _selectedTime,
                isAllDay: _isAllDay,
                onTimeChanged: (time) {
                  setDialogState(() => _selectedTime = time);
                },
                onAllDayChanged: (value) {
                  setDialogState(() {
                    _isAllDay = value;
                    if (value) {
                      _selectedTime = null;
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<TouchpointStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: TouchpointStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                inputFormatters: [
                  UppercaseTextFormatter(),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (touchpoint == null) ...[
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await _saveTouchpoint(keepDialogOpen: true, touchpoint: null);
              if (mounted) {
                setDialogState(() {}); // Refresh dialog to show updated counter
              }
            },
            icon: const Icon(Icons.playlist_add),
            label: const Text('Add & Continue'),
          ),
        ],
        const SizedBox(width: 16),
        ElevatedButton(
          onPressed: () async {
            await _saveTouchpoint(touchpoint: touchpoint);
          },
          child: Text(touchpoint == null ? 'Add' : 'Update'),
        ),
      ],
      ),
    );
  }

  Color _getStatusColor(TouchpointStatus status) {
    switch (status) {
      case TouchpointStatus.scheduled:
        return Colors.blue;
      case TouchpointStatus.completed:
        return Colors.green;
      case TouchpointStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getChannelIcon(String channel) {
    switch (channel.toLowerCase()) {
      case 'meeting':
        return Icons.people;
      case 'call':
        return Icons.phone;
      case 'email':
        return Icons.email;
      case 'whatsapp':
      case 'other':
        return Icons.chat;
      case 'birthday':
        return Icons.cake;
      default:
        return Icons.event;
    }
  }

  @override
  Widget build(BuildContext context) {
    final touchpointsAsync = ref.watch(clientTouchpointsProvider(widget.clientId));

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Touchpoints'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: _showAddTouchpointDialog,
              ),
            ],
          ),
      body: touchpointsAsync.when(
        data: (touchpoints) {
          if (touchpoints.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.event_note, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No touchpoints yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add your first touchpoint to start tracking',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Sort touchpoints by date (most recent first)
          final sortedTouchpoints = List<Touchpoint>.from(touchpoints)
            ..sort((a, b) => b.date.compareTo(a.date));

          // Group touchpoints by month
          final Map<String, List<Touchpoint>> groupedTouchpoints = {};
          for (final touchpoint in sortedTouchpoints) {
            final monthKey = '${DateFormat('MMMM').format(touchpoint.date)} ${touchpoint.date.year}';
            groupedTouchpoints.putIfAbsent(monthKey, () => []).add(touchpoint);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupedTouchpoints.length,
            itemBuilder: (context, index) {
              final monthKey = groupedTouchpoints.keys.elementAt(index);
              final monthTouchpoints = groupedTouchpoints[monthKey]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month header
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade100,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.blue.shade300, width: 1),
                          ),
                          child: Text(
                            monthKey,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${monthTouchpoints.length} touchpoint${monthTouchpoints.length == 1 ? '' : 's'})',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Touchpoints for this month
                  ...monthTouchpoints.map((touchpoint) {
                    final isPast = touchpoint.date.isBefore(DateTime.now());
                    final isToday = CustomDateUtils.DateUtils.isToday(touchpoint.date);
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: InkWell(
                          onTap: () => _showTouchpointDetailsDialog(touchpoint),
                          borderRadius: BorderRadius.circular(4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                              child: Icon(
                                _getChannelIcon(touchpoint.type),
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              touchpoint.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                decoration: touchpoint.status == TouchpointStatus.cancelled
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                // Channel display
                                Row(
                                  children: [
                                    Icon(
                                      _getChannelIcon(touchpoint.type),
                                      size: 16,
                                      color: Colors.blue,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      touchpoint.type.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                LayoutBuilder(
                                  builder: (context, c) {
                                    final narrow = c.maxWidth < 340;
                                    
                                    // Due date row
                                    final dueDateRow = Row(
                                      children: [
                                        Icon(
                                          Icons.event,
                                          size: 16,
                                          color: isPast ? Colors.red : Colors.grey,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            'Due: ${CustomDateUtils.DateUtils.formatDate(touchpoint.date)}',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isPast ? Colors.red : (isToday ? Colors.blue : Colors.grey),
                                              fontWeight: isPast ? FontWeight.bold : (isToday ? FontWeight.bold : FontWeight.normal),
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                    
                                    // Creation date row (if available)
                                    final creationDateRow = touchpoint.createdAt != null ? Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          size: 16,
                                          color: Colors.green,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            'Created: ${DateFormat('MMM dd, yyyy HH:mm').format(touchpoint.createdAt!)}',
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.green,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ) : null;
                                    
                                    // Status row
                                    final statusRow = Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        (touchpoint.status ?? TouchpointStatus.scheduled).name.toUpperCase(),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                    
                                    if (!narrow) {
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          dueDateRow,
                                          if (creationDateRow != null) ...[
                                            const SizedBox(height: 4),
                                            creationDateRow,
                                          ],
                                          const SizedBox(height: 8),
                                          statusRow,
                                        ],
                                      );
                                    }
                                    
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        dueDateRow,
                                        if (creationDateRow != null) ...[
                                          const SizedBox(height: 4),
                                          creationDateRow,
                                        ],
                                        const SizedBox(height: 8),
                                        statusRow,
                                      ],
                                    );
                                  },
                                ),
                                if (touchpoint.notes != null && touchpoint.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    touchpoint.notes!,
                                    style: const TextStyle(fontSize: 12),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                                // Tags display
                                if (touchpoint.tags != null && touchpoint.tags!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 4,
                                    children: touchpoint.tags!.map((tag) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                                      ),
                                      child: Text(
                                        tag,
                                        style: const TextStyle(fontSize: 10, color: Colors.grey),
                                      ),
                                    )).toList(),
                                  ),
                                ],
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.open_in_new, size: 20),
                                  tooltip: 'Open Details',
                                  onPressed: () => _showTouchpointDetailsDialog(touchpoint),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _showEditTouchpointDialog(touchpoint);
                                    } else if (value == 'delete') {
                                      _showDeleteConfirmation(touchpoint);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit),
                                          SizedBox(width: 8),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('Delete', style: TextStyle(color: Colors.red)),
                                        ],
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
                ],
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'tpFab_${widget.clientId}',
        onPressed: _showAddTouchpointDialog,
        child: const Icon(Icons.add),
      ),
        ),
      ],
    );
  }

  void _showTouchpointDetailsDialog(Touchpoint touchpoint) {
    final isPast = touchpoint.date.isBefore(DateTime.now());
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and type
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                    radius: 24,
                    child: Icon(
                      _getChannelIcon(touchpoint.type),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          touchpoint.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            decoration: touchpoint.status == TouchpointStatus.cancelled
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          touchpoint.type.toUpperCase(),
                          style: TextStyle(
                            color: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Date and status
              Row(
                children: [
                  Expanded(
                    child: _detailItem(
                      context,
                      'Due Date',
                      CustomDateUtils.DateUtils.formatDateTime(touchpoint.date),
                      Icons.event,
                      color: isPast ? Colors.red : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _detailItem(
                      context,
                      'Status',
                      (touchpoint.status ?? TouchpointStatus.scheduled).name.toUpperCase(),
                      Icons.info_outline,
                      color: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                    ),
                  ),
                ],
              ),
              
              // Creation date (if available)
              if (touchpoint.createdAt != null) ...[
                const SizedBox(height: 16),
                _detailItem(
                  context,
                  'Created',
                  DateFormat('MMM dd, yyyy HH:mm').format(touchpoint.createdAt!),
                  Icons.access_time,
                  color: Colors.green,
                ),
              ],
              
              const SizedBox(height: 24),
              
              // Notes
              if (touchpoint.notes != null && touchpoint.notes!.isNotEmpty) ...[
                Text(
                  'Notes',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    touchpoint.notes!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(height: 24),
              ],
              
              // Action buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showEditTouchpointDialog(touchpoint);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _detailItem(BuildContext context, String label, String value, IconData icon, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 16, color: color ?? Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
  
  // Removed _getTypeName method - now using channel directly

  void _showDeleteConfirmation(Touchpoint touchpoint) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Touchpoint'),
        content: Text('Are you sure you want to delete "${touchpoint.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Check if widget is still mounted before using ref
                if (!mounted) return;
                
                await ref.read(deleteTouchpointProvider((
                  clientId: widget.clientId, 
                  touchpointId: touchpoint.id
                )).future);
                
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Touchpoint deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting touchpoint: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
} 