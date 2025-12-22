import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../providers/filter_provider.dart';
import '../../../data/providers.dart';
import '../../../data/models.dart';

/// Compact headcount display widget that shows filtered client count
/// Placed outside the advanced filter section for better visibility
class CompactHeadcountDisplay extends ConsumerWidget {
  const CompactHeadcountDisplay({super.key});

  // Premium color palette
  static const Color primaryGold = Color(0xFFD8B04E);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredClients = ref.watch(filteredClientsProvider);
    final clientsAsync = ref.watch(clientsProvider);
    final ncaAsync = ref.watch(ncaEntriesProvider);
    
    return clientsAsync.when(
      data: (clients) {
        // Get actual clients (not prospects)
        final filteredActualClients = filteredClients.where((client) => !client.id.startsWith('system_prospect_client')).toList();
        
        // Get total counts for reference
        final totalActualClients = clients.where((client) => !client.id.startsWith('system_prospect_client')).length;
        
        // Get prospect count from NCAs (not from clients)
        final prospectCount = ncaAsync.maybeWhen(
          data: (ncas) => ncas.length, // NCAs without conversionDate are prospects
          orElse: () => 0,
        );
        
        final filteredProspectCount = ncaAsync.maybeWhen(
          data: (ncas) {
            // Filter NCAs that match the current search/filter criteria
            // For now, just return total count - filtering by name would require more complex logic
            return ncas.length;
          },
          orElse: () => 0,
        );
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                Icons.people,
                color: primaryGold,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Filtered Results:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: primaryGold,
                    width: 1,
                  ),
                ),
                child: Text(
                  '${filteredActualClients.length} actual clients',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: primaryGold,
                  ),
                ),
              ),
              if (filteredProspectCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '$filteredProspectCount prospects',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue.shade700,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              // Show total breakdown
              Text(
                'of $totalActualClients total actual${prospectCount > 0 ? ' + $prospectCount prospects' : ''}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: subtleGrey,
                ),
              ),
            ],
          ),
        );
      },
      loading: () => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.people,
              color: primaryGold,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'Loading...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ],
        ),
      ),
      error: (_, __) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.people,
              color: primaryGold,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'Error loading count',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
