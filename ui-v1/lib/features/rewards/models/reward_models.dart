/// Reward system models

/// User level/tier
enum UserTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
}

extension UserTierExtension on UserTier {
  String get name {
    switch (this) {
      case UserTier.bronze: return 'Bronze';
      case UserTier.silver: return 'Silver Elite';
      case UserTier.gold: return 'Gold Elite';
      case UserTier.platinum: return 'Platinum';
      case UserTier.diamond: return 'Diamond';
    }
  }

  int get minXP {
    switch (this) {
      case UserTier.bronze: return 0;
      case UserTier.silver: return 1000;
      case UserTier.gold: return 3000;
      case UserTier.platinum: return 7000;
      case UserTier.diamond: return 15000;
    }
  }

  String get emoji {
    switch (this) {
      case UserTier.bronze: return '🥉';
      case UserTier.silver: return '🥈';
      case UserTier.gold: return '🥇';
      case UserTier.platinum: return '💎';
      case UserTier.diamond: return '👑';
    }
  }
}

/// User XP and rewards profile
class RewardsProfile {
  final String userId;
  final int xpPoints;
  final UserTier tier;
  final int streakDays;
  final int totalBadges;
  final double totalRewardsEarned;
  final int leaderboardRank;
  final List<Badge> badges;
  final List<Reward> availableRewards;
  final List<RewardClaim> claimHistory;

  const RewardsProfile({
    required this.userId,
    required this.xpPoints,
    required this.tier,
    required this.streakDays,
    required this.totalBadges,
    required this.totalRewardsEarned,
    required this.leaderboardRank,
    required this.badges,
    required this.availableRewards,
    required this.claimHistory,
  });

  int get xpToNextTier {
    final tiers = UserTier.values;
    final currentIndex = tiers.indexOf(tier);
    if (currentIndex >= tiers.length - 1) return 0;
    return tiers[currentIndex + 1].minXP - xpPoints;
  }

  double get progressToNextTier {
    final tiers = UserTier.values;
    final currentIndex = tiers.indexOf(tier);
    if (currentIndex >= tiers.length - 1) return 1.0;
    
    final currentMin = tier.minXP;
    final nextMin = tiers[currentIndex + 1].minXP;
    final range = nextMin - currentMin;
    final progress = xpPoints - currentMin;
    return progress / range;
  }
}

/// Badge earned by user
class Badge {
  final String id;
  final String name;
  final String description;
  final String emoji;
  final BadgeCategory category;
  final int xpValue;
  final bool isEarned;
  final DateTime? earnedAt;

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.category,
    required this.xpValue,
    required this.isEarned,
    this.earnedAt,
  });
}

enum BadgeCategory {
  consistency,   // Login streaks, daily completion
  growth,        // AUM, SIP growth
  acquisition,   // New clients, referrals
  engagement,    // App usage, features used
  milestone,     // Career milestones
}

/// Reward that can be claimed
class Reward {
  final String id;
  final String title;
  final String description;
  final RewardType type;
  final double value;
  final String? partnerName;
  final RewardCriteria criteria;
  final int currentProgress;
  final int targetProgress;
  final DateTime? expiresAt;

  const Reward({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    this.partnerName,
    required this.criteria,
    required this.currentProgress,
    required this.targetProgress,
    this.expiresAt,
  });

  bool get isClaimable => currentProgress >= targetProgress;
  double get progressPercent => currentProgress / targetProgress;
}

enum RewardType {
  amazonVoucher,
  movieTicket,
  creditCardBenefit,
  loungeAccess,
  cashback,
  subscription,
  merchandise,
}

/// Criteria to earn a reward
class RewardCriteria {
  final CriteriaType type;
  final int target;
  final Duration? timeframe;

  const RewardCriteria({
    required this.type,
    required this.target,
    this.timeframe,
  });
}

enum CriteriaType {
  newClients,
  newSips,
  aumGrowth,
  loginStreak,
  tasksCompleted,
  referrals,
  goalsCreated,
}

/// Record of a claimed reward
class RewardClaim {
  final String id;
  final String rewardId;
  final String rewardTitle;
  final RewardType type;
  final double value;
  final DateTime claimedAt;
  final ClaimStatus status;
  final String? redemptionCode;

  const RewardClaim({
    required this.id,
    required this.rewardId,
    required this.rewardTitle,
    required this.type,
    required this.value,
    required this.claimedAt,
    required this.status,
    this.redemptionCode,
  });
}

enum ClaimStatus {
  pending,
  processing,
  completed,
  expired,
}

/// Partner perk/benefit
class PartnerPerk {
  final String id;
  final String partnerName;
  final String partnerLogo;
  final PartnerCategory category;
  final String title;
  final String description;
  final List<String> benefits;
  final UserTier minimumTier;
  final String? applyUrl;
  final bool isActive;

  const PartnerPerk({
    required this.id,
    required this.partnerName,
    required this.partnerLogo,
    required this.category,
    required this.title,
    required this.description,
    required this.benefits,
    required this.minimumTier,
    this.applyUrl,
    required this.isActive,
  });
}

enum PartnerCategory {
  creditCard,
  shopping,
  entertainment,
  travel,
  health,
  dining,
}

/// Leaderboard entry
class LeaderboardEntry {
  final String odiserId;
  final String name;
  final String? avatarUrl;
  final int xpPoints;
  final int rank;
  final int rankChange; // Positive = moved up, negative = moved down
  final UserTier tier;

  const LeaderboardEntry({
    required this.odiserId,
    required this.name,
    this.avatarUrl,
    required this.xpPoints,
    required this.rank,
    required this.rankChange,
    required this.tier,
  });
}









