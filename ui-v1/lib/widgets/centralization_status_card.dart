import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../data/providers.dart';

/// Smart Centralization Status Card
/// Displays the health status of tasks, NCA, EBU, goals, and follow-ups
class CentralizationStatusCard extends ConsumerWidget {
  const CentralizationStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(centralizationStatusProvider);

    return statusAsync.when(
      data: (status) {
        if (status == null) {
          return _buildLoadingCard();
        }

        final isHealthy = status['isHealthy'] as bool? ?? true;
        final totalIssues = status['totalIssues'] as int? ?? 0;
        final lastChecked = status['lastChecked'] as String?;

        return InkWell(
          onTap: () => _showDetailsDialog(context, status),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: isHealthy
                    ? const Color(0xFF10B981).withOpacity(0.3)
                    : const Color(0xFFF59E0B).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isHealthy
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : const Color(0xFFF59E0B).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isHealthy ? Icons.check_circle : Icons.warning,
                      color: isHealthy
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Centralization Status',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isHealthy ? '✅ Healthy' : '⚠️ Attention Needed',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isHealthy
                                ? const Color(0xFF10B981)
                                : const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Issues Count
              if (totalIssues > 0) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: Colors.orange[700],
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$totalIssues issue${totalIssues > 1 ? 's' : ''} need attention',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              // Last checked time
              if (lastChecked != null)
                Text(
                  'Last checked: ${_formatLastChecked(lastChecked)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
            ],
          ),
          ),
        );
      },
      loading: () => _buildLoadingCard(),
      error: (error, stack) => _buildErrorCard(error.toString()),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 32),
          const SizedBox(height: 8),
          Text(
            'Error loading status',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _formatLastChecked(String lastChecked) {
    try {
      final dateTime = DateTime.parse(lastChecked);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else {
        return DateFormat('MMM dd, HH:mm').format(dateTime);
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  void _showDetailsDialog(BuildContext context, Map<String, dynamic> status) {
    final overdueTasks = status['overdueTasks'] as int? ?? 0;
    final incompleteTasks = status['incompleteTasks'] as int? ?? 0;
    final overdueNCA = status['overdueNCA'] as int? ?? 0;
    final overdueEBU = status['overdueEBU'] as int? ?? 0;
    final missingFollowUps = status['missingFollowUps'] as int? ?? 0;
    final overdueGoals = status['overdueGoals'] as int? ?? 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.dashboard, color: Color(0xFF1E3A8A), size: 24),
            SizedBox(width: 12),
            Text(
              'Centralization Details',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E3A8A),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Overdue Tasks', overdueTasks, Icons.task_alt, Colors.red),
              const SizedBox(height: 12),
              _buildDetailRow('Incomplete Tasks (Today)', incompleteTasks, Icons.pending, Colors.orange),
              const SizedBox(height: 12),
              _buildDetailRow('Overdue NCA', overdueNCA, Icons.description, Colors.purple),
              const SizedBox(height: 12),
              _buildDetailRow('Overdue EBU', overdueEBU, Icons.event_busy, Colors.blue),
              const SizedBox(height: 12),
              _buildDetailRow('Missing Follow-ups', missingFollowUps, Icons.phone_callback, Colors.teal),
              const SizedBox(height: 12),
              _buildDetailRow('Overdue Goals', overdueGoals, Icons.flag, Colors.amber),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, int count, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: count > 0 ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: count > 0 ? color : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}

