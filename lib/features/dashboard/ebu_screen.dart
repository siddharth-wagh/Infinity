import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/notifications.dart';
import '../../services/mock_firestore_service.dart';
import 'nca_dialog.dart';

class EbuScreen extends ConsumerStatefulWidget {
  const EbuScreen({super.key});

  @override
  ConsumerState<EbuScreen> createState() => _EbuScreenState();
}

class _EbuScreenState extends ConsumerState<EbuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  final _dueDateCtrl = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedClientId;
  
  // Controllers for EBU fields
  final _processController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  final _remarkController = TextEditingController();
  
  // EBU-specific fields
  String? _selectedTaskMedium; // Tele Call, WhatsApp, Email, Meeting, Other
  String? _selectedTaskSubcategory; // dependent on medium
  DateTime? _selectedClosingDate;
  bool _businessOpportunityOpened = false;
  BusinessOpportunity? _selectedBusinessOpportunity = BusinessOpportunity.none;
  EbuStatus? _selectedStatus;
  String? _selectedOpportunity; // SIP, Lump Sum, Mediclaim, Insurance
  
  @override
  void dispose() {
    _amountController.dispose();
    _productController.dispose();
    _notesController.dispose();
    _dueDateCtrl.dispose();
    
    _processController.dispose();
    _taskTypeController.dispose();
    _taskDescriptionController.dispose();
    _remarkController.dispose();
    
    super.dispose();
  }
  
  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDateCtrl.text = DateFormat('yyyy-MM-dd').format(picked));
  }

  @override
  void initState() {
    super.initState();
    // Force refresh of EBU entries when screen is first loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Make sure the mock service has properly seeded data
      final firestoreService = ref.read(firestoreServiceProvider);
      if (firestoreService is MockFirestoreService) {
        firestoreService.getEBUEntries().then((_) {
          // After ensuring data is loaded, invalidate the provider to refresh UI
          ref.invalidate(ebuEntriesProvider);
        });
      } else {
        ref.invalidate(ebuEntriesProvider);
      }
    });
  }
  
  List<DropdownMenuItem<String>> _subcategoryItemsFor(String? medium) {
    final List<String> items;
    switch (medium) {
      case 'Tele Call':
        items = const ['Intro Call', 'Follow-up', 'Reminder', 'Closing'];
        break;
      case 'WhatsApp':
        items = const ['Greeting', 'Portfolio Update', 'Reminder'];
        break;
      case 'Email':
        items = const ['Proposal', 'Update', 'Reminder'];
        break;
      case 'Meeting':
        items = const ['Office', 'Client Site', 'Video'];
        break;
      default:
        items = const ['Other'];
    }
    return items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList();
  }
  
  String? _composeEbuNotes() {
    final parts = <String>[];
    if (_selectedTaskMedium != null) {
      parts.add('Medium: ${_selectedTaskMedium!}${_selectedTaskSubcategory != null ? ' • ${_selectedTaskSubcategory!}' : ''}');
    }
    if (_notesController.text.trim().isNotEmpty) {
      parts.add(_notesController.text.trim());
    }
    if (parts.isEmpty) return null;
    return parts.join(' • ');
  }
  
  List<String?> _parseMediumFromNotes(String notes) {
    final mediumRegex = RegExp(r'Medium:\s*([^•]+)');
    final match = mediumRegex.firstMatch(notes);
    String? medium;
    String? sub;
    if (match != null) {
      medium = match.group(1)?.trim();
      final parts = notes.split('•').map((e) => e.trim()).toList();
      if (parts.length >= 2) {
        final idx = parts.indexWhere((p) => p.startsWith('Medium:'));
        if (idx != -1 && idx + 1 < parts.length) {
          sub = parts[idx + 1];
          if (sub.startsWith('Medium:')) sub = null;
        }
      }
    }
    return [medium, sub];
  }
  @override
  Widget build(BuildContext context) {
    final ebuAsync = ref.watch(ebuEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Existing Business Update (EBU)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/nca-ebu-selection'),
          tooltip: 'Back to Selection',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEntryDialog(),
            tooltip: 'Add EBU Entry',
          ),
        ],
      ),
      body: ebuAsync.when(
        data: (ebuEntries) {
          if (ebuEntries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.business, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No EBU entries yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add your first EBU entry to start tracking',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Sort by date (most recent first)
          final sortedEntries = List<EBU>.from(ebuEntries)
            ..sort((a, b) => b.date.compareTo(a.date));

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowColor: MaterialStateProperty.all(Theme.of(context).colorScheme.secondary),
                    columns: const [
                      DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Month', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Client Name', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Process', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Medium', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Sub-Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Description', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Remark', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Closing Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Business Opportunity', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Opportunity Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                    ],
                    rows: List<DataRow>.generate(
                      sortedEntries.length,
                      (index) {
                        final entry = sortedEntries[index];
                        final clientName = ref.watch(clientsProvider).when(
                              data: (clients) => clients
                                  .firstWhere((c) => c.id == entry.clientId,
                                      orElse: () => Client(
                                          id: 'unknown',
                                          name: 'Unknown',
                                          age: 0,
                                          riskProfile: 'Unknown',
                                          netWorthHistory: [],
                                          events: [],
                                          tasks: []))
                                  .name,
                              loading: () => 'Loading...',
                              error: (_, __) => 'Error',
                            );
                        
                        // Determine row color based on status
                        Color? rowColor;
                        if (entry.status != null) {
                          switch (entry.status) {
                            case EbuStatus.followup:
                              rowColor = Colors.yellow[100];
                              break;
                            case EbuStatus.closedBySelf:
                              rowColor = Colors.green[100];
                              break;
                            case EbuStatus.closedByOther:
                              rowColor = Colors.blue[100];
                              break;
                            case EbuStatus.cancelled:
                              rowColor = Colors.red[100];
                              break;
                            default:
                              rowColor = null;
                          }
                        }
                        
                        return DataRow(
                          color: rowColor != null ? MaterialStateProperty.all(rowColor) : null,
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(entry.month ?? DateFormat('MMM').format(entry.date))),
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date))),
                            DataCell(Text(entry.dueDate != null ? DateFormat('dd/MM/yyyy').format(entry.dueDate!) : 'N/A')),
                            DataCell(Text(clientName)),
                            DataCell(Text(entry.process ?? 'N/A')),
                            DataCell(Text(entry.taskMedium ?? 'N/A')),
                            DataCell(Text(entry.taskSubType ?? 'N/A')),
                            DataCell(Text(entry.taskType ?? 'N/A')),
                            DataCell(Text(entry.taskDescription ?? 'N/A')),
                            DataCell(Text(entry.remark ?? entry.notes ?? 'N/A')),
                            DataCell(Text(entry.closingDate != null ? DateFormat('dd/MM/yyyy').format(entry.closingDate!) : 'N/A')),
                            DataCell(Text(entry.businessOpportunityOpened == true ? 'Yes' : 'No')),
                            DataCell(Text(entry.businessOpportunityType?.toString().split('.').last ?? 'N/A')),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(entry.status),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _getStatusText(entry.status),
                                  style: TextStyle(
                                    color: _getStatusTextColor(entry.status),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                                                      onPressed: () {
                                    _showEditEntryDialog(entry);
                                  },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                    onPressed: () => _showDeleteConfirmation(entry),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedEntries.length,
                  itemBuilder: (context, index) {
                    final entry = sortedEntries[index];
                    return _buildEntryCard(entry);
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddEntryDialog();
        },
        tooltip: 'Add EBU Entry',
        child: const Icon(Icons.add),
      ),
    );
  }
  
  Color _getStatusColor(EbuStatus? status) {
    if (status == null) return Colors.grey;
    
    switch (status) {
      case EbuStatus.followup:
        return Colors.yellow;
      case EbuStatus.closedBySelf:
        return Colors.green;
      case EbuStatus.closedByOther:
        return Colors.blue;
      case EbuStatus.cancelled:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  
  Color _getStatusTextColor(EbuStatus? status) {
    if (status == null) return Colors.white;
    
    switch (status) {
      case EbuStatus.followup:
        return Colors.black; // Yellow background needs dark text
      default:
        return Colors.white;
    }
  }
  
  String _getStatusText(EbuStatus? status) {
    if (status == null) return 'N/A';
    
    switch (status) {
      case EbuStatus.followup:
        return 'Follow up';
      case EbuStatus.closedBySelf:
        return 'Closed by self';
      case EbuStatus.closedByOther:
        return 'Closed by other';
      case EbuStatus.cancelled:
        return 'Cancelled';
      default:
        return 'N/A';
    }
  }

  Widget _buildEntryCard(EBU entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          child: const Icon(
            Icons.business,
            color: Colors.white,
          ),
        ),
        title: Consumer(
          builder: (context, ref, child) {
            final clientsAsync = ref.watch(clientsProvider);
            return clientsAsync.when(
              data: (clients) {
                final client = clients.firstWhere(
                  (c) => c.id == entry.clientId,
                  orElse: () => Client(
                    id: 'unknown',
                    name: 'Unknown Client',
                    age: 0,
                    riskProfile: 'Unknown',
                    netWorthHistory: [],
                    events: [],
                    tasks: [],
                  ),
                );
                return Text(
                  client.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                );
              },
              loading: () => const Text('Loading...'),
              error: (error, stack) => const Text('Error loading client'),
            );
          },
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(entry.date),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(width: 16),
                                 Icon(
                  Icons.currency_rupee,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  '${NumberFormat('#,##,###').format(entry.amount)}',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (entry.product != null && entry.product!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Product: ${entry.product}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            if (entry.notes != null && entry.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                entry.notes!,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (entry.status != null) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(entry.status),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getStatusText(entry.status),
                  style: TextStyle(
                    fontSize: 10,
                    color: _getStatusTextColor(entry.status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditEntryDialog(entry);
            } else if (value == 'delete') {
              _showDeleteConfirmation(entry);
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
      ),
    );
  }

  void _showAddEntryDialog() {
    _clearForm();
    
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: false,
        onSave: () {
          ref.invalidate(ebuEntriesProvider);
        },
      ),
      barrierDismissible: false,
    );
  }
  
  void _clearForm() {
    _amountController.clear();
    _productController.clear();
    _notesController.clear();
    _dueDateCtrl.clear();
    _selectedDate = DateTime.now();
    _selectedClientId = null;
    
    // Clear EBU field controllers
    _processController.clear();
    _taskTypeController.clear();
    _taskDescriptionController.clear();
    _remarkController.clear();
    
    // Reset EBU-specific fields
    _selectedTaskMedium = null;
    _selectedTaskSubcategory = null;
    _selectedClosingDate = null;
    _businessOpportunityOpened = false;
    _selectedBusinessOpportunity = BusinessOpportunity.none;
    _selectedStatus = null;
    _selectedOpportunity = null;
  }

  void _showEditEntryDialog(EBU entry) {
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: false,
        entry: entry,
        onSave: () {
          ref.invalidate(ebuEntriesProvider);
        },
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildEntryDialog({EBU? entry}) {
    return AlertDialog(
      title: Text(entry == null ? 'Add EBU Entry' : 'Edit EBU Entry'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Client selection
              Consumer(
                builder: (context, ref, child) {
                  final clientsAsync = ref.watch(clientsProvider);
                  
                  return clientsAsync.when(
                    data: (clients) {
                      return DropdownButtonFormField<String>(
                        value: _selectedClientId,
                        decoration: const InputDecoration(
                          labelText: 'Client',
                          border: OutlineInputBorder(),
                        ),
                        items: clients.map((client) {
                          return DropdownMenuItem(
                            value: client.id,
                            child: Text(client.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedClientId = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a client';
                          }
                          return null;
                        },
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (error, stack) => Text('Error: $error'),
                  );
                },
              ),
              const SizedBox(height: 16),
              

              
              // Process
              TextFormField(
                controller: _processController,
                decoration: const InputDecoration(
                  labelText: 'Process',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixText: '₹',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Date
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
              
              // Due Date
              InkWell(
                onTap: _pickDueDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Due Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dueDateCtrl.text.isEmpty 
                            ? 'Select Due Date' 
                            : DateFormat('MMM dd, yyyy').format(DateFormat('yyyy-MM-dd').parse(_dueDateCtrl.text)),
                      ),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Task Medium dropdown
              DropdownButtonFormField<String>(
                value: _selectedTaskMedium,
                decoration: const InputDecoration(
                  labelText: 'Task Medium',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Tele Call', child: Text('Tele Call')),
                  DropdownMenuItem(value: 'WhatsApp', child: Text('WhatsApp')),
                  DropdownMenuItem(value: 'Email', child: Text('Email')),
                  DropdownMenuItem(value: 'Meeting', child: Text('Meeting')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (v) {
                  setState(() {
                    _selectedTaskMedium = v;
                    _selectedTaskSubcategory = null;
                  });
                },
              ),
              const SizedBox(height: 12),
              
              // Task Sub-Type dropdown
              DropdownButtonFormField<String>(
                value: _selectedTaskSubcategory,
                decoration: const InputDecoration(
                  labelText: 'Task Sub-Type',
                  border: OutlineInputBorder(),
                ),
                items: _subcategoryItemsFor(_selectedTaskMedium),
                onChanged: (v) => setState(() => _selectedTaskSubcategory = v),
              ),
              const SizedBox(height: 16),
              
              // Task Type
              TextFormField(
                controller: _taskTypeController,
                decoration: const InputDecoration(
                  labelText: 'Task Type',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Task Description
              TextFormField(
                controller: _taskDescriptionController,
                decoration: const InputDecoration(
                  labelText: 'Task Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Closing Date
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedClosingDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedClosingDate = date;
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Closing Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    _selectedClosingDate != null
                        ? DateFormat('MMM dd, yyyy').format(_selectedClosingDate!)
                        : 'Select Closing Date',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Business Opportunity
              CheckboxListTile(
                title: const Text('Business Opportunity Opened'),
                value: _businessOpportunityOpened,
                onChanged: (value) {
                  setState(() {
                    _businessOpportunityOpened = value ?? false;
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 8),
              
              if (_businessOpportunityOpened) ...[
                // Business Opportunity Type
                DropdownButtonFormField<BusinessOpportunity>(
                  value: _selectedBusinessOpportunity,
                  decoration: const InputDecoration(
                    labelText: 'Opportunity Type',
                    border: OutlineInputBorder(),
                  ),
                  items: BusinessOpportunity.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toString().split('.').last),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedBusinessOpportunity = v),
                ),
                const SizedBox(height: 16),
              ],
              
              // Status
              DropdownButtonFormField<EbuStatus>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: EbuStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(_getStatusText(status)),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedStatus = v),
              ),
              const SizedBox(height: 16),
              
              // Business Opportunity (for backward compatibility)
              DropdownButtonFormField<String>(
                value: _selectedOpportunity,
                decoration: const InputDecoration(
                  labelText: 'Business Opportunity (Legacy)',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                  DropdownMenuItem(value: 'Lump Sum', child: Text('Lump Sum')),
                  DropdownMenuItem(value: 'Mediclaim', child: Text('Mediclaim')),
                  DropdownMenuItem(value: 'Insurance', child: Text('Insurance')),
                ],
                onChanged: (v) => setState(() => _selectedOpportunity = v),
              ),
              const SizedBox(height: 16),
              
              // Remark
              TextFormField(
                controller: _remarkController,
                decoration: const InputDecoration(
                  labelText: 'Remark',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Notes (for backward compatibility)
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Legacy)',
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
              
              if (entry == null) {
                // Add new entry
                final newEbu = EBU(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  clientId: _selectedClientId!,
                  date: _selectedDate!,
                  amount: double.parse(_amountController.text),
                  month: DateFormat('MMM').format(_selectedDate!),
                  dueDate: _dueDateCtrl.text.isEmpty ? null : DateFormat('yyyy-MM-dd').parse(_dueDateCtrl.text),
                  process: _processController.text.isEmpty ? null : _processController.text,
                  taskMedium: _selectedTaskMedium,
                  taskSubType: _selectedTaskSubcategory,
                  taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,

                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,

                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: _selectedClosingDate,
                  businessOpportunityOpened: _businessOpportunityOpened,
                  businessOpportunityType: _selectedBusinessOpportunity,
                  status: _selectedStatus,
                  product: _selectedOpportunity ?? (_productController.text.isEmpty ? null : _productController.text),
                  notes: _composeEbuNotes(),
                );
                await firestoreService.addEBUEntry(newEbu);
                
                // Notification: EBU_CREATED
                final clients = await ref.read(clientsProvider.future);
                final clientName = clients.firstWhere((c) => c.id == newEbu.clientId).name;
                ref.read(notificationsProvider.notifier).addEbuCreated(newEbu, clientName: clientName);
              } else {
                // Update existing entry
                final updatedEbu = entry.copyWith(
                  clientId: _selectedClientId!,
                  date: _selectedDate!,
                  amount: double.parse(_amountController.text),
                  month: DateFormat('MMM').format(_selectedDate!),
                  dueDate: _dueDateCtrl.text.isEmpty ? null : DateFormat('yyyy-MM-dd').parse(_dueDateCtrl.text),
                  process: _processController.text.isEmpty ? null : _processController.text,
                  taskMedium: _selectedTaskMedium,
                  taskSubType: _selectedTaskSubcategory,
                  taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,

                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,

                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: _selectedClosingDate,
                  businessOpportunityOpened: _businessOpportunityOpened,
                  businessOpportunityType: _selectedBusinessOpportunity,
                  status: _selectedStatus,
                  product: _selectedOpportunity ?? (_productController.text.isEmpty ? null : _productController.text),
                  notes: _composeEbuNotes(),
                );
                await firestoreService.updateEBUEntry(updatedEbu);
                
                // Notification: EBU_UPDATED
                final clients = await ref.read(clientsProvider.future);
                final clientName = clients.firstWhere((c) => c.id == updatedEbu.clientId).name;
                ref.read(notificationsProvider.notifier).addEbuUpdated(updatedEbu, clientName: clientName);
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ebuEntriesProvider);
              }
            }
          },
          child: Text(entry == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(EBU entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete EBU Entry'),
        content: const Text('Are you sure you want to delete this EBU entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final firestoreService = ref.read(firestoreServiceProvider);
              
              await firestoreService.deleteEBUEntry(entry.id);
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ebuEntriesProvider);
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

