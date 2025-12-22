
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/universal_original_wrapper.dart';
import '../../services/firestore_service.dart';
import '../../data/notifications.dart';
import '../../widgets/premium_dropdown.dart';
import '../../widgets/voice_ui_components.dart';

class NcaEbuScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const NcaEbuScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<NcaEbuScreen> createState() => _NcaEbuScreenState();
}

class _NcaEbuScreenState extends ConsumerState<NcaEbuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedClientId;
  bool _isNca = true; // true for NCA, false for EBU
  // EBU-specific fields
  String? _selectedOpportunity; // SIP, Lump Sum, Mediclaim, Insurance
  String? _selectedTaskMedium; // Online, Offline, Tele, Hybrid
  String? _selectedTaskSubcategory; // dependent on medium
  List<String> _selectedTools = []; // Multiple tools selection

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex.clamp(0, 1));
    _scrollController = ScrollController();
  }

  List<DropdownMenuItem<String>> _subcategoryItemsFor(String? medium) {
    final List<String> items;
    switch (medium) {
      case 'Online':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Offline':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Tele':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      case 'Hybrid':
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
        break;
      default:
        items = const ['Appointment Booking', 'Review', 'Audit', 'Goal Identification', '7 Step Process', 'Information Update', 'Awareness', 'Survey'];
    }
    return items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList();
  }

  Widget _buildToolChip(String tool) {
    final isSelected = _selectedTools.contains(tool);
    return FilterChip(
      label: Text(tool),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedTools.add(tool);
          } else {
            _selectedTools.remove(tool);
          }
        });
      },
      selectedColor: Colors.blue.withOpacity(0.2),
      checkmarkColor: Colors.blue,
    );
  }

  Widget _buildCompactToolChip(String tool) {
    final isSelected = _selectedTools.contains(tool);
    return FilterChip(
      label: Text(
        tool,
        style: const TextStyle(fontSize: 12),
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedTools.add(tool);
          } else {
            _selectedTools.remove(tool);
          }
        });
      },
      selectedColor: Colors.blue.withOpacity(0.2),
      checkmarkColor: Colors.blue,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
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
    _scrollController.dispose();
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
    // _activityForGoalController.dispose(); // Removed - not part of EBU model
    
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
  // final _activityForGoalController = TextEditingController(); // Removed - not part of EBU model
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
    _selectedTools.clear();
    
    // Clear new field controllers
    _dueDateController.clear();
    _processController.clear();
    _productTypeController.clear();
    _taskTypeController.clear();
    _taskDescriptionController.clear();
    _stakeholderTypeController.clear();
    _stakeholderDescriptionController.clear();
    _remarkController.clear();
          // _activityForGoalController.clear(); // Removed - not part of EBU model
    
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
      // _activityForGoalController.text = entry.activityForGoal ?? ''; // Removed - not part of EBU model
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
      // _activityForGoalController.clear(); // Removed - not part of EBU model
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
                      return PremiumDropdown<String>(
                        value: _selectedClientId,
                        labelText: 'Client',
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
                  inputFormatters: [UppercaseTextFormatter()],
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
                  inputFormatters: [UppercaseTextFormatter()],
                ),
                const SizedBox(height: 16),
                
                // Task Type
                TextFormField(
                  controller: _taskTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Task Type',
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [UppercaseTextFormatter()],
                ),
                const SizedBox(height: 16),
                
                // Task Description
                TextFormField(
                  controller: _taskDescriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Task Description',
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [
                    UppercaseTextFormatter(),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Task Medium dropdown
                PremiumDropdown<String>(
                  value: _selectedTaskMedium,
                  labelText: 'Task Medium',
                  items: const [
                    DropdownMenuItem(value: 'ONLINE', child: Text('ONLINE')),
                    DropdownMenuItem(value: 'OFFLINE', child: Text('OFFLINE')),
                    DropdownMenuItem(value: 'TELE', child: Text('TELE')),
                    DropdownMenuItem(value: 'HYBRID', child: Text('HYBRID')),
                  ],
                  onChanged: (v) {
                    setState(() {
                      _selectedTaskMedium = v;
                      _selectedTaskSubcategory = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Tools Used (Multiple Selection) - Compact
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        child: Text(
                          'Tools Used',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            'Tracker',
                            'Presentation',
                            'Mannequin',
                            'Story',
                            'Script',
                            'Calculator',
                            'Combination',
                            'Other',
                          ].map((tool) => _buildCompactToolChip(tool)).toList(),
                        ),
                      ),
                    ],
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
                  inputFormatters: [UppercaseTextFormatter()],
                ),
                const SizedBox(height: 16),
              ],
              
              // EBU specific fields
              if (!_isNca) ...[
                // Task Medium dropdown
                PremiumDropdown<String>(
                  value: _selectedTaskMedium,
                  labelText: 'Task Medium',
                  items: const [
                    DropdownMenuItem(value: 'ONLINE', child: Text('ONLINE')),
                    DropdownMenuItem(value: 'OFFLINE', child: Text('OFFLINE')),
                    DropdownMenuItem(value: 'TELE', child: Text('TELE')),
                    DropdownMenuItem(value: 'HYBRID', child: Text('HYBRID')),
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
                PremiumDropdown<String>(
                  value: _selectedTaskSubcategory,
                  labelText: 'Task Sub-Type',
                  items: _subcategoryItemsFor(_selectedTaskMedium),
                  onChanged: (v) => setState(() => _selectedTaskSubcategory = v),
                ),
                const SizedBox(height: 16),
                
                // Tools Used (Multiple Selection) - Compact
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                        child: Text(
                          'Tools Used',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            'Tracker',
                            'Presentation',
                            'Mannequin',
                            'Story',
                            'Script',
                            'Calculator',
                            'Combination',
                            'Other',
                          ].map((tool) => _buildCompactToolChip(tool)).toList(),
                        ),
                      ),
                    ],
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
                  inputFormatters: [UppercaseTextFormatter()],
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
                  inputFormatters: [
                    UppercaseTextFormatter(),
                  ],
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
                  PremiumDropdown<BusinessOpportunity>(
                    value: _selectedBusinessOpportunity,
                    labelText: 'Opportunity Type',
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
                PremiumDropdown<EbuStatus>(
                  value: _selectedStatus,
                  labelText: 'Status',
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
                PremiumDropdown<String>(
                  value: _selectedOpportunity,
                  labelText: 'Business Opportunity (Legacy)',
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
                inputFormatters: [UppercaseTextFormatter()],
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
                inputFormatters: [UppercaseTextFormatter()],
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
                    taskMedium: _selectedTaskMedium,
                    remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                    closingDate: _selectedClosingDate,
                    turnaroundTime: _turnaroundTime,
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                    toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
                  );
                  await ref.read(addNCAProvider(newNca).future);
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
                    toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
                  );
                  await ref.read(addEBUProvider(newEbu).future);
                  // Notification: EBU_CREATED
                  final clients = await ref.read(clientsProvider.future);
                  final client = clients.cast<Client?>().firstWhere(
                    (c) => c?.id == newEbu.clientId, 
                    orElse: () => null,
                  );
                  final clientName = client?.name ?? 'Unknown Client';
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
                    productType: _productController.text.isEmpty ? null : _productController.text,
                    taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                    taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                    // Removed stakeholder fields
                    taskMedium: _selectedTaskMedium,
                    remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                    closingDate: _selectedClosingDate,
                    turnaroundTime: _turnaroundTime,
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                    toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
                  );
                  await ref.read(updateNCAProvider(updatedNca).future);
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
                    toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
                  );
                  await ref.read(updateEBUProvider(updatedEbu).future);
                  // Notification: EBU_UPDATED
                  final clients = await ref.read(clientsProvider.future);
                  final client = clients.cast<Client?>().firstWhere(
                    (c) => c?.id == updatedEbu.clientId, 
                    orElse: () => null,
                  );
                  final clientName = client?.name ?? 'Unknown Client';
                  ref.read(notificationsProvider.notifier).addEbuUpdated(updatedEbu, clientName: clientName);
                }
              }
              
              if (mounted) {
                Navigator.of(context).pop();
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
          onPressed: () => context.go('/broker-diary'),
          tooltip: 'Back to Broker Diary',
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
      // EMERGENCY: Wrap body in SafeArea and SingleChildScrollView to prevent overflow
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F7FB), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: UniversalOriginalWrapper.dashboard(
          scrollController: _scrollController,
          child: SafeArea(
            child: Column(
              children: [
                // Voice status display
                VoiceStatusDisplay(),
                
                // Tab content
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: MediaQuery.of(context).size.height - 
                                  MediaQuery.of(context).padding.top - 
                                  kToolbarHeight - 
                                  kBottomNavigationBarHeight - 100, // Account for voice status
                      ),
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          _buildNcaTab(),
                          _buildEbuTab(),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          setState(() {
            _isNca = _tabController.index == 0;
          });
          _showAddEntryDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('NEW'),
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
                'Add your first Prospect entry to start tracking',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        );
      }

      // EMERGENCY: Limit entries to prevent freezing
      final limitedEntries = ncaEntries.take(50).toList();
      
      // Sort by date (most recent first) - optimized
      final sortedEntries = List<NCA>.from(limitedEntries)
        ..sort((a, b) => b.date.compareTo(a.date));

      // Pre-compute client map for O(1) lookup
      final clientMap = clientsAsync.when(
        data: (clients) => {for (var client in clients) client.id: client.name},
        loading: () => <String, String>{},
        error: (_, __) => <String, String>{},
      );

      return Column(
        children: [
          // EMERGENCY: Simplified grid to prevent freezing
          Expanded(
            child: sortedEntries.isEmpty 
              ? const Center(child: Text('No entries found'))
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 1.7, // width : height ratio
                  ),
                  itemCount: sortedEntries.length,
                  cacheExtent: 500,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: true,
                  addSemanticIndexes: false,
                  itemBuilder: (context, index) {
                    final entry = sortedEntries[index];
                    return _buildModernNcaCard(entry, clientMap, index);
                  },
                ),
          ),

          // EMERGENCY: Fixed table view with proper overflow handling
          ExpansionTile(
            title: const Text('Table View'),
            initiallyExpanded: false,
            children: [
              Container(
                height: 250, // EMERGENCY: Further reduced height to prevent overflow
                padding: const EdgeInsets.all(8.0),
                child: _buildOptimizedNcaDataTable(sortedEntries, clientMap),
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

Future<void> _convertNcaToClient(BuildContext context, NCA nca) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Convert to Client'),
      content: Text('Do you really want to convert "${nca.prospectName ?? 'prospect'}" to a client?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Convert', style: TextStyle(color: Colors.white)), style: ElevatedButton.styleFrom(backgroundColor: Colors.green)),
      ],
    ),
  );
  if (confirm != true) return;
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    final supabase = container.read(supabaseDataServiceProvider);
    
    // Check if a client with the same name already exists
    final prospectName = nca.prospectName ?? 'Prospect';
    final allClients = await supabase.getClients();
    final existingClient = allClients.firstWhere(
      (client) => client.name.trim().toLowerCase() == prospectName.trim().toLowerCase(),
      orElse: () => Client(
        id: '',
        name: '',
        age: 0,
        riskProfile: 'moderate',
        netWorthHistory: const [],
        events: const [],
        tasks: const [],
        assignedMfdUserId: null,
      ),
    );
    
    String clientId;
    if (existingClient.id.isNotEmpty) {
      // Use existing client
      print('DEBUG: Found existing client ${existingClient.id} with name "$prospectName", reusing it');
      clientId = existingClient.id;
    } else {
      // Create new client only if it doesn't exist
      final newClient = Client(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: prospectName,
        age: 0,
        riskProfile: 'moderate',
        netWorthHistory: const [],
        events: const [],
        tasks: const [],
        assignedMfdUserId: null,
      );
      await supabase.addClient(newClient);
      clientId = newClient.id;
      print('DEBUG: Created new client ${clientId} for prospect "$prospectName"');
    }
    
    // Update NCA with conversionDate to mark it as converted (this filters it out)
    final updated = nca.copyWith(
      clientId: clientId,
      conversionDate: DateTime.now(),
      status: NcaStatus.closedBySelf,
    );
    await supabase.updateNCAEntry(updated);
    container.invalidate(ncaEntriesProvider);
    container.invalidate(clientsProvider);
    container.invalidate(ncaBySelectedDateProvider);
    
    // Wait and refresh
    await Future.delayed(const Duration(milliseconds: 500));
    await container.refresh(ncaEntriesProvider.future);
    await container.refresh(clientsProvider.future);
    container.refresh(ncaBySelectedDateProvider);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Converted prospect to client')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error converting: $e')),
    );
  }
}

Future<void> _markNcaFollowUp(BuildContext context, NCA nca) async {
  try {
    final container = ProviderScope.containerOf(context, listen: false);
    final supabase = container.read(supabaseDataServiceProvider);
    final updated = nca.copyWith(status: NcaStatus.followup);
    await supabase.updateNCAEntry(updated);
    container.invalidate(ncaEntriesProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Marked as follow up')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error updating NCA: $e')),
    );
  }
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

      // EMERGENCY: Limit entries to prevent freezing
      final limitedEntries = ebuEntries.take(50).toList();
      
      // Sort by date (most recent first) - optimized
      final sortedEntries = List<EBU>.from(limitedEntries)
        ..sort((a, b) => b.date.compareTo(a.date));

      // Pre-compute client map for O(1) lookup
      final clientMap = clientsAsync.when(
        data: (clients) => {for (var client in clients) client.id: client.name},
        loading: () => <String, String>{},
        error: (_, __) => <String, String>{},
      );

      return Column(
        children: [
          // EMERGENCY: Simplified grid to prevent freezing
          Expanded(
            child: sortedEntries.isEmpty 
              ? const Center(child: Text('No entries found'))
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 20,
                    childAspectRatio: 1.7, // width : height ratio
                  ),
                  itemCount: sortedEntries.length,
                  cacheExtent: 500,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: true,
                  addSemanticIndexes: false,
                  itemBuilder: (context, index) {
                    final entry = sortedEntries[index];
                    return _buildModernEbuCard(entry, clientMap, index);
                  },
                ),
          ),

          // EMERGENCY: Fixed table view with proper overflow handling
          ExpansionTile(
            title: const Text('Table View'),
            initiallyExpanded: false,
            children: [
              Container(
                height: 300, // EMERGENCY: Reduced height to prevent overflow
                padding: const EdgeInsets.all(8.0),
                child: _buildOptimizedEbuDataTable(sortedEntries, clientMap),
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

Widget _buildOptimizedEbuDataTable(List<EBU> sortedEntries, Map<String, String> clientMap) {
  // EMERGENCY: Limit to 20 rows to prevent overflow
  final displayEntries = sortedEntries.take(20).toList();
  
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        columnSpacing: 10, // EMERGENCY: Reduced spacing
        headingRowColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        columns: const [
          DataColumn(label: Text('Sr.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Task', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        ],
        rows: displayEntries.asMap().entries.map((entry) {
          final index = entry.key;
          final ebuEntry = entry.value;
          
          // Use pre-computed client map for O(1) lookup
          final clientName = clientMap[ebuEntry.clientId] ?? 'Unknown';
          
          return DataRow(
            cells: [
              DataCell(Text('${index + 1}', style: const TextStyle(fontSize: 12))),
              DataCell(Text(DateFormat('dd/MM/yy').format(ebuEntry.date), style: const TextStyle(fontSize: 12))),
              DataCell(Text(clientName, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(Text(ebuEntry.taskType ?? 'N/A', style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(Text(_formatAmount(ebuEntry.amount), style: const TextStyle(fontSize: 12))),
              DataCell(
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getStatusColor(ebuEntry.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getStatusText(ebuEntry.status),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getStatusColor(ebuEntry.status),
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
                      icon: const Icon(Icons.edit, size: 16),
                      onPressed: () => _showEditEntryDialog(ebuEntry),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                      onPressed: () => _showDeleteConfirmation(ebuEntry, false),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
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
                      color: (isNca ? Colors.green : Colors.blue).withOpacity(0.2),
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

            // Action buttons (NCA Updates)
            if (isNca) Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Convert to Client - Green
                TextButton.icon(
                  onPressed: () => _convertNcaToClient(context, entry),
                  icon: const Icon(Icons.check_circle, color: Colors.white, size: 16),
                  label: const Text('Convert', style: TextStyle(color: Colors.white, fontSize: 12)),
                  style: TextButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                ),
                const SizedBox(width: 8),
                // Follow up - Yellow
                TextButton.icon(
                  onPressed: () => _markNcaFollowUp(context, entry),
                  icon: const Icon(Icons.schedule, color: Colors.black, size: 16),
                  label: const Text('Follow up', style: TextStyle(color: Colors.black, fontSize: 12)),
                  style: TextButton.styleFrom(backgroundColor: Colors.yellow.shade400, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
                ),
                const SizedBox(width: 8),
                // Delete - Red
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(entry, isNca),
                  icon: const Icon(Icons.delete, color: Colors.white, size: 16),
                  label: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12)),
                  style: TextButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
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
                await ref.read(deleteNCAProvider(entry.id).future);
              } else {
                await ref.read(deleteEBUProvider(entry.id).future);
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

Widget _buildModernNcaCard(NCA entry, Map<String, String> clientMap, int index) {
  final clientName = clientMap[entry.clientId] ?? entry.prospectName ?? 'Unknown';
  final dateStr = DateFormat('MMM dd').format(entry.date);
  
  // Color scheme rotation
  final colors = [
    const Color(0xFF3666F2), // blue
    const Color(0xFFFFDA3C), // yellow
    const Color(0xFF1C1C1E), // dark
    const Color(0xFFE9EEF7), // light gray
  ];
  final bgColor = colors[index % colors.length];
  final textColor = (bgColor.computeLuminance() < 0.5) ? Colors.white : const Color(0xFF1C1C1E);
  
  return Container(
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 25,
          spreadRadius: -5,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateStr,
          style: TextStyle(
            color: textColor.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          clientName,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'SF Pro Display',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const Spacer(),
        Text(
          _formatAmount(entry.amount),
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            fontFamily: 'SF Pro Display',
          ),
        ),
        if (entry.remark?.isNotEmpty == true) ...[
          const SizedBox(height: 8),
          Text(
            entry.remark!,
            style: TextStyle(
              color: textColor.withOpacity(0.7),
              fontSize: 12,
              fontFamily: 'SF Pro Display',
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    ),
  );
}

Widget _buildSimpleNcaCard(NCA entry, Map<String, String> clientMap) {
  final clientName = clientMap[entry.clientId] ?? 'Unknown';
  
  return Card(
    margin: const EdgeInsets.all(2),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            clientName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            _formatAmount(entry.amount),
            style: const TextStyle(fontSize: 14, color: Colors.green),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('MM/dd/yy').format(entry.date),
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}

Widget _buildOptimizedNcaCard(NCA entry, Map<String, String> clientMap) {
  final clientName = clientMap[entry.clientId] ?? 'Unknown';
  
  return Card(
    margin: const EdgeInsets.all(4),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            clientName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _formatAmount(entry.amount),
            style: const TextStyle(fontSize: 16, color: Colors.green),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM dd, yyyy').format(entry.date),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (entry.remark?.isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              entry.remark!,
              style: const TextStyle(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    ),
  );
}

Widget _buildOptimizedNcaDataTable(List<NCA> sortedEntries, Map<String, String> clientMap) {
  // EMERGENCY: Limit to 20 rows to prevent overflow
  final displayEntries = sortedEntries.take(20).toList();
  
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        columnSpacing: 12, // EMERGENCY: Reduced spacing
        headingRowColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        columns: const [
          DataColumn(label: Text('Sr.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Client', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Task', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Remark', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
        ],
        rows: displayEntries.asMap().entries.map((entry) {
          final index = entry.key;
          final ncaEntry = entry.value;
          
          // Use pre-computed client map for O(1) lookup
          final clientName = clientMap[ncaEntry.clientId] ?? 'Unknown';
          
          return DataRow(
            cells: [
              DataCell(Text('${index + 1}', style: const TextStyle(fontSize: 12))),
              DataCell(Text(DateFormat('dd/MM/yy').format(ncaEntry.date), style: const TextStyle(fontSize: 12))),
              DataCell(Text(clientName, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(Text(ncaEntry.taskType ?? 'N/A', style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(Text(_formatAmount(ncaEntry.amount), style: const TextStyle(fontSize: 12))),
              DataCell(Text(ncaEntry.remark ?? ncaEntry.notes ?? 'N/A', style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Convert
                    TextButton(
                      onPressed: () => _convertNcaToClient(context, ncaEntry),
                      style: TextButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0, 0)),
                      child: const Text('Convert', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                    const SizedBox(width: 6),
                    // Follow up
                    TextButton(
                      onPressed: () => _markNcaFollowUp(context, ncaEntry),
                      style: TextButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0, 0)),
                      child: const Text('Follow up', style: TextStyle(color: Colors.black, fontSize: 11)),
                    ),
                    const SizedBox(width: 6),
                    // Delete
                    TextButton(
                      onPressed: () => _showDeleteConfirmation(ncaEntry, true),
                      style: TextButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0, 0)),
                      child: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ],
          );
        }).toList(),
      ),
    ),
  );
}

Widget _buildModernEbuCard(EBU entry, Map<String, String> clientMap, int index) {
  final clientName = clientMap[entry.clientId] ?? 'Unknown';
  final dateStr = DateFormat('MMM dd').format(entry.date);
  
  // Color scheme rotation
  final colors = [
    const Color(0xFF3666F2), // blue
    const Color(0xFFFFDA3C), // yellow
    const Color(0xFF1C1C1E), // dark
    const Color(0xFFE9EEF7), // light gray
  ];
  final bgColor = colors[index % colors.length];
  final textColor = (bgColor.computeLuminance() < 0.5) ? Colors.white : const Color(0xFF1C1C1E);
  
  return Container(
    decoration: BoxDecoration(
      color: bgColor,
      borderRadius: BorderRadius.circular(28),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 25,
          spreadRadius: -5,
          offset: const Offset(0, 10),
        ),
      ],
    ),
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateStr,
          style: TextStyle(
            color: textColor.withOpacity(0.8),
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'SF Pro Display',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          clientName,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'SF Pro Display',
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const Spacer(),
        Text(
          _formatAmount(entry.amount),
          style: TextStyle(
            color: textColor,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            fontFamily: 'SF Pro Display',
          ),
        ),
        if (entry.businessOpportunityOpened == true) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: textColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'BO',
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontFamily: 'SF Pro Display',
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

Widget _buildSimpleEbuCard(EBU entry, Map<String, String> clientMap) {
  final clientName = clientMap[entry.clientId] ?? 'Unknown';
  
  return Card(
    margin: const EdgeInsets.all(2),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            clientName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            _formatAmount(entry.amount),
            style: const TextStyle(fontSize: 14, color: Colors.green),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('MM/dd/yy').format(entry.date),
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
          if (entry.businessOpportunityOpened == true) ...[
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: const Text(
                'BO',
                style: TextStyle(fontSize: 8, color: Colors.blue),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

Widget _buildOptimizedEbuCard(EBU entry, Map<String, String> clientMap) {
  final clientName = clientMap[entry.clientId] ?? 'Unknown';
  
  return Card(
    margin: const EdgeInsets.all(4),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            clientName,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _formatAmount(entry.amount),
            style: const TextStyle(fontSize: 16, color: Colors.green),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('MMM dd, yyyy').format(entry.date),
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (entry.remark?.isNotEmpty == true) ...[
            const SizedBox(height: 4),
            Text(
              entry.remark!,
              style: const TextStyle(fontSize: 12),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (entry.businessOpportunityOpened == true) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Business Opportunity',
                style: TextStyle(fontSize: 10, color: Colors.blue),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
}