import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../data/gamification_models.dart';
import '../../../theme/gamification_tokens.dart';
import '../../../shared/indian_currency_utils.dart';

/// Opportunities Top Banner - Hero section for opportunities
/// Features gradient background, 3D parallax shapes, and call-to-action
class OpportunitiesTopBanner extends HookWidget {
  final List<Opportunity>? opportunities;
  final VoidCallback? onViewOpportunities;
  final VoidCallback? onAutoAssign;

  const OpportunitiesTopBanner({
    super.key,
    this.opportunities,
    this.onViewOpportunities,
    this.onAutoAssign,
  });

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: const Duration(milliseconds: 2000),
    );
    final slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(
        parent: animationController,
        curve: GamificationTokens.curveEaseOutCubic,
      ),
    );
    final countAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animationController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    final currentOpportunities = opportunities ?? SampleDataGenerator.getSampleOpportunities();
    final totalValue = currentOpportunities.fold<double>(
      0, 
      (sum, opp) => sum + opp.potentialValue,
    );
    final animatedValue = totalValue * countAnimation.value;

    return SlideTransition(
      position: slideAnimation,
      child: Container(
        height: GamificationTokens.opportunitiesBannerHeight,
        margin: const EdgeInsets.symmetric(
          horizontal: GamificationTokens.spacing4,
          vertical: GamificationTokens.spacing2,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              GamificationTokens.primary.withOpacity(0.1),
              GamificationTokens.accent.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(GamificationTokens.radiusLarge),
          boxShadow: [GamificationTokens.shadowMedium],
        ),
        child: Stack(
          children: [
            // Background decorative elements
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: GamificationTokens.accent.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -30,
              left: -30,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: GamificationTokens.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(GamificationTokens.spacing6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(GamificationTokens.spacing2),
                        decoration: BoxDecoration(
                          color: GamificationTokens.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                        ),
                        child: const Icon(
                          Icons.local_fire_department,
                          color: GamificationTokens.danger,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: GamificationTokens.spacing3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '🔥 Hot Opportunities',
                              style: GamificationTokens.h1.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: GamificationTokens.spacing1),
                            Text(
                              '${currentOpportunities.length} new leads worth ${IndianCurrencyUtils.formatCurrencyFull(animatedValue)} — act now',
                              style: GamificationTokens.body.copyWith(
                                color: GamificationTokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onViewOpportunities ?? () => context.go('/opportunities'),
                          icon: const Icon(Icons.visibility, size: 18),
                          label: const Text('View Opportunities'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GamificationTokens.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: GamificationTokens.spacing3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: GamificationTokens.spacing3),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onAutoAssign ?? () => _autoAssign(context),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: const Text('Auto-assign'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: GamificationTokens.primary,
                            side: BorderSide(color: GamificationTokens.primary),
                            padding: const EdgeInsets.symmetric(
                              vertical: GamificationTokens.spacing3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                            ),
                          ),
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
  }

  void _autoAssign(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opportunities auto-assigned to your queue'),
        backgroundColor: GamificationTokens.success,
      ),
    );
  }
}

/// Opportunity Card - Individual opportunity display
/// Features 3D effect, metrics, and action buttons
class OpportunityCard extends HookWidget {
  final Opportunity opportunity;
  final VoidCallback? onContact;
  final VoidCallback? onCreateTask;
  final VoidCallback? onTap;

  const OpportunityCard({
    super.key,
    required this.opportunity,
    this.onContact,
    this.onCreateTask,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: GamificationTokens.animationFast,
    );
    final scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(
        parent: animationController,
        curve: GamificationTokens.curveEaseOut,
      ),
    );

    return AnimatedBuilder(
      animation: scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: scaleAnimation.value,
          child: GestureDetector(
            onTapDown: (_) => animationController.forward(),
            onTapUp: (_) => animationController.reverse(),
            onTapCancel: () => animationController.reverse(),
            onTap: onTap ?? () => _showOpportunityDetails(context),
            child: Container(
              height: GamificationTokens.opportunityCardHeight,
              margin: const EdgeInsets.symmetric(
                horizontal: GamificationTokens.spacing4,
                vertical: GamificationTokens.spacing1,
              ),
              decoration: GamificationTokens.get3DCardDecoration(),
              child: Stack(
                children: [
                  // Priority gradient header
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 4,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getPriorityColor(opportunity.priority),
                            _getPriorityColor(opportunity.priority).withOpacity(0.7),
                          ],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(GamificationTokens.radiusMedium),
                          topRight: Radius.circular(GamificationTokens.radiusMedium),
                        ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(GamificationTokens.spacing4),
                    child: Row(
                      children: [
                        // Client avatar
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: _getOpportunityTypeColor(opportunity.type).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(GamificationTokens.radiusMedium),
                            border: Border.all(
                              color: _getOpportunityTypeColor(opportunity.type).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              opportunity.clientName.split(' ').map((e) => e[0]).take(2).join(),
                              style: GamificationTokens.body.copyWith(
                                fontWeight: FontWeight.w700,
                                color: _getOpportunityTypeColor(opportunity.type),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: GamificationTokens.spacing4),
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                opportunity.title,
                                style: GamificationTokens.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: GamificationTokens.spacing1),
                              Text(
                                opportunity.description,
                                style: GamificationTokens.mutedText.copyWith(
                                  fontSize: 12,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: GamificationTokens.spacing2),
                              // Metrics row
                              Row(
                                children: [
                                  _buildMetricChip(
                                    'AUM',
                                    '₹${(opportunity.currentAum / 100000).toStringAsFixed(1)}L',
                                    GamificationTokens.primary,
                                  ),
                                  const SizedBox(width: GamificationTokens.spacing2),
                                  _buildMetricChip(
                                    'Potential',
                                    IndianCurrencyUtils.formatCurrencyFull(opportunity.potentialValue),
                                    GamificationTokens.success,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: GamificationTokens.spacing2),
                        // Action buttons
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: onContact ?? () => _contactClient(context),
                              icon: const Icon(Icons.phone, size: 18),
                              tooltip: 'Contact',
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            IconButton(
                              onPressed: onCreateTask ?? () => _createTask(context),
                              icon: const Icon(Icons.task_alt, size: 18),
                              tooltip: 'Create Task',
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: GamificationTokens.spacing2,
        vertical: GamificationTokens.spacing1,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GamificationTokens.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          Text(
            label,
            style: GamificationTokens.caption.copyWith(
              color: color,
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'urgent':
        return GamificationTokens.priorityUrgent;
      case 'high':
        return GamificationTokens.priorityHigh;
      case 'medium':
        return GamificationTokens.priorityMedium;
      case 'low':
        return GamificationTokens.priorityLow;
      default:
        return GamificationTokens.priorityMedium;
    }
  }

  Color _getOpportunityTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return GamificationTokens.success;
      case 'new_investment':
        return GamificationTokens.primary;
      case 'portfolio_rebalance':
        return GamificationTokens.accent;
      case 'insurance':
        return GamificationTokens.danger;
      default:
        return GamificationTokens.primary;
    }
  }

  void _showOpportunityDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _OpportunityDetailsModal(opportunity: opportunity),
    );
  }

  void _contactClient(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Contacting ${opportunity.clientName}...'),
        backgroundColor: GamificationTokens.primary,
      ),
    );
  }

  void _createTask(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task created for ${opportunity.clientName}'),
        backgroundColor: GamificationTokens.success,
      ),
    );
  }
}

/// Opportunity Details Modal
class _OpportunityDetailsModal extends StatelessWidget {
  final Opportunity opportunity;

  const _OpportunityDetailsModal({required this.opportunity});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: GamificationTokens.card,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(GamificationTokens.radiusLarge),
          topRight: Radius.circular(GamificationTokens.radiusLarge),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: GamificationTokens.spacing6,
          right: GamificationTokens.spacing6,
          top: GamificationTokens.spacing6,
          bottom: MediaQuery.of(context).viewInsets.bottom + GamificationTokens.spacing6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: GamificationTokens.muted.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Header
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _getOpportunityTypeColor(opportunity.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(GamificationTokens.radiusMedium),
                  ),
                  child: Center(
                    child: Text(
                      opportunity.clientName.split(' ').map((e) => e[0]).take(2).join(),
                      style: GamificationTokens.h2.copyWith(
                        color: _getOpportunityTypeColor(opportunity.type),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: GamificationTokens.spacing4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opportunity.title,
                        style: GamificationTokens.h2,
                      ),
                      const SizedBox(height: GamificationTokens.spacing1),
                      Text(
                        opportunity.clientName,
                        style: GamificationTokens.mutedText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Description
            Text(
              opportunity.description,
              style: GamificationTokens.body.copyWith(height: 1.5),
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Details grid
            Container(
              padding: const EdgeInsets.all(GamificationTokens.spacing4),
              decoration: BoxDecoration(
                color: GamificationTokens.bg,
                borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
              ),
              child: Column(
                children: [
                  _buildDetailRow('Current AUM', '₹${(opportunity.currentAum / 100000).toStringAsFixed(1)}L'),
                  _buildDetailRow('Potential Value', IndianCurrencyUtils.formatCurrencyFull(opportunity.potentialValue)),
                  _buildDetailRow('Priority', opportunity.priority.toUpperCase()),
                  _buildDetailRow('Status', opportunity.status.toUpperCase()),
                  if (opportunity.lastTouchpoint != null)
                    _buildDetailRow('Last Touchpoint', opportunity.lastTouchpoint!),
                ],
              ),
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Contact action
                    },
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Contact'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: GamificationTokens.primary,
                      side: BorderSide(color: GamificationTokens.primary),
                      padding: const EdgeInsets.symmetric(vertical: GamificationTokens.spacing4),
                    ),
                  ),
                ),
                const SizedBox(width: GamificationTokens.spacing3),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Create task action
                    },
                    icon: const Icon(Icons.task_alt, size: 18),
                    label: const Text('Create Task'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GamificationTokens.success,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: GamificationTokens.spacing4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GamificationTokens.spacing1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GamificationTokens.mutedText,
          ),
          Text(
            value,
            style: GamificationTokens.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getOpportunityTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return GamificationTokens.success;
      case 'new_investment':
        return GamificationTokens.primary;
      case 'portfolio_rebalance':
        return GamificationTokens.accent;
      case 'insurance':
        return GamificationTokens.danger;
      default:
        return GamificationTokens.primary;
    }
  }
}
