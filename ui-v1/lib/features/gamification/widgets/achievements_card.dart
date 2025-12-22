import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../../data/gamification_models.dart';
import '../../../theme/gamification_tokens.dart';

/// Achievements Card - Shows XP, level, and top badges on dashboard
/// Features semicircle progress indicator and badge grid
class AchievementsCard extends HookWidget {
  final UserXP? userXP;
  final List<GamificationBadge>? badges;
  final VoidCallback? onTap;

  const AchievementsCard({
    super.key,
    this.userXP,
    this.badges,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: GamificationTokens.animationNormal,
    );
    final progressAnimation = useAnimation(
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: animationController,
          curve: GamificationTokens.curveEaseOut,
        ),
      ),
    );

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    // Use sample data if none provided
    final currentXP = userXP ?? _getSampleUserXP();
    final currentBadges = badges ?? _getSampleBadges();
    final topBadges = currentBadges.take(3).toList();
    
    final progress = XPLevels.getProgressPercentage(currentXP.xpPoints);
    final animatedProgress = progress * progressAnimation;

    return GestureDetector(
      onTap: onTap ?? () => context.go('/achievements'),
      child: Container(
        height: GamificationTokens.achievementsCardHeight,
        margin: const EdgeInsets.symmetric(
          horizontal: GamificationTokens.spacing4,
          vertical: GamificationTokens.spacing2,
        ),
        decoration: GamificationTokens.cardDecoration,
        child: Padding(
          padding: const EdgeInsets.all(GamificationTokens.spacing4),
          child: Row(
            children: [
              // Left content
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Header
                    Row(
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: GamificationTokens.accent,
                          size: 20,
                        ),
                        const SizedBox(width: GamificationTokens.spacing1),
                        Text(
                          'Achievements',
                          style: GamificationTokens.h2.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: GamificationTokens.spacing2),
                    // XP and Level
                    Text(
                      'XP: ${currentXP.xpPoints} • Level: ${currentXP.level}',
                      style: GamificationTokens.mutedText.copyWith(
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: GamificationTokens.spacing3),
                    // Badge grid
                    Expanded(
                      child: Row(
                        children: [
                          ...topBadges.map((badge) => _buildBadgeIcon(badge)),
                          if (currentBadges.length > 3)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: GamificationTokens.muted.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                                border: Border.all(
                                  color: GamificationTokens.muted.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '+${currentBadges.length - 3}',
                                  style: GamificationTokens.caption.copyWith(
                                    color: GamificationTokens.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: GamificationTokens.spacing4),
              // Right progress indicator
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  children: [
                    // Background circle
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: GamificationTokens.bg,
                      ),
                    ),
                    // Progress arc
                    CustomPaint(
                      size: const Size(80, 80),
                      painter: _ProgressArcPainter(
                        progress: animatedProgress,
                        color: _getLevelColor(currentXP.level),
                      ),
                    ),
                    // Center content
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${(animatedProgress * 100).toInt()}%',
                            style: GamificationTokens.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: _getLevelColor(currentXP.level),
                            ),
                          ),
                          Text(
                            'to ${_getNextLevel(currentXP.level)}',
                            style: GamificationTokens.caption.copyWith(
                              fontSize: 8,
                              color: GamificationTokens.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Arrow indicator
              const SizedBox(width: GamificationTokens.spacing2),
              const Icon(
                Icons.arrow_forward_ios,
                color: GamificationTokens.muted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeIcon(GamificationBadge badge) {
    return Container(
      width: 32,
      height: 32,
      margin: const EdgeInsets.only(right: GamificationTokens.spacing1),
      decoration: BoxDecoration(
        color: badge.isEarned 
            ? GamificationTokens.success.withOpacity(0.1)
            : GamificationTokens.muted.withOpacity(0.1),
        borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
        border: Border.all(
          color: badge.isEarned 
              ? GamificationTokens.success.withOpacity(0.3)
              : GamificationTokens.muted.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Icon(
        badge.isEarned ? Icons.emoji_events : Icons.lock,
        color: badge.isEarned 
            ? GamificationTokens.success
            : GamificationTokens.muted,
        size: 16,
      ),
    );
  }

  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'bronze':
        return GamificationTokens.bronze;
      case 'silver':
        return GamificationTokens.silver;
      case 'gold':
        return GamificationTokens.gold;
      case 'platinum':
        return GamificationTokens.platinum;
      case 'diamond':
        return GamificationTokens.levelColors['Diamond']!;
      default:
        return GamificationTokens.bronze;
    }
  }

  String _getNextLevel(String currentLevel) {
    switch (currentLevel.toLowerCase()) {
      case 'bronze':
        return 'Silver';
      case 'silver':
        return 'Gold';
      case 'gold':
        return 'Platinum';
      case 'platinum':
        return 'Diamond';
      case 'diamond':
        return 'Max';
      default:
        return 'Silver';
    }
  }

  UserXP _getSampleUserXP() {
    return UserXP(
      userId: 'sample',
      xpPoints: 2450,
      level: 'Silver',
      lastUpdated: DateTime.now(),
    );
  }

  List<GamificationBadge> _getSampleBadges() {
    return [
      const GamificationBadge(
        id: 'b1',
        name: 'Consistency King',
        description: 'Complete daily mission for 7 consecutive days',
        iconUrl: '',
        xpValue: 100,
        isEarned: true,
        earnedAt: null,
        category: 'consistency',
      ),
      const GamificationBadge(
        id: 'b2',
        name: 'Growth Hacker',
        description: 'Achieve 10% AUM growth quarter',
        iconUrl: '',
        xpValue: 150,
        isEarned: true,
        earnedAt: null,
        category: 'growth',
      ),
      const GamificationBadge(
        id: 'b3',
        name: 'Referral Star',
        description: 'Get 5 client referrals in a month',
        iconUrl: '',
        xpValue: 200,
        isEarned: false,
        earnedAt: null,
        category: 'referral',
      ),
    ];
  }
}

/// Custom painter for progress arc
class _ProgressArcPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ProgressArcPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    
    // Background arc
    final backgroundPaint = Paint()
      ..color = GamificationTokens.muted.withOpacity(0.2)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57, // Start from top (-π/2)
      3.14, // Full circle (π)
      false,
      backgroundPaint,
    );
    
    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57, // Start from top (-π/2)
      3.14 * progress, // Progress portion
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ProgressArcPainter && 
           (oldDelegate.progress != progress || oldDelegate.color != color);
  }
}
