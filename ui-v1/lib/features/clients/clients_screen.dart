import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../providers/filter_provider.dart';
import '../../services/segmentation_service.dart';
import '../../services/auth_service.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/indian_currency_utils.dart';
import '../../shared/universal_original_wrapper.dart';
import '../../widgets/infinity_navigation_header.dart';
import '../../widgets/premium_dropdown.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../services/email_service.dart';
import '../../services/supabase_data_service.dart';
import 'widgets/client_avatar.dart';
import 'widgets/compact_client_header.dart';
import 'widgets/compact_client_controls.dart';
import 'widgets/compact_filters_section.dart';
import 'widgets/compact_client_row_card.dart';
import 'widgets/compact_headcount_display.dart';
import '../../services/client_completion_service.dart';
import '../dashboard/nca_dialog.dart';
import '../../widgets/editable_data_cell.dart';


class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  bool _isFilterExpanded = false;
  bool _isTableView = true; // true = table view (default), false = card view
  int _currentTabIndex = 0; // 0 = Clients, 1 = Prospects/Leads
  bool _isDeleteAllClientsDisabled = false; // Track if delete button is disabled
  
  // Search controller for persistent text input
  late TextEditingController _searchController;
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _scrollController = ScrollController();
    _loadDeleteButtonState();
  }

  Future<void> _loadDeleteButtonState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = ref.read(authServiceProvider).currentUser?.id ?? '';
      if (userId.isNotEmpty) {
        final disabled = prefs.getBool('delete_all_clients_disabled_$userId') ?? false;
        if (mounted) {
          setState(() {
            _isDeleteAllClientsDisabled = disabled;
          });
        }
      }
    } catch (e) {
      print('Error loading delete button state: $e');
    }
  }

  Future<void> _disableDeleteButton() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = ref.read(authServiceProvider).currentUser?.id ?? '';
      if (userId.isNotEmpty) {
        await prefs.setBool('delete_all_clients_disabled_$userId', true);
        if (mounted) {
          setState(() {
            _isDeleteAllClientsDisabled = true;
          });
        }
      }
    } catch (e) {
      print('Error disabling delete button: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Premium color palette matching broker diary
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);


  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);
    
    // Refresh data when screen is built (similar to broker's diary)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(clientsProvider);
    });

    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.people, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'Client Management',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: deepBlue),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: deepBlue,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: softWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleGrey.withOpacity(0.2)),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: deepBlue),
              onPressed: () => ref.refresh(clientsProvider),
              tooltip: 'Refresh',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: dangerRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: dangerRed.withOpacity(0.3)),
            ),
            child: IconButton(
              icon: Icon(
                Icons.delete_sweep, 
                color: _isDeleteAllClientsDisabled ? Colors.grey : dangerRed,
              ),
              onPressed: _isDeleteAllClientsDisabled ? null : _showDeleteAllConfirmation,
              tooltip: _isDeleteAllClientsDisabled ? 'Delete All Clients Disabled - Multiple Failed Password Attempts' : 'Delete All Clients',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: successGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.upload_file, color: Colors.white),
              onPressed: () => context.go('/clients/import'),
              tooltip: 'Import',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tabs Section - Fixed at top
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: _buildTabs(context),
          ),
          
          // Content Area
          Expanded(
            child: UniversalOriginalWrapper.dashboard(
              scrollController: _scrollController,
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  // Infinity Navigation Header
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: const InfinityNavigationHeader(),
                    ),
                  ),
                  
                  // Compact Header Overview
                  SliverToBoxAdapter(
                    child: const CompactClientHeader(),
                  ),

                  // Compact Controls (Search, View Toggle, Add Button)
                  SliverToBoxAdapter(
                    child: CompactClientControls(
                      searchController: _searchController,
                      isTableView: _isTableView,
                      onViewModeChanged: (isTable) {
                        setState(() {
                          _isTableView = isTable;
                        });
                      },
                      onAddClient: () => _addNewClient(context),
                    ),
                  ),

                  // Compact Filters Section
                  SliverToBoxAdapter(
                    child: const CompactFiltersSection(),
                  ),

                  // Headcount Display (outside filters)
                  SliverToBoxAdapter(
                    child: const CompactHeadcountDisplay(),
                  ),
                  
                  // Clients or Prospects/Leads list
                  Consumer(
                    builder: (context, ref, _) {
                      if (_currentTabIndex == 0) {
                        // Clients tab
                        final filteredClients = ref.watch(filteredClientsProvider);
                        
                        if (filteredClients.isEmpty) {
                          return const SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(child: Text('No clients found')),
                          );
                        }

                        if (_isTableView) {
                          return SliverFillRemaining(
                            child: _buildTableView(filteredClients),
                          );
                        } else {
                          return SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final client = filteredClients[index];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
                                  child: CompactClientRowCard(client: client, isProspectClient: false),
                                );
                              },
                              childCount: filteredClients.length,
                            ),
                          );
                        }
                      } else {
                        // Prospects/Leads tab
                        return _buildNCATab(ref);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTabs(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _currentTabIndex = 0),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: _currentTabIndex == 0 ? primaryGold : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _currentTabIndex == 0 ? primaryGold : subtleGrey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people,
                    color: _currentTabIndex == 0 ? Colors.white : subtleGrey,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Clients',
                    style: TextStyle(
                      color: _currentTabIndex == 0 ? Colors.white : deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _currentTabIndex = 1),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: _currentTabIndex == 1 ? primaryGold : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _currentTabIndex == 1 ? primaryGold : subtleGrey.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_add_alt_1,
                    color: _currentTabIndex == 1 ? Colors.white : subtleGrey,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Prospects/Leads',
                    style: TextStyle(
                      color: _currentTabIndex == 1 ? Colors.white : deepBlue,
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
    );
  }

  Widget _buildNCATab(WidgetRef ref) {
    final ncaAsync = ref.watch(ncaEntriesProvider);
    
    return ncaAsync.when(
      loading: () => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('Error loading Prospects/Leads: $err')),
      ),
      data: (ncaEntries) {
        if (ncaEntries.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(),
          );
        }
        
        // Convert Prospects/Leads entries to client-like objects for display
        final prospectClients = ncaEntries.map((nca) {
          final prospectName = nca.prospectName ?? 'Unknown Prospect';
          return Client(
            id: nca.id,
            name: prospectName,
            age: 0,
            riskProfile: 'N/A',
            netWorthHistory: const [],
            events: const [],
            tasks: const [],
          );
        }).toList();
        
        // Render either Row View or Table View for Prospects/Leads (reuse global _isTableView)
        return SliverToBoxAdapter(
          child: Column(
            children: [
              const SizedBox(height: 12),
              // Add Prospects/Leads button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton.icon(
                  onPressed: () => _showAddNCADialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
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
              const SizedBox(height: 12),
              _buildViewModeSelector(),
              const SizedBox(height: 12),
              if (!_isTableView)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: prospectClients.length,
                  itemBuilder: (context, index) {
              final client = prospectClients[index];
              final nca = ncaEntries[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
                child: CompactClientRowCard(
                  client: client,
                  isProspectClient: true,
                  onProspectConvert: () => _convertProspectToClient(context, nca),
                  onProspectFollowUp: () => _markProspectFollowUp(context, nca),
                  onProspectDelete: () => _deleteProspect(context, nca),
                ),
              );
            },
                )
              else
                _buildNcaProspectsTable(ncaEntries),
            ],
          ),
        );
      },
    );
  }

  // Simple re-usable view toggle for this tab (uses _isTableView)
  Widget _buildViewModeSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: subtleGrey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 8),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isTableView = false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: !_isTableView ? primaryGold : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: !_isTableView ? primaryGold : subtleGrey.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Text('Card View', style: TextStyle(color: !_isTableView ? Colors.white : deepBlue, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isTableView = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _isTableView ? primaryGold : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _isTableView ? primaryGold : subtleGrey.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Text('Table View', style: TextStyle(color: _isTableView ? Colors.white : deepBlue, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNcaProspectsTable(List<NCA> entries) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: DataTable(
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Prospect Name')),
          DataColumn(label: Text('Income Group')),
          DataColumn(label: Text('Area')),
          DataColumn(label: Text('Actions')),
        ],
        rows: entries.map((nca) {
          return DataRow(cells: [
            DataCell(Text(DateFormat('dd/MM/yy').format(nca.date))),
            DataCell(Text(nca.prospectName ?? 'Prospect')),
            DataCell(Text(nca.incomeGroup ?? 'N/A')),
            DataCell(Text(nca.area ?? 'N/A')),
            DataCell(Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => _convertProspectToClient(context, nca),
                  style: TextButton.styleFrom(backgroundColor: successGreen, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0,0)),
                  child: const Text('Convert', style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => _markProspectFollowUp(context, nca),
                  style: TextButton.styleFrom(backgroundColor: Colors.yellow, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0,0)),
                  child: const Text('Follow up', style: TextStyle(color: Colors.black, fontSize: 11)),
                ),
                const SizedBox(width: 6),
                TextButton(
                  onPressed: () => _deleteProspect(context, nca),
                  style: TextButton.styleFrom(backgroundColor: dangerRed, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), minimumSize: const Size(0,0)),
                  child: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ],
            )),
          ]);
        }).toList(),
      ),
    );
  }

  Future<void> _convertProspectToClient(BuildContext context, NCA nca) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Convert to Client'),
        content: Text('Do you really want to convert "${nca.prospectName ?? 'prospect'}" to a client?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), style: ElevatedButton.styleFrom(backgroundColor: successGreen), child: const Text('Convert', style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      final supabase = ref.read(supabaseDataServiceProvider);
      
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
          name: prospectName.toUpperCase(),
          age: 0,
          riskProfile: 'moderate',
          netWorthHistory: const [],
          events: const [],
          tasks: const [],
        );
        await supabase.addClient(newClient);
        clientId = newClient.id;
        print('DEBUG: Created new client ${clientId} for prospect "$prospectName"');
      }
      
      // Update Prospects/Leads with conversionDate to mark it as converted (this filters it out)
      final updated = nca.copyWith(clientId: clientId, conversionDate: DateTime.now(), status: NcaStatus.closedBySelf);
      print('DEBUG: Converting Prospects/Leads ${nca.id} - setting conversionDate to ${updated.conversionDate}, clientId to $clientId');
      await supabase.updateNCAEntry(updated);
      print('DEBUG: Prospects/Leads updated in database');
      
      // Force immediate refresh of providers
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(clientsProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      
      // Wait a bit for the database to sync, then refresh
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Refresh providers - await to ensure they complete
      await ref.refresh(ncaEntriesProvider.future);
      await ref.refresh(clientsProvider.future);
      ref.refresh(ncaBySelectedDateProvider);
      
      // Force UI rebuild
      if (mounted) {
        setState(() {});
      }
      
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Converted prospect to client')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error converting: $e')));
    }
  }

  Future<void> _markProspectFollowUp(BuildContext context, NCA nca) async {
    try {
      final supabase = ref.read(supabaseDataServiceProvider);
      final updated = nca.copyWith(status: NcaStatus.followup);
      await supabase.updateNCAEntry(updated);
      ref.invalidate(ncaEntriesProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as follow up')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error updating: $e')));
    }
  }

  Future<void> _deleteProspect(BuildContext context, NCA nca) async {
    // Reuse existing delete flow via Prospects/Leads dialog utilities
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Prospect'),
        content: Text('Delete ${nca.prospectName ?? 'prospect'}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                // Use the deleteNCAProvider to ensure proper synchronization
                await ref.read(deleteNCAProvider(nca.id).future);
                
                // Force refresh of providers to sync both screens
                ref.invalidate(ncaEntriesProvider);
                ref.invalidate(ncaBySelectedDateProvider);
                
                // Wait a bit for the database to sync, then refresh
                await Future.delayed(const Duration(milliseconds: 300));
                
                // Refresh providers to ensure both screens update
                await ref.refresh(ncaEntriesProvider.future);
                ref.refresh(ncaBySelectedDateProvider);
                
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Prospect deleted successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting prospect: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddNCADialog(BuildContext context) {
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
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Prospects/Leads entry added successfully')),
            );
          }
        },
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: subtleGrey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.people_outline, size: 64, color: subtleGrey),
          ),
          const SizedBox(height: 24),
          const Text(
            'No clients found',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: deepBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 16,
              color: subtleGrey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: dangerRed.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.error_outline, size: 64, color: dangerRed),
          ),
          const SizedBox(height: 24),
          const Text(
            'Error loading clients',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: deepBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            error.toString(),
            style: TextStyle(
              fontSize: 16,
              color: subtleGrey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => ref.refresh(clientsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: primaryGold.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryGold.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: deepBlue,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, color: deepBlue, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRiskProfileChip(String riskProfile) {
    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);
        final databaseValue = _getDatabaseRiskProfile(riskProfile);
        final isSelected = filters.selectedRiskProfile == databaseValue;
        
    
    return FilterChip(
      label: Text(
        riskProfile,
        style: TextStyle(
          color: isSelected ? Colors.white : deepBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
            ref.read(filterProvider.notifier).updateRiskProfile(
              selected ? databaseValue : 'All'
            );
      },
      backgroundColor: Colors.white,
      selectedColor: primaryGold,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? primaryGold : subtleGrey.withOpacity(0.3),
        width: 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        );
      },
    );
  }

  Widget _buildTouchpointDropdown() {
    const touchpointOptions = [
      'All',
      '1-3 months',
      '4-8 months',
      '8-12 months',
      '12-16 months',
      '16-24 months',
    ];
    
    return Consumer(
      builder: (context, ref, _) {
        final filters = ref.watch(filterProvider);
        return PremiumDropdown<String>(
          value: filters.selectedTouchpointFilter,
          labelText: 'Select time period',
          items: touchpointOptions.map((String option) {
            return DropdownMenuItem<String>(
              value: option,
              child: Text(option),
            );
          }).toList(),
          onChanged: (String? newValue) {
            ref.read(filterProvider.notifier).updateTouchpointFilter(newValue ?? 'All');
          },
        );
      },
    );
  }

  Widget _buildClientCard(BuildContext context, Client client) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.go('/clients/${client.id}');
              });
            },
            borderRadius: BorderRadius.circular(20),
            hoverColor: primaryGold.withOpacity(0.05),
            splashColor: primaryGold.withOpacity(0.1),
            highlightColor: primaryGold.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Client avatar with premium styling - 3D for high-AUM clients
                InfinityClientAvatarCompact(
                  aum: client.aum,
                  avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                  profileImageUrl: client.profilePicturePath,
                  size: 60,
                ),
                const SizedBox(width: 20),
                
                // Client details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              client.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: deepBlue,
                              ),
                            ),
                          ),
                          if (ClientCompletionService.isIncomplete(client)) ...[
                            const SizedBox(width: 8),
                            Tooltip(
                              message: 'Incomplete Profile\n\nMissing fields:\n${ClientCompletionService.getIncompleteFields(client).join('\n')}',
                              waitDuration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.red,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.warning,
                                  size: 16,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: _getRiskProfileColor(client.riskProfile).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _getRiskProfileColor(client.riskProfile).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              client.riskProfile,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getRiskProfileColor(client.riskProfile),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: subtleGrey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${client.age} years',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: subtleGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (client.email != null && client.email!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: 16,
                              color: subtleGrey.withOpacity(0.7),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                client.email!,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: subtleGrey.withOpacity(0.8),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            _hasRealTouchpointData(client) 
                                ? Icons.check_circle_outline 
                                : Icons.schedule_outlined,
                            size: 16,
                            color: _hasRealTouchpointData(client) 
                                ? successGreen.withOpacity(0.8)
                                : warningOrange.withOpacity(0.8),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Last interaction: ${_formatTimeSinceInteraction(_getLastInteractionDate(client))}${_hasRealTouchpointData(client) ? '' : ' (estimated)'}',
                              style: TextStyle(
                                fontSize: 14,
                                color: _hasRealTouchpointData(client) 
                                    ? successGreen.withOpacity(0.9)
                                    : warningOrange.withOpacity(0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Action buttons
                Row(
                  children: [
                    // Edit button (pen)
                    IconButton(
                      onPressed: () => _editClient(context, client),
                  icon: Icon(
                        Icons.edit,
                        color: successGreen,
                    size: 20,
                  ),
                    ),
                    // Delete button (dustbin)
                    IconButton(
                      onPressed: () => _deleteClient(context, client),
                      icon: Icon(
                        Icons.delete,
                        color: dangerRed,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  /// Maps display names to database values for risk profiles
  /// Database enum expects lowercase values only
  String _getDatabaseRiskProfile(String displayName) {
    // Always convert to lowercase since database enum only accepts lowercase
    final normalized = displayName.toLowerCase().trim();
    
    switch (normalized) {
      case 'conservative':
        return 'conservative';
      case 'moderately conservative':
        return 'moderately conservative';
      case 'moderate':
        return 'moderate';
      case 'moderately aggressive':
        return 'moderately aggressive';
      case 'aggressive':
        return 'aggressive';
      default:
        return normalized; // Return lowercase version
    }
  }

  Color _getRiskProfileColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return successGreen;
      case 'moderately conservative':
        return const Color(0xFF8BC34A); // Light green
      case 'moderate':
        return warningOrange;
      case 'moderately aggressive':
        return const Color(0xFFFF9800); // Orange
      case 'aggressive':
        return dangerRed;
      default:
        return subtleGrey;
    }
  }



  void _showAgeRangeDialog() {
    final filters = ref.read(filterProvider);
    final TextEditingController minAgeController = TextEditingController(text: filters.ageRange.start.round().toString());
    final TextEditingController maxAgeController = TextEditingController(text: filters.ageRange.end.round().toString());
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Age Range Filter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle between slider and manual input
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Slider'),
                        value: false,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Manual Input'),
                        value: true,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (!useManualInput) ...[
                  // Slider mode
                  Text('Age: ${filters.ageRange.start.round()} - ${filters.ageRange.end.round()}'),
                  const SizedBox(height: 16),
                  RangeSlider(
                    values: filters.ageRange,
                    min: 18,
                    max: 90,
                    divisions: 72,
                    onChanged: (values) {
                      setState(() {
                        ref.read(filterProvider.notifier).updateAgeRange(values);
                        minAgeController.text = values.start.round().toString();
                        maxAgeController.text = values.end.round().toString();
                      });
                    },
                  ),
                ] else ...[
                  // Manual input mode
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: minAgeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Min Age',
                            border: OutlineInputBorder(),
                            suffixText: 'years',
                          ),
                          onChanged: (value) {
                            final minAge = int.tryParse(value) ?? 18;
                            if (minAge >= 18 && minAge <= 90) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateAgeRange(RangeValues(minAge.toDouble(), filters.ageRange.end));
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: maxAgeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Max Age',
                            border: OutlineInputBorder(),
                            suffixText: 'years',
                          ),
                          onChanged: (value) {
                            final maxAge = int.tryParse(value) ?? 70;
                            if (maxAge >= 18 && maxAge <= 90) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateAgeRange(RangeValues(filters.ageRange.start, maxAge.toDouble()));
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (useManualInput) {
                    final minAge = int.tryParse(minAgeController.text) ?? 18;
                    final maxAge = int.tryParse(maxAgeController.text) ?? 70;
                    ref.read(filterProvider.notifier).updateAgeRange(RangeValues(
                      minAge.clamp(18, 90).toDouble(),
                      maxAge.clamp(18, 90).toDouble(),
                    ));
                  }
                  Navigator.pop(context);
                  setState(() {});
                  
                  // Refresh clients data to ensure UI updates
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSipRangeDialog() {
    final filters = ref.read(filterProvider);
    final TextEditingController minSipController = TextEditingController(text: (filters.sipRange.start * 1000).round().toString());
    final TextEditingController maxSipController = TextEditingController(text: (filters.sipRange.end * 1000).round().toString());
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('SIP Range Filter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle between slider and manual input
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Slider'),
                        value: false,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Manual Input'),
                        value: true,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (!useManualInput) ...[
                  // Slider mode
                  Text('SIP: ₹${(filters.sipRange.start * 1000).round()} - ₹${(filters.sipRange.end * 1000).round()}L'),
                  const SizedBox(height: 16),
                  RangeSlider(
                    values: filters.sipRange,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    onChanged: (values) {
                      setState(() {
                        ref.read(filterProvider.notifier).updateSipRange(values);
                        minSipController.text = (values.start * 1000).round().toString();
                        maxSipController.text = (values.end * 1000).round().toString();
                      });
                    },
                  ),
                ] else ...[
                  // Manual input mode
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: minSipController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Min SIP',
                            border: OutlineInputBorder(),
                            suffixText: '₹',
                          ),
                          onChanged: (value) {
                            final minSip = double.tryParse(value) ?? 0;
                            if (minSip >= 0 && minSip <= 100000) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateSipRange(RangeValues(minSip / 1000, filters.sipRange.end));
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: maxSipController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Max SIP',
                            border: OutlineInputBorder(),
                            suffixText: '₹',
                          ),
                          onChanged: (value) {
                            final maxSip = double.tryParse(value) ?? 100000;
                            if (maxSip >= 0 && maxSip <= 100000) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateSipRange(RangeValues(filters.sipRange.start, maxSip / 1000));
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (useManualInput) {
                    final minSip = double.tryParse(minSipController.text) ?? 0;
                    final maxSip = double.tryParse(maxSipController.text) ?? 100000;
                    ref.read(filterProvider.notifier).updateSipRange(RangeValues(
                      (minSip / 1000).clamp(0, 100),
                      (maxSip / 1000).clamp(0, 100),
                    ));
                  }
                  Navigator.pop(context);
                  setState(() {});
                  
                  // Refresh clients data to ensure UI updates
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAumRangeDialog() {
    final filters = ref.read(filterProvider);
    final TextEditingController minAumController = TextEditingController(text: (filters.aumRange.start * 100000).round().toString());        
    final TextEditingController maxAumController = TextEditingController(text: (filters.aumRange.end * 100000).round().toString());
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('AUM Range Filter'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Toggle between slider and manual input
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Slider'),
                        value: false,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<bool>(
                        title: const Text('Manual Input'),
                        value: true,
                        groupValue: useManualInput,
                        onChanged: (value) => setState(() => useManualInput = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                if (!useManualInput) ...[
                  // Slider mode
                  Text('AUM: ₹${(filters.aumRange.start * 100000).round()}L - ₹${(filters.aumRange.end * 100000).round()}L'),
                  const SizedBox(height: 16),
                  RangeSlider(
                    values: filters.aumRange,
                    min: 0,
                    max: 1000,
                    divisions: 100,
                    onChanged: (values) {
                      setState(() {
                        ref.read(filterProvider.notifier).updateAumRange(values);
                        minAumController.text = (values.start * 100000).round().toString();
                        maxAumController.text = (values.end * 100000).round().toString();
                      });
                    },
                  ),
                ] else ...[
                  // Manual input mode
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: minAumController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Min AUM',
                            border: OutlineInputBorder(),
                            suffixText: '₹L',
                          ),
                          onChanged: (value) {
                            final minAum = double.tryParse(value) ?? 0;
                            if (minAum >= 0 && minAum <= 1000000) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateAumRange(RangeValues(minAum / 100000, filters.aumRange.end));
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: maxAumController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Max AUM',
                            border: OutlineInputBorder(),
                            suffixText: '₹L',
                          ),
                          onChanged: (value) {
                            final maxAum = double.tryParse(value) ?? 1000000;
                            if (maxAum >= 0 && maxAum <= 1000000) {
                              setState(() {
                                ref.read(filterProvider.notifier).updateAumRange(RangeValues(filters.aumRange.start, maxAum / 100000));
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (useManualInput) {
                    final minAum = double.tryParse(minAumController.text) ?? 0;
                    final maxAum = double.tryParse(maxAumController.text) ?? 1000000;
                    ref.read(filterProvider.notifier).updateAumRange(RangeValues(
                      (minAum / 100000).clamp(0, 1000),
                      (maxAum / 100000).clamp(0, 1000),
                    ));
                  }
                  Navigator.pop(context);
                  setState(() {});
                  
                  // Refresh clients data to ensure UI updates
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAreaDialog() {
    final TextEditingController manualAreaController = TextEditingController();
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Select Area'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400, // Fixed height to prevent overflow
              child: Column(
                children: [
                  // Toggle between list and manual input
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Select from List'),
                          value: false,
                          groupValue: useManualInput,
                          onChanged: (value) => setState(() => useManualInput = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Manual Input'),
                          value: true,
                          groupValue: useManualInput,
                          onChanged: (value) => setState(() => useManualInput = value!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  if (!useManualInput) ...[
                    // List mode with scrollable content
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, _) {
                          final clientsAsync = ref.watch(clientsProvider);
                          return clientsAsync.when(
                            data: (clients) {
                              final areas = {'All', ...clients.map((c) => c.area ?? 'N/A')};
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: areas.length,
                                itemBuilder: (context, index) {
                                  final area = areas.elementAt(index);
                                  return ListTile(
                                    title: Text(area),
                                    onTap: () {
                                      setState(() {
                                        ref.read(filterProvider.notifier).updateArea(area);
                                      });
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const Center(child: Text('Error loading areas')),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    // Manual input mode
                    TextField(
controller: manualAreaController,
                      decoration: const InputDecoration(
                        labelText: 'Enter Area',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., Mumbai, Delhi, Bangalore',
                      ),
                      onChanged: (value) {
                        setState(() {
                          ref.read(filterProvider.notifier).updateArea(value.isEmpty ? 'All' : value);
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (useManualInput) {
                    ref.read(filterProvider.notifier).updateArea(manualAreaController.text.isEmpty ? 'All' : manualAreaController.text);
                  }
                  Navigator.pop(context);
                  setState(() {});
                  
                  // Refresh clients data to ensure UI updates
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSourcedByDialog() {
    final filters = ref.read(filterProvider);
    final TextEditingController manualSourcedByController = TextEditingController();
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Sourced By Filter'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Manual Input'),
                      value: true,
                      groupValue: useManualInput,
                      onChanged: (value) {
                        setDialogState(() {
                          useManualInput = value!;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      title: const Text('Dropdown'),
                      value: false,
                      groupValue: useManualInput,
                      onChanged: (value) {
                        setDialogState(() {
                          useManualInput = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (useManualInput) ...[
                TextField(
controller: manualSourcedByController,
                  decoration: const InputDecoration(
                    labelText: 'Enter Sourced By',
                    border: OutlineInputBorder(),
                    hintText: 'e.g., John Smith, Marketing Team',
                  ),
                  onChanged: (value) {
                    ref.read(filterProvider.notifier).updateSourcedBy(value.isEmpty ? 'All' : value);
                  },
                ),
              ] else ...[
                PremiumDropdown<String>(
                  value: filters.selectedSourcedBy == 'All' ? null : filters.selectedSourcedBy,
                  labelText: 'Select Sourced By',
                  items: ['All', 'John Smith', 'Marketing Team', 'Referral Program', 'Website', 'Social Media'].map((sourcedBy) {
                    return DropdownMenuItem<String>(
                      value: sourcedBy,
                      child: Text(sourcedBy),
                    );
                  }).toList(),
                  onChanged: (value) {
                    ref.read(filterProvider.notifier).updateSourcedBy(value ?? 'All');
                  },
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (useManualInput) {
                  ref.read(filterProvider.notifier).updateSourcedBy(manualSourcedByController.text.isEmpty ? 'All' : manualSourcedByController.text);
                }
                Navigator.pop(context);
                setState(() {});
                
                // Refresh clients data to ensure UI updates
                ref.invalidate(clientsProvider);
              },
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSourceDialog() {
    final TextEditingController manualSourceController = TextEditingController();
    bool useManualInput = true;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Select Source'),
            content: SizedBox(
              width: double.maxFinite,
              height: 400, // Fixed height to prevent overflow
              child: Column(
                children: [
                  // Toggle between list and manual input
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Select from List'),
                          value: false,
                          groupValue: useManualInput,
                          onChanged: (value) => setState(() => useManualInput = value!),
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<bool>(
                          title: const Text('Manual Input'),
                          value: true,
                          groupValue: useManualInput,
                          onChanged: (value) => setState(() => useManualInput = value!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  if (!useManualInput) ...[
                    // List mode with scrollable content
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, _) {
                          final clientsAsync = ref.watch(clientsProvider);
                          return clientsAsync.when(
                            data: (clients) {
                              final sources = {'All', ...clients.map((c) => c.source ?? 'N/A')};
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: sources.length,
                                itemBuilder: (context, index) {
                                  final source = sources.elementAt(index);
                                  return ListTile(
                                    title: Text(source),
                                    onTap: () {
                                      setState(() {
                                        ref.read(filterProvider.notifier).updateSource(source);
                                      });
                                      Navigator.pop(context);
                                    },
                                  );
                                },
                              );
                            },
                            loading: () => const Center(child: CircularProgressIndicator()),
                            error: (_, __) => const Center(child: Text('Error loading sources')),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    // Manual input mode
                    TextField(
controller: manualSourceController,
                      decoration: const InputDecoration(
                        labelText: 'Enter Source',
                        border: OutlineInputBorder(),
                        hintText: 'e.g., Referral, Website, Social Media',
                      ),
                      onChanged: (value) {
                        setState(() {
                          ref.read(filterProvider.notifier).updateSource(value.isEmpty ? 'All' : value);
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (useManualInput) {
                    ref.read(filterProvider.notifier).updateSource(manualSourceController.text.isEmpty ? 'All' : manualSourceController.text);
                  }
                  Navigator.pop(context);
                  setState(() {});
                  
                  // Refresh clients data to ensure UI updates
                  ref.invalidate(clientsProvider);
                },
                child: const Text('Apply'),
              ),
            ],
          );
        },
      ),
    );
  }


  // Advanced Profile Filter Dialog Methods
  
  void _showOccupationDialog() {
    final filters = ref.read(filterProvider);
    // Copy currently selected occupations to local state
    List<String> selectedOccupations = List<String>.from(filters.selectedOccupations);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final clientsAsync = ref.watch(clientsProvider);

            final occupations = clientsAsync.when(
              data: (clients) {
                final occupationSet = <String>{};
                for (final client in clients) {
                  final occ = client.occupation?.trim();
                  if (occ != null && occ.isNotEmpty) {
                    occupationSet.add(occ);
                  } else {
                    occupationSet.add('N/A');
                  }
                }
                return occupationSet.toList()..sort();
              },
              loading: () => <String>[],
              error: (_, __) => <String>[],
            );
            
            return AlertDialog(
              title: const Text('Occupation Filter'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: occupations.map((occupation) {
                      final isChecked = selectedOccupations.contains(occupation);
                      return CheckboxListTile(
                        title: Text(occupation),
                        value: isChecked,
                        activeColor: primaryGold,
                        checkColor: Colors.white,
                        onChanged: (value) {
                          setDialogState(() {
                            if (value == true) {
                              selectedOccupations.add(occupation);
                            } else {
                              selectedOccupations.remove(occupation);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      selectedOccupations.clear();
                    });
                  },
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(filterProvider.notifier).updateOccupations(selectedOccupations);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
                  child: const Text('Apply', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
  void _showSegmentationDialog() {
  final filters = ref.read(filterProvider);

    showDialog(
      context: context,
    builder: (context) {
      // Copy currently selected segmentations to local state
      List<String> selectedSegmentations = List<String>.from(filters.selectedSegmentations);

      return StatefulBuilder(
        builder: (context, setDialogState) {
          final availableSegments = SegmentationService.getAvailableSegments();

          return AlertDialog(
        title: const Text('Segmentation Filter'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
          mainAxisSize: MainAxisSize.min,
                  children: availableSegments.map((segment) {
                    final isChecked = selectedSegmentations.contains(segment);
                    return CheckboxListTile(
                      title: Text(segment),
                      subtitle: Text(SegmentationService.getSegmentDescription(segment)),
                      value: isChecked,
              activeColor: primaryGold,
              checkColor: Colors.white,
              onChanged: (value) {
                setDialogState(() {
                  if (value == true) {
                            selectedSegmentations.add(segment);
                  } else {
                            selectedSegmentations.remove(segment);
                  }
                });
              },
                    );
                  }).toList(),
                ),
              ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setDialogState(() {
                    selectedSegmentations.clear();
              });
            },
            child: const Text('Clear All'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
                  ref.read(filterProvider.notifier).updateSegmentations(selectedSegmentations);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
            child: const Text('Apply', style: TextStyle(color: Colors.white)),
          ),
        ],
          );
        },
      );
    },
    );
  }

  bool _matchesTouchpointFilter(Client client) {
    final filters = ref.watch(filterProvider);
    if (filters.selectedTouchpointFilter == 'All') {
      return true;
    }

    try {
      final now = DateTime.now();
      final lastInteractionDate = _getLastInteractionDate(client);
      final daysSinceInteraction = now.difference(lastInteractionDate).inDays;
      
      // Handle edge case: negative days (future dates)
      if (daysSinceInteraction < 0) {
        return false;
      }
      
      switch (filters.selectedTouchpointFilter) {
        case '1-3 months':
          // Show clients who haven't been contacted for 30-90 days (1-3 months)
          return daysSinceInteraction >= 30 && daysSinceInteraction <= 90;
        case '4-8 months':
          // Show clients who haven't been contacted for 120-240 days (4-8 months)
          return daysSinceInteraction >= 120 && daysSinceInteraction <= 240;
        case '8-12 months':
          // Show clients who haven't been contacted for 240-365 days (8-12 months)
          return daysSinceInteraction >= 240 && daysSinceInteraction <= 365;
        case '12-16 months':
          // Show clients who haven't been contacted for 365-480 days (12-16 months)
          return daysSinceInteraction >= 365 && daysSinceInteraction <= 480;
        case '16-24 months':
          // Show clients who haven't been contacted for 480-730 days (16-24 months)
          return daysSinceInteraction >= 480 && daysSinceInteraction <= 730;
        default:
          // Handle unknown filter values gracefully
          print('Warning: Unknown touchpoint filter: ${filters.selectedTouchpointFilter}');
          return true;
      }
    } catch (e) {
      // Handle any date calculation errors gracefully
      print('Error in touchpoint filter: $e');
      return true;
    }
  }

  // Get the last interaction date - real data if available, otherwise fake data
  DateTime _getLastInteractionDate(Client client) {
    // Check if client has real touchpoints
    if (client.touchpoints != null && client.touchpoints!.isNotEmpty) {
      // Use real data - find the most recent touchpoint
      return client.touchpoints!
          .reduce((a, b) => a.date.isAfter(b.date) ? a : b)
          .date;
    } else {
      // Use fake data when no real touchpoints exist
      return _getFakeLastInteractionDate(client);
    }
  }

  // Advanced Profile Filter Methods
  
  bool _matchesSegmentationFilter(Client client) {
    final filters = ref.watch(filterProvider);
    if (filters.selectedSegmentations.isEmpty) return true;
    
    // Use the segmentation service to check if client matches selected segments
    return SegmentationService.clientMatchesSegments(client, filters.selectedSegmentations);
  }
  
  bool _matchesOccupationFilter(Client client) {
    final filters = ref.watch(filterProvider);
    if (filters.selectedOccupations.isEmpty) return true;
    
    // Handle edge cases: null occupation, empty string, whitespace
    final clientOccupation = client.occupation?.trim();
    if (clientOccupation == null || clientOccupation.isEmpty) {
      return filters.selectedOccupations.contains('N/A');
    }
    
    // Case-insensitive comparison for better matching
    return filters.selectedOccupations.any((selectedOcc) => 
      clientOccupation.toLowerCase() == selectedOcc.toLowerCase()
    );
  }

  // Check if the client has real touchpoint data
  bool _hasRealTouchpointData(Client client) {
    return client.touchpoints != null && client.touchpoints!.isNotEmpty;
  }

  // Generate a consistent fake last interaction date for each client
  DateTime _getFakeLastInteractionDate(Client client) {
    // Use client ID hash to generate consistent random dates
    final hash = client.id.hashCode;
    final random = hash % 1000; // 0-999
    
    final now = DateTime.now();
    
    // Generate dates ranging from 1 day ago to 3 years ago
    if (random < 100) {
      // 10% - Recent (1-30 days ago)
      return now.subtract(Duration(days: (random % 30) + 1));
    } else if (random < 300) {
      // 20% - 1-3 months ago
      return now.subtract(Duration(days: (random % 60) + 30));
    } else if (random < 500) {
      // 20% - 3-6 months ago
      return now.subtract(Duration(days: (random % 90) + 90));
    } else if (random < 700) {
      // 20% - 6 months - 1 year ago
      return now.subtract(Duration(days: (random % 180) + 180));
    } else if (random < 900) {
      // 20% - 1-2 years ago
      return now.subtract(Duration(days: (random % 365) + 365));
    } else {
      // 10% - 2-3 years ago
      return now.subtract(Duration(days: (random % 365) + 730));
    }
  }

  // Format the time since last interaction
  String _formatTimeSinceInteraction(DateTime lastInteraction) {
    final now = DateTime.now();
    final difference = now.difference(lastInteraction);
    
    if (difference.inDays < 1) {
      return 'Today';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks week${weeks == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months month${months == 1 ? '' : 's'} ago';
    } else {
      // Convert to years after 12 months
      final totalMonths = (difference.inDays / 30).floor();
      if (totalMonths < 18) {
        return '1 year ago';
      } else if (totalMonths < 24) {
        return '1.5 years ago';
      } else {
        final years = (totalMonths / 12).floor();
        final remainingMonths = totalMonths % 12;
        if (remainingMonths == 0) {
          return '$years year${years == 1 ? '' : 's'} ago';
        } else if (remainingMonths == 6) {
          return '${years}.5 years ago';
        } else {
          return '$years year${years == 1 ? '' : 's'} ago';
        }
      }
    }
  }


  Widget _buildDropdown({required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    final unique = items.toSet().toList();
    return PremiumDropdown<String>(
      value: value,
      items: unique.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
    );
  }

  void _addNewClient(BuildContext context) {
    context.go('/clients/new');
  }

  void _editClient(BuildContext context, Client client) {
    context.go('/clients/${client.id}/edit');
  }

  void _deleteClient(BuildContext context, Client client) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.warning_amber, size: 48, color: Colors.red),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Delete Client',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Are you sure you want to delete ${client.name}?',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          try {
                            // Check if widget is still mounted before using ref
                            if (!mounted) return;
                            
                            await ref.read(deleteClientProvider(client.id).future);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Client deleted successfully'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error deleting client: $e'),
                                  backgroundColor: Colors.red,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderOverview() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [deepBlue, deepBlue.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: deepBlue.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryGold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.analytics, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Client Overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Consumer(
                  builder: (context, ref, _) {
                    final clientsAsync = ref.watch(clientsProvider);
                    return clientsAsync.when(
                      data: (clients) => Text(
                        '${clients.length} total clients in your portfolio',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      loading: () => Text(
                        'Loading client count...',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      error: (_, __) => Text(
                        'Error loading client count',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
      child: TextField(
        controller: _searchController,
        inputFormatters: [UppercaseTextFormatter()],
        decoration: InputDecoration(
          hintText: 'Search clients by name or email...',
          hintStyle: TextStyle(
            color: subtleGrey.withOpacity(0.6),
            fontSize: 16,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.search, color: primaryGold, size: 20),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primaryGold, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(20),
        ),
        onChanged: (value) {
          ref.read(filterProvider.notifier).updateSearchQuery(value.toLowerCase());
        },
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
      child: Column(
        children: [
          // Filter Header with Toggle and Reset Button
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _isFilterExpanded = !_isFilterExpanded;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list, color: primaryGold, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: deepBlue,
                          ),
                        ),
                        const Spacer(),
                        AnimatedRotation(
                          turns: _isFilterExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: deepBlue,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Reset Filters Button
                Consumer(
                  builder: (context, ref, _) {
                    final hasActiveFilters = ref.watch(hasActiveFiltersProvider);
                    return AnimatedOpacity(
                      opacity: hasActiveFilters ? 1.0 : 0.5,
                      duration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: hasActiveFilters ? () {
                          ref.read(filterProvider.notifier).resetFilters();
                        } : null,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: hasActiveFilters ? Colors.red.shade50 : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: hasActiveFilters ? Colors.red.shade200 : Colors.grey.shade300,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh,
                                color: hasActiveFilters ? Colors.red.shade600 : Colors.grey.shade500,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Reset',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: hasActiveFilters ? Colors.red.shade600 : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Collapsible Filter Content
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: _isFilterExpanded ? null : 0,
            child: _isFilterExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter Row 1: Age and SIP Range
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Age: ${filters.ageRange.start.round()}-${filters.ageRange.end.round()}', () => _showAgeRangeDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('SIP: ₹${(filters.sipRange.start * 1000).round()}-₹${(filters.sipRange.end * 1000).round()}L', () => _showSipRangeDialog());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Filter Row 2: AUM Range and Area
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('AUM: ₹${(filters.aumRange.start * 100000).round()}L-₹${(filters.aumRange.end * 100000).round()}L', () => _showAumRangeDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Area: ${filters.selectedArea}', () => _showAreaDialog());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Filter Row 3: Source
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Source: ${filters.selectedSource}', () => _showSourceDialog());
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip('Sourced By: ${filters.selectedSourcedBy}', () => _showSourcedByDialog());
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Advanced Profile Filters Row 1: Occupation and Segmentation
                        Row(
                          children: [
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip(
                                    'Occupation: ${filters.selectedOccupations.isEmpty ? 'All' : filters.selectedOccupations.length == 1 ? filters.selectedOccupations.first : '${filters.selectedOccupations.length} selected'}', 
                                    () => _showOccupationDialog()
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Consumer(
                                builder: (context, ref, _) {
                                  final filters = ref.watch(filterProvider);
                                  return _buildFilterChip(
                                    'Segmentation: ${filters.selectedSegmentations.isEmpty ? 'All' : filters.selectedSegmentations.join(', ')}', 
                                    () => _showSegmentationDialog()
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskProfileChips() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildRiskProfileChip('All'),
            const SizedBox(width: 12),
            _buildRiskProfileChip('Conservative'),
            const SizedBox(width: 12),
            _buildRiskProfileChip('Moderately Conservative'),
            const SizedBox(width: 12),
            _buildRiskProfileChip('Moderate'),
            const SizedBox(width: 12),
            _buildRiskProfileChip('Moderately Aggressive'),
            const SizedBox(width: 12),
            _buildRiskProfileChip('Aggressive'),
          ],
        ),
      ),
    );
  }

  Widget _buildTouchpointDropdownCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(Icons.schedule, color: warningOrange, size: 20),
            const SizedBox(width: 12),
            Text(
              'Last Touchpoint:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTouchpointDropdown(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadcountDisplay() {
    return Consumer(
      builder: (context, ref, _) {
        final filteredClients = ref.watch(filteredClientsProvider);
        final clientsAsync = ref.watch(clientsProvider);
        final hasActiveFilters = ref.watch(hasActiveFiltersProvider);
        
        return clientsAsync.when(
          data: (clients) {
            final totalClients = clients.length;
            final filteredCount = filteredClients.length;
            
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
                    Icon(
                      Icons.people,
                      color: hasActiveFilters ? primaryGold : deepBlue,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Total Headcount:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: hasActiveFilters ? primaryGold.withOpacity(0.1) : deepBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hasActiveFilters ? primaryGold : deepBlue,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        hasActiveFilters ? '$filteredCount of $totalClients' : '$totalClients',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: hasActiveFilters ? primaryGold : deepBlue,
                        ),
                      ),
                    ),
                    if (hasActiveFilters) ...[
                      const SizedBox(width: 8),
                      Text(
                        'clients',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
          loading: () => Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.all(16),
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
            child: Row(
              children: [
                Icon(Icons.people, color: deepBlue, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Total Headcount:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
                  ),
                ),
              ],
            ),
          ),
          error: (error, stack) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            padding: const EdgeInsets.all(16),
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
            child: Row(
              children: [
                Icon(Icons.people, color: Colors.red, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Total Headcount:',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Error loading',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildViewToggle() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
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
            Icon(Icons.view_module, color: primaryGold, size: 20),
            const SizedBox(width: 8),
            Text(
              'View Mode:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: deepBlue,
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
                          color: !_isTableView ? primaryGold : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: !_isTableView ? primaryGold : subtleGrey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.view_list,
                              color: !_isTableView ? Colors.white : subtleGrey,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Row View',
                              style: TextStyle(
                                color: !_isTableView ? Colors.white : subtleGrey,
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
                          color: _isTableView ? primaryGold : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isTableView ? primaryGold : subtleGrey.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.table_chart,
                              color: _isTableView ? Colors.white : subtleGrey,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Table View',
                              style: TextStyle(
                                color: _isTableView ? Colors.white : subtleGrey,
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

  Widget _buildTableView(List<Client> clients) {
    return Container(
      margin: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: _buildHeaderCell('Name')),
                Expanded(flex: 2, child: _buildHeaderCell('AUM')),
                Expanded(flex: 2, child: _buildHeaderCell('SIP')),
                Expanded(flex: 2, child: _buildHeaderCell('Contact Number')),
                Expanded(flex: 1, child: _buildHeaderCell('Dependents')),
                Expanded(flex: 2, child: _buildHeaderCell('Occupation')),
                Expanded(flex: 2, child: _buildHeaderCell('Source')),
                Expanded(flex: 2, child: _buildHeaderCell('Birthday')),
                Expanded(flex: 1, child: _buildHeaderCell('Gender')),
                Expanded(flex: 2, child: _buildHeaderCell('Marital Status')),
                Expanded(flex: 2, child: _buildHeaderCell('Income Group')),
                Expanded(flex: 2, child: _buildHeaderCell('Area')),
                Expanded(flex: 1, child: _buildHeaderCell('Actions')),
              ],
            ),
          ),
          // Table Body with ListView.builder for performance
          Expanded(
            child: ListView.builder(
              itemCount: clients.length,
              itemBuilder: (context, index) {
                final client = clients[index];
                return _buildTableRow(client, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: deepBlue,
        fontSize: 14,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildTableRow(Client client, int index) {
    return Container(
      decoration: BoxDecoration(
        color: index % 2 == 0 ? Colors.white : softWhite.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: subtleGrey.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: InkWell(
        onTap: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.go('/clients/${client.id}');
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Name
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    InfinityClientAvatarCompact(
                      aum: client.aum,
                      avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                      profileImageUrl: client.profilePicturePath,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: EditableDataCell(
                        initialValue: client.name,
                        isBold: true,
                        hintText: 'Name',
                        onSave: (newValue) => _updateClientField(client, 'name', newValue),
                      ),
                    ),
                    if (ClientCompletionService.isIncomplete(client)) ...[
                      const SizedBox(width: 6),
                      Tooltip(
                        message: 'Incomplete Profile\n\nMissing fields:\n${ClientCompletionService.getIncompleteFields(client).join('\n')}',
                        waitDuration: const Duration(milliseconds: 300),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.red,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.warning,
                            size: 12,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              // AUM
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: _formatCurrency(client.aum ?? 0),
                    hintText: 'AUM',
                    keyboardType: TextInputType.number,
                    onSave: (newValue) => _updateClientField(client, 'aum', newValue),
                  ),
                ),
              ),
              // SIP
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: _formatCurrency(client.sipAmount ?? 0),
                    hintText: 'SIP',
                    keyboardType: TextInputType.number,
                    onSave: (newValue) => _updateClientField(client, 'sipAmount', newValue),
                  ),
                ),
              ),
              // Contact Number
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.phone ?? '',
                    hintText: 'Contact',
                    keyboardType: TextInputType.phone,
                    onSave: (newValue) => _updateClientField(client, 'phone', newValue),
                  ),
                ),
              ),
              // Dependents
              Expanded(
                flex: 1,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.dependants?.toString() ?? '',
                    hintText: 'Dependents',
                    keyboardType: TextInputType.number,
                    onSave: (newValue) => _updateClientField(client, 'dependants', newValue),
                  ),
                ),
              ),
              // Occupation
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.occupation ?? '',
                    hintText: 'Occupation',
                    onSave: (newValue) => _updateClientField(client, 'occupation', newValue),
                  ),
                ),
              ),
              // Source
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.source ?? '',
                    hintText: 'Source',
                    onSave: (newValue) => _updateClientField(client, 'source', newValue),
                  ),
                ),
              ),
              // Birthday
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.dateOfBirth != null 
                        ? DateFormat('dd/MM/yyyy').format(client.dateOfBirth!)
                        : '',
                    hintText: 'Birthday',
                    onSave: (newValue) => _updateClientField(client, 'dateOfBirth', newValue),
                  ),
                ),
              ),
              // Gender
              Expanded(
                flex: 1,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.gender ?? '',
                    hintText: 'Gender',
                    onSave: (newValue) => _updateClientField(client, 'gender', newValue),
                  ),
                ),
              ),
              // Marital Status
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.maritalStatus ?? '',
                    hintText: 'Marital Status',
                    onSave: (newValue) => _updateClientField(client, 'maritalStatus', newValue),
                  ),
                ),
              ),
              // Income Group
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.incomeGroup ?? '',
                    hintText: 'Income Group',
                    onSave: (newValue) => _updateClientField(client, 'incomeGroup', newValue),
                  ),
                ),
              ),
              // Area
              Expanded(
                flex: 2,
                child: Center(
                  child: EditableDataCell(
                    initialValue: client.area ?? '',
                    hintText: 'Area',
                    onSave: (newValue) => _updateClientField(client, 'area', newValue),
                  ),
                ),
              ),
              // Actions - only delete icon
              Expanded(
                flex: 1,
                child: Center(
                  child: IconButton(
                    onPressed: () => _deleteClient(context, client),
                    icon: Icon(Icons.delete, color: dangerRed, size: 18),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Update Client field inline
  Future<void> _updateClientField(Client client, String fieldName, String newValue) async {
    try {
      // Parse currency values
      double? parseCurrency(String value) {
        if (value.isEmpty) return null;
        // Remove currency symbols and commas
        final cleaned = value.replaceAll(RegExp(r'[₹,\s]'), '');
        // Handle Lakhs (L) and Crores (Cr)
        if (cleaned.toUpperCase().endsWith('L')) {
          final num = double.tryParse(cleaned.substring(0, cleaned.length - 1));
          return num != null ? num * 100000 : null;
        } else if (cleaned.toUpperCase().endsWith('CR')) {
          final num = double.tryParse(cleaned.substring(0, cleaned.length - 2));
          return num != null ? num * 10000000 : null;
        }
        return double.tryParse(cleaned);
      }

      // Parse date of birth if needed
      DateTime? parseDateOfBirth(String value) {
        if (value.isEmpty) return null;
        try {
          // Try parsing dd/MM/yyyy format
          final parts = value.split('/');
          if (parts.length == 3) {
            return DateTime(
              int.parse(parts[2]), // year
              int.parse(parts[1]), // month
              int.parse(parts[0]), // day
            );
          }
          // Try ISO format
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }

      // Create updated Client object with ALL editable fields
      final updatedClient = client.copyWith(
        name: fieldName == 'name' ? newValue : client.name,
        age: fieldName == 'age' ? (int.tryParse(newValue) ?? client.age) : client.age,
        riskProfile: fieldName == 'riskProfile' ? newValue : client.riskProfile,
        aum: fieldName == 'aum' ? parseCurrency(newValue) : client.aum,
        sipAmount: fieldName == 'sipAmount' ? parseCurrency(newValue) : client.sipAmount,
        area: fieldName == 'area' ? (newValue.isEmpty ? null : newValue) : client.area,
        // Additional fields for full table sync
        phone: fieldName == 'phone' ? (newValue.isEmpty ? null : newValue) : client.phone,
        dependants: fieldName == 'dependants' ? (int.tryParse(newValue)) : client.dependants,
        occupation: fieldName == 'occupation' ? (newValue.isEmpty ? null : newValue) : client.occupation,
        source: fieldName == 'source' ? (newValue.isEmpty ? null : newValue) : client.source,
        dateOfBirth: fieldName == 'dateOfBirth' ? parseDateOfBirth(newValue) : client.dateOfBirth,
        gender: fieldName == 'gender' ? (newValue.isEmpty ? null : newValue) : client.gender,
        maritalStatus: fieldName == 'maritalStatus' ? (newValue.isEmpty ? null : newValue) : client.maritalStatus,
        incomeGroup: fieldName == 'incomeGroup' ? (newValue.isEmpty ? null : newValue) : client.incomeGroup,
      );

      // Update via provider
      await ref.read(updateClientProvider(updatedClient).future);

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

  String _formatCurrency(double amount) {
    return IndianCurrencyUtils.formatCurrency(amount);
  }

  String _formatCurrencyFull(double amount) {
    return IndianCurrencyUtils.formatCurrencyFull(amount);
  }

  void _showDeleteAllConfirmation() {
    final clientsAsync = ref.read(clientsProvider);
    
    clientsAsync.whenData((clients) {
      if (clients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No clients to delete'),
            backgroundColor: warningOrange,
          ),
        );
        return;
      }
      
      showDialog(
        context: context,
        builder: (context) {
          final passwordController = TextEditingController();
          final formKey = GlobalKey<FormState>();
          
          return StatefulBuilder(
            builder: (context, setState) {
              bool obscurePassword = true;
              bool isVerifying = false;
              int passwordAttempts = 0; // Track password attempts (max 2)
              
              // Add listener to password controller to enable/disable delete button
              passwordController.addListener(() {
                setState(() {}); // Rebuild to update button state
              });
              
              return AlertDialog(
          title: const Text(
            'Delete All Clients',
            style: TextStyle(color: dangerRed, fontWeight: FontWeight.bold),
          ),
                content: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you absolutely sure you want to delete ALL ${clients.length} clients?',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: dangerRed.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: dangerRed.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning, color: dangerRed, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'This action cannot be undone!',
                        style: TextStyle(
                          color: dangerRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
                        const SizedBox(height: 20),
                        const Text(
                          'Please enter your login password to confirm:',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Enter your login password',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword ? Icons.visibility : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                          enabled: !isVerifying,
                        ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
                    onPressed: isVerifying ? null : () {
                      passwordController.dispose();
                      Navigator.of(context).pop();
                    },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
                    onPressed: (isVerifying || passwordController.text.isEmpty) ? null : () async {
                      if (!formKey.currentState!.validate()) return;
                      
                      setState(() {
                        isVerifying = true;
                      });
                      
                      // Verify password by re-authenticating
                      try {
                        final authService = ref.read(authServiceProvider);
                        final currentUser = authService.currentUser;
                        
                        if (currentUser?.email == null) {
                          throw Exception('No user logged in');
                        }
                        
                        // Re-authenticate with current email and entered password
                        await authService.signInWithEmailAndPassword(
                          currentUser!.email!,
                          passwordController.text,
                        );
                        
                        // Password verified successfully, proceed with deletion
                        if (context.mounted) {
                          passwordController.dispose();
                Navigator.of(context).pop();
                _deleteAllClients(clients);
                        }
                      } catch (e) {
                        setState(() {
                          isVerifying = false;
                          passwordAttempts++;
                        });
                        
                        if (context.mounted) {
                          // Check if this is the second failed attempt
                          if (passwordAttempts >= 2) {
                            // Disable delete button and send email warning
                            await _disableDeleteButton();
                            final authService = ref.read(authServiceProvider);
                            final userForWarning = authService.currentUser;
                            final userEmailForWarning = userForWarning?.email ?? '';
                            if (userEmailForWarning.isNotEmpty) {
                              await _sendDeleteAttemptWarningEmail(userEmailForWarning);
                            }
                            
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('❌ DELETE ALL CLIENTS BUTTON HAS BEEN DISABLED DUE TO MULTIPLE FAILED ATTEMPTS. A WARNING EMAIL HAS BEEN SENT.'),
                                backgroundColor: dangerRed,
                                duration: Duration(seconds: 5),
                              ),
                            );
                            
                            passwordController.dispose();
                            Navigator.of(context).pop();
                          } else {
                            // First failed attempt - show warning
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('❌ Wrong password. Last try.'),
                                backgroundColor: dangerRed,
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        }
                      }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerRed,
                foregroundColor: Colors.white,
              ),
                    child: isVerifying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Delete All'),
            ),
          ],
              );
            },
          );
        },
      );
    });
  }

  Future<void> _deleteAllClients(List<Client> clients) async {
    try {
      final service = ref.read(supabaseDataServiceProvider);
      
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
      
      // Delete all clients
      await service.deleteAllClients();
      
      // Invalidate and refresh the clients list
      ref.invalidate(clientsProvider);
      
      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully deleted ${clients.length} clients'),
            backgroundColor: successGreen,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting clients: $e'),
            backgroundColor: dangerRed,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _sendDeleteAttemptWarningEmail(String userEmail) async {
    try {
      // Get MFD email from mfds table
      final supabaseService = ref.read(supabaseDataServiceProvider);
      final mfdProfile = await supabaseService.getMfdProfile();
      final mfdEmail = mfdProfile?['email'] as String? ?? userEmail; // Fallback to user email if MFD email not found
      
      if (mfdEmail.isEmpty) {
        print('WARNING: MFD email not found, cannot send warning email');
        return;
      }
      
      // Prepare email content
      final subject = '⚠️ SECURITY ALERT: Multiple Failed Delete All Clients Attempts';
      final htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background-color: #dc3545; color: white; padding: 20px; text-align: center; }
        .content { padding: 20px; background-color: #f8f9fa; }
        .warning { background-color: #fff3cd; border-left: 4px solid #ffc107; padding: 15px; margin: 15px 0; }
        .details { background-color: white; padding: 15px; margin: 15px 0; border-radius: 5px; }
        .footer { text-align: center; padding: 20px; color: #666; font-size: 12px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>⚠️ SECURITY ALERT</h1>
        </div>
        <div class="content">
            <div class="warning">
                <h2>⚠️ Multiple Failed Password Attempts Detected</h2>
                <p>Someone attempted to delete ALL your clients information but entered the wrong password <strong>TWICE</strong>.</p>
            </div>
            
            <div class="details">
                <h3>Alert Details:</h3>
                <p><strong>User Email:</strong> $userEmail</p>
                <p><strong>Time:</strong> ${DateTime.now().toString()}</p>
                <p><strong>Action Attempted:</strong> Delete All Clients</p>
                <p><strong>Result:</strong> Delete All Clients button has been DISABLED for security.</p>
            </div>
            
            <div class="warning">
                <p><strong>⚠️ IMPORTANT:</strong></p>
                <p>For your security, the "Delete All Clients" button has been permanently disabled. If this was you and you need to re-enable it, please contact support.</p>
            </div>
        </div>
        <div class="footer">
            <p>This is an automated security alert from Advisor 360</p>
            <p>If you did not attempt this action, please secure your account immediately.</p>
        </div>
    </div>
</body>
</html>
      ''';
      
      // Send email via Python backend
      try {
        final response = await http.post(
          Uri.parse('http://localhost:8000/send-email'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: json.encode({
            'to': mfdEmail,
            'subject': subject,
            'html_content': htmlContent,
          }),
        );
        
        if (response.statusCode == 200) {
          print('✅ Warning email sent successfully to $mfdEmail');
        } else {
          print('❌ Failed to send warning email. Status: ${response.statusCode}');
        }
      } catch (e) {
        print('❌ Error sending warning email via backend: $e');
        // Fallback: Try using EmailService if available
        try {
          await EmailService.sendEmail(
            to: mfdEmail,
            subject: subject,
            body: htmlContent,
            isHtml: true,
          );
          print('✅ Warning email sent via EmailService to $mfdEmail');
        } catch (emailError) {
          print('❌ Error sending email via EmailService: $emailError');
        }
      }
    } catch (e) {
      print('❌ Error in _sendDeleteAttemptWarningEmail: $e');
    }
  }

}

class _ClientsShimmer extends StatelessWidget {
  const _ClientsShimmer();
  
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        return Container(
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Shimmer avatar
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(width: 20),
                // Shimmer content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            height: 16,
                            width: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            height: 16,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}