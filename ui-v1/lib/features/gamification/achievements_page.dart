import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';
import '../../data/gamification_models.dart';
import '../../services/gamification_service.dart';
import '../../theme/gamification_tokens.dart';

class AchievementsPage extends HookConsumerWidget {
  const AchievementsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabController = useTabController(initialLength: 3);
    final pageController = usePageController();
    final selectedBadge = useState<GamificationBadge?>(null);
    final animationController = useAnimationController(
      duration: GamificationTokens.animationSlow,
    );
    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: GamificationTokens.curveEaseInOut,
      ),
    );
    final slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animationController,
            curve: GamificationTokens.curveEaseOutCubic,
          ),
        );

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    useEffect(() {
      pageController.addListener(() {
        tabController.animateTo(pageController.page!.round());
      });
      return null;
    }, [pageController, tabController]);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: GamificationTokens.bg,
          appBar: AppBar(
            backgroundColor: GamificationTokens.card,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: GamificationTokens.primary,
              ),
              onPressed: () => context.go('/dashboard'),
            ),
            title: Text(
              'Achievements',
              style: GamificationTokens.h1.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.refresh,
                  color: GamificationTokens.muted,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Achievements refreshed'),
                      backgroundColor: GamificationTokens.success,
                    ),
                  );
                },
                tooltip: 'Refresh',
              ),
            ],
            bottom: TabBar(
              controller: tabController,
              onTap: (index) => pageController.animateToPage(
                index,
                duration: GamificationTokens.animationNormal,
                curve: GamificationTokens.curveEaseInOut,
              ),
              tabs: const [
                Tab(text: 'Missions'),
                Tab(text: 'Badges'),
                Tab(text: 'History'),
              ],
              labelColor: GamificationTokens.primary,
              unselectedLabelColor: GamificationTokens.muted,
              indicatorColor: GamificationTokens.primary,
            ),
          ),
          body: FadeTransition(
            opacity: fadeAnimation,
            child: SlideTransition(
              position: slideAnimation,
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: PageView(
                      controller: pageController,
                      children: [
                        _MissionsTab(),
                        _BadgesTab(selectedBadge: selectedBadge),
                        _HistoryTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Badge Detail Modal
        if (selectedBadge.value != null)
          _buildBadgeDetailModal(selectedBadge.value!, () {
            selectedBadge.value = null;
          }),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF4CAF50),
            const Color(0xFF4CAF50).withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Track your growth journey',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Earn XP, unlock badges, and complete missions to level up your advisory skills',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeDetailModal(GamificationBadge badge, VoidCallback onClose) {
    final badgeColor = _getBadgeColor(badge.category);
    final isEarned = badge.isEarned;

    return GestureDetector(
      onTap: onClose,
      child: Container(
        color: Colors.black.withOpacity(0.5),
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () {}, // Prevent closing when tapping inside modal
          child: Container(
            width: 420,
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with badge icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isEarned
                          ? [badgeColor, badgeColor.withOpacity(0.8)]
                          : [Colors.grey[400]!, Colors.grey[500]!],
                    ),
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: isEarned
                            ? badgeColor.withOpacity(0.3)
                            : Colors.grey.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    _getBadgeIcon(badge.category),
                    color: Colors.white,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 16),

                // Badge name
                Text(
                  badge.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                // XP reward
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isEarned
                          ? [badgeColor, badgeColor.withOpacity(0.8)]
                          : [Colors.grey[400]!, Colors.grey[500]!],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: isEarned
                            ? badgeColor.withOpacity(0.3)
                            : Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '+${badge.xpValue} XP',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Divider
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.grey[300]!,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Criteria/Description
                Text(
                  _getBadgeCriteria(badge.category),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Status information
                if (isEarned) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF4CAF50).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: const Color(0xFF4CAF50),
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Earned on ${_formatBadgeEarnedDate(badge.earnedAt)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4CAF50),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock, color: Colors.orange, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          _getBadgeTip(badge.category),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Close button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onClose,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: badgeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBadgeColor(String? category) {
    switch (category) {
      case 'consistency':
        return const Color(0xFF4CAF50); // Green
      case 'growth':
        return const Color(0xFF2196F3); // Blue
      case 'referral':
        return const Color(0xFF9C27B0); // Purple
      case 'service':
        return const Color(0xFFFF9800); // Orange
      case 'portfolio':
        return const Color(0xFF607D8B); // Blue Grey
      case 'risk':
        return const Color(0xFFE91E63); // Pink
      case 'sip':
        return const Color(0xFF00BCD4); // Cyan
      case 'tax':
        return const Color(0xFF795548); // Brown
      case 'goals':
        return const Color(0xFF3F51B5); // Indigo
      case 'communication':
        return const Color(0xFF009688); // Teal
      case 'education':
        return const Color(0xFF673AB7); // Deep Purple
      case 'innovation':
        return const Color(0xFFFF5722); // Deep Orange
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  IconData _getBadgeIcon(String? category) {
    switch (category) {
      case 'consistency':
        return Icons.calendar_today;
      case 'growth':
        return Icons.trending_up;
      case 'referral':
        return Icons.people;
      case 'service':
        return Icons.star;
      case 'portfolio':
        return Icons.account_balance;
      case 'risk':
        return Icons.security;
      case 'sip':
        return Icons.savings;
      case 'tax':
        return Icons.receipt;
      case 'goals':
        return Icons.flag;
      case 'communication':
        return Icons.chat;
      case 'education':
        return Icons.school;
      case 'innovation':
        return Icons.lightbulb;
      default:
        return Icons.emoji_events;
    }
  }

  String _getBadgeCriteria(String? category) {
    switch (category) {
      case 'consistency':
        return 'Completed daily missions for 7 consecutive days.';
      case 'growth':
        return 'Achieved 10% AUM growth this quarter.';
      case 'referral':
        return 'Refer 5 new clients with successful onboarding.';
      case 'service':
        return 'Achieved 95% client satisfaction in monthly survey.';
      case 'portfolio':
        return 'Rebalanced 15+ client portfolios within one month.';
      case 'risk':
        return 'Completed risk assessment for 20+ clients.';
      case 'sip':
        return 'Activated 20 SIPs this quarter.';
      case 'tax':
        return 'Helped 10+ clients with tax-saving investments.';
      case 'goals':
        return 'Completed goal planning sessions with 15+ clients.';
      case 'communication':
        return 'Maintained 100% response rate to client queries.';
      case 'education':
        return 'Completed 5 financial planning courses.';
      case 'innovation':
        return 'Implemented new investment strategies for 10+ clients.';
      default:
        return 'Complete specific tasks to earn this badge.';
    }
  }

  String _getBadgeTip(String? category) {
    switch (category) {
      case 'consistency':
        return 'Complete 3 more daily missions to unlock this badge.';
      case 'growth':
        return 'Focus on client retention and new investments.';
      case 'referral':
        return 'You\'ve referred 2/5 clients so far.';
      case 'service':
        return 'Maintain excellent client communication.';
      case 'portfolio':
        return 'Rebalance 5 more portfolios to earn this badge.';
      case 'risk':
        return 'Complete risk assessments for 5 more clients.';
      case 'sip':
        return 'Activate 8 more SIPs this quarter.';
      case 'tax':
        return 'Help 3 more clients with tax-saving investments.';
      case 'goals':
        return 'Complete goal planning with 5 more clients.';
      case 'communication':
        return 'Respond to all client queries within 24 hours.';
      case 'education':
        return 'Complete 2 more financial planning courses.';
      case 'innovation':
        return 'Implement new strategies for 3 more clients.';
      default:
        return 'Keep working towards this achievement!';
    }
  }

  String _formatBadgeEarnedDate(DateTime? earnedAt) {
    if (earnedAt == null) {
      return 'Recently earned';
    }
    return DateFormat('MMM d, yyyy').format(earnedAt.toLocal());
  }
}

/// Missions Tab - Shows daily, weekly, and special missions
class _MissionsTab extends HookConsumerWidget {
  const _MissionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _buildXPProgressSection(),
          const SizedBox(height: 24),
          _buildMissionsSection(),
        ],
      ),
    );
  }

  Widget _buildXPProgressSection() {
    return FutureBuilder<UserXP>(
      future: GamificationService.getOrCreateUserXP(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard();
        }
        if (snapshot.hasError) {
          return _buildErrorCard('Unable to load your XP right now.');
        }

        final userXP =
            snapshot.data ??
            UserXP(
              userId: 'anonymous',
              xpPoints: 0,
              level: 'Bronze',
              lastUpdated: DateTime.now(),
            );

        final levelColor = _getLevelColor(userXP.level);
        final currentLevelXP = XPLevels.getCurrentLevelXP(userXP.xpPoints);
        final nextLevelXP = XPLevels.getNextLevelXP(userXP.xpPoints);
        final hasMaxedLevel = nextLevelXP == currentLevelXP;
        final progress = XPLevels.getProgressPercentage(userXP.xpPoints);
        final normalizedProgress = hasMaxedLevel
            ? 1.0
            : progress.clamp(0.0, 1.0);
        final progressLabel = hasMaxedLevel
            ? '${userXP.xpPoints} XP (Max level)'
            : '${userXP.xpPoints} / $nextLevelXP XP';
        final percentageLabel = hasMaxedLevel
            ? '100%'
            : '${(normalizedProgress * 100).round()}%';

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                levelColor.withOpacity(0.1),
                levelColor.withOpacity(0.05),
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: levelColor.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: levelColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: levelColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level ${userXP.level}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: levelColor,
                          ),
                        ),
                        Text(
                          progressLabel,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: levelColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: levelColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      percentageLabel,
                      style: TextStyle(
                        color: levelColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LinearProgressIndicator(
                value: normalizedProgress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                minHeight: 8,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMissionsSection() {
    return FutureBuilder<List<GamificationMission>>(
      future: GamificationService.getMissions(includeCompleted: true),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard();
        }
        if (snapshot.hasError) {
          return _buildErrorCard('Unable to load missions right now.');
        }
        final missions = snapshot.data ?? <GamificationMission>[];

        if (missions.isEmpty) {
          return _buildEmptyState(
            icon: Icons.flag_circle_rounded,
            title: 'No missions yet',
            subtitle:
                'You will see new missions here as soon as they are assigned.',
          );
        }

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: GamificationTokens.cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(GamificationTokens.spacing3),
                    decoration: BoxDecoration(
                      color: GamificationTokens.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        GamificationTokens.radiusSmall,
                      ),
                    ),
                    child: Icon(
                      Icons.flag_circle_rounded,
                      color: GamificationTokens.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: GamificationTokens.spacing4),
                  Text('Active Missions', style: GamificationTokens.h2),
                ],
              ),
              const SizedBox(height: GamificationTokens.spacing5),
              ...missions.map((mission) => _buildMissionCard(mission)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: GamificationTokens.cardDecoration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: GamificationTokens.cardDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: GamificationTokens.primary, size: 36),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMissionCard(GamificationMission mission) {
    final priorityColor = _getPriorityColor(mission.priority);
    final isCompleted = mission.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isCompleted
              ? [
                  const Color(0xFF4CAF50).withOpacity(0.1),
                  const Color(0xFF4CAF50).withOpacity(0.05),
                  Colors.white,
                ]
              : [
                  priorityColor.withOpacity(0.1),
                  priorityColor.withOpacity(0.05),
                  Colors.white,
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF4CAF50).withOpacity(0.3)
              : priorityColor.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isCompleted
                ? const Color(0xFF4CAF50).withOpacity(0.15)
                : priorityColor.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF4CAF50).withOpacity(0.2)
                      : priorityColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isCompleted ? Icons.check_circle : Icons.flag_circle_rounded,
                  color: isCompleted ? const Color(0xFF4CAF50) : priorityColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  mission.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: isCompleted ? Colors.grey[600] : Colors.black87,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: priorityColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: priorityColor.withOpacity(0.3)),
                ),
                child: Text(
                  '+${mission.xpReward} XP',
                  style: TextStyle(
                    color: priorityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mission.description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildPill(mission.priority, _getPriorityColor(mission.priority)),
              const SizedBox(width: 8),
              _buildPill(
                mission.type,
                GamificationTokens.primary.withOpacity(0.1),
              ),
              const Spacer(),
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF4CAF50).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: const Color(0xFF4CAF50),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Completed',
                        style: TextStyle(
                          color: const Color(0xFF4CAF50),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFE91E63);
      case 'medium':
        return const Color(0xFFFF9800);
      case 'low':
        return const Color(0xFF4CAF50);
      default:
        return GamificationTokens.primary;
    }
  }

  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'bronze':
        return const Color(0xFFCD7F32);
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'gold':
        return const Color(0xFFFFD700);
      case 'platinum':
        return const Color(0xFFE5E4E2);
      default:
        return GamificationTokens.primary;
    }
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: GamificationTokens.cardDecoration,
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

/// Badges Tab - Shows earned and available badges
class _BadgesTab extends HookConsumerWidget {
  final ValueNotifier<GamificationBadge?> selectedBadge;

  const _BadgesTab({required this.selectedBadge});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [_buildBadgesSection()]),
    );
  }

  Widget _buildBadgesSection() {
    return FutureBuilder<List<GamificationBadge>>(
      future: GamificationService.getUserBadges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingCard();
        }
        if (snapshot.hasError) {
          return _buildErrorCard('Unable to load achievements right now.');
        }

        final badges = snapshot.data ?? <GamificationBadge>[];
        if (badges.isEmpty) {
          return _buildEmptyState(
            icon: Icons.emoji_events,
            title: 'No achievements yet',
            subtitle: 'Complete missions to unlock your first badge.',
          );
        }

        final sortedBadges = [...badges]
          ..sort((a, b) {
            if (a.isEarned != b.isEarned) {
              return a.isEarned ? -1 : 1;
            }
            return b.xpValue.compareTo(a.xpValue);
          });
        final earnedCount = sortedBadges
            .where((badge) => badge.isEarned)
            .length;

        return Container(
          padding: const EdgeInsets.all(GamificationTokens.spacing6),
          decoration: GamificationTokens.cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(GamificationTokens.spacing3),
                    decoration: BoxDecoration(
                      color: GamificationTokens.levelColors['Gold']!
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        GamificationTokens.radiusSmall,
                      ),
                    ),
                    child: Icon(
                      Icons.emoji_events,
                      color: GamificationTokens.levelColors['Gold'],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: GamificationTokens.spacing4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('All Badges', style: GamificationTokens.h2),
                        const SizedBox(height: 4),
                        Text(
                          '$earnedCount of ${sortedBadges.length} earned',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: GamificationTokens.spacing5),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: sortedBadges.length,
                itemBuilder: (context, index) {
                  final badge = sortedBadges[index];
                  return _buildCompactBadgeCard(badge);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing6),
      decoration: GamificationTokens.cardDecoration,
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing6),
      decoration: GamificationTokens.cardDecoration,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing6),
      decoration: GamificationTokens.cardDecoration,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: GamificationTokens.primary, size: 36),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBadgeCard(GamificationBadge badge) {
    final badgeColor = _getBadgeColor(badge.category);
    final isEarned = badge.isEarned;
    final statusLabel = badge.isEarned
        ? (badge.earnedAt != null
              ? DateFormat('MMM d').format(badge.earnedAt!.toLocal())
              : 'Earned')
        : 'Locked';
    final statusColor = badge.isEarned
        ? GamificationTokens.primary
        : Colors.grey[600]!;

    return GestureDetector(
      onTap: () => selectedBadge.value = badge,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isEarned
                ? [Colors.white, badgeColor.withOpacity(0.05)]
                : [Colors.grey[50]!, Colors.grey[100]!],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isEarned ? badgeColor.withOpacity(0.2) : Colors.grey[300]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isEarned
                  ? badgeColor.withOpacity(0.15)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Badge Icon with enhanced styling
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isEarned
                      ? [badgeColor, badgeColor.withOpacity(0.8)]
                      : [Colors.grey[400]!, Colors.grey[500]!],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: isEarned
                        ? badgeColor.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                _getBadgeIcon(badge.category),
                color: Colors.white,
                size: 18,
              ),
            ),

            const SizedBox(height: 8),

            // Badge Name
            Text(
              badge.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isEarned
                    ? GamificationTokens.primary
                    : Colors.grey[600]!,
                height: 1.1,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 4),

            // XP Value with enhanced styling
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isEarned
                      ? [badgeColor, badgeColor.withOpacity(0.8)]
                      : [Colors.grey[400]!, Colors.grey[500]!],
                ),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: isEarned
                        ? badgeColor.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.2),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Text(
                '+${badge.xpValue} XP',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              statusLabel,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getBadgeColor(String? category) {
    switch (category) {
      case 'consistency':
        return const Color(0xFF4CAF50); // Green
      case 'growth':
        return const Color(0xFF2196F3); // Blue
      case 'referral':
        return const Color(0xFF9C27B0); // Purple
      case 'service':
        return const Color(0xFFFF9800); // Orange
      case 'portfolio':
        return const Color(0xFF607D8B); // Blue Grey
      case 'risk':
        return const Color(0xFFE91E63); // Pink
      case 'sip':
        return const Color(0xFF00BCD4); // Cyan
      case 'tax':
        return const Color(0xFF795548); // Brown
      case 'goals':
        return const Color(0xFF3F51B5); // Indigo
      case 'communication':
        return const Color(0xFF009688); // Teal
      case 'education':
        return const Color(0xFF673AB7); // Deep Purple
      case 'innovation':
        return const Color(0xFFFF5722); // Deep Orange
      default:
        return const Color(0xFF9E9E9E); // Grey
    }
  }

  IconData _getBadgeIcon(String? category) {
    switch (category) {
      case 'consistency':
        return Icons.calendar_today;
      case 'growth':
        return Icons.trending_up;
      case 'referral':
        return Icons.people;
      case 'service':
        return Icons.star;
      case 'portfolio':
        return Icons.account_balance;
      case 'risk':
        return Icons.security;
      case 'sip':
        return Icons.savings;
      case 'tax':
        return Icons.receipt;
      case 'goals':
        return Icons.flag;
      case 'communication':
        return Icons.chat;
      case 'education':
        return Icons.school;
      case 'innovation':
        return Icons.lightbulb;
      default:
        return Icons.emoji_events;
    }
  }
}

/// History Tab - Shows completed missions and achievements
class _HistoryTab extends HookConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(children: [_buildHistorySection()]),
    );
  }

  Widget _buildHistorySection() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: GamificationService.getGamificationHistory(),
      builder: (context, snapshot) {
        final Widget content;
        if (snapshot.connectionState == ConnectionState.waiting) {
          content = _buildLoadingCard();
        } else if (snapshot.hasError) {
          content = _buildErrorCard(
            'Unable to load recent activity right now.',
          );
        } else {
          final history = snapshot.data ?? <Map<String, dynamic>>[];
          if (history.isEmpty) {
            content = _buildEmptyState(
              icon: Icons.history,
              title: 'No activity yet',
              subtitle:
                  'Complete missions or earn badges to see your history here.',
            );
          } else {
            final entries = history
                .map((entry) => _buildHistoryEntry(entry))
                .toList();
            content = Column(children: entries);
          }
        }

        return Container(
          padding: const EdgeInsets.all(GamificationTokens.spacing6),
          decoration: GamificationTokens.cardDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(GamificationTokens.spacing3),
                    decoration: BoxDecoration(
                      color: GamificationTokens.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        GamificationTokens.radiusSmall,
                      ),
                    ),
                    child: Icon(
                      Icons.history,
                      color: GamificationTokens.success,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: GamificationTokens.spacing4),
                  Text('Activity History', style: GamificationTokens.h2),
                ],
              ),
              const SizedBox(height: GamificationTokens.spacing5),
              content,
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: GamificationTokens.primary, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryEntry(Map<String, dynamic> entry) {
    final typeValue = (entry['type'] ?? '').toString();
    final typeColor = _getTypeColor(typeValue);
    final typeLabel = _formatTypeLabel(typeValue);
    final title = (entry['title'] ?? 'Activity').toString();
    final description =
        (entry['description'] ?? 'No additional details provided').toString();
    final dateLabel = _formatDateLabel(entry['date']);
    final xp = entry['xp'] as int? ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            typeColor.withOpacity(0.1),
            typeColor.withOpacity(0.05),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: typeColor.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: typeColor.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_getTypeIcon(typeValue), color: typeColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: typeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: typeColor.withOpacity(0.3)),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [typeColor, typeColor.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: typeColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, color: Colors.white, size: 14),
                const SizedBox(width: 4),
                Text(
                  '+$xp XP',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTypeLabel(String type) {
    if (type.isEmpty) return 'Activity';
    final lower = type.toLowerCase();
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }

  String _formatDateLabel(dynamic value) {
    if (value is DateTime) {
      return DateFormat('MMM d, yyyy').format(value.toLocal());
    }
    if (value is String && value.isNotEmpty) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return DateFormat('MMM d, yyyy').format(parsed.toLocal());
      }
      return value;
    }
    return 'Recently';
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'mission':
        return const Color(0xFF2196F3);
      case 'badge':
        return const Color(0xFFFF9800);
      case 'level':
        return const Color(0xFF4CAF50);
      case 'achievement':
        return const Color(0xFF9C27B0);
      default:
        return GamificationTokens.primary;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'mission':
        return Icons.flag_circle_rounded;
      case 'badge':
        return Icons.emoji_events;
      case 'level':
        return Icons.trending_up;
      case 'achievement':
        return Icons.star;
      default:
        return Icons.history;
    }
  }
}
