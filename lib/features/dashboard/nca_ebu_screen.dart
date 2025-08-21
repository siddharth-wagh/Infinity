import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';
import '../../data/notifications.dart';

class NcaEbuScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const NcaEbuScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<NcaEbuScreen> createState() => _NcaEbuScreenState();
}

class _NcaEbuScreenState extends ConsumerState<NcaEbuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedClientId;
  bool _isNca = true; // true for NCA, false for EBU
  // EBU-specific fields
  String? _selectedOpportunity; // SIP, Lump Sum, Mediclaim, Insurance
  String? _selectedTaskMedium; // Tele Call, WhatsApp, Email, Meeting, Other
  String? _selectedTaskSubcategory; // dependent on medium

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex.clamp(0, 1));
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
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _productController.dispose();
    _notesController.dispose();
    
    // Dispose new controllers
    _dueDateController.dispose();
    _processController.dispose();
    _productTypeController.dispose();
    _taskTypeController.dispose();
    _taskDescriptionController.dispose();
    _stakeholderTypeController.dispose();
    _stakeholderDescriptionController.dispose();
    _remarkController.dispose();
    _activityForGoalController.dispose();
    
    super.dispose();
  }

  // Controllers for new fields
  // Removed RM name controller but keeping for backward compatibility
  final _rmNameController = TextEditingController();
  final _dueDateController = TextEditingController();
  final _processController = TextEditingController();
  final _productTypeController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  // Removed stakeholder controllers but keeping for backward compatibility
  final _stakeholderTypeController = TextEditingController();
  final _stakeholderDescriptionController = TextEditingController();
  final _remarkController = TextEditingController();
  // Removed activity for goal controller but keeping for backward compatibility
  final _activityForGoalController = TextEditingController();
  final _taskMediumController = TextEditingController(); // For NCA
  
  // Additional state variables
  DateTime? _selectedClosingDate;
  int? _turnaroundTime;
  bool _businessOpportunityOpened = false;
  BusinessOpportunity? _selectedBusinessOpportunity = BusinessOpportunity.none;
  EbuStatus? _selectedStatus;

  void _showAddEntryDialog() {
    _amountController.clear();
    _productController.clear();
    _notesController.clear();
    _selectedDate = DateTime.now();
    _selectedClientId = null;
    _selectedOpportunity = null;
    _selectedTaskMedium = null;
    _selectedTaskSubcategory = null;
    
    // Clear new field controllers
    _dueDateController.clear();
    _processController.clear();
    _productTypeController.clear();
    _taskTypeController.clear();
    _taskDescriptionController.clear();
    _stakeholderTypeController.clear();
    _stakeholderDescriptionController.clear();
    _remarkController.clear();
    _activityForGoalController.clear();
    
    // Reset additional state
    _selectedClosingDate = null;
    _turnaroundTime = null;
    _businessOpportunityOpened = false;
    _selectedBusinessOpportunity = BusinessOpportunity.none;
    _selectedStatus = null;

    showDialog(
      context: context,
      builder: (context) => _buildEntryDialog(),
    );
  }

  void _showEditEntryDialog(dynamic entry) {
    _amountController.text = entry.amount.toString();
    _productController.text = entry.product ?? '';
    _notesController.text = entry.notes ?? '';
    _selectedDate = entry.date;
    _selectedClientId = entry.clientId;
    
    // Set common fields for both NCA and EBU
    _rmNameController.text = entry.rmName ?? '';
    _processController.text = entry.process ?? '';
    _remarkController.text = entry.remark ?? '';
    _stakeholderTypeController.text = entry.stakeholderType ?? '';
    _stakeholderDescriptionController.text = entry.stakeholderDescription ?? '';
    _selectedClosingDate = entry.closingDate;

    if (entry is EBU) {
      // Set EBU-specific fields
      _selectedOpportunity = entry.product;
      _taskTypeController.text = entry.taskType ?? '';
      _taskDescriptionController.text = entry.taskDescription ?? '';
      _activityForGoalController.text = entry.activityForGoal ?? '';
      _selectedTaskMedium = entry.taskMedium;
      _selectedTaskSubcategory = entry.taskSubType;
      _businessOpportunityOpened = entry.businessOpportunityOpened ?? false;
      _selectedBusinessOpportunity = entry.businessOpportunityType ?? BusinessOpportunity.none;
      _selectedStatus = entry.status;
      
      // For backward compatibility
      if (_selectedTaskMedium == null && entry.notes != null) {
        final parsed = _parseMediumFromNotes(entry.notes!);
      _selectedTaskMedium = parsed[0];
      _selectedTaskSubcategory = parsed[1];
      }
    } else if (entry is NCA) {
      // Set NCA-specific fields
      _productTypeController.text = entry.productType ?? '';
      _taskTypeController.text = entry.taskType ?? '';
      _taskDescriptionController.text = entry.taskDescription ?? '';
      _taskMediumController.text = entry.taskMedium ?? '';
      _turnaroundTime = entry.turnaroundTime;
      
      // Reset EBU-specific fields
      _selectedOpportunity = null;
      _selectedTaskMedium = null;
      _selectedTaskSubcategory = null;
      _businessOpportunityOpened = false;
      _selectedBusinessOpportunity = BusinessOpportunity.none;
      _selectedStatus = null;
      _activityForGoalController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => _buildEntryDialog(entry: entry),
    );
  }

  Widget _buildEntryDialog({dynamic entry}) {
    return AlertDialog(
      title: Text(entry == null ? 'Add ${_isNca ? 'NCA' : 'EBU'} Entry' : 'Edit ${_isNca ? 'NCA' : 'EBU'} Entry'),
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
              
              // Due Date
              TextFormField(
                controller: _dueDateController,
                decoration: InputDecoration(
                  labelText: 'Due Date',
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.calendar_today),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() {
                          _dueDateController.text = DateFormat('yyyy-MM-dd').format(date);
                        });
                      }
                        },
                      ),
                ),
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
                      // Calculate TAT if both dates are available
                      if (_selectedDate != null) {
                        _turnaroundTime = date.difference(_selectedDate!).inDays;
                      }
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
              
              // TAT (Turn Around Time)
              TextFormField(
                initialValue: _turnaroundTime?.toString() ?? '',
                decoration: const InputDecoration(
                  labelText: 'Turn Around Time (days)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    setState(() {
                      _turnaroundTime = int.tryParse(value);
                    });
                  } else {
                    setState(() {
                      _turnaroundTime = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              
              // NCA specific fields
              if (_isNca) ...[
                // Product Type
                TextFormField(
                  controller: _productTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Product Type',
                    border: OutlineInputBorder(),
                  ),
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
                
                // Task Medium
                TextFormField(
                  controller: _taskMediumController,
                  decoration: const InputDecoration(
                    labelText: 'Task Medium',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Product (for backward compatibility)
                TextFormField(
                  controller: _productController,
                  decoration: const InputDecoration(
                    labelText: 'Product (Optional)',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Mutual Fund, Insurance, etc.',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // EBU specific fields
              if (!_isNca) ...[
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
                
                // Removed Activity for Goal
                
                // Task Description
                TextFormField(
                  controller: _taskDescriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Task Description',
                    border: OutlineInputBorder(),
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
              ],
              
              // Common fields for both NCA and EBU
              
              // Removed stakeholder fields
              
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
                if (_isNca) {
                  final newNca = NCA(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    month: DateFormat('MMM').format(_selectedDate!),
                    // Removed RM name
                    process: _processController.text.isEmpty ? null : _processController.text,
                    productType: _productTypeController.text.isEmpty ? null : _productTypeController.text,
                    taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                    taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                    // Removed stakeholder fields
                    taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
                    remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                    closingDate: _selectedClosingDate,
                    turnaroundTime: _turnaroundTime,
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  );
                  await firestoreService.addNCAEntry(newNca);
                } else {
                  final newEbu = EBU(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    month: DateFormat('MMM').format(_selectedDate!),
                    // Removed RM name
                    process: _processController.text.isEmpty ? null : _processController.text,
                    taskMedium: _selectedTaskMedium,
                    taskSubType: _selectedTaskSubcategory,
                    taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                    // Removed activity for goal
                    taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                    // Removed stakeholder fields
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
                }
              } else {
                // Update existing entry
                if (_isNca) {
                  final updatedNca = entry.copyWith(
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    month: DateFormat('MMM').format(_selectedDate!),
                    // Removed RM name
                    process: _processController.text.isEmpty ? null : _processController.text,
                    productType: _productTypeController.text.isEmpty ? null : _productTypeController.text,
                    taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                    taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                    // Removed stakeholder fields
                    taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
                    remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                    closingDate: _selectedClosingDate,
                    turnaroundTime: _turnaroundTime,
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  );
                  await firestoreService.updateNCAEntry(updatedNca);
                } else {
                  final updatedEbu = entry.copyWith(
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    month: DateFormat('MMM').format(_selectedDate!),
                    // Removed RM name
                    process: _processController.text.isEmpty ? null : _processController.text,
                    taskMedium: _selectedTaskMedium,
                    taskSubType: _selectedTaskSubcategory,
                    taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                    // Removed activity for goal
                    taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                    // Removed stakeholder fields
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
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ncaEntriesProvider);
                ref.invalidate(ebuEntriesProvider);
              }
            }
          },
          child: Text(entry == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: const Text('NCA & EBU Tracking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'NCA'),
            Tab(text: 'EBU'),
          ],
        ),
         actions: [
           IconButton(
             icon: const Icon(Icons.cake),
             tooltip: 'Send Birthday Wishes (Mock)',
             onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                 const SnackBar(content: Text('Birthday wishes queued (mock).')),
               );
             },
           ),
           IconButton(
             icon: const Icon(Icons.add),
             onPressed: _showAddEntryDialog,
           ),
         ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildNcaTab(),
          _buildEbuTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _isNca = _tabController.index == 0;
          });
          _showAddEntryDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  // Imports assumed:
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:intl/intl.dart';

// Helpers assumed available in your codebase:
// - ncaEntriesProvider, ebuEntriesProvider, clientsProvider
// - types: NCA, EBU, Client, EbuStatus
// - FirestoreService with deleteNCAEntry / deleteEBUEntry

Widget _buildNcaTab() {
  final ncaAsync = ref.watch(ncaEntriesProvider);
  final clientsAsync = ref.watch(clientsProvider);

  return ncaAsync.when(
    data: (ncaEntries) {
      if (ncaEntries.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_add, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text(
                'No NCA entries yet',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
              SizedBox(height: 8),
              Text(
                'Add your first NCA entry to start tracking',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      }

      // Sort by date (most recent first)
      final sortedEntries = List<NCA>.from(ncaEntries)
        ..sort((a, b) => b.date.compareTo(a.date));

      return Column(
        children: [
          // Card grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              itemCount: sortedEntries.length,
              itemBuilder: (context, index) {
                final entry = sortedEntries[index];
                return _buildEntryCard(entry, true);
              },
            ),
          ),

          // Collapsible table view
          ExpansionTile(
            title: const Text('Table View'),
            initiallyExpanded: false,
            children: [
              Container(
                height: 300,
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowColor: MaterialStatePropertyAll(
                      Theme.of(context).colorScheme.surfaceVariant,
                    ),
                    columns: const [
                      DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Date of Entry', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Client Name', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Task', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Remark', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Closing Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Business Opportunity', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: List<DataRow>.generate(
                      sortedEntries.length,
                      (index) {
                        final entry = sortedEntries[index];

                        final clientName = clientsAsync.when(
                          data: (clients) => clients
                              .firstWhere(
                                (c) => c.id == entry.clientId,
                                orElse: () => Client(
                                  id: 'unknown',
                                  name: 'Unknown',
                                  age: 0,
                                  riskProfile: 'Unknown',
                                  netWorthHistory: const [],
                                  events: const [],
                                  tasks: const [],
                                ),
                              )
                              .name,
                          loading: () => 'Loading...',
                          error: (_, __) => 'Error',
                        );

                        return DataRow(
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date))),
                            DataCell(Text(clientName)),
                            DataCell(Text(entry.taskType ?? 'N/A')),
                            DataCell(Text(_formatAmount(entry.amount))),
                            DataCell(Text(entry.remark ?? entry.notes ?? 'N/A')),
                            // Sample due date as +7 days from entry date (your original logic)
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date.add(const Duration(days: 7))))),
                            DataCell(Text(entry.closingDate != null ? DateFormat('dd/MM/yyyy').format(entry.closingDate!) : 'N/A')),
                            DataCell(Text(entry.productType ?? entry.product ?? 'N/A')),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 20),
                                    onPressed: () {
                                      setState(() {
                                        _isNca = true;
                                      });
                                      _showEditEntryDialog(entry);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                    onPressed: () => _showDeleteConfirmation(entry, true),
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
            ],
          ),
        ],
      );
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, stack) => Center(child: Text('Error: $error')),
  );
}

Widget _buildEbuTab() {
  final ebuAsync = ref.watch(ebuEntriesProvider);
  final clientsAsync = ref.watch(clientsProvider);

  return ebuAsync.when(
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
          // Card grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.5,
              ),
              itemCount: sortedEntries.length,
              itemBuilder: (context, index) {
                final entry = sortedEntries[index];
                return _buildEntryCard(entry, false);
              },
            ),
          ),

          // Collapsible table view
          ExpansionTile(
            title: const Text('Table View'),
            initiallyExpanded: false,
            children: [
              Container(
                height: 300,
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowColor: MaterialStatePropertyAll(
                      Theme.of(context).colorScheme.surfaceVariant,
                    ),
                    columns: const [
                      DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Date of Entry', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Client Name', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Task', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Remark', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Closing Date', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Business Opportunity', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Opportunity Type', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: List<DataRow>.generate(
                      sortedEntries.length,
                      (index) {
                        final entry = sortedEntries[index];

                        final clientName = clientsAsync.when(
                          data: (clients) => clients
                              .firstWhere(
                                (c) => c.id == entry.clientId,
                                orElse: () => Client(
                                  id: 'unknown',
                                  name: 'Unknown',
                                  age: 0,
                                  riskProfile: 'Unknown',
                                  netWorthHistory: const [],
                                  events: const [],
                                  tasks: const [],
                                ),
                              )
                              .name,
                          loading: () => 'Loading...',
                          error: (_, __) => 'Error',
                        );

                        // Row background based on status
                        final Color? rowColor = switch (entry.status) {
                          EbuStatus.followup => Colors.yellow[100],
                          EbuStatus.closedBySelf => Colors.green[100],
                          EbuStatus.closedByOther => Colors.blue[100],
                          EbuStatus.cancelled => Colors.red[100],
                          _ => null,
                        };

                        return DataRow(
                          color: rowColor != null ? MaterialStatePropertyAll(rowColor) : null,
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date))),
                            DataCell(Text(clientName)),
                            DataCell(Text(entry.taskType ?? 'N/A')),
                            DataCell(Text(_formatAmount(entry.amount))),
                            DataCell(Text(entry.remark ?? entry.notes ?? 'N/A')),
                            // Sample due date as +7 days from entry date (your original logic)
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date.add(const Duration(days: 7))))),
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
                                      setState(() {
                                        _isNca = false;
                                      });
                                      _showEditEntryDialog(entry);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                    onPressed: () => _showDeleteConfirmation(entry, false),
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
            ],
          ),
        ],
      );
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, stack) => Center(child: Text('Error: $error')),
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
  }
}

Color _getStatusTextColor(EbuStatus? status) {
  // Ensure contrast for the yellow chip
  if (status == EbuStatus.followup) return Colors.black;
  return Colors.white;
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
  }
}

Widget _buildEntryCard(dynamic entry, bool isNca) {
  // Defensive reads
  final String? product = (entry.product ?? entry.productType)?.toString();
  final String notes = (entry.notes ?? entry.remark ?? '').toString();
  final String amountStr = _formatAmount(entry.amount);

  return Card
  (
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: InkWell(
      onTap: () {
        // Optional: show detail dialog/sheet
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with client name and amount
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (isNca ? Colors.green : Colors.blue).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isNca ? Icons.person_add : Icons.business,
                    color: isNca ? Colors.green : Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),

                // Client name (resolve via provider once per card)
                Expanded(
                  child: Consumer(
                    builder: (context, ref, _) {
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
                              netWorthHistory: const [],
                              events: const [],
                              tasks: const [],
                            ),
                          );
                          return Text(
                            client.name,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                        loading: () => const Text('Loading...'),
                        error: (error, stack) => const Text('Error loading client'),
                      );
                    },
                  ),
                ),

                // Amount badge
                if (amountStr != 'N/A')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: (isNca ? Colors.green : Colors.blue).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.currency_rupee,
                          size: 14,
                          color: isNca ? Colors.green : Colors.blue,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          amountStr.replaceFirst('₹', ''), // Rupee icon already present
                          style: TextStyle(
                            color: isNca ? Colors.green : Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),

            // Date and product
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM dd, yyyy').format(entry.date),
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (product != null && product.isNotEmpty)
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.category, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product,
                            style: TextStyle(color: Colors.grey[600], fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 8),

            // Notes
            if (notes.isNotEmpty)
              Expanded(
                child: Text(
                  notes,
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () {
                    setState(() {
                      _isNca = isNca;
                    });
                    _showEditEntryDialog(entry);
                  },
                  tooltip: 'Edit',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  onPressed: () => _showDeleteConfirmation(entry, isNca),
                  tooltip: 'Delete',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void _showDeleteConfirmation(dynamic entry, bool isNca) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete ${isNca ? 'NCA' : 'EBU'} Entry'),
      content: Text('Are you sure you want to delete this ${isNca ? 'NCA' : 'EBU'} entry?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () async {
            Navigator.of(context).pop();
            try {
              if (isNca) {
                await FirestoreService().deleteNCAEntry(entry.id);
              } else {
                await FirestoreService().deleteEBUEntry(entry.id);
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${isNca ? "NCA" : "EBU"} entry deleted successfully')),
              );
              setState(() {}); // trigger refresh (consider invalidating providers for better UX)
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error deleting entry: $e')),
              );
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

/// Formats amounts safely for display.
String _formatAmount(num? amount) {
  if (amount == null) return 'N/A';
  return '₹${NumberFormat('#,##,###').format(amount)}';
}
