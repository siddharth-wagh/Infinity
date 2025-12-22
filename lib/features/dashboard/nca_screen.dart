import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../data/notifications.dart';
import '../../services/export_service.dart';
import '../../services/mock_firestore_service.dart';
import '../../services/navigation_service.dart';
import '../../services/google_sheets_auto_sync_service.dart';
import '../../widgets/export_dropdown_button.dart';
import '../../widgets/editable_data_cell.dart';

import 'nca_dialog.dart';

class NcaScreen extends ConsumerStatefulWidget {
  final String? source;
  
  const NcaScreen({super.key, this.source});

  @override
  ConsumerState<NcaScreen> createState() => _NcaScreenState();
}

class _NcaScreenState extends ConsumerState<NcaScreen> {
  bool _isTableView = true; // true = table view (default), false = card view
  bool _isSyncingToSheets = false; // Track manual sync state
  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static const List<String> _ncaHeaders = [
    'Prospect',
    'Contact',
    'Due Date',
    'Amount',
    'Status',
    'Source',
  ];

  List<List<String>> _buildNcaExportRows(List<NCA> entries) {
    final dateFormatter = DateFormat('yyyy-MM-dd');
    return entries.map((entry) {
      final dueDate = entry.dueDate != null ? dateFormatter.format(entry.dueDate!) : '-';
      final amount = entry.amount;
      final status = entry.status?.name ?? 'pending';

      return [
        entry.prospectName ?? entry.title ?? 'Prospect',
        entry.contact ?? '-',
        dueDate,
        _formatCurrency(amount),
        _titleCase(status.replaceAll('_', ' ')),
        entry.source ?? '-',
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
  
  String _calculateTAT(NCA entry) {
    if (entry.dueDate == null) {
      return 'N/A';
    }
    
    final now = DateTime.now();
    final dueDate = entry.dueDate!;
    final difference = dueDate.difference(now).inDays;
    
    if (difference < 0) {
      return 'Overdue (${difference.abs()} days)';
    } else if (difference == 0) {
      return 'Due Today';
    } else {
      return '$difference days';
    }
  }

  Future<void> _convertNcaToClient(BuildContext context, NCA nca) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Convert to Client'),
        content: Text('Do you really want to convert "${nca.prospectName ?? 'prospect'}" to a client?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Convert', style: TextStyle(color: Colors.white)),
          ),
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
      
      // Update Prospects/Leads with conversionDate to mark it as converted (this filters it out)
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
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Converted prospect to client')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error converting: $e')),
        );
      }
    }
  }

  Future<void> _markNcaFollowUp(BuildContext context, NCA nca) async {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final supabase = container.read(supabaseDataServiceProvider);
      final updated = nca.copyWith(status: NcaStatus.followup);
      await supabase.updateNCAEntry(updated);
      container.invalidate(ncaEntriesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marked as follow up')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating Prospects/Leads: $e')),
        );
      }
    }
  }
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _productController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  String? _selectedClientId;
  
  // Controllers for Prospects/Leads fields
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
  }

  Future<void> _pullFromSheets() async {
    print('🔽🔽🔽 PULLING Prospects/Leads FROM GOOGLE SHEETS (Sheets → App)...');
    final success = await GoogleSheetsAutoSyncService().syncNCAFromSheets(silent: false);
    
    // Always refresh the Prospects/Leads list to show any changes
    print('🔄 Refreshing Prospects/Leads providers...');
    ref.invalidate(ncaEntriesProvider);
    
    // Wait a moment for the provider to refresh
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Successfully pulled changes from Google Sheets!\nCheck the Prospects/Leads list for updates.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Pull sync failed. Check console logs for details.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }
  
  Future<void> _showDeleteAllDialog() async {
    final ncaAsync = ref.read(ncaEntriesProvider);
    final entries = await ncaAsync.when(
      data: (data) => Future.value(data),
      loading: () => Future.value(<NCA>[]),
      error: (_, __) => Future.value(<NCA>[]),
    );
    
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No Prospects/Leads entries to delete'),
          backgroundColor: Colors.blue,
        ),
      );
      return;
    }
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Prospects/Leads Entries?'),
        content: Text(
          'Are you sure you want to delete all ${entries.length} Prospects/Leads entries?\n\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && mounted) {
      // Delete all entries
      for (final entry in entries) {
        try {
          await ref.read(deleteNCAProvider(entry.id).future);
        } catch (e) {
          print('Error deleting Prospects/Leads ${entry.id}: $e');
        }
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Deleted ${entries.length} Prospects/Leads entries'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }
  
  Future<void> _syncNCAToSheets() async {
    setState(() => _isSyncingToSheets = true);

    try {
      // Get current Prospects/Leads count first
      final ncaAsync = ref.read(ncaEntriesProvider);
      final currentNCAs = await ncaAsync.when(
        data: (data) => Future.value(data),
        loading: () => Future.value(<NCA>[]),
        error: (_, __) => Future.value(<NCA>[]),
      );
      final ncaCount = currentNCAs.length;
      
      if (ncaCount == 0) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('ℹ️ No Prospects/Leads entries to sync.'),
              backgroundColor: Colors.blue,
              duration: Duration(seconds: 2),
            ),
          );
        }
        setState(() => _isSyncingToSheets = false);
        return;
      }
      
      print('🔄 Syncing $ncaCount Prospects/Leads entries to Google Sheets...');
      
      final success = await GoogleSheetsAutoSyncService().syncNCAToSheets(silent: false);
      
      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Successfully synced $ncaCount Prospects/Leads entries to Google Sheets!\nCheck the "Prospects/Leads" tab in your sheet.'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ Sync failed. Please check:\n1. Google Sheet is connected in Profile settings\n2. Check console logs for details'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 5),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error in _syncNCAToSheets: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Error syncing to Google Sheets: $e\nCheck console for details.'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncingToSheets = false);
      }
    }
  }

    @override
  Widget build(BuildContext context) {
    final ncaAsync = ref.watch(ncaEntriesProvider);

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
              child: const Icon(Icons.person_add, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              "Prospects/Leads",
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
            print('Prospects/Leads Back button pressed. Source: ${widget.source}, NavigationSource: $navigationSource');
            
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
          ncaAsync.when(
            data: (entries) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ExportDropdownButton(
                enabled: entries.isNotEmpty,
                onDownloadPdf: () {
                  final rows = _buildNcaExportRows(entries);
                  ExportService.downloadPdf(context, 'Prospects/Leads', _ncaHeaders, rows);
                },
                onPrint: () {
                  final rows = _buildNcaExportRows(entries);
                  ExportService.printData(context, 'Prospects/Leads', _ncaHeaders, rows);
                },
                onExportExcel: () {
                  final rows = _buildNcaExportRows(entries);
                  ExportService.exportExcel(context, 'Prospects/Leads', _ncaHeaders, rows);
                },
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.cloud_download, color: Color(0xFF1E3A8A)),
              onPressed: () => _pullFromSheets(),
              tooltip: 'Pull from Google Sheets',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: _isSyncingToSheets
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1E3A8A)),
                      ),
                    )
                  : const Icon(Icons.cloud_upload, color: Color(0xFF1E3A8A)),
              onPressed: _isSyncingToSheets ? null : _syncNCAToSheets,
              tooltip: 'Push to Google Sheets',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Color(0xFF1E3A8A)),
              onPressed: () {
                ref.invalidate(ncaEntriesProvider);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Prospects/Leads data refreshed')),
                );
              },
              tooltip: 'Refresh',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.red),
              onPressed: () => _showDeleteAllDialog(),
              tooltip: 'Delete All Prospects/Leads',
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
              label: const Text('Add Prospect Entry'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Disclaimer banner about Google Sheets sync
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.blue.shade200, width: 1),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Google Sheets Sync: Changes made in Google Sheets may take up to 1 minute to appear in the app. Click the download button (↓) after editing the sheet for instant updates. Please be patient.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.blue.shade900,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main content
          Expanded(
            child: ncaAsync.when(
              data: (ncaEntries) {
              if (ncaEntries.isEmpty) {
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
                            Icons.person_add,
                            size: 64,
                            color: const Color(0xFFD4AF37), // Gold
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No Prospects/Leads entries yet',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFD4AF37), // Gold
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Add your first Prospects/Leads entry to start tracking',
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
          final sortedEntries = List<NCA>.from(ncaEntries)
            ..sort((a, b) => b.date.compareTo(a.date));

          return SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                // View Toggle
                _buildViewToggle(),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
              const SizedBox(height: 16),
              Text(
                'Error loading Prospects/Leads entries',
                style: TextStyle(fontSize: 16, color: Colors.red.shade700),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddEntryDialog();
        },
        tooltip: 'Add Prospects/Leads Entry',
        icon: const Icon(Icons.add),
        label: const Text('NEW'),
      ),

    );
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
            if (entry.clientId.startsWith('system_prospect_client')) {
              return Text(
                entry.prospectName ?? 'Prospect',
                style: const TextStyle(fontWeight: FontWeight.bold),
              );
            }
            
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
                  entry.incomeGroup ?? 'N/A',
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
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
                children: [
            // Convert to client - green
            TextButton.icon(
              onPressed: () => _convertNcaToClient(context, entry),
              icon: const Icon(Icons.check_circle, color: Colors.white, size: 16),
              label: const Text('Convert', style: TextStyle(color: Colors.white, fontSize: 12)),
              style: TextButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
            ),
            const SizedBox(width: 6),
            // Follow up - yellow
            TextButton(
              onPressed: () => _markNcaFollowUp(context, entry),
              style: TextButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
              child: const Text('Follow up', style: TextStyle(color: Colors.black, fontSize: 12)),
            ),
            const SizedBox(width: 6),
            // Delete - red
            TextButton.icon(
              onPressed: () => _showDeleteConfirmation(entry),
              icon: const Icon(Icons.delete, color: Colors.white, size: 16),
              label: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12)),
              style: TextButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6)),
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
    
    // Clear Prospects/Leads field controllers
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
        onSave: ({required bool isNca, required String entryId, required bool isNew}) async {
          // Force refresh of providers to sync both screens
          ref.invalidate(ncaEntriesProvider);
          ref.invalidate(ncaBySelectedDateProvider);
          
          // Wait a bit for the database to sync, then refresh
          await Future.delayed(const Duration(milliseconds: 300));
          
          // Refresh providers to ensure both screens update
          await ref.refresh(ncaEntriesProvider.future);
          ref.refresh(ncaBySelectedDateProvider);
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
        onSave: ({required bool isNca, required String entryId, required bool isNew}) async {
          // Force refresh of providers to sync both screens
          ref.invalidate(ncaEntriesProvider);
          ref.invalidate(ncaBySelectedDateProvider);
          
          // Wait a bit for the database to sync, then refresh
          await Future.delayed(const Duration(milliseconds: 300));
          
          // Refresh providers to ensure both screens update
          await ref.refresh(ncaEntriesProvider.future);
          ref.refresh(ncaBySelectedDateProvider);
        },
      ),
      barrierDismissible: false,
    );
  }



  void _showDeleteConfirmation(NCA entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Prospects/Leads Entry'),
        content: const Text('Are you sure you want to delete this Prospects/Leads entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Check if widget is still mounted before using ref
              if (!mounted) return;
              
              try {
                // Use deleteNCAProvider to ensure proper synchronization
                await ref.read(deleteNCAProvider(entry.id).future);
                
                // Force refresh of providers to sync both screens
                ref.invalidate(ncaEntriesProvider);
                ref.invalidate(ncaBySelectedDateProvider);
                
                // Wait a bit for the database to sync, then refresh
                await Future.delayed(const Duration(milliseconds: 300));
                
                // Refresh providers to ensure both screens update
                await ref.refresh(ncaEntriesProvider.future);
                ref.refresh(ncaBySelectedDateProvider);
                
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Prospects/Leads entry deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting Prospects/Leads entry: $e')),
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

  Widget _buildViewToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.view_module, color: const Color(0xFFD4AF37), size: 20),
            const SizedBox(width: 8),
            Text(
              'View Mode:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isTableView = false;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: !_isTableView ? const Color(0xFFD4AF37) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !_isTableView ? const Color(0xFFD4AF37) : const Color(0xFF64748B).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.view_list,
                              color: !_isTableView ? Colors.white : const Color(0xFF64748B),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Card View',
                              style: TextStyle(
                                color: !_isTableView ? Colors.white : const Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _isTableView = true;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: _isTableView ? const Color(0xFFD4AF37) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isTableView ? const Color(0xFFD4AF37) : const Color(0xFF64748B).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.table_chart,
                              color: _isTableView ? Colors.white : const Color(0xFF64748B),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Table View',
                              style: TextStyle(
                                color: _isTableView ? Colors.white : const Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableView(List<NCA> entries) {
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
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withOpacity(0.8),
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
                  'Prospects/Leads Entries Table View',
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
          // Scrollable Prospects/Leads Table (both vertical + horizontal)
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Scrollbar(
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: DataTable(
                            columnSpacing: 20,
                            horizontalMargin: 12,
                            headingRowColor:
                                MaterialStateProperty.all(const Color(0xFFE9ECF5)),
                            dataRowColor: MaterialStateProperty.resolveWith(
                              (states) => states.contains(MaterialState.hovered)
                                  ? Colors.grey.shade100
                                  : Colors.white,
                            ),
                            columns: const [
                              DataColumn(label: Text('Sr. No.')),
                              DataColumn(label: Text('Date')),
                              DataColumn(label: Text('Prospect Name')),
                              DataColumn(label: Text('Age Group')),
                              DataColumn(label: Text('Gender')),
                              DataColumn(label: Text('Occupation')),
                              DataColumn(label: Text('Income Group')),
                              DataColumn(label: Text('Dependants')),
                              DataColumn(label: Text('Area')),
                              DataColumn(label: Text('Source')),
                              DataColumn(label: Text('Sourced By')),
                              DataColumn(label: Text('TAT (Days)')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: List<DataRow>.generate(entries.length, (index) {
                              final entry = entries[index];

                              // resolve prospect / client name
                              final clientName = entry.clientId.startsWith('system_prospect_client')
                                  ? (entry.prospectName ?? 'Prospect')
                                  : ref.watch(clientsProvider).when(
                                        data: (clients) => clients
                                            .firstWhere(
                                                (c) => c.id == entry.clientId,
                                                orElse: () => Client(
                                                      id: 'unknown',
                                                      name: 'Unknown',
                                                      age: 0,
                                                      riskProfile: 'Unknown',
                                                      netWorthHistory: [],
                                                      events: [],
                                                      tasks: [],
                                                    ))
                                            .name,
                                        loading: () => 'Loading...',
                                        error: (_, __) => 'Error',
                                      );

                              return DataRow(
                                color: MaterialStateProperty.all(
                                    index.isEven ? Colors.white : Colors.grey[50]),
                                cells: [
                                  DataCell(Text('${index + 1}')), // Sr. No. is not editable
                                  DataCell(EditableDataCell(
                                    initialValue: DateFormat('dd/MM/yyyy').format(entry.date),
                                    isBold: false,
                                    hintText: 'Date',
                                    onSave: (newValue) => _updateNCAField(entry, 'date', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.prospectName ?? clientName,
                                    isBold: true,
                                    hintText: 'Prospect Name',
                                    onSave: (newValue) => _updateNCAField(entry, 'prospectName', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.ageGroup ?? '',
                                    hintText: 'Age Group',
                                    onSave: (newValue) => _updateNCAField(entry, 'ageGroup', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.gender ?? '',
                                    hintText: 'Gender',
                                    onSave: (newValue) => _updateNCAField(entry, 'gender', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.occupation ?? '',
                                    hintText: 'Occupation',
                                    onSave: (newValue) => _updateNCAField(entry, 'occupation', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.incomeGroup ?? '',
                                    hintText: 'Income Group',
                                    onSave: (newValue) => _updateNCAField(entry, 'incomeGroup', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.dependants?.toString() ?? '',
                                    hintText: 'Dependants',
                                    keyboardType: TextInputType.number,
                                    onSave: (newValue) => _updateNCAField(entry, 'dependants', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.area ?? '',
                                    hintText: 'Area',
                                    onSave: (newValue) => _updateNCAField(entry, 'area', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.source ?? '',
                                    hintText: 'Source',
                                    onSave: (newValue) => _updateNCAField(entry, 'source', newValue),
                                  )),
                                  DataCell(EditableDataCell(
                                    initialValue: entry.sourcedBy ?? '',
                                    hintText: 'Sourced By',
                                    onSave: (newValue) => _updateNCAField(entry, 'sourcedBy', newValue),
                                  )),
                                  DataCell(Text(_calculateTAT(entry))), // TAT is calculated, not editable
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _actionBtn(
                                          label: 'Convert',
                                          color: Colors.green,
                                          textColor: Colors.white,
                                          onTap: () =>
                                              _convertNcaToClient(context, entry),
                                        ),
                                        const SizedBox(width: 6),
                                        _actionBtn(
                                          label: 'Follow up',
                                          color: Colors.amber,
                                          textColor: Colors.black,
                                          onTap: () =>
                                              _markNcaFollowUp(context, entry),
                                        ),
                                        const SizedBox(width: 6),
                                        _actionBtn(
                                          label: 'Delete',
                                          color: Colors.red,
                                          textColor: Colors.white,
                                          onTap: () => _showDeleteConfirmation(entry),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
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

  Widget _buildCardView(List<NCA> entries) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return _buildEntryCard(entry);
      },
    );
  }

  // Update Prospects/Leads field inline
  Future<void> _updateNCAField(NCA entry, String fieldName, String newValue) async {
    try {
      // Create updated Prospects/Leads object
      final updatedNca = entry.copyWith(
        // Handle different field types
        prospectName: fieldName == 'prospectName' ? (newValue.isEmpty ? null : newValue) : entry.prospectName,
        ageGroup: fieldName == 'ageGroup' ? (newValue.isEmpty ? null : newValue) : entry.ageGroup,
        gender: fieldName == 'gender' ? (newValue.isEmpty ? null : newValue) : entry.gender,
        occupation: fieldName == 'occupation' ? (newValue.isEmpty ? null : newValue) : entry.occupation,
        incomeGroup: fieldName == 'incomeGroup' ? (newValue.isEmpty ? null : newValue) : entry.incomeGroup,
        dependants: fieldName == 'dependants' ? (newValue.isEmpty ? null : int.tryParse(newValue)) : entry.dependants,
        area: fieldName == 'area' ? (newValue.isEmpty ? null : newValue) : entry.area,
        source: fieldName == 'source' ? (newValue.isEmpty ? null : newValue) : entry.source,
        sourcedBy: fieldName == 'sourcedBy' ? (newValue.isEmpty ? null : newValue) : entry.sourcedBy,
        date: fieldName == 'date' ? _parseDate(newValue) ?? entry.date : entry.date,
      );

      // Update via provider
      await ref.read(updateNCAProvider(updatedNca).future);
      
      // Trigger auto-sync to Google Sheets
      Future.delayed(const Duration(milliseconds: 1500), () async {
        await GoogleSheetsAutoSyncService().syncNCAToSheets(silent: true);
      });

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

  DateTime? _parseDate(String dateStr) {
    try {
      // Try parsing dd/MM/yyyy format
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
      // Try parsing yyyy-MM-dd format
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  // Helper methods for table cells
  DataCell _dataCell(String text, {bool isBold = false}) => DataCell(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      );

  TextButton _actionBtn({
    required String label,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label,
          style: TextStyle(color: textColor, fontSize: 11, height: 1.1)),
    );
  }
}

