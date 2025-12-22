import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../data/gamification_models.dart';
import '../../../theme/gamification_tokens.dart';

/// Mock Task Card - Quick actionable tasks on dashboard
/// Features compact layout with Lottie icon, text, and CTA
class MockTaskCard extends HookWidget {
  final MockTask task;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onSnooze;

  const MockTaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onComplete,
    this.onSnooze,
  });

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: GamificationTokens.animationFast,
    );
    final scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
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
            onTap: onTap ?? () => _showTaskModal(context),
            child: Container(
              height: GamificationTokens.mockTaskCardHeight,
              margin: const EdgeInsets.symmetric(
                horizontal: GamificationTokens.spacing4,
                vertical: GamificationTokens.spacing1,
              ),
              decoration: GamificationTokens.cardDecoration,
              child: Padding(
                padding: const EdgeInsets.all(GamificationTokens.spacing4),
                child: Row(
                  children: [
                    // Task icon
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getTaskTypeColor(task.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                      ),
                      child: Icon(
                        _getTaskTypeIcon(task.type),
                        color: _getTaskTypeColor(task.type),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: GamificationTokens.spacing3),
                    // Task content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            task.title,
                            style: GamificationTokens.body.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: GamificationTokens.spacing1),
                          Text(
                            task.description,
                            style: GamificationTokens.mutedText.copyWith(
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: GamificationTokens.spacing2),
                    // Action buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Snooze button
                        IconButton(
                          onPressed: onSnooze ?? () => _snoozeTask(context),
                          icon: const Icon(
                            Icons.snooze,
                            color: GamificationTokens.muted,
                            size: 18,
                          ),
                          tooltip: 'Snooze',
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        // Complete button
                        IconButton(
                          onPressed: onComplete ?? () => _completeTask(context),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            color: GamificationTokens.success,
                            size: 20,
                          ),
                          tooltip: 'Mark Done',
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
            ),
          ),
        );
      },
    );
  }

  IconData _getTaskTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return Icons.trending_up;
      case 'portfolio_review':
        return Icons.pie_chart;
      case 'insurance':
        return Icons.security;
      case 'follow_up':
        return Icons.phone;
      default:
        return Icons.task_alt;
    }
  }

  Color _getTaskTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return GamificationTokens.success;
      case 'portfolio_review':
        return GamificationTokens.primary;
      case 'insurance':
        return GamificationTokens.accent;
      case 'follow_up':
        return GamificationTokens.muted;
      default:
        return GamificationTokens.primary;
    }
  }

  void _showTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TaskModal(
        task: task,
        onComplete: () {
          Navigator.pop(context);
          _completeTask(context);
        },
        onSnooze: () {
          Navigator.pop(context);
          _snoozeTask(context);
        },
      ),
    );
  }

  void _completeTask(BuildContext context) {
    // Show confetti animation
    _showConfetti(context);
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.celebration, color: Colors.white),
            const SizedBox(width: GamificationTokens.spacing2),
            Text('Task completed! +${task.xpReward} XP'),
          ],
        ),
        backgroundColor: GamificationTokens.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _snoozeTask(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Task snoozed for 1 hour'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showConfetti(BuildContext context) {
    // Simple confetti effect using animated container
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const Center(
        child: Icon(
          Icons.celebration,
          color: GamificationTokens.accent,
          size: 64,
        ),
      ),
    );
    
    // Auto dismiss after animation
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    });
  }
}

/// Task Modal for detailed task actions
class _TaskModal extends StatelessWidget {
  final MockTask task;
  final VoidCallback? onComplete;
  final VoidCallback? onSnooze;

  const _TaskModal({
    required this.task,
    this.onComplete,
    this.onSnooze,
  });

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
            // Task header
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getTaskTypeColor(task.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(GamificationTokens.radiusMedium),
                  ),
                  child: Icon(
                    _getTaskTypeIcon(task.type),
                    color: _getTaskTypeColor(task.type),
                    size: 24,
                  ),
                ),
                const SizedBox(width: GamificationTokens.spacing4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: GamificationTokens.h2.copyWith(
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: GamificationTokens.spacing1),
                      Text(
                        'Client: ${task.clientName}',
                        style: GamificationTokens.mutedText,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Task description
            Text(
              task.description,
              style: GamificationTokens.body.copyWith(
                height: 1.5,
              ),
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Task details
            Container(
              padding: const EdgeInsets.all(GamificationTokens.spacing4),
              decoration: BoxDecoration(
                color: GamificationTokens.bg,
                borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
              ),
              child: Column(
                children: [
                  _buildDetailRow('XP Reward', '+${task.xpReward} XP'),
                  _buildDetailRow('Priority', task.priority.toUpperCase()),
                  if (task.dueDate != null)
                    _buildDetailRow('Due', _formatDueDate(task.dueDate!)),
                ],
              ),
            ),
            const SizedBox(height: GamificationTokens.spacing6),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSnooze,
                    icon: const Icon(Icons.snooze, size: 18),
                    label: const Text('Snooze'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: GamificationTokens.muted,
                      side: BorderSide(color: GamificationTokens.muted.withOpacity(0.3)),
                      padding: const EdgeInsets.symmetric(vertical: GamificationTokens.spacing4),
                    ),
                  ),
                ),
                const SizedBox(width: GamificationTokens.spacing3),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onComplete,
                    icon: const Icon(Icons.check_circle, size: 18),
                    label: const Text('Mark Done'),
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

  IconData _getTaskTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return Icons.trending_up;
      case 'portfolio_review':
        return Icons.pie_chart;
      case 'insurance':
        return Icons.security;
      case 'follow_up':
        return Icons.phone;
      default:
        return Icons.task_alt;
    }
  }

  Color _getTaskTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'sip_increase':
        return GamificationTokens.success;
      case 'portfolio_review':
        return GamificationTokens.primary;
      case 'insurance':
        return GamificationTokens.accent;
      case 'follow_up':
        return GamificationTokens.muted;
      default:
        return GamificationTokens.primary;
    }
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final difference = dueDate.difference(now);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'Overdue';
    }
  }
}
