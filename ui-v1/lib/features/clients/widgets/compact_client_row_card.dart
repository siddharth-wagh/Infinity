import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../data/models.dart';
import '../../../shared/indian_currency_utils.dart';
import '../../../services/client_completion_service.dart';

/// Compact client row card with modern styling and reduced height
/// Optimized for space efficiency while maintaining readability
class CompactClientRowCard extends StatelessWidget {
  final Client client;
  final bool isProspectClient;
  final VoidCallback? onProspectConvert;
  final VoidCallback? onProspectFollowUp;
  final VoidCallback? onProspectDelete;

  const CompactClientRowCard({
    super.key,
    required this.client,
    this.isProspectClient = false,
    this.onProspectConvert,
    this.onProspectFollowUp,
    this.onProspectDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFF6F8FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.black.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.go('/clients/${client.id}');
              }
            });
          },
          borderRadius: BorderRadius.circular(12),
          hoverColor: const Color(0xFFD8B04E).withOpacity(0.05),
          splashColor: const Color(0xFFD8B04E).withOpacity(0.1),
          highlightColor: const Color(0xFFD8B04E).withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Client Info - 35% width
                Expanded(
                  flex: 35,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              client.name,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2937),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (client.phone != null && client.phone!.isNotEmpty) ...[
                            Icon(
                              Icons.phone,
                              size: 12,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              client.phone!,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF6B7280),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ] else ...[
                            Text(
                              client.email ?? 'No email',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: Color(0xFF6B7280),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (client.bestCallTime != null && client.bestCallTime!.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFF10B981).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.access_time,
                                    size: 10,
                                    color: Colors.green[700],
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatBestCallTime(client.bestCallTime!),
                                    style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                // AUM - 25% width
                Expanded(
                  flex: 25,
                  child: Center(
                    child: Text(
                      IndianCurrencyUtils.formatCurrency(client.aum ?? 0),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ),
                ),
                
                // Risk Profile - 25% width
                Expanded(
                  flex: 25,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getRiskProfileColor(client.riskProfile).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: _getRiskProfileColor(client.riskProfile).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _capitalizeFirst(client.riskProfile),
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _getRiskProfileColor(client.riskProfile),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Action Buttons - 15% width
                Expanded(
                  flex: 15,
                  child: isProspectClient 
                      ? _buildProspectClientActions(context)
                      : _buildViewButton(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildViewButton(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.go('/clients/${client.id}');
            }
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD8B04E),
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(68, 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        child: const Text(
          'View',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildProspectClientActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TextButton(
          onPressed: onProspectConvert ?? () { _showConvertDialog(context); },
          style: TextButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 0),
        ),
          child: const Text('Convert', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: onProspectFollowUp,
          style: TextButton.styleFrom(
            backgroundColor: Colors.yellow,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 0),
        ),
          child: const Text('Follow up', style: TextStyle(color: Colors.black, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 6),
        TextButton(
          onPressed: onProspectDelete ?? () { _showDeleteDialog(context); },
          style: TextButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 0),
          ),
          child: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  void _showConvertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 12),
            Text('Convert to Client'),
          ],
        ),
        content: Text('Convert ${client.name} from Prospect to active Client?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement convert logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Converting ${client.name} to client...')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Convert', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 12),
            Text('Delete Prospect Client'),
          ],
        ),
        content: Text('Are you sure you want to delete ${client.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement delete logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Deleting ${client.name}...')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  Color _getRiskProfileColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return const Color(0xFF10B981); // Green
      case 'moderately conservative':
        return const Color(0xFF059669); // Darker Green
      case 'moderate':
        return const Color(0xFF3552A3); // Blue
      case 'moderately aggressive':
        return const Color(0xFFF59E0B); // Orange
      case 'aggressive':
        return const Color(0xFFEF4444); // Red
      default:
        return const Color(0xFF64748B); // Grey
    }
  }

  String _formatBestCallTime(String bestCallTime) {
    final value = bestCallTime.toLowerCase();
    switch (value) {
      case 'morning':
        return 'Morning';
      case 'afternoon':
        return 'Afternoon';
      case 'evening':
        return 'Evening';
      default:
        // Custom time in HH:mm format
        try {
          final parts = value.split(':');
          if (parts.length == 2) {
            final hour = int.parse(parts[0]);
            final minute = int.parse(parts[1]);
            final period = hour >= 12 ? 'PM' : 'AM';
            final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
            return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
          }
        } catch (e) {
          // Invalid format, return as is
        }
        return bestCallTime;
    }
  }
}
