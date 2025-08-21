import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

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
  DateTime? _selectedDate;
  TouchpointType _selectedType = TouchpointType.meeting;
  TouchpointStatus _selectedStatus = TouchpointStatus.scheduled;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showAddTouchpointDialog() {
    _titleController.clear();
    _notesController.clear();
    _selectedDate = DateTime.now();
    _selectedType = TouchpointType.meeting;
    _selectedStatus = TouchpointStatus.scheduled;

    showDialog(
      context: context,
      builder: (context) => _buildTouchpointDialog(),
    );
  }

  void _showEditTouchpointDialog(Touchpoint touchpoint) {
    _titleController.text = touchpoint.title;
    _notesController.text = touchpoint.notes ?? '';
    _selectedDate = touchpoint.date;
    _selectedType = touchpoint.type;
    _selectedStatus = touchpoint.status ?? TouchpointStatus.scheduled;

    showDialog(
      context: context,
      builder: (context) => _buildTouchpointDialog(touchpoint: touchpoint),
    );
  }

  Widget _buildTouchpointDialog({Touchpoint? touchpoint}) {
    return AlertDialog(
      title: Text(touchpoint == null ? 'Add Touchpoint' : 'Edit Touchpoint'),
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
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TouchpointType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),
                items: TouchpointType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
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
                    setState(() {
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
                  setState(() {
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
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate() && _selectedDate != null) {
              final firestoreService = ref.read(firestoreServiceProvider);
              
              if (touchpoint == null) {
                // Add new touchpoint
                final newTouchpoint = Touchpoint(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: _titleController.text,
                  date: _selectedDate!,
                  type: _selectedType,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                  status: _selectedStatus,
                );
                
                await firestoreService.addTouchpoint(widget.clientId, newTouchpoint);
              } else {
                // Update existing touchpoint
                final updatedTouchpoint = touchpoint.copyWith(
                  title: _titleController.text,
                  date: _selectedDate!,
                  type: _selectedType,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                  status: _selectedStatus,
                );
                
                await firestoreService.updateTouchpoint(updatedTouchpoint);
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(clientTouchpointsProvider(widget.clientId));
              }
            }
          },
          child: Text(touchpoint == null ? 'Add' : 'Update'),
        ),
      ],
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

  IconData _getTypeIcon(TouchpointType type) {
    switch (type) {
      case TouchpointType.meeting:
        return Icons.people;
      case TouchpointType.call:
        return Icons.phone;
      case TouchpointType.email:
        return Icons.email;
      case TouchpointType.review:
        return Icons.assessment;
      case TouchpointType.birthday:
        return Icons.cake;
      case TouchpointType.anniversary:
        return Icons.celebration;
      case TouchpointType.other:
        return Icons.event;
    }
  }

  @override
  Widget build(BuildContext context) {
    final touchpointsAsync = ref.watch(clientTouchpointsProvider(widget.clientId));

    return Scaffold(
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

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedTouchpoints.length,
            itemBuilder: (context, index) {
              final touchpoint = sortedTouchpoints[index];
              final isPast = touchpoint.date.isBefore(DateTime.now());
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => _showTouchpointDetailsDialog(touchpoint),
                  borderRadius: BorderRadius.circular(4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(touchpoint.status ?? TouchpointStatus.scheduled),
                      child: Icon(
                        _getTypeIcon(touchpoint.type),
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
                        LayoutBuilder(
                          builder: (context, c) {
                            final narrow = c.maxWidth < 340;
                            final row = Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: isPast ? Colors.red : Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    DateFormat('MMM dd, yyyy').format(touchpoint.date),
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: isPast ? Colors.red : Colors.grey,
                                      fontWeight: isPast ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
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
                                ),
                              ],
                            );
                            if (!narrow) return row;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [row],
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
                      _getTypeIcon(touchpoint.type),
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
                          _getTypeName(touchpoint.type),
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
                      'Date',
                      DateFormat('MMMM dd, yyyy').format(touchpoint.date),
                      Icons.calendar_today,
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
  
  String _getTypeName(TouchpointType type) {
    switch (type) {
      case TouchpointType.meeting:
        return 'In-Person Meeting';
      case TouchpointType.call:
        return 'Phone Call';
      case TouchpointType.email:
        return 'Email Communication';
      case TouchpointType.review:
        return 'Portfolio Review';
      case TouchpointType.birthday:
        return 'Birthday Greeting';
      case TouchpointType.anniversary:
        return 'Anniversary Greeting';
      case TouchpointType.other:
        return 'Other Touchpoint';
    }
  }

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
              final firestoreService = ref.read(firestoreServiceProvider);
              await firestoreService.deleteClientTouchpoint(widget.clientId, touchpoint.id);
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(clientTouchpointsProvider(widget.clientId));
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