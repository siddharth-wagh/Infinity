import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

class NcaWidget extends ConsumerWidget {
  const NcaWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ncaAsync = ref.watch(ncaEntriesProvider);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('Recent Prospects/Leads', style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/nca'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ncaAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const _EmptyState();
                }
                final recent = List<NCA>.from(items)
                  ..sort((a, b) => b.date.compareTo(a.date));
                final take = recent.take(3).toList();
                return Column(
                  children: [
                    for (final e in take) _NcaTile(entry: e),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NcaTile extends ConsumerWidget {
  final NCA entry;
  const _NcaTile({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: const CircleAvatar(child: Icon(Icons.person_add)),
      title: clientsAsync.when(
        loading: () => const Text('...'),
        error: (_, __) => const Text('Unknown client'),
        data: (clients) {
          final c = clients.firstWhere(
            (x) => x.id == entry.clientId,
            orElse: () => Client(
              id: 'unknown', name: 'Unknown', age: 0, riskProfile: 'N/A', netWorthHistory: [], events: [], tasks: [],
            ),
          );
          final displayName = entry.clientId.startsWith('system_prospect_client')
              ? '${entry.prospectName ?? 'Prospect'} (Prospect)'
              : c.name;
          return Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis);
        },
      ),
      subtitle: Text('${entry.product ?? 'Prospects/Leads'} • ₹${entry.amount.toStringAsFixed(0)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${entry.date.day}/${entry.date.month}'),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete, size: 20),
            color: Colors.red,
            onPressed: () => _showDeleteConfirmation(context, ref, entry),
            tooltip: 'Delete Prospects/Leads',
          ),
        ],
      ),
      onTap: () => context.go('/nca'),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, NCA entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 12),
            Text('Delete Prospects/Leads'),
          ],
        ),
        content: Text('Are you sure you want to delete this Prospects/Leads entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteNca(context, ref, entry);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteNca(BuildContext context, WidgetRef ref, NCA entry) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.deleteNCAEntry(entry.id);
      ref.invalidate(ncaEntriesProvider);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Prospects/Leads deleted successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting Prospects/Leads: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: const [
          Icon(Icons.inbox, color: Colors.grey),
          SizedBox(height: 8),
          Text('No Prospects/Leads yet', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}


