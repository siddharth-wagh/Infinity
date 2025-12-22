import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

class EbuWidget extends ConsumerWidget {
  const EbuWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ebuAsync = ref.watch(ebuEntriesProvider);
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
                const Text('Recent Business Opportunities', style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/ebu'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ebuAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return const _EmptyState();
                }
                final recent = List<EBU>.from(items)
                  ..sort((a, b) => b.date.compareTo(a.date));
                final take = recent.take(5).toList();
                return Column(
                  children: [
                    for (final e in take) _EbuTile(entry: e),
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

class _EbuTile extends ConsumerWidget {
  final EBU entry;
  const _EbuTile({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 6),
      leading: const CircleAvatar(child: Icon(Icons.business)),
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
          return Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis);
        },
      ),
      subtitle: Text('${entry.product ?? 'Business Opportunity'} • ₹${entry.amount.toStringAsFixed(0)}'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${entry.date.day}/${entry.date.month}'),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete, size: 20),
            color: Colors.red,
            onPressed: () => _showDeleteConfirmation(context, ref, entry),
            tooltip: 'Delete Business Opportunity',
          ),
        ],
      ),
      onTap: () => context.go('/ebu'),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref, EBU entry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 12),
            Text('Delete Business Opportunity'),
          ],
        ),
        content: Text('Are you sure you want to delete this business opportunity?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteEbu(context, ref, entry);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteEbu(BuildContext context, WidgetRef ref, EBU entry) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.deleteEBUEntry(entry.id);
      ref.invalidate(ebuEntriesProvider);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business opportunity deleted successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting business opportunity: $e'), backgroundColor: Colors.red),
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
          Text('No Business Opportunities yet', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}


