import 'package:flutter/material.dart';
import '../models/daily_metrics.dart';

/// Dopamine Hit Widget - Motivational content and gamification rewards
class DopamineHitWidget extends StatefulWidget {
  const DopamineHitWidget({super.key});

  @override
  State<DopamineHitWidget> createState() => _DopamineHitWidgetState();
}

class _DopamineHitWidgetState extends State<DopamineHitWidget> {
  // Sample dopamine hits
  final List<DopamineHit> _hits = [
    DopamineHit(
      id: '1',
      type: DopamineType.streak,
      title: '🔥 7-Day Streak!',
      message: "You've logged in for 7 consecutive days. Keep the momentum going!",
      value: 7,
      createdAt: DateTime.now(),
    ),
    DopamineHit(
      id: '2',
      type: DopamineType.milestone,
      title: '🎯 Milestone Reached!',
      message: 'Congratulations! You crossed ₹4 Cr AUM this week.',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    DopamineHit(
      id: '3',
      type: DopamineType.achievement,
      title: '🏆 New Badge Unlocked!',
      message: '"SIP Champion" - 10 new SIPs registered this month!',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    DopamineHit(
      id: '4',
      type: DopamineType.comparison,
      title: '📊 Top Performer!',
      message: "You're in the top 15% of advisors in your region this week!",
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    DopamineHit(
      id: '5',
      type: DopamineType.reward,
      title: '🎁 Points Earned!',
      message: 'You earned 150 XP for completing all daily tasks yesterday!',
      value: 150,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    DopamineHit(
      id: '6',
      type: DopamineType.encouragement,
      title: '💪 Keep Going!',
      message: "Only 2 more SIPs to reach your monthly target. You've got this!",
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with XP
          _buildXPHeader(),
          const SizedBox(height: 20),
          
          // Today's motivation
          _buildTodaysMotivation(),
          const SizedBox(height: 20),
          
          // Recent achievements
          const Text(
            'Recent Achievements',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ..._hits.map((hit) => _buildDopamineCard(hit)),
          
          const SizedBox(height: 20),
          
          // Perks section
          _buildPerksSection(),
        ],
      ),
    );
  }

  Widget _buildXPHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade600, Colors.purple.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('🏅', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Silver Elite',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '2,450 XP • Level 12',
                      style: TextStyle(color: Colors.white.withOpacity(0.8)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 4),
                    const Text(
                      '7 days',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '550 XP to Gold',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                  ),
                  Text(
                    '82%',
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: 0.82,
                  minHeight: 8,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodaysMotivation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💡', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 8),
              const Text(
                "Today's Motivation",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '"Success is the sum of small efforts, repeated day in and day out."',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '— Robert Collier',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDopamineCard(DopamineHit hit) {
    final config = _getHitConfig(hit.type);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: config.color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: config.color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: config.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(config.emoji, style: const TextStyle(fontSize: 24)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hit.title,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  hit.message,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          if (hit.value != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: config.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '+${hit.value}',
                style: TextStyle(
                  color: config.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPerksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('🎁', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            const Text(
              'Rewards & Perks',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        // Credit card partner
        _buildPerkCard(
          title: 'Credit Card Benefits',
          subtitle: 'Tie-up with leading credit card companies',
          icon: '💳',
          color: Colors.blue,
          rewards: ['2X reward points', 'Free lounge access', 'Annual fee waiver'],
        ),
        
        // Amazon coupons
        _buildPerkCard(
          title: 'Amazon Coupons',
          subtitle: 'Earn shopping vouchers',
          icon: '🛒',
          color: Colors.orange,
          rewards: ['₹500 on 5 NCA', '₹1000 on 10 NCA', 'Prime subscription'],
        ),
        
        // Movie tickets
        _buildPerkCard(
          title: 'Movie Tickets',
          subtitle: 'Entertainment rewards',
          icon: '🎬',
          color: Colors.red,
          rewards: ['2 free tickets monthly', 'BookMyShow credit', 'OTT subscriptions'],
        ),
        
        // More perks coming
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
          ),
          child: Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'More perks coming soon!',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Travel rewards, insurance benefits & more',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerkCard({
    required String title,
    required String subtitle,
    required String icon,
    required Color color,
    required List<String> rewards,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(icon, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rewards.map((r) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                r,
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  _HitConfig _getHitConfig(DopamineType type) {
    switch (type) {
      case DopamineType.achievement:
        return _HitConfig(Colors.amber, '🏆');
      case DopamineType.milestone:
        return _HitConfig(Colors.green, '🎯');
      case DopamineType.streak:
        return _HitConfig(Colors.orange, '🔥');
      case DopamineType.comparison:
        return _HitConfig(Colors.blue, '📊');
      case DopamineType.celebration:
        return _HitConfig(Colors.pink, '🎉');
      case DopamineType.encouragement:
        return _HitConfig(Colors.purple, '💪');
      case DopamineType.reward:
        return _HitConfig(Colors.teal, '🎁');
    }
  }
}

class _HitConfig {
  final Color color;
  final String emoji;
  
  _HitConfig(this.color, this.emoji);
}









