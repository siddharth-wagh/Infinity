import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';
import '../client_detail/client_profile_screen.dart';

class ClientsScreen extends ConsumerStatefulWidget {
  const ClientsScreen({super.key});

  @override
  ConsumerState<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends ConsumerState<ClientsScreen> {
  String _searchQuery = '';
  String _selectedRiskProfile = 'All';
  RangeValues _ageRange = const RangeValues(18, 70);
  String _selectedArea = 'All';
  String _selectedSource = 'All';
  String _selectedSourcedBy = 'All';

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: const Text('Clients'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(clientsProvider),
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: () => context.go('/clients/import'),
            tooltip: 'Import',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search clients...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('All'),
                const SizedBox(width: 8),
                _buildFilterChip('Conservative'),
                const SizedBox(width: 8),
                _buildFilterChip('Moderate'),
                const SizedBox(width: 8),
                _buildFilterChip('Aggressive'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          // Clients list
          Expanded(
            child: clientsAsync.when(
              data: (clients) {
                // Collect distinct filters
                final areas = {'All', ...clients.map((c) => c.area ?? 'N/A')};
                final sources = {'All', ...clients.map((c) => c.source ?? 'N/A')};
                final sourcedBy = {'All', ...clients.map((c) => c.sourcedBy ?? 'N/A')};

                // Apply filters
                final filteredClients = clients.where((client) {
                  // Apply search filter
                  final matchesSearch = _searchQuery.isEmpty ||
                      client.name.toLowerCase().contains(_searchQuery) ||
                      (client.email?.toLowerCase().contains(_searchQuery) ?? false);
                  
                  // Apply risk profile filter
                  final matchesRiskProfile = _selectedRiskProfile == 'All' ||
                      client.riskProfile == _selectedRiskProfile;
                  // Age range
                  final matchesAge = client.age >= _ageRange.start && client.age <= _ageRange.end;
                  // Area/source filters
                  final matchesArea = _selectedArea == 'All' || (client.area ?? 'N/A') == _selectedArea;
                  final matchesSource = _selectedSource == 'All' || (client.source ?? 'N/A') == _selectedSource;
                  final matchesSourcedBy = _selectedSourcedBy == 'All' || (client.sourcedBy ?? 'N/A') == _selectedSourcedBy;
                  
                  return matchesSearch && matchesRiskProfile && matchesAge && matchesArea && matchesSource && matchesSourcedBy;
                }).toList();
                
                if (filteredClients.isEmpty) {
                  return const Center(
                    child: Text('No clients found'),
                  );
                }
                
                return ListView.builder(
                  itemCount: filteredClients.length,
                  itemBuilder: (context, index) {
                    final client = filteredClients[index];
                    return _buildClientCard(context, client);
                  },
                );
              },
              loading: () => const _ClientsShimmer(),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading clients: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(clientsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addNewClient(context),
        child: const Icon(Icons.add),
        tooltip: 'Add New Client',
      ),
    );
  }

  Widget _buildFilterChip(String riskProfile) {
    final isSelected = _selectedRiskProfile == riskProfile;
    
    return FilterChip(
      label: Text(riskProfile),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedRiskProfile = selected ? riskProfile : 'All';
        });
      },
      backgroundColor: Colors.grey[200],
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildClientCard(BuildContext context, Client client) {
    // Keep simple card: show name only
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: InkWell(
        onTap: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) context.go('/clients/${client.id}');
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row with name and actions
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        // simplified: no extra details
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _editClient(context, client);
                          break;
                        case 'delete':
                          _deleteClient(context, client);
                          break;
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Filter Clients'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              const Text('Risk Profile'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildFilterChip('All'),
                  _buildFilterChip('Conservative'),
                  _buildFilterChip('Moderate'),
                  _buildFilterChip('Aggressive'),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Age Range'),
              RangeSlider(
                values: _ageRange,
                min: 18,
                max: 90,
                divisions: 72,
                labels: RangeLabels('${_ageRange.start.round()}', '${_ageRange.end.round()}'),
                onChanged: (v) => setState(() => _ageRange = v),
              ),
              const SizedBox(height: 16),
              const Text('Area'),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedArea,
                items: ['All', ...{...ref.read(clientsProvider).maybeWhen(data: (c) => c.map((e) => e.area ?? 'N/A').toSet().toList(), orElse: () => <String>[])}],
                onChanged: (v) => setState(() => _selectedArea = v ?? 'All'),
              ),
              const SizedBox(height: 12),
              const Text('Sourced From'),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedSource,
                items: ['All', ...{...ref.read(clientsProvider).maybeWhen(data: (c) => c.map((e) => e.source ?? 'N/A').toSet().toList(), orElse: () => <String>[])}],
                onChanged: (v) => setState(() => _selectedSource = v ?? 'All'),
              ),
              const SizedBox(height: 12),
              const Text('Sourced By'),
              const SizedBox(height: 8),
              _buildDropdown(
                value: _selectedSourcedBy,
                items: ['All', ...{...ref.read(clientsProvider).maybeWhen(data: (c) => c.map((e) => e.sourcedBy ?? 'N/A').toSet().toList(), orElse: () => <String>[])}],
                onChanged: (v) => setState(() => _selectedSourcedBy = v ?? 'All'),
              ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDropdown({required String value, required List<String> items, required ValueChanged<String?> onChanged}) {
    final unique = items.toSet().toList();
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: unique.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      decoration: const InputDecoration(border: OutlineInputBorder()),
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
        return AlertDialog(
          title: const Text('Delete Client'),
          content: Text('Are you sure you want to delete ${client.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  final firestoreService = ref.read(firestoreServiceProvider);
                  await firestoreService.deleteClient(client.id);
                  ref.refresh(clientsProvider);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Client deleted successfully')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting client: $e')),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _ClientsShimmer extends StatelessWidget {
  const _ClientsShimmer();
  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Container(
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[200],
          ),
        );
      },
    );
  }
}