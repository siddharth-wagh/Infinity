/// Daily metrics model
class DailyMetrics {
  final String id;
  final DateTime date;
  final AumMetrics aum;
  final SipMetrics sip;
  final DiaryMetrics diary;
  final BusinessMetrics business;
  final MarketMetrics market;

  const DailyMetrics({
    required this.id,
    required this.date,
    required this.aum,
    required this.sip,
    required this.diary,
    required this.business,
    required this.market,
  });
}

/// AUM related metrics
class AumMetrics {
  final double totalAum;
  final double previousAum;
  final double changePercent;
  final List<double> weeklyTrend;

  const AumMetrics({
    required this.totalAum,
    required this.previousAum,
    required this.changePercent,
    required this.weeklyTrend,
  });

  bool get isPositive => changePercent >= 0;

  String get formattedAum {
    if (totalAum >= 10000000) {
      return '₹${(totalAum / 10000000).toStringAsFixed(1)} Cr';
    } else if (totalAum >= 100000) {
      return '₹${(totalAum / 100000).toStringAsFixed(1)} L';
    }
    return '₹${totalAum.toStringAsFixed(0)}';
  }
}

/// SIP related metrics
class SipMetrics {
  final double totalSipAmount;
  final int totalSipCount;
  final double newSipAmount;
  final int newSipCount;
  final double stoppedSipAmount;
  final int stoppedSipCount;

  const SipMetrics({
    required this.totalSipAmount,
    required this.totalSipCount,
    required this.newSipAmount,
    required this.newSipCount,
    required this.stoppedSipAmount,
    required this.stoppedSipCount,
  });

  double get netChange => newSipAmount - stoppedSipAmount;
  bool get isPositive => netChange >= 0;
}

/// Diary/task related metrics
class DiaryMetrics {
  final int pendingTasks;
  final int completedToday;
  final int followUpsToday;
  final int meetingsToday;
  final int renewalsDue;
  final List<TaskItem> topTasks;

  const DiaryMetrics({
    required this.pendingTasks,
    required this.completedToday,
    required this.followUpsToday,
    required this.meetingsToday,
    required this.renewalsDue,
    required this.topTasks,
  });
}

/// Task item
class TaskItem {
  final String id;
  final String title;
  final String? clientName;
  final TaskPriority priority;
  final DateTime? dueTime;
  final bool isCompleted;

  const TaskItem({
    required this.id,
    required this.title,
    this.clientName,
    required this.priority,
    this.dueTime,
    this.isCompleted = false,
  });
}

enum TaskPriority { high, medium, low }

/// Business related metrics
class BusinessMetrics {
  final int totalClients;
  final int newClientsThisMonth;
  final double trailIncome;
  final double previousTrailIncome;
  final int referralsReceived;
  final double conversionRate;

  const BusinessMetrics({
    required this.totalClients,
    required this.newClientsThisMonth,
    required this.trailIncome,
    required this.previousTrailIncome,
    required this.referralsReceived,
    required this.conversionRate,
  });

  double get trailChangePercent {
    if (previousTrailIncome == 0) return 0;
    return ((trailIncome - previousTrailIncome) / previousTrailIncome) * 100;
  }
}

/// Market related metrics
class MarketMetrics {
  final double niftyValue;
  final double niftyChange;
  final double sensexValue;
  final double sensexChange;
  final List<MarketNews> topNews;
  final String marketSentiment; // bullish, bearish, neutral

  const MarketMetrics({
    required this.niftyValue,
    required this.niftyChange,
    required this.sensexValue,
    required this.sensexChange,
    required this.topNews,
    required this.marketSentiment,
  });
}

/// Market news item
class MarketNews {
  final String title;
  final String source;
  final DateTime publishedAt;
  final String? url;

  const MarketNews({
    required this.title,
    required this.source,
    required this.publishedAt,
    this.url,
  });
}

/// Opportunity for follow-up
class BusinessOpportunity {
  final String id;
  final String title;
  final String description;
  final String clientId;
  final String clientName;
  final OpportunityType type;
  final OpportunityPriority priority;
  final double? potentialValue;
  final DateTime? expiresAt;

  const BusinessOpportunity({
    required this.id,
    required this.title,
    required this.description,
    required this.clientId,
    required this.clientName,
    required this.type,
    required this.priority,
    this.potentialValue,
    this.expiresAt,
  });
}

enum OpportunityType {
  sipStepUp,
  sipRenewal,
  insuranceGap,
  goalPlanning,
  referral,
  topUp,
  newProduct,
}

enum OpportunityPriority { hot, warm, cold }

/// Dopamine hit - motivational content
class DopamineHit {
  final String id;
  final DopamineType type;
  final String title;
  final String message;
  final String? emoji;
  final int? value;
  final DateTime createdAt;

  const DopamineHit({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.emoji,
    this.value,
    required this.createdAt,
  });
}

enum DopamineType {
  achievement,    // You unlocked a badge!
  milestone,      // Reached 100 clients!
  streak,         // 7-day login streak!
  comparison,     // You're in top 10% this week
  celebration,    // Birthday/anniversary
  encouragement,  // Keep going!
  reward,         // You earned 50 points
}









