import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';

class NcaEbuDialog extends ConsumerStatefulWidget {
  final dynamic entry;
  final bool isNca;
  final Function? onSave;

  const NcaEbuDialog({
    super.key,
    this.entry,
    required this.isNca,
    this.onSave,
  });

  @override
  ConsumerState<NcaEbuDialog> createState() => _NcaEbuDialogState();
}

class _NcaEbuDialogState extends ConsumerState<NcaEbuDialog> {
  final _formKey = GlobalKey<FormState>();
  
  // Common form controllers
  final _amountController = TextEditingController();
  final _processController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  final _taskMediumController = TextEditingController();
  final _remarkController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  
  // EBU specific controllers
  final _taskSubTypeController = TextEditingController();
  
  // State variables
  String? _selectedClientId;
  DateTime? _selectedDate;
  DateTime? _selectedDueDate;
  DateTime? _selectedClosingDate;
  int? _turnaroundTime;
  
  // EBU specific state
  BusinessOpportunity _selectedBusinessOpportunity = BusinessOpportunity.none;
  bool _businessOpportunityOpened = false;
  String? _selectedTaskMedium;
  String? _selectedTaskSubcategory;
  EbuStatus? _selectedStatus;
  String? _selectedOpportunity;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    
    // Populate form if editing
    if (widget.entry != null) {
      _populateForm();
    }
  }
  
  @override
  void dispose() {
    _amountController.dispose();
    _processController.dispose();
    _taskTypeController.dispose();
    _taskDescriptionController.dispose();
    _taskMediumController.dispose();
    _remarkController.dispose();
    _productController.dispose();
    _notesController.dispose();
    _taskSubTypeController.dispose();
    super.dispose();
  }
  
  void _populateForm() {
    final entry = widget.entry;
    
    // Common fields
    _selectedClientId = entry.clientId;
    _amountController.text = entry.amount.toString();
    _processController.text = entry.process ?? '';
    _taskTypeController.text = entry.taskType ?? '';
    _taskDescriptionController.text = entry.taskDescription ?? '';
    _taskMediumController.text = entry.taskMedium ?? '';
    _remarkController.text = entry.remark ?? '';
    _productController.text = entry.product ?? '';
    _notesController.text = entry.notes ?? '';
    _selectedDate = entry.date;
    _selectedDueDate = entry.dueDate;
    _selectedClosingDate = entry.closingDate;
    _turnaroundTime = entry.turnaroundTime;
    
    // EBU specific fields
    if (!widget.isNca && entry is EBU) {
      _selectedTaskMedium = entry.taskMedium;
      _selectedTaskSubcategory = entry.taskSubType;
      _taskSubTypeController.text = entry.taskSubType ?? '';
      _businessOpportunityOpened = entry.businessOpportunityOpened ?? false;
      _selectedBusinessOpportunity = entry.businessOpportunityType ?? BusinessOpportunity.none;
      _selectedStatus = entry.status;
      _selectedOpportunity = entry.product;
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.entry == null 
                    ? 'Add ${widget.isNca ? "NCA" : "EBU"} Entry' 
                    : 'Edit ${widget.isNca ? "NCA" : "EBU"} Entry',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Main content in rows
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left column
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Client dropdown - moved to top as requested
                                  clientsAsync.when(
                                    data: (clients) {
                                      return DropdownButtonFormField<String>(
                                        decoration: const InputDecoration(
                                          labelText: 'Client Name',
                                          border: OutlineInputBorder(),
                                        ),
                                        value: _selectedClientId,
                                        items: clients.map((client) {
                                          return DropdownMenuItem<String>(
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
                                    error: (_, __) => const Text('Error loading clients'),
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
                                  
                                  // Product Type (NCA only)
                                  if (widget.isNca)
                                    TextFormField(
                                      controller: _productController,
                                      decoration: const InputDecoration(
                                        labelText: 'Product Type',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  if (widget.isNca)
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
                                    maxLines: 2,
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
                                  
                                  // Task Sub-Type (EBU only)
                                  if (!widget.isNca)
                                    TextFormField(
                                      controller: _taskSubTypeController,
                                      decoration: const InputDecoration(
                                        labelText: 'Task Sub-Type',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                  if (!widget.isNca)
                                    const SizedBox(height: 16),
                                  
                                  // Amount
                                  TextFormField(
                                    controller: _amountController,
                                    decoration: const InputDecoration(
                                      labelText: 'Amount',
                                      prefixText: '₹',
                                      border: OutlineInputBorder(),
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
                                ],
                              ),
                            ),
                            const SizedBox(width: 24),
                            
                            // Right column
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Remark
                                  TextFormField(
                                    controller: _remarkController,
                                    decoration: const InputDecoration(
                                      labelText: 'Remark',
                                      border: OutlineInputBorder(),
                                    ),
                                    maxLines: 2,
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  // Date picker - FIRST date field as requested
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
                                  
                                  // Due Date - SECOND date field as requested
                                  InkWell(
                                    onTap: () async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 7)),
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime(2030),
                                      );
                                      if (date != null) {
                                        setState(() {
                                          _selectedDueDate = date;
                                        });
                                      }
                                    },
                                    child: InputDecorator(
                                      decoration: const InputDecoration(
                                        labelText: 'Due Date',
                                        border: OutlineInputBorder(),
                                      ),
                                      child: Text(
                                        _selectedDueDate != null
                                            ? DateFormat('MMM dd, yyyy').format(_selectedDueDate!)
                                            : 'Select Due Date',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  
                                  // Closing Date - THIRD date field as requested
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
                                  
                                  // TAT (Turn Around Time) - FOURTH date field as requested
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
                                  
                                  if (!widget.isNca) ...[
                                    const SizedBox(height: 16),
                                    // Business Opportunity (EBU only)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: SwitchListTile(
                                            title: const Text('Business Opportunity'),
                                            value: _businessOpportunityOpened,
                                            onChanged: (value) {
                                              setState(() {
                                                _businessOpportunityOpened = value;
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    if (_businessOpportunityOpened) ...[
                                      const SizedBox(height: 8),
                                      // Opportunity Type (EBU only)
                                      DropdownButtonFormField<BusinessOpportunity>(
                                        decoration: const InputDecoration(
                                          labelText: 'Opportunity Type',
                                          border: OutlineInputBorder(),
                                        ),
                                        value: _selectedBusinessOpportunity,
                                        items: BusinessOpportunity.values.map((type) {
                                          return DropdownMenuItem<BusinessOpportunity>(
                                            value: type,
                                            child: Text(_getBusinessOpportunityLabel(type)),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          if (value != null) {
                                            setState(() {
                                              _selectedBusinessOpportunity = value;
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                    
                                    const SizedBox(height: 16),
                                    // Status (EBU only)
                                    DropdownButtonFormField<EbuStatus>(
                                      decoration: const InputDecoration(
                                        labelText: 'Status',
                                        border: OutlineInputBorder(),
                                      ),
                                      value: _selectedStatus,
                                      items: EbuStatus.values.map((status) {
                                        return DropdownMenuItem<EbuStatus>(
                                          value: status,
                                          child: Text(_getEbuStatusLabel(status)),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedStatus = value;
                                        });
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Notes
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
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _saveEntry,
                    child: Text(widget.entry == null ? 'Add' : 'Update'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  String _getBusinessOpportunityLabel(BusinessOpportunity type) {
    switch (type) {
      case BusinessOpportunity.none:
        return 'None';
      case BusinessOpportunity.newDemat:
        return 'New Demat';
      case BusinessOpportunity.sip:
        return 'SIP';
      case BusinessOpportunity.lumpsum:
        return 'Lumpsum';
      case BusinessOpportunity.swp:
        return 'SWP';
      case BusinessOpportunity.term:
        return 'Term';
      case BusinessOpportunity.mediclaim:
        return 'Mediclaim';
      case BusinessOpportunity.referrals:
        return 'Referrals';
      case BusinessOpportunity.other:
        return 'Other';
    }
  }
  
  String _getEbuStatusLabel(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return 'Follow Up';
      case EbuStatus.closedBySelf:
        return 'Closed By Self';
      case EbuStatus.closedByOther:
        return 'Closed By Other';
      case EbuStatus.cancelled:
        return 'Cancelled';
    }
  }
  
  void _saveEntry() async {
    if (_formKey.currentState!.validate() && _selectedDate != null && _selectedClientId != null) {
      final firestoreService = ref.read(firestoreServiceProvider);
      
      try {
        if (widget.isNca) {
          if (widget.entry == null) {
            // Add new NCA entry
            final newNca = NCA(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.parse(_amountController.text),
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              productType: _productController.text.isEmpty ? null : _productController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              turnaroundTime: _turnaroundTime,
              product: _productController.text.isEmpty ? null : _productController.text,
              notes: _notesController.text.isEmpty ? null : _notesController.text,
            );
            
            await firestoreService.addNCAEntry(newNca);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('NCA entry added successfully')),
            );
          } else {
            // Update existing NCA entry
            final updatedNca = (widget.entry as NCA).copyWith(
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.parse(_amountController.text),
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              productType: _productController.text.isEmpty ? null : _productController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              turnaroundTime: _turnaroundTime,
              product: _productController.text.isEmpty ? null : _productController.text,
              notes: _notesController.text.isEmpty ? null : _notesController.text,
            );
            
            await firestoreService.updateNCAEntry(updatedNca);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('NCA entry updated successfully')),
            );
          }
          
          // Refresh NCA entries
          ref.invalidate(ncaEntriesProvider);
        } else {
          // EBU logic
          if (widget.entry == null) {
            // Add new EBU entry
            final newEbu = EBU(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.parse(_amountController.text),
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
              taskSubType: _taskSubTypeController.text.isEmpty ? null : _taskSubTypeController.text,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              businessOpportunityOpened: _businessOpportunityOpened,
              businessOpportunityType: _selectedBusinessOpportunity,
              status: _selectedStatus,
              product: _productController.text.isEmpty ? null : _productController.text,
              notes: _notesController.text.isEmpty ? null : _notesController.text,
            );
            
            await firestoreService.addEBUEntry(newEbu);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('EBU entry added successfully')),
            );
          } else {
            // Update existing EBU entry
            final updatedEbu = (widget.entry as EBU).copyWith(
              clientId: _selectedClientId!,
              date: _selectedDate!,
              amount: double.parse(_amountController.text),
              month: DateFormat('MMM').format(_selectedDate!),
              process: _processController.text.isEmpty ? null : _processController.text,
              taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
              taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
              taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
              taskSubType: _taskSubTypeController.text.isEmpty ? null : _taskSubTypeController.text,
              remark: _remarkController.text.isEmpty ? null : _remarkController.text,
              dueDate: _selectedDueDate,
              closingDate: _selectedClosingDate,
              businessOpportunityOpened: _businessOpportunityOpened,
              businessOpportunityType: _selectedBusinessOpportunity,
              status: _selectedStatus,
              product: _productController.text.isEmpty ? null : _productController.text,
              notes: _notesController.text.isEmpty ? null : _notesController.text,
            );
            
            await firestoreService.updateEBUEntry(updatedEbu);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('EBU entry updated successfully')),
            );
          }
          
          // Refresh EBU entries
          ref.invalidate(ebuEntriesProvider);
        }
        
        // Call onSave callback if provided
        if (widget.onSave != null) {
          widget.onSave!();
        }
        
        // Close dialog
        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}