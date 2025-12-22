import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models.dart';
import '../../services/duplicate_removal_service.dart';
import '../../data/providers.dart';

class DuplicateManagementScreen extends ConsumerStatefulWidget {
  const DuplicateManagementScreen({super.key});

  @override
  ConsumerState<DuplicateManagementScreen> createState() => _DuplicateManagementScreenState();
}

class _DuplicateManagementScreenState extends ConsumerState<DuplicateManagementScreen> {
  final DuplicateRemovalService _duplicateService = DuplicateRemovalService();
  
  Map<String, List<List<Client>>> _duplicates = {};
  bool _isLoading = false;
  bool _isRemoving = false;
  String _selectedCriteria = 'email';
  int _currentProgress = 0;
  int _totalGroups = 0;

  @override
  void initState() {
    super.initState();
    _findDuplicates();
  }

  Future<void> _findDuplicates() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final duplicates = await _duplicateService.findDuplicates();
      setState(() {
        _duplicates = duplicates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorSnackBar('Error finding duplicates: $e');
    }
  }

  Future<void> _removeDuplicates() async {
    final duplicateGroups = _duplicates[_selectedCriteria] ?? [];
    if (duplicateGroups.isEmpty) return;

    setState(() {
      _isRemoving = true;
      _currentProgress = 0;
      _totalGroups = duplicateGroups.length;
    });

    try {
      final result = await _duplicateService.removeDuplicates(
        duplicateGroups: duplicateGroups,
        criteria: _selectedCriteria,
        onProgress: (current, total) {
          setState(() {
            _currentProgress = current;
          });
        },
      );

      setState(() {
        _isRemoving = false;
      });

      _showResultsDialog(
        'Duplicates Removed',
        'Successfully removed ${result['removed']} duplicate clients.\nErrors: ${result['errors']}',
      );

      // Refresh duplicates
      _findDuplicates();
      
      // Refresh clients list
      ref.invalidate(clientsProvider);
    } catch (e) {
      setState(() {
        _isRemoving = false;
      });
      _showErrorSnackBar('Error removing duplicates: $e');
    }
  }

  Future<void> _mergeDuplicates() async {
    final duplicateGroups = _duplicates[_selectedCriteria] ?? [];
    if (duplicateGroups.isEmpty) return;

    setState(() {
      _isRemoving = true;
      _currentProgress = 0;
      _totalGroups = duplicateGroups.length;
    });

    try {
      final result = await _duplicateService.mergeDuplicates(
        duplicateGroups: duplicateGroups,
        criteria: _selectedCriteria,
        onProgress: (current, total) {
          setState(() {
            _currentProgress = current;
          });
        },
      );

      setState(() {
        _isRemoving = false;
      });

      _showResultsDialog(
        'Duplicates Merged',
        'Successfully merged ${result['merged']} duplicate clients.\nErrors: ${result['errors']}',
      );

      // Refresh duplicates
      _findDuplicates();
      
      // Refresh clients list
      ref.invalidate(clientsProvider);
    } catch (e) {
      setState(() {
        _isRemoving = false;
      });
      _showErrorSnackBar('Error merging duplicates: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Duplicate Management'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _findDuplicates,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Criteria Selection
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Text('Duplicate Criteria:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButton<String>(
                          value: _selectedCriteria,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 'email', child: Text('Email')),
                            DropdownMenuItem(value: 'phone', child: Text('Phone')),
                            DropdownMenuItem(value: 'pan', child: Text('PAN Number')),
                            DropdownMenuItem(value: 'name', child: Text('Name')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedCriteria = value!;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Statistics
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Email Duplicates',
                          _duplicates['email']?.length ?? 0,
                          Colors.red,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'Phone Duplicates',
                          _duplicates['phone']?.length ?? 0,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'PAN Duplicates',
                          _duplicates['pan']?.length ?? 0,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatCard(
                          'Name Duplicates',
                          _duplicates['name']?.length ?? 0,
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Action Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isRemoving ? null : _removeDuplicates,
                          icon: const Icon(Icons.delete_forever),
                          label: const Text('Remove Duplicates'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isRemoving ? null : _mergeDuplicates,
                          icon: const Icon(Icons.merge),
                          label: const Text('Merge Duplicates'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Progress Indicator
                if (_isRemoving) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        LinearProgressIndicator(
                          value: _totalGroups > 0 ? _currentProgress / _totalGroups : 0,
                        ),
                        const SizedBox(height: 8),
                        Text('Processing group $_currentProgress of $_totalGroups'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                
                // Duplicates List
                Expanded(
                  child: _buildDuplicatesList(),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
            Text('groups', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildDuplicatesList() {
    final duplicateGroups = _duplicates[_selectedCriteria] ?? [];
    
    if (duplicateGroups.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 64, color: Colors.green),
            SizedBox(height: 16),
            Text('No duplicates found!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Your client database is clean.', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: duplicateGroups.length,
      itemBuilder: (context, index) {
        final group = duplicateGroups[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ExpansionTile(
            title: Text('Group ${index + 1} (${group.length} duplicates)'),
            subtitle: Text(_getGroupSubtitle(group)),
            children: group.map((client) => _buildClientTile(client)).toList(),
          ),
        );
      },
    );
  }

  String _getGroupSubtitle(List<Client> group) {
    switch (_selectedCriteria) {
      case 'email':
        return 'Email: ${group.first.email}';
      case 'phone':
        return 'Phone: ${group.first.phone}';
      case 'pan':
        return 'PAN: ${group.first.panNumber}';
      case 'name':
        return 'Name: ${group.first.name}';
      default:
        return '${group.length} duplicates';
    }
  }

  Widget _buildClientTile(Client client) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.blue[100],
        child: Text(
          client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
          style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(client.name.isNotEmpty ? client.name : 'Unknown'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (client.email != null && client.email!.isNotEmpty)
            Text('Email: ${client.email}'),
          if (client.phone != null && client.phone!.isNotEmpty)
            Text('Phone: ${client.phone}'),
          if (client.panNumber != null && client.panNumber!.isNotEmpty)
            Text('PAN: ${client.panNumber}'),
          Text('ID: ${client.id}'),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _showDeleteConfirmation(client),
      ),
    );
  }

  void _showDeleteConfirmation(Client client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Client'),
        content: Text('Are you sure you want to delete ${client.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteClient(client);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteClient(Client client) async {
    try {
      // Use Supabase client directly
      final supabase = Supabase.instance.client;
      await supabase.from('clients').delete().eq('id', client.id);
      _showSuccessSnackBar('Client deleted successfully');
      _findDuplicates();
      ref.invalidate(clientsProvider);
    } catch (e) {
      _showErrorSnackBar('Error deleting client: $e');
    }
  }

  void _showResultsDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
