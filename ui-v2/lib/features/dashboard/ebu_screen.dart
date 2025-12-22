import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/notifications.dart';
import '../../services/navigation_service.dart';
import '../../services/export_service.dart';
import '../../widgets/export_dropdown_button.dart';
import '../../widgets/editable_data_cell.dart';
import 'widgets/priority_rating_dialog.dart';

import 'nca_dialog.dart';


class EbuScreen extends ConsumerStatefulWidget {
  final String? source;
  final DateTime? initialDate;
  final String? returnRoute;
  
  const EbuScreen({super.key, this.source, this.initialDate, this.returnRoute});

  @override
  ConsumerState<EbuScreen> createState() => _EbuScreenState();
}

class _EbuScreenState extends ConsumerState<EbuScreen> {
  bool _isTableView = true; // true = table view (default), false = card view
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static const List<String> _ebuHeaders = [
    'Title',
    'Due Date',
    'Amount',
    'Status',
    'Process',
    'Notes',
  ];

  List<List<String>> _buildEbuExportRows(List<EBU> entries) {
    final dateFormatter = DateFormat('yyyy-MM-dd');
    return entries.map((entry) {
      final dueDate = entry.dueDate != null ? dateFormatter.format(entry.dueDate!) : '-';
      final status = entry.status?.name ?? 'pending';
      final process = entry.process ?? entry.taskType ?? '-';

      return [
        entry.title ?? entry.description ?? entry.clientId,
        dueDate,
        _formatCurrency(entry.amount),
        _titleCase(status.replaceAll('_', ' ')),
        _titleCase(process.replaceAll('_', ' ')),
        entry.notes ?? entry.remark ?? '-',
      ];
    }).toList();
  }

  String _formatCurrency(double? value) {
    if (value == null || value == 0) {
      return '₹0';
    }
    return _currencyFormatter.format(value);
  }

  String _titleCase(String text) {
    return text
        .split(' ')
        .where((segment) => segment.trim().isNotEmpty)
        .map((segment) => segment[0].toUpperCase() + segment.substring(1))
        .join(' ');
  }
  
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  final _dueDateCtrl = TextEditingController();
  DateTime? _selectedDate;
  DateTime? _selectedDueDate;
  String? _selectedClientId;
  
  // Controllers for EBU fields
  final _processController = TextEditingController();
  final _taskTypeController = TextEditingController();
  final _taskDescriptionController = TextEditingController();
  final _remarkController = TextEditingController();
  
  // EBU-specific fields
  String? _selectedTaskMedium; // Online, Offline, Tele, Hybrid
  String? _selectedTaskSubcategory; // dependent on medium
  DateTime? _selectedClosingDate;
  bool _businessOpportunityOpened = false;
  BusinessOpportunity? _selectedBusinessOpportunity = BusinessOpportunity.none;
  EbuStatus? _selectedStatus;
  String? _selectedOpportunity; // SIP, Lump Sum, Mediclaim, Insurance
  List<String> _selectedTools = []; // Multiple tools selection
  String? _selectedProductType; // SIP, Lumpsum, SWP, Term, Mediclaim, Other
  
  // Search debounce timer
  Timer? _searchDebounceTimer;
  
  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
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
    if (picked != null) {
      setState(() {
        _dueDateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    
    // Initialize _selectedDate if not provided
    _selectedDate = widget.initialDate ?? DateTime.now();
    
    // Force refresh of EBU entries when screen is first loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Invalidate the provider to refresh UI
      ref.invalidate(ebuEntriesProvider);
    });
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

  Widget _buildSearchableClientSelector(List<Client> clients) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Client',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showClientSearchDialog(clients),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedClientId != null
                        ? clients.cast<Client?>().firstWhere((c) => c?.id == _selectedClientId, orElse: () => null)?.name ?? 'Unknown Client'
                        : 'Search and select a client...',
                    style: TextStyle(
                      color: _selectedClientId != null ? Colors.black : Colors.grey.shade600,
                    ),
                  ),
                ),
                const Icon(Icons.search, color: Colors.grey),
              ],
            ),
          ),
        ),
        if (_selectedClientId == null)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Please select a client',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Future<bool> _getEBUPriority(String ebuId) async {
    try {
      // Get from database
      final response = await Supabase.instance.client
          .from('ebu')
          .select('is_priority')
          .eq('id', ebuId)
          .single();
      
      // Check if it's manually marked as priority
      final isPriority = response['is_priority'] as bool? ?? false;
      
      return isPriority; // Only manual priority
    } catch (e) {
      // If database column doesn't exist, fall back to local storage
      if (e.toString().contains('is_priority') || e.toString().contains('42703')) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'ebu_priority_$ebuId';
        return prefs.getBool(key) ?? false;
      }
      return false;
    }
  }

  Future<void> _updateEBUPriority(String ebuId, bool isPriority) async {
    try {
      // Update EBU priority status in Supabase
      await Supabase.instance.client
          .from('ebu')
          .update({
            'is_priority': isPriority,
            // No calculated priority - only manual priority
          })
          .eq('id', ebuId);
      
      // Refresh the EBU entries
      ref.invalidate(ebuEntriesProvider);
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isPriority 
                ? 'EBU added to Priority Tasks' 
                : 'EBU removed from Priority Tasks'
            ),
            backgroundColor: isPriority ? Colors.green : Colors.orange,
          ),
        );
      }
    } catch (e) {
      // If the column doesn't exist yet, use local storage as fallback
      if (e.toString().contains('is_priority') || e.toString().contains('42703')) {
        // Use local storage as temporary solution
        final prefs = await SharedPreferences.getInstance();
        final key = 'ebu_priority_$ebuId';
        await prefs.setBool(key, isPriority);
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isPriority 
                  ? 'EBU added to Priority Tasks (local storage)' 
                  : 'EBU removed from Priority Tasks (local storage)'
              ),
              backgroundColor: Colors.orange,
            ),
          );
        }
        
        // Refresh the UI
        if (mounted) {
          setState(() {});
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update EBU priority: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _showClientSearchDialog(List<Client> clients) {
    final searchController = TextEditingController();
    List<Client> filteredClients = List.from(clients);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Select Client'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400,
              child: Column(
                children: [
                  // Search bar
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search clients...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      // Cancel previous timer
                      _searchDebounceTimer?.cancel();
                      
                      // Set new timer for debounced search
                      _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
                        if (mounted) {
                          setState(() {
                            filteredClients = clients.where((client) =>
                              client.name.toLowerCase().startsWith(value.toLowerCase())
                            ).toList();
                          });
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  // Client list
                  Expanded(
                    child: filteredClients.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'No results found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Try a different search term',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredClients.length,
                            itemBuilder: (context, index) {
                              final client = filteredClients[index];
                        final isSelected = client.id == _selectedClientId;
                        
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isSelected ? Colors.blue : Colors.grey.shade300,
                            child: Text(
                              client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            client.name,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text('ID: ${client.id}'),
                          trailing: isSelected ? const Icon(Icons.check, color: Colors.blue) : null,
                          onTap: () {
                            // Update the parent widget's state
                            this.setState(() {
                              _selectedClientId = client.id;
                            });
                            Navigator.of(context).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          );
        },
      ),
    );
  }
  

  @override
  Widget build(BuildContext context) {
    final ebuAsync = ref.watch(ebuEntriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Soft white background like Diary
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37), // Primary Gold
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.business, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              "Business Opportunities",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E3A8A), // Deep Blue like Diary
              ),
            ),
            const Spacer(),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E3A8A)),
          onPressed: () {
            // Smart back navigation based on source
            final navigationSource = NavigationService.lastNavigationSource;
            print('EBU Back button pressed. Source: ${widget.source}, NavigationSource: $navigationSource');
            
            // Use navigation service source if available, otherwise use widget source, otherwise default to broker-diary
            if (navigationSource == 'dashboard' || widget.source == 'dashboard') {
              print('Navigating to dashboard');
              NavigationService.clearNavigationSource();
              context.go('/dashboard');
            } else {
              print('Navigating to broker-diary (default behavior)');
              NavigationService.clearNavigationSource();
              context.go('/broker-diary');
            }
          },
          tooltip: 'Back to ${NavigationService.lastNavigationSource == 'dashboard' ? 'Dashboard' : 'Broker Diary'}',
        ),
        actions: [
          ebuAsync.when(
            data: (entries) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ExportDropdownButton(
                enabled: entries.isNotEmpty,
                onDownloadPdf: () {
                  final rows = _buildEbuExportRows(entries);
                  ExportService.downloadPdf(context, 'EBU', _ebuHeaders, rows);
                },
                onPrint: () {
                  final rows = _buildEbuExportRows(entries);
                  ExportService.printData(context, 'EBU', _ebuHeaders, rows);
                },
                onExportExcel: () {
                  final rows = _buildEbuExportRows(entries);
                  ExportService.exportExcel(context, 'EBU', _ebuHeaders, rows);
                },
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFF1E3A8A)),
              onPressed: () {
                ref.invalidate(ebuEntriesProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('EBU data refreshed')),
                );
              },
              tooltip: 'Refresh',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: () async {
                final ebuAsync = ref.read(ebuEntriesProvider);
                final ebuEntries = await ebuAsync.value;
                if (ebuEntries == null || ebuEntries.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No EBU entries available')),
                  );
                  return;
                }
                
                final sortedEntries = List<EBU>.from(ebuEntries)..sort((a, b) => b.date.compareTo(a.date));
                final selectedEntries = <EBU>[];
                for (final entry in sortedEntries) {
                  final isPriority = await _getEBUPriority(entry.id);
                  if (isPriority) {
                    selectedEntries.add(entry);
                  }
                }
                
                if (selectedEntries.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select at least one EBU entry')),
                  );
                  return;
                }
                
                final today = DateTime.now();
                final todayEntries = selectedEntries.where((entry) {
                  if (entry.dueDate == null) return false;
                  return entry.dueDate!.year == today.year &&
                         entry.dueDate!.month == today.month &&
                         entry.dueDate!.day == today.day;
                }).toList();
                
                ref.invalidate(ebuEntriesProvider);
                
                String message = '${selectedEntries.length} EBU entries added to Priority Tasks';
                if (todayEntries.isNotEmpty) {
                  message += '\n${todayEntries.length} entries are due today and will appear in Today\'s Schedule';
                }
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message)),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: const Icon(Icons.priority_high, size: 18),
              label: const Text('Add Selected to Priority Tasks', style: TextStyle(fontSize: 13)),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: () => _showAddEntryDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37), // Primary Gold
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Business Opportunity'),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          ebuAsync.when(
            data: (ebuEntries) {
              if (ebuEntries.isEmpty) {
                return Center(
                  child: Container(
                    padding: const EdgeInsets.all(48),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.1), // Gold shadow
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.1), // Gold
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Icon(
                            Icons.business,
                            size: 64,
                            color: const Color(0xFFD4AF37), // Gold
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No Business Opportunities yet',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFD4AF37), // Gold
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Add your first Business Opportunity to start tracking',
                          style: TextStyle(
                            fontSize: 16,
                            color: const Color(0xFF64748B), // Neutral Grey
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Sort by date (most recent first)
              final sortedEntries = List<EBU>.from(ebuEntries)
                ..sort((a, b) => b.date.compareTo(a.date));

              return SizedBox(
                width: double.infinity,
                child: Column(
                children: [
                    // View Mode Toggle Container
                  Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    child: Row(
                      children: [
                        // Grid Icon
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.grid_view,
                            color: Color(0xFFD4AF37),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // View Mode Label
                        const Text(
                          'View Mode:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                        const Spacer(),
                        // Card View Button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isTableView = false;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                            decoration: BoxDecoration(
                              color: !_isTableView ? const Color(0xFFD4AF37) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: !_isTableView ? const Color(0xFFD4AF37) : const Color(0xFF64748B).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.view_list,
                                  color: !_isTableView ? Colors.white : const Color(0xFF64748B),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Card View',
                                  style: TextStyle(
                                    color: !_isTableView ? Colors.white : const Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Table View Button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _isTableView = true;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                            decoration: BoxDecoration(
                              color: _isTableView ? const Color(0xFFD4AF37) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _isTableView ? const Color(0xFFD4AF37) : const Color(0xFF64748B).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.table_chart,
                                  color: _isTableView ? Colors.white : const Color(0xFF64748B),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Table View',
                                  style: TextStyle(
                                    color: _isTableView ? Colors.white : const Color(0xFF64748B),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Content based on view mode
                  Expanded(
                    child: _isTableView 
                        ? _buildTableView(sortedEntries)
                        : _buildCardView(sortedEntries),
                  ),
                ],
              ),
            );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text('Error: $error'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddEntryDialog();
        },
        tooltip: 'Add Business Opportunity',
        icon: const Icon(Icons.add),
        label: const Text('NEW'),
      ),
    );
  }

  Widget _buildTableView(List<EBU> entries) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table header with title
                  Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.secondary,
                  Theme.of(context).colorScheme.secondary.withOpacity(0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.table_chart, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Business Opportunities Table View',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${entries.length} entries',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Fixed header row
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
              border: Border(
                bottom: BorderSide(color: Theme.of(context).colorScheme.secondary.withOpacity(0.2), width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(child: _buildHeaderCell('Priority')),
                Expanded(child: _buildHeaderCell('Sr.No')),
                Expanded(child: _buildHeaderCell('Month')),
                Expanded(child: _buildHeaderCell('Created')),
                Expanded(child: _buildHeaderCell('Due')),
                Expanded(child: _buildHeaderCell('Client')),
                Expanded(child: _buildHeaderCell('Medium')),
                Expanded(child: _buildHeaderCell('Type')),
                Expanded(child: _buildHeaderCell('Description')),
                Expanded(child: _buildHeaderCell('Closed')),
                Expanded(child: _buildHeaderCell('Opportunity')),
                Expanded(child: _buildHeaderCell('Opp.Desc')),
                Expanded(child: _buildHeaderCell('Status')),
                Expanded(child: _buildHeaderCell('Actions')),
              ],
            ),
          ),
          // Scrollable table data (vertical only)
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                        maxWidth: constraints.maxWidth,
                      ),
                      child: DataTable(
                        columnSpacing: 24,
                        horizontalMargin: 12,
                        headingRowColor: MaterialStateProperty.all(Color(0xFFE9ECF5)),
                        dataRowColor: MaterialStateProperty.all(Colors.white),
                        columns: const [
                          DataColumn(label: Text('Priority')),
                          DataColumn(label: Text('Sr.No')),
                          DataColumn(label: Text('Month')),
                          DataColumn(label: Text('Created')),
                          DataColumn(label: Text('Due')),
                          DataColumn(label: Text('Client')),
                          DataColumn(label: Text('Medium')),
                          DataColumn(label: Text('Type')),
                          DataColumn(label: Text('Description')),
                          DataColumn(label: Text('Amount')),
                          DataColumn(label: Text('Opportunity')),
                          DataColumn(label: Text('Opp.Desc')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: List<DataRow>.generate(
                    entries.length,
                          (index) {
                      final entry = entries[index];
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
                        color: MaterialStateProperty.all(
                          index % 2 == 0 ? Colors.white : Colors.grey[100]!,
                        ),
                              cells: [
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              child: FutureBuilder<bool>(
                                    future: _getEBUPriority(entry.id),
                                    builder: (context, snapshot) {
                                      final isPriority = snapshot.data ?? false;
                                      return Checkbox(
                                        value: isPriority,
                                        onChanged: (value) async {
                                          try {
                                            await _updateEBUPriority(entry.id, value ?? false);
                                            ref.invalidate(ebuEntriesProvider);
                                            setState(() {});
                                          } catch (e) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(content: Text('Error updating EBU: $e')),
                                            );
                                          }
                                        },
                                      );
                                    },
                                  ),
                            )),
                            DataCell(Text('${index + 1}')), // Sr. No. is not editable
                            DataCell(EditableDataCell(
                              initialValue: entry.month ?? DateFormat('MMM').format(entry.date),
                              hintText: 'Month',
                              onSave: (newValue) => _updateEBUField(entry, 'month', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: DateFormat('dd/MM/yyyy').format(entry.date),
                              hintText: 'Date',
                              onSave: (newValue) => _updateEBUField(entry, 'date', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: entry.dueDate != null ? DateFormat('dd/MM/yyyy').format(entry.dueDate!) : '',
                              hintText: 'Due Date',
                              onSave: (newValue) => _updateEBUField(entry, 'dueDate', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: clientName,
                              isBold: true,
                              hintText: 'Client',
                              onSave: (newValue) => _updateEBUField(entry, 'clientName', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: entry.taskMedium ?? '',
                              hintText: 'Medium',
                              onSave: (newValue) => _updateEBUField(entry, 'taskMedium', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: entry.taskType ?? '',
                              hintText: 'Type',
                              onSave: (newValue) => _updateEBUField(entry, 'taskType', newValue),
                            )),
                            DataCell(EditableDataCell(
                              initialValue: entry.taskDescription ?? '',
                              hintText: 'Description',
                              maxLines: 2,
                              onSave: (newValue) => _updateEBUField(entry, 'taskDescription', newValue),
                            )),
                            // Amount column (replaces Closed)
                            DataCell(EditableDataCell(
                              initialValue: entry.amount != null ? NumberFormat('#,##,###').format(entry.amount) : '0',
                              hintText: 'Amount',
                              keyboardType: TextInputType.number,
                              onSave: (newValue) => _updateEBUField(entry, 'amount', newValue),
                            )),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              child: Text(entry.businessOpportunityOpened == true ? 'Yes' : 'No', style: TextStyle(fontSize: 13)),
                            )),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              child: Text(entry.businessOpportunityType?.toString().split('.').last ?? 'N/A', style: TextStyle(fontSize: 13)),
                            )),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                              child: Container(
                                     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(entry.status),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      _getStatusText(entry.status),
                                      style: TextStyle(
                                        color: _getStatusTextColor(entry.status),
                                        fontWeight: FontWeight.bold,
                                   fontSize: 11,
                                      ),
                                    ),
                                  ),
                            )),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                              child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 20),
                                        onPressed: () => _showEditEntryDialog(entry),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                                        onPressed: () => _showDeleteConfirmation(entry),
                                      ),
                                    ],
                                  ),
                            )),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Update EBU field inline
  Future<void> _updateEBUField(EBU entry, String fieldName, String newValue) async {
    try {
      // Parse date values
      DateTime? parseDate(String dateStr) {
        try {
          final parts = dateStr.split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            return DateTime(year, month, day);
          }
          return DateTime.tryParse(dateStr);
        } catch (e) {
          return null;
        }
      }

      // Parse amount
      double? parseAmount(String value) {
        if (value.isEmpty) return null;
        final cleaned = value.replaceAll(RegExp(r'[,\s]'), '');
        return double.tryParse(cleaned);
      }

      // Create updated EBU object
      final updatedEbu = entry.copyWith(
        month: fieldName == 'month' ? (newValue.isEmpty ? null : newValue) : entry.month,
        date: fieldName == 'date' ? (parseDate(newValue) ?? entry.date) : entry.date,
        dueDate: fieldName == 'dueDate' ? (newValue.isEmpty ? null : parseDate(newValue)) : entry.dueDate,
        taskMedium: fieldName == 'taskMedium' ? (newValue.isEmpty ? null : newValue) : entry.taskMedium,
        taskType: fieldName == 'taskType' ? (newValue.isEmpty ? null : newValue) : entry.taskType,
        taskDescription: fieldName == 'taskDescription' ? (newValue.isEmpty ? null : newValue) : entry.taskDescription,
        amount: fieldName == 'amount' ? (parseAmount(newValue) ?? entry.amount) : entry.amount,
        // Note: clientName update would require finding client by name and updating clientId
        // This is complex, so we'll skip it for now
      );

      // Update via provider
      await ref.read(updateEBUProvider(updatedEbu).future);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Field updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating field: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

  Widget _buildHeaderCell(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13,
          color: Color(0xFF1E3A8A),
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }

  Widget _buildEntryCard(EBU entry) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Checkbox
            Checkbox(
              value: entry.status == EbuStatus.closedBySelf || entry.status == EbuStatus.closedByOther,
              onChanged: (value) async {
                try {
                  if (value == true) {
                    await ref.read(updateEBUProvider(entry.copyWith(status: EbuStatus.closedBySelf)).future);
                  } else {
                    await ref.read(updateEBUProvider(entry.copyWith(status: EbuStatus.followup)).future);
                  }
                  ref.invalidate(ebuEntriesProvider);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating EBU: $e')),
                  );
                }
              },
              activeColor: Colors.green,
              checkColor: Colors.white,
            ),
            const SizedBox(width: 8),
            // Client Icon
            CircleAvatar(
              backgroundColor: const Color(0xFF1E3A8A),
              radius: 20,
              child: const Icon(
                Icons.business,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Client Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Consumer(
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
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                );
              },
                        loading: () => const Text('Loading...', style: TextStyle(fontWeight: FontWeight.bold)),
                        error: (error, stack) => const Text('Error loading client', style: TextStyle(fontWeight: FontWeight.bold)),
            );
          },
        ),
            const SizedBox(height: 4),
            Row(
              children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(entry.date),
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.currency_rupee, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                        NumberFormat('#,##,###').format(entry.amount),
                  style: TextStyle(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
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
            ),
            // Options Menu
            PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') {
              _showEditEntryDialog(entry);
            } else if (value == 'delete') {
              _showDeleteConfirmation(entry);
            } else if (value == 'priority') {
              _showPriorityRatingDialog(entry);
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
    );
  }

  Widget _buildCardView(List<EBU> entries) {
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _buildEntryCard(entry);
      },
    );
  }

  String _getPriorityLevel(int priority) {
    if (priority >= 80) {
      return 'Critical';
    } else if (priority >= 60) {
      return 'High';
    } else if (priority >= 40) {
      return 'Medium';
    } else if (priority >= 20) {
      return 'Low';
    } else {
      return 'Minimal';
    }
  }

  Color _getPriorityColor(int priority) {
    if (priority >= 80) {
      return const Color(0xFFEF4444); // Red
    } else if (priority >= 60) {
      return const Color(0xFFF59E0B); // Orange
    } else if (priority >= 40) {
      return const Color(0xFF10B981); // Green
    } else if (priority >= 20) {
      return const Color(0xFF3B82F6); // Blue
    } else {
      return const Color(0xFF6B7280); // Grey
    }
  }

  void _showPriorityRatingDialog(EBU entry) async {
    // Get client name for the dialog
    final clientsAsync = ref.read(clientsProvider);
    String clientName = 'Unknown Client';
    
    clientsAsync.when(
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
        clientName = client.name;
      },
      loading: () {},
      error: (error, stack) {},
    );

    await showDialog(
      context: context,
      builder: (context) => PriorityRatingDialog(
        ebuEntry: entry,
        clientName: clientName,
      ),
    );

    // Refresh the EBU entries to show updated priority
    ref.invalidate(ebuEntriesProvider);
  }

  void _showAddEntryDialog() {
    _clearForm();
    
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: false,
        onSave: ({required bool isNca, required String entryId, required bool isNew}) {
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
    _selectedDate = widget.initialDate ?? DateTime.now();
    print('DEBUG: _clearForm - _selectedDate set to: $_selectedDate');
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
    _selectedTools.clear();
  }

  void _showEditEntryDialog(EBU entry) {
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        isNca: false,
        entry: entry,
        onSave: ({required bool isNca, required String entryId, required bool isNew}) {
          ref.invalidate(ebuEntriesProvider);
        },
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildEntryDialog({EBU? entry}) {
    return AlertDialog(
      title: Text(entry == null ? 'Add Business Opportunity' : 'Edit Business Opportunity'),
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
                      return _buildSearchableClientSelector(clients);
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
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                  prefixText: '₹',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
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
              
              // Due Date
              InkWell(
                onTap: _pickDueDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Due Date *',
                    border: const OutlineInputBorder(),
                    errorText: _dueDateCtrl.text.isEmpty ? 'Due date is required' : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _dueDateCtrl.text.isEmpty 
                            ? 'Select Due Date' 
                            : DateFormat('MMM dd, yyyy').format(DateTime.tryParse(_dueDateCtrl.text) ?? DateTime.now()),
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'Online', child: Text('Online')),
                  DropdownMenuItem(value: 'Offline', child: Text('Offline')),
                  DropdownMenuItem(value: 'Telephone', child: Text('Telephone')),
                  DropdownMenuItem(value: 'Hybrid', child: Text('Hybrid')),
                ],
                onChanged: (v) {
                  setState(() {
                    _selectedTaskMedium = v;
                    _selectedTaskSubcategory = null;
                  });
                },
                borderRadius: BorderRadius.circular(12),
                dropdownColor: Colors.white,
              ),
              const SizedBox(height: 12),
              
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
                          'Retirement',
                          'Cash Surplus',
                          'Risk Appetite',
                          'Child Education',
                          'SIP/SWP Calc',
                        ].map((tool) => _buildCompactToolChip(tool)).toList(),
                      ),
                    ),
                  ],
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
              
              // Product Type dropdown
              DropdownButtonFormField<String>(
                value: _selectedProductType,
                decoration: const InputDecoration(
                  labelText: 'Product Type',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                  DropdownMenuItem(value: 'Lumpsum', child: Text('Lumpsum')),
                  DropdownMenuItem(value: 'SWP', child: Text('SWP')),
                  DropdownMenuItem(value: 'Term', child: Text('Term')),
                  DropdownMenuItem(value: 'Mediclaim', child: Text('Mediclaim')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (v) => setState(() => _selectedProductType = v),
                borderRadius: BorderRadius.circular(12),
                dropdownColor: Colors.white,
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  items: BusinessOpportunity.values.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type.toString().split('.').last),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedBusinessOpportunity = v),
                  borderRadius: BorderRadius.circular(12),
                  dropdownColor: Colors.white,
                ),
                const SizedBox(height: 16),
              ],
              
              // Business Opportunity (for backward compatibility)
              DropdownButtonFormField<String>(
                value: _selectedOpportunity,
                decoration: const InputDecoration(
                  labelText: 'Business Opportunity (Legacy)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'SIP', child: Text('SIP')),
                  DropdownMenuItem(value: 'Lump Sum', child: Text('Lump Sum')),
                  DropdownMenuItem(value: 'Mediclaim', child: Text('Mediclaim')),
                  DropdownMenuItem(value: 'Insurance', child: Text('Insurance')),
                ],
                onChanged: (v) => setState(() => _selectedOpportunity = v),
                borderRadius: BorderRadius.circular(12),
                dropdownColor: Colors.white,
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
          onPressed: () {
            if (widget.returnRoute != null) {
              context.go(widget.returnRoute!);
            } else {
              Navigator.of(context).pop();
            }
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formKey.currentState!.validate() && _selectedDate != null && _selectedClientId != null && _dueDateCtrl.text.isNotEmpty) {
              
              if (entry == null) {
                // Add new entry
                final newEbu = EBU(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  clientId: _selectedClientId!,
                  date: _selectedDate ?? DateTime.now(),
                  amount: double.tryParse(_amountController.text) ?? 0.0,
                  month: DateFormat('MMM').format(_selectedDate ?? DateTime.now()),
                  dueDate: _dueDateCtrl.text.isEmpty ? null : DateTime.tryParse(_dueDateCtrl.text),
                  process: null, // Process field removed
                  taskMedium: _selectedTaskMedium,
                  taskSubType: null, // Task Sub-Type field removed
                  taskType: null, // Task Type field removed

                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,

                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: null, // Closing Date field removed
                  businessOpportunityOpened: _businessOpportunityOpened,
                  businessOpportunityType: _selectedBusinessOpportunity,
                  status: null, // Status field removed
                  product: _selectedProductType ?? (_productController.text.isEmpty ? null : _productController.text),
                  notes: _composeEbuNotes(),
                  toolsUsed: _selectedTools.isNotEmpty ? _selectedTools : null,
                );
                print('DEBUG: Creating EBU with date: ${newEbu.date}, dueDate: ${newEbu.dueDate}');
                print('DEBUG: _selectedDate: $_selectedDate, _dueDateCtrl.text: ${_dueDateCtrl.text}');
                await ref.read(addEBUProvider(newEbu).future);
                print('DEBUG: EBU created successfully');
                
                // Notification: EBU_CREATED
                final clients = await ref.read(clientsProvider.future);
                final client = clients.cast<Client?>().firstWhere(
                  (c) => c?.id == newEbu.clientId, 
                  orElse: () => null,
                );
                final clientName = client?.name ?? 'Unknown Client';
                ref.read(notificationsProvider.notifier).addEbuCreated(newEbu, clientName: clientName);
              } else {
                // Update existing entry
                final updatedEbu = entry.copyWith(
                  clientId: _selectedClientId!,
                  date: _selectedDate ?? DateTime.now(),
                  amount: double.tryParse(_amountController.text) ?? 0.0,
                  month: DateFormat('MMM').format(_selectedDate ?? DateTime.now()),
                  dueDate: _dueDateCtrl.text.isEmpty ? null : DateTime.tryParse(_dueDateCtrl.text),
                  process: null, // Process field removed
                  taskMedium: _selectedTaskMedium,
                  taskSubType: null, // Task Sub-Type field removed
                  taskType: null, // Task Type field removed

                  taskDescription: _taskDescriptionController.text.isEmpty ? null : _taskDescriptionController.text,

                  remark: _remarkController.text.isEmpty ? null : _remarkController.text,
                  closingDate: null, // Closing Date field removed
                  businessOpportunityOpened: _businessOpportunityOpened,
                  businessOpportunityType: _selectedBusinessOpportunity,
                  status: null, // Status field removed
                  product: _selectedProductType ?? (_productController.text.isEmpty ? null : _productController.text),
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
              
              if (mounted) {
                if (widget.returnRoute != null) {
                  context.go(widget.returnRoute!);
                } else {
                  Navigator.of(context).pop();
                }
              }
            } else {
              // Show error message if due date is not selected
              if (_dueDateCtrl.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please select a due date'),
                    backgroundColor: Colors.red,
                  ),
                );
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
              await ref.read(deleteEBUProvider(entry.id).future);
              
              if (mounted) {
                Navigator.of(context).pop();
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




