import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';

class NcaEbuScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  const NcaEbuScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<NcaEbuScreen> createState() => _NcaEbuScreenState();
}

class _NcaEbuScreenState extends ConsumerState<NcaEbuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Selected entry for form view
  dynamic _selectedEntry;
  bool _isCreatingNew = false;
  
  // Form controllers
  final _clientIdController = TextEditingController();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  final _remarkController = TextEditingController();
  
  // Date selection
  DateTime _selectedDate = DateTime.now();
  DateTime? _selectedDueDate;
  DateTime? _selectedClosingDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex.clamp(0, 1));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _clientIdController.dispose();
    _amountController.dispose();
    _productController.dispose();
    _notesController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _clientIdController.clear();
    _amountController.clear();
    _productController.clear();
    _notesController.clear();
    _remarkController.clear();
    _selectedDate = DateTime.now();
    _selectedDueDate = null;
    _selectedClosingDate = null;
  }

  void _populateForm(dynamic entry) {
    if (entry == null) {
      _clearForm();
      return;
    }
    
    _clientIdController.text = entry.clientId;
    _amountController.text = entry.amount.toString();
    _productController.text = entry.product ?? '';
    _notesController.text = entry.notes ?? '';
    _remarkController.text = entry.remark ?? '';
    _selectedDate = entry.date;
    _selectedDueDate = entry.dueDate;
    _selectedClosingDate = entry.closingDate;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NCA & EBU Tracking'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'NCA'),
            Tab(text: 'EBU'),
          ],
        ),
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
            _selectedEntry = null;
            _isCreatingNew = true;
            _clearForm();
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildNcaTab() {
    final ncaAsync = ref.watch(ncaEntriesProvider);

    return ncaAsync.when(
      data: (ncaEntries) {
        if (ncaEntries.isEmpty && !_isCreatingNew) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No NCA entries yet'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add Prospect Entry'),
                  onPressed: () {
                    setState(() {
                      _selectedEntry = null;
                      _isCreatingNew = true;
                      _clearForm();
                    });
                  },
                ),
              ],
            ),
          );
        }

        final sortedEntries = List<NCA>.from(ncaEntries)
          ..sort((a, b) => b.date.compareTo(a.date));

        return _buildPanelView(
          entries: sortedEntries,
          isNca: true,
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
        if (ebuEntries.isEmpty && !_isCreatingNew) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No EBU entries yet'),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Add EBU Entry'),
                  onPressed: () {
                    setState(() {
                      _selectedEntry = null;
                      _isCreatingNew = true;
                      _clearForm();
                    });
                  },
                ),
              ],
            ),
          );
        }

        final sortedEntries = List<EBU>.from(ebuEntries)
          ..sort((a, b) => b.date.compareTo(a.date));

        return _buildPanelView(
          entries: sortedEntries,
          isNca: false,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Error: $error'),
      ),
    );
  }

  Widget _buildPanelView({required List<dynamic> entries, required bool isNca}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side: Entry list
        Expanded(
          flex: 2,
          child: Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${isNca ? "NCA" : "EBU"} Entries (${entries.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Entry'),
                        onPressed: () {
                          setState(() {
                            _selectedEntry = null;
                            _isCreatingNew = true;
                            _clearForm();
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: _isCreatingNew && entries.isEmpty
                      ? const Center(child: Text('Create your first entry using the form on the right'))
                      : ListView.builder(
                          itemCount: entries.length,
                          itemBuilder: (context, index) {
                            final item = entries[index];
                            final isSelected = _selectedEntry == item;
                            
                            // Get client name from the client provider
                            final clientAsync = ref.watch(selectedClientProvider(item.clientId));
                            String clientName = 'Loading...';
                            
                            if (clientAsync != null) {
                              clientName = clientAsync.name;
                            }
                            
                            final dateFormat = DateFormat('dd MMM yyyy');
                            final currencyFormat = NumberFormat('#,##,###');
                            
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
                              child: ListTile(
                                title: Text(
                                  clientName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('₹${currencyFormat.format(item.amount)} • ${item.product ?? 'N/A'}'),
                                    Text('Date: ${dateFormat.format(item.date)}'),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 20),
                                      tooltip: 'Edit',
                                      onPressed: () {
                                        setState(() {
                                          _selectedEntry = item;
                                          _isCreatingNew = false;
                                          _populateForm(item);
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, size: 20),
                                      tooltip: 'Delete',
                                      onPressed: () => _showDeleteConfirmation(item, isNca),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  setState(() {
                                    _selectedEntry = item;
                                    _isCreatingNew = false;
                                    _populateForm(item);
                                  });
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        
        // Right side: Form
        Expanded(
          flex: 3,
          child: Card(
            margin: const EdgeInsets.all(16),
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isCreatingNew 
                        ? 'Create New ${isNca ? "NCA" : "EBU"} Entry' 
                        : 'Edit ${isNca ? "NCA" : "EBU"} Entry',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildEntryForm(isNca),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _selectedEntry = null;
                            _isCreatingNew = false;
                            _clearForm();
                          });
                        },
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: () => _saveEntry(isNca),
                        child: Text(_isCreatingNew ? 'Create' : 'Update'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEntryForm(bool isNca) {
    // Get clients for dropdown
    final clientsAsync = ref.watch(clientsProvider);
    List<Client> clients = [];
    
    if (clientsAsync is AsyncData && clientsAsync.value != null) {
      clients = clientsAsync.value ?? [];
    }
    
    return Form(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Client dropdown
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Client',
              border: OutlineInputBorder(),
            ),
            value: clients.any((c) => c.id == _clientIdController.text) ? _clientIdController.text : null,
            items: clients.map((client) {
              return DropdownMenuItem<String>(
                value: client.id,
                child: Text(client.name),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _clientIdController.text = value;
                });
              }
            },
          ),
          const SizedBox(height: 16),
          
          // Amount field
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          
          // Product field
          TextFormField(
            controller: _productController,
            decoration: const InputDecoration(
              labelText: 'Product',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          
          // Date row
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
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
                    child: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDueDate ?? DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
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
                    child: Text(_selectedDueDate != null 
                        ? DateFormat('dd/MM/yyyy').format(_selectedDueDate!) 
                        : 'Not set'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Closing date
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedClosingDate ?? DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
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
              child: Text(_selectedClosingDate != null 
                  ? DateFormat('dd/MM/yyyy').format(_selectedClosingDate!) 
                  : 'Not set'),
            ),
          ),
          const SizedBox(height: 16),
          
          // Notes field
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          
          // Remark field
          TextFormField(
            controller: _remarkController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Remarks',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  void _saveEntry(bool isNca) async {
    // Validate form
    if (_clientIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a client')),
      );
      return;
    }
    
    if (_amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an amount')),
      );
      return;
    }
    
    try {
      final amount = double.parse(_amountController.text.replaceAll(',', ''));
      final firestoreService = FirestoreService();
      
      if (isNca) {
        if (_isCreatingNew) {
          // Create new NCA
          final nca = NCA(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            clientId: _clientIdController.text,
            date: _selectedDate,
            amount: amount,
            month: DateFormat('MMM').format(_selectedDate),
            product: _productController.text.isEmpty ? null : _productController.text,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            remark: _remarkController.text.isEmpty ? null : _remarkController.text,
            dueDate: _selectedDueDate,
            closingDate: _selectedClosingDate,
          );
          
          await firestoreService.addNCAEntry(nca);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('NCA entry created successfully')),
          );
        } else {
          // Update existing NCA
          final updatedNca = (_selectedEntry as NCA).copyWith(
            clientId: _clientIdController.text,
            date: _selectedDate,
            amount: amount,
            month: DateFormat('MMM').format(_selectedDate),
            product: _productController.text.isEmpty ? null : _productController.text,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            remark: _remarkController.text.isEmpty ? null : _remarkController.text,
            dueDate: _selectedDueDate,
            closingDate: _selectedClosingDate,
          );
          
          await firestoreService.updateNCAEntry(updatedNca);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('NCA entry updated successfully')),
          );
        }
        
        // Refresh NCA entries
        ref.invalidate(ncaEntriesProvider);
      } else {
        if (_isCreatingNew) {
          // Create new EBU
          final ebu = EBU(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            clientId: _clientIdController.text,
            date: _selectedDate,
            amount: amount,
            month: DateFormat('MMM').format(_selectedDate),
            product: _productController.text.isEmpty ? null : _productController.text,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            remark: _remarkController.text.isEmpty ? null : _remarkController.text,
            dueDate: _selectedDueDate,
            closingDate: _selectedClosingDate,
          );
          
          await firestoreService.addEBUEntry(ebu);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('EBU entry created successfully')),
          );
        } else {
          // Update existing EBU
          final updatedEbu = (_selectedEntry as EBU).copyWith(
            clientId: _clientIdController.text,
            date: _selectedDate,
            amount: amount,
            month: DateFormat('MMM').format(_selectedDate),
            product: _productController.text.isEmpty ? null : _productController.text,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            remark: _remarkController.text.isEmpty ? null : _remarkController.text,
            dueDate: _selectedDueDate,
            closingDate: _selectedClosingDate,
          );
          
          await firestoreService.updateEBUEntry(updatedEbu);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('EBU entry updated successfully')),
          );
        }
        
        // Refresh EBU entries
        ref.invalidate(ebuEntriesProvider);
      }
      
      // Reset form
      setState(() {
        _selectedEntry = null;
        _isCreatingNew = false;
        _clearForm();
      });
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void _showDeleteConfirmation(dynamic entry, bool isNca) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${isNca ? "NCA" : "EBU"} Entry'),
        content: Text('Are you sure you want to delete this ${isNca ? "NCA" : "EBU"} entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              try {
                if (isNca) {
                  // Delete NCA entry
                  await FirestoreService().deleteNCAEntry(entry.id);
                  ref.invalidate(ncaEntriesProvider);
                } else {
                  // Delete EBU entry
                  await FirestoreService().deleteEBUEntry(entry.id);
                  ref.invalidate(ebuEntriesProvider);
                }
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${isNca ? "NCA" : "EBU"} entry deleted successfully')),
                );
                
                // Reset form if the deleted entry was selected
                if (_selectedEntry == entry) {
                  setState(() {
                    _selectedEntry = null;
                    _isCreatingNew = false;
                    _clearForm();
                  });
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting entry: $e')),
                );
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