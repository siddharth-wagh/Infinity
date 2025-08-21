import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/notifications.dart';
import '../../services/mock_firestore_service.dart';
import 'nca_dialog.dart';

class NcaScreen extends ConsumerStatefulWidget {
  const NcaScreen({super.key});

  @override
  ConsumerState<NcaScreen> createState() => _NcaScreenState();
}

class _NcaScreenState extends ConsumerState<NcaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedClientId;
  
  // Controllers for NCA fields
  final _rmNameController = TextEditingController();
  final _processController = TextEditingController();
  final _productTypeController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  // Stakeholder Type field removed
  // Stakeholder Description field removed
  final _remarkController = TextEditingController();
  final _taskMediumController = TextEditingController();
  
  // Additional state variables
  DateTime? _selectedClosingDate;
  int? _turnaroundTime;
  
  @override
  void dispose() {
    _amountController.dispose();
    _productController.dispose();
    _notesController.dispose();
    
    _rmNameController.dispose();
    _processController.dispose();
    _productTypeController.dispose();
    _taskTypeController.dispose();
    _taskDescriptionController.dispose();
    // Stakeholder Type field removed
    // Stakeholder Description field removed
    _remarkController.dispose();
    _taskMediumController.dispose();
    
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    // Force refresh of NCA entries when screen is first loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Make sure the mock service has properly seeded data
      final firestoreService = ref.read(firestoreServiceProvider);
      if (firestoreService is MockFirestoreService) {
        firestoreService.getNCAEntries().then((_) {
          // After ensuring data is loaded, invalidate the provider to refresh UI
          ref.invalidate(ncaEntriesProvider);
        });
      } else {
        ref.invalidate(ncaEntriesProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ncaAsync = ref.watch(ncaEntriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Client Acquisition (NCA)'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/nca-ebu-selection'),
          tooltip: 'Back to Selection',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddEntryDialog(),
            tooltip: 'Add NCA Entry',
          ),
        ],
      ),
      body: ncaAsync.when(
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
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 20,
                    headingRowColor: MaterialStateProperty.all(Theme.of(context).colorScheme.primary),
                    columns: const [
                      DataColumn(label: Text('Sr. No.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Month', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Client Name', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Process', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Product Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Type', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Description', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Task Medium', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Remark', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('Closing Date', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
                      DataColumn(label: Text('TAT', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))),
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
                        
                        return DataRow(
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(entry.month ?? DateFormat('MMM').format(entry.date))),
                            DataCell(Text(DateFormat('dd/MM/yyyy').format(entry.date))),
                            DataCell(Text(clientName)),
                            DataCell(Text(entry.process ?? 'N/A')),
                            DataCell(Text(entry.productType ?? entry.product ?? 'N/A')),
                            DataCell(Text(entry.taskType ?? 'N/A')),
                            DataCell(Text(entry.taskDescription ?? 'N/A')),
                            DataCell(Text(entry.taskMedium ?? 'N/A')),
                            DataCell(Text(entry.remark ?? entry.notes ?? 'N/A')),
                            DataCell(Text(entry.dueDate != null ? DateFormat('dd/MM/yyyy').format(entry.dueDate!) : 'N/A')),
                            DataCell(Text(entry.closingDate != null ? DateFormat('dd/MM/yyyy').format(entry.closingDate!) : 'N/A')),
                            DataCell(Text(entry.turnaroundTime?.toString() ?? 'N/A')),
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
        tooltip: 'Add NCA Entry',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEntryCard(NCA entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: const Icon(
            Icons.person_add,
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

  void _clearForm() {
    _amountController.clear();
    _productController.clear();
    _notesController.clear();
    _selectedDate = DateTime.now();
    _selectedClientId = null;
    
    // Clear NCA field controllers
    _rmNameController.clear();
    _processController.clear();
    _productTypeController.clear();
    _taskTypeController.clear();
    _taskDescriptionController.clear();
    // Stakeholder Type field removed
    // Stakeholder Description field removed
    _remarkController.clear();
    _taskMediumController.clear();
    
    // Reset additional state
    _selectedClosingDate = null;
    _turnaroundTime = null;
  }

  void _showAddEntryDialog() {
    _clearForm();
    
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: true,
        onSave: () {
          ref.invalidate(ncaEntriesProvider);
        },
      ),
      barrierDismissible: false,
    );
  }

  void _showEditEntryDialog(NCA entry) {
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: true,
        entry: entry,
        onSave: () {
          ref.invalidate(ncaEntriesProvider);
        },
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildEntryDialog({NCA? entry}) {
    return AlertDialog(
      title: Text(entry == null ? 'Add NCA Entry' : 'Edit NCA Entry'),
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
              
              // RM Name
              TextFormField(
                controller: _rmNameController,
                decoration: const InputDecoration(
                  labelText: 'RM Name',
                  border: OutlineInputBorder(),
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
              
              // Stakeholder Type
              TextFormField(
                // Stakeholder Type field removed
                decoration: const InputDecoration(
                  labelText: 'Stakeholder Type',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              
              // Stakeholder Description
              TextFormField(
                // Stakeholder Description field removed
                decoration: const InputDecoration(
                  labelText: 'Stakeholder Description',
                  border: OutlineInputBorder(),
                ),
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
                final newNca = NCA(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  clientId: _selectedClientId!,
                  date: _selectedDate!,
                  amount: double.parse(_amountController.text),
                  month: DateFormat('MMM').format(_selectedDate!),
                  // RM Name field removed
                  process: _processController.text.isEmpty ? null : _processController.text,
                  productType: _productTypeController.text.isEmpty ? null : _productTypeController.text,
                  taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                  // Stakeholder Type field removed
                  // Stakeholder Description field removed
                  taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: _selectedClosingDate,
                  turnaroundTime: _turnaroundTime,
                  product: _productController.text.isEmpty ? null : _productController.text,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                );
                await firestoreService.addNCAEntry(newNca);
              } else {
                // Update existing entry
                final updatedNca = entry.copyWith(
                  clientId: _selectedClientId!,
                  date: _selectedDate!,
                  amount: double.parse(_amountController.text),
                  month: DateFormat('MMM').format(_selectedDate!),
                  // RM Name field removed
                  process: _processController.text.isEmpty ? null : _processController.text,
                  productType: _productTypeController.text.isEmpty ? null : _productTypeController.text,
                  taskType: _taskTypeController.text.isEmpty ? null : _taskTypeController.text,
                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,
                  // Stakeholder Type field removed
                  // Stakeholder Description field removed
                  taskMedium: _taskMediumController.text.isEmpty ? null : _taskMediumController.text,
                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: _selectedClosingDate,
                  turnaroundTime: _turnaroundTime,
                  product: _productController.text.isEmpty ? null : _productController.text,
                  notes: _notesController.text.isEmpty ? null : _notesController.text,
                );
                await firestoreService.updateNCAEntry(updatedNca);
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ncaEntriesProvider);
              }
            }
          },
          child: Text(entry == null ? 'Add' : 'Update'),
        ),
      ],
    );
  }

  void _showDeleteConfirmation(NCA entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete NCA Entry'),
        content: const Text('Are you sure you want to delete this NCA entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final firestoreService = ref.read(firestoreServiceProvider);
              
              await firestoreService.deleteNCAEntry(entry.id);
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ncaEntriesProvider);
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

