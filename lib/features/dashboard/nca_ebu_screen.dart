import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class NcaEbuScreen extends ConsumerStatefulWidget {
  const NcaEbuScreen({super.key});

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _productController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showAddEntryDialog() {
    _amountController.clear();
    _productController.clear();
    _notesController.clear();
    _selectedDate = DateTime.now();
    _selectedClientId = null;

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
              
              // Amount
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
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
              
              // Product
              TextFormField(
                controller: _productController,
                decoration: const InputDecoration(
                  labelText: 'Product (Optional)',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., Mutual Fund, Insurance, etc.',
                ),
              ),
              const SizedBox(height: 16),
              
              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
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
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  );
                  await firestoreService.addEBUEntry(newEbu);
                }
              } else {
                // Update existing entry
                if (_isNca) {
                  final updatedNca = entry.copyWith(
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  );
                  await firestoreService.updateNCAEntry(updatedNca);
                } else {
                  final updatedEbu = entry.copyWith(
                    clientId: _selectedClientId!,
                    date: _selectedDate!,
                    amount: double.parse(_amountController.text),
                    product: _productController.text.isEmpty ? null : _productController.text,
                    notes: _notesController.text.isEmpty ? null : _notesController.text,
                  );
                  await firestoreService.updateEBUEntry(updatedEbu);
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

  Widget _buildNcaTab() {
    final ncaAsync = ref.watch(ncaEntriesProvider);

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

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sortedEntries.length,
          itemBuilder: (context, index) {
            final entry = sortedEntries[index];
            return _buildEntryCard(entry, true);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildEbuTab() {
    final ebuAsync = ref.watch(ebuEntriesProvider);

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

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: sortedEntries.length,
          itemBuilder: (context, index) {
            final entry = sortedEntries[index];
            return _buildEntryCard(entry, false);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildEntryCard(dynamic entry, bool isNca) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isNca ? Colors.green : Colors.blue,
          child: Icon(
            isNca ? Icons.person_add : Icons.business,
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
                  Icons.attach_money,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  '₹${NumberFormat('#,##,###').format(entry.amount)}',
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
              setState(() {
                _isNca = isNca;
              });
              _showEditEntryDialog(entry);
            } else if (value == 'delete') {
              _showDeleteConfirmation(entry, isNca);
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
            onPressed: () async {
              final firestoreService = ref.read(firestoreServiceProvider);
              
              if (isNca) {
                await firestoreService.deleteNCAEntry(entry.id);
              } else {
                await firestoreService.deleteEBUEntry(entry.id);
              }
              
              if (mounted) {
                Navigator.of(context).pop();
                ref.invalidate(ncaEntriesProvider);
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