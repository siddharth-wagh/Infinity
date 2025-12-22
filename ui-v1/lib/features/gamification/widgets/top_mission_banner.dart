import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../data/gamification_models.dart';
import '../../../theme/gamification_tokens.dart';

/// Today's Mission Banner - Prominent card at top of dashboard
/// Features animated golden target icon, mission content, and priority pills
class TopMissionBanner extends HookWidget {
  final GamificationMission? mission;
  final VoidCallback? onTap;

  const TopMissionBanner({
    super.key,
    this.mission,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: GamificationTokens.animationSlow,
    );
    final pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: animationController,
        curve: GamificationTokens.curveEaseInOut,
      ),
    );

    useEffect(() {
      animationController.repeat(reverse: true);
      return null;
    }, []);

    // Use sample mission if none provided
    final currentMission = mission ?? _getSampleMission();
    
    return AnimatedBuilder(
      animation: pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: pulseAnimation.value,
          child: GestureDetector(
            onTap: onTap ?? () => context.go('/achievements/missions'),
            child: Container(
              height: GamificationTokens.missionBannerHeight,
              margin: const EdgeInsets.symmetric(
                horizontal: GamificationTokens.spacing4,
                vertical: GamificationTokens.spacing2,
              ),
              decoration: BoxDecoration(
                gradient: GamificationTokens.glassGradient,
                borderRadius: BorderRadius.circular(GamificationTokens.radiusLarge),
                boxShadow: [GamificationTokens.shadowSubtle],
                border: Border.all(
                  color: GamificationTokens.accent.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Stack(
                children: [
                  // Accent stripe
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: GamificationTokens.accentGradient,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(GamificationTokens.radiusLarge),
                          bottomLeft: Radius.circular(GamificationTokens.radiusLarge),
                        ),
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(GamificationTokens.spacing6),
                    child: Row(
                      children: [
                        // Animated target icon
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: GamificationTokens.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(GamificationTokens.radiusMedium),
                          ),
                          child: const Icon(
                            Icons.gps_fixed,
                            color: GamificationTokens.accent,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: GamificationTokens.spacing4),
                        // Mission content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.emoji_events,
                                    color: GamificationTokens.accent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: GamificationTokens.spacing1),
                                  Text(
                                    'Today\'s Mission',
                                    style: GamificationTokens.h2.copyWith(
                                      color: GamificationTokens.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: GamificationTokens.spacing2),
                              Text(
                                currentMission.title,
                                style: GamificationTokens.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: GamificationTokens.spacing2),
                              // Priority pills
                              Wrap(
                                spacing: GamificationTokens.spacing2,
                                runSpacing: GamificationTokens.spacing1,
                                children: [
                                  _buildPill(
                                    'XP +${currentMission.xpReward}',
                                    GamificationTokens.accent,
                                  ),
                                  _buildPill(
                                    _getDueText(currentMission.dueDate),
                                    GamificationTokens.priorityMedium,
                                  ),
                                  _buildPill(
                                    'Priority: ${currentMission.priority.toUpperCase()}',
                                    _getPriorityColor(currentMission.priority),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Arrow indicator
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: GamificationTokens.muted,
                          size: 16,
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

  Widget _buildPill(String text, Color color) {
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
      child: Text(
        text,
        style: GamificationTokens.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return GamificationTokens.priorityHigh;
      case 'medium':
        return GamificationTokens.priorityMedium;
      case 'low':
        return GamificationTokens.priorityLow;
      case 'urgent':
        return GamificationTokens.priorityUrgent;
      default:
        return GamificationTokens.priorityMedium;
    }
  }

  String _getDueText(DateTime? dueDate) {
    if (dueDate == null) return 'No due date';
    
    final now = DateTime.now();
    final difference = dueDate.difference(now).inDays;
    
    if (difference == 0) return 'Due today';
    if (difference == 1) return 'Due tomorrow';
    if (difference < 0) return 'Overdue';
    return 'Due in $difference days';
  }

  GamificationMission _getSampleMission() {
    return GamificationMission(
      id: 'sample',
      title: 'Call 3 clients with SIP top-up opportunities worth ₹18,000',
      description: 'Identify and call 3 clients today who can increase SIPs',
      xpReward: 100,
      isCompleted: false,
      date: DateTime.now(),
      type: 'daily',
      dueDate: DateTime.now().add(const Duration(days: 1)),
      priority: 'high',
      progress: 33,
      category: 'sales',
    );
  }
}
