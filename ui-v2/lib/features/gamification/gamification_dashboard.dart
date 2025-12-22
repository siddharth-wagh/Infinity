import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../data/gamification_models.dart';
import '../../theme/gamification_tokens.dart';
import 'widgets/top_mission_banner.dart';
import 'widgets/mock_task_card.dart';
import 'widgets/achievements_card.dart';
import 'widgets/opportunities_widgets.dart';

/// Gamification Dashboard Section
/// Integrates all gamification widgets into the main dashboard
class GamificationDashboardSection extends HookConsumerWidget {
  final List<GamificationMission>? missions;
  final List<MockTask>? mockTasks;
  final UserXP? userXP;
  final List<GamificationBadge>? badges;
  final List<Opportunity>? opportunities;

  const GamificationDashboardSection({
    super.key,
    this.missions,
    this.mockTasks,
    this.userXP,
    this.badges,
    this.opportunities,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final animationController = useAnimationController(
      duration: GamificationTokens.animationSlow,
    );
    final staggerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: GamificationTokens.curveEaseOutCubic,
      ),
    );

    useEffect(() {
      animationController.forward();
      return null;
    }, []);

    return FadeTransition(
      opacity: staggerAnimation,
      child: Column(
        children: [
          // Today's Mission Banner (most prominent)
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animationController,
              curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
            )),
            child: TopMissionBanner(
              mission: missions?.isNotEmpty == true ? missions!.first : null,
            ),
          ),
          
          const SizedBox(height: GamificationTokens.spacing4),
          
          // Opportunities Banner
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animationController,
              curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
            )),
            child: OpportunitiesTopBanner(
              opportunities: opportunities,
            ),
          ),
          
          const SizedBox(height: GamificationTokens.spacing4),
          
          // Main content row
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animationController,
              curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
            )),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 800;
                
                if (isNarrow) {
                  return Column(
                    children: [
                      // Mock Tasks Column
                      _buildMockTasksSection(),
                      const SizedBox(height: GamificationTokens.spacing4),
                      // Achievements Card
                      AchievementsCard(
                        userXP: userXP,
                        badges: badges,
                      ),
                    ],
                  );
                } else {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Mock Tasks Column
                      Expanded(
                        flex: 2,
                        child: _buildMockTasksSection(),
                      ),
                      const SizedBox(width: GamificationTokens.spacing4),
                      // Achievements Card
                      Expanded(
                        flex: 1,
                        child: AchievementsCard(
                          userXP: userXP,
                          badges: badges,
                        ),
                      ),
                    ],
                  );
                }
              },
            ),
          ),
          
          const SizedBox(height: GamificationTokens.spacing6),
          
          // Opportunities Cards
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animationController,
              curve: const Interval(0.6, 1.0, curve: Curves.easeOutCubic),
            )),
            child: _buildOpportunitiesSection(),
          ),
        ],
      ),
    );
  }

  Widget _buildMockTasksSection() {
    final tasks = mockTasks ?? SampleDataGenerator.getSampleMockTasks();
    
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing4),
      decoration: GamificationTokens.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(GamificationTokens.spacing2),
                decoration: BoxDecoration(
                  color: GamificationTokens.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(GamificationTokens.radiusSmall),
                ),
                child: const Icon(
                  Icons.task_alt,
                  color: GamificationTokens.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: GamificationTokens.spacing3),
              Text(
                'Quick Tasks',
                style: GamificationTokens.h2.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${tasks.where((t) => !t.isCompleted).length} pending',
                style: GamificationTokens.mutedText.copyWith(
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: GamificationTokens.spacing4),
          ...tasks.take(3).map((task) => MockTaskCard(task: task)),
          if (tasks.length > 3) ...[
            const SizedBox(height: GamificationTokens.spacing2),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  // Navigate to full tasks view
                },
                icon: const Icon(Icons.more_horiz, size: 16),
                label: Text('View ${tasks.length - 3} more tasks'),
                style: TextButton.styleFrom(
                  foregroundColor: GamificationTokens.muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOpportunitiesSection() {
    final opps = opportunities ?? SampleDataGenerator.getSampleOpportunities();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                size: 20,
              ),
            ),
            const SizedBox(width: GamificationTokens.spacing3),
            Text(
              'Hot Opportunities',
              style: GamificationTokens.h2.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                // Navigate to full opportunities view
              },
              child: Text(
                'View All',
                style: GamificationTokens.body.copyWith(
                  color: GamificationTokens.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: GamificationTokens.spacing4),
        ...opps.take(2).map((opportunity) => OpportunityCard(
          opportunity: opportunity,
        )),
        if (opps.length > 2) ...[
          const SizedBox(height: GamificationTokens.spacing2),
          Center(
            child: TextButton.icon(
              onPressed: () {
                // Navigate to full opportunities view
              },
              icon: const Icon(Icons.more_horiz, size: 16),
              label: Text('View ${opps.length - 2} more opportunities'),
              style: TextButton.styleFrom(
                foregroundColor: GamificationTokens.muted,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Gamification Service Provider
/// Provides gamification data to the dashboard
final gamificationDataProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  // This would typically fetch from Supabase
  // For now, return sample data
  return {
    'missions': SampleDataGenerator.getSampleMissions(),
    'mockTasks': SampleDataGenerator.getSampleMockTasks(),
    'userXP': UserXP(
      userId: 'sample',
      xpPoints: 2450,
      level: 'Silver',
      lastUpdated: DateTime.now(),
    ),
    'badges': [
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
    ],
    'opportunities': SampleDataGenerator.getSampleOpportunities(),
  };
});

/// Gamification Dashboard Widget
/// Main widget that can be integrated into the dashboard
class GamificationDashboard extends ConsumerWidget {
  const GamificationDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamificationData = ref.watch(gamificationDataProvider);

    return gamificationData.when(
      data: (data) => GamificationDashboardSection(
        missions: data['missions'] as List<GamificationMission>?,
        mockTasks: data['mockTasks'] as List<MockTask>?,
        userXP: data['userXP'] as UserXP?,
        badges: data['badges'] as List<GamificationBadge>?,
        opportunities: data['opportunities'] as List<Opportunity>?,
      ),
      loading: () => _buildLoadingState(),
      error: (error, stack) => _buildErrorState(error),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing6),
      child: Column(
        children: [
          _buildShimmerCard(height: GamificationTokens.missionBannerHeight),
          const SizedBox(height: GamificationTokens.spacing4),
          _buildShimmerCard(height: GamificationTokens.opportunitiesBannerHeight),
          const SizedBox(height: GamificationTokens.spacing4),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildShimmerCard(height: 200),
              ),
              const SizedBox(width: GamificationTokens.spacing4),
              Expanded(
                flex: 1,
                child: _buildShimmerCard(height: 200),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Container(
      padding: const EdgeInsets.all(GamificationTokens.spacing6),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: GamificationTokens.danger,
              size: 48,
            ),
            const SizedBox(height: GamificationTokens.spacing4),
            Text(
              'Failed to load gamification data',
              style: GamificationTokens.h2,
            ),
            const SizedBox(height: GamificationTokens.spacing2),
            Text(
              error.toString(),
              style: GamificationTokens.mutedText,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: GamificationTokens.spacing4),
            ElevatedButton.icon(
              onPressed: () {
                // Retry loading
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: GamificationTokens.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: GamificationTokens.bg,
        borderRadius: BorderRadius.circular(GamificationTokens.radiusMedium),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
