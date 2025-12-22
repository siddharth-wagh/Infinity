class GamificationMission {
  final String id;
  final String title;
  final String description;
  final int xpReward;
  final bool isCompleted;
  final DateTime date;
  final String? category;
  final Map<String, dynamic>? metadata;
  final String type; // 'daily', 'weekly', 'special'
  final DateTime? dueDate;
  final String priority; // 'low', 'medium', 'high'
  final int progress; // 0-100
  final Map<String, dynamic>? criteria;

  const GamificationMission({
    required this.id,
    required this.title,
    required this.description,
    required this.xpReward,
    required this.isCompleted,
    required this.date,
    this.category,
    this.metadata,
    this.type = 'daily',
    this.dueDate,
    this.priority = 'medium',
    this.progress = 0,
    this.criteria,
  });

  factory GamificationMission.fromJson(Map<String, dynamic> json) {
    return GamificationMission(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      xpReward: json['xp_reward'] as int? ?? 100,
      isCompleted: json['is_completed'] as bool? ?? false,
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      type: json['type'] as String? ?? 'daily',
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date'] as String) : null,
      priority: json['priority'] as String? ?? 'medium',
      progress: json['progress'] as int? ?? 0,
      criteria: json['criteria'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'xp_reward': xpReward,
      'is_completed': isCompleted,
      'date': date.toIso8601String(),
      'category': category,
      'metadata': metadata,
      'type': type,
      'due_date': dueDate?.toIso8601String(),
      'priority': priority,
      'progress': progress,
      'criteria': criteria,
    };
  }

  GamificationMission copyWith({
    String? id,
    String? title,
    String? description,
    int? xpReward,
    bool? isCompleted,
    DateTime? date,
    String? category,
    Map<String, dynamic>? metadata,
    String? type,
    DateTime? dueDate,
    String? priority,
    int? progress,
    Map<String, dynamic>? criteria,
  }) {
    return GamificationMission(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
      category: category ?? this.category,
      metadata: metadata ?? this.metadata,
      type: type ?? this.type,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      progress: progress ?? this.progress,
      criteria: criteria ?? this.criteria,
    );
  }
}

class GamificationBadge {
  final String id;
  final String name;
  final String description;
  final String iconUrl;
  final int xpValue;
  final bool isEarned;
  final DateTime? earnedAt;
  final String? category;
  final Map<String, dynamic>? requirements;

  const GamificationBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    required this.xpValue,
    required this.isEarned,
    this.earnedAt,
    this.category,
    this.requirements,
  });

  factory GamificationBadge.fromJson(Map<String, dynamic> json) {
    return GamificationBadge(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      iconUrl: json['icon_url'] as String,
      xpValue: json['xp_value'] as int? ?? 100,
      isEarned: json['is_earned'] as bool? ?? false,
      earnedAt: json['earned_at'] != null 
          ? DateTime.parse(json['earned_at'] as String)
          : null,
      category: json['category'] as String?,
      requirements: json['requirements'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon_url': iconUrl,
      'xp_value': xpValue,
      'is_earned': isEarned,
      'earned_at': earnedAt?.toIso8601String(),
      'category': category,
      'requirements': requirements,
    };
  }
}

class UserXP {
  final String userId;
  final int xpPoints;
  final String level;
  final DateTime lastUpdated;
  final int? currentLevelXP;
  final int? nextLevelXP;

  const UserXP({
    required this.userId,
    required this.xpPoints,
    required this.level,
    required this.lastUpdated,
    this.currentLevelXP,
    this.nextLevelXP,
  });

  factory UserXP.fromJson(Map<String, dynamic> json) {
    return UserXP(
      userId: json['user_id'] as String,
      xpPoints: json['xp_points'] as int? ?? 0,
      level: json['level'] as String? ?? 'Bronze',
      lastUpdated: DateTime.parse(json['last_updated'] as String),
      currentLevelXP: json['current_level_xp'] as int?,
      nextLevelXP: json['next_level_xp'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'xp_points': xpPoints,
      'level': level,
      'last_updated': lastUpdated.toIso8601String(),
      'current_level_xp': currentLevelXP,
      'next_level_xp': nextLevelXP,
    };
  }
}

class ClientGrowthStatus {
  final String clientId;
  final String status; // 'growing', 'stagnant', 'at_risk'
  final double aumChange;
  final DateTime lastUpdated;
  final String? reason;

  const ClientGrowthStatus({
    required this.clientId,
    required this.status,
    required this.aumChange,
    required this.lastUpdated,
    this.reason,
  });

  factory ClientGrowthStatus.fromJson(Map<String, dynamic> json) {
    return ClientGrowthStatus(
      clientId: json['client_id'] as String,
      status: json['status'] as String,
      aumChange: (json['aum_change'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: DateTime.parse(json['last_updated'] as String),
      reason: json['reason'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      'status': status,
      'aum_change': aumChange,
      'last_updated': lastUpdated.toIso8601String(),
      'reason': reason,
    };
  }
}

// XP Level definitions
class XPLevels {
  static const Map<String, int> levelThresholds = {
    'Bronze': 0,
    'Silver': 1000,
    'Gold': 2500,
    'Platinum': 5000,
    'Diamond': 10000,
  };

  static String getLevelFromXP(int xp) {
    if (xp >= 10000) return 'Diamond';
    if (xp >= 5000) return 'Platinum';
    if (xp >= 2500) return 'Gold';
    if (xp >= 1000) return 'Silver';
    return 'Bronze';
  }

  static int getCurrentLevelXP(int xp) {
    final level = getLevelFromXP(xp);
    return levelThresholds[level]!;
  }

  static int getNextLevelXP(int xp) {
    final level = getLevelFromXP(xp);
    final levels = levelThresholds.keys.toList();
    final currentIndex = levels.indexOf(level);
    
    if (currentIndex < levels.length - 1) {
      return levelThresholds[levels[currentIndex + 1]]!;
    }
    return levelThresholds[level]!; // Max level reached
  }

  static double getProgressPercentage(int xp) {
    final currentLevelXP = getCurrentLevelXP(xp);
    final nextLevelXP = getNextLevelXP(xp);
    
    if (nextLevelXP == currentLevelXP) return 1.0; // Max level
    
    return (xp - currentLevelXP) / (nextLevelXP - currentLevelXP);
  }
}

// Opportunity model for the opportunities section
class Opportunity {
  final String id;
  final String clientId;
  final String clientName;
  final String title;
  final String description;
  final double potentialValue;
  final String priority; // 'low', 'medium', 'high', 'urgent'
  final String status; // 'new', 'contacted', 'in_progress', 'completed', 'lost'
  final String type; // 'sip_increase', 'new_investment', 'portfolio_rebalance', 'insurance'
  final DateTime createdAt;
  final DateTime? dueDate;
  final Map<String, dynamic>? metadata;
  final double currentAum;
  final String? lastTouchpoint;
  final DateTime? lastContactDate;

  const Opportunity({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.title,
    required this.description,
    required this.potentialValue,
    required this.priority,
    required this.status,
    required this.type,
    required this.createdAt,
    this.dueDate,
    this.metadata,
    required this.currentAum,
    this.lastTouchpoint,
    this.lastContactDate,
  });

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    return Opportunity(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      clientName: json['client_name'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      potentialValue: (json['potential_value'] as num?)?.toDouble() ?? 0.0,
      priority: json['priority'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'new',
      type: json['type'] as String? ?? 'sip_increase',
      createdAt: DateTime.parse(json['created_at'] as String),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date'] as String) : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
      currentAum: (json['current_aum'] as num?)?.toDouble() ?? 0.0,
      lastTouchpoint: json['last_touchpoint'] as String?,
      lastContactDate: json['last_contact_date'] != null ? DateTime.parse(json['last_contact_date'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'client_name': clientName,
      'title': title,
      'description': description,
      'potential_value': potentialValue,
      'priority': priority,
      'status': status,
      'type': type,
      'created_at': createdAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'metadata': metadata,
      'current_aum': currentAum,
      'last_touchpoint': lastTouchpoint,
      'last_contact_date': lastContactDate?.toIso8601String(),
    };
  }

  Opportunity copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? title,
    String? description,
    double? potentialValue,
    String? priority,
    String? status,
    String? type,
    DateTime? createdAt,
    DateTime? dueDate,
    Map<String, dynamic>? metadata,
    double? currentAum,
    String? lastTouchpoint,
    DateTime? lastContactDate,
  }) {
    return Opportunity(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      title: title ?? this.title,
      description: description ?? this.description,
      potentialValue: potentialValue ?? this.potentialValue,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      metadata: metadata ?? this.metadata,
      currentAum: currentAum ?? this.currentAum,
      lastTouchpoint: lastTouchpoint ?? this.lastTouchpoint,
      lastContactDate: lastContactDate ?? this.lastContactDate,
    );
  }
}

// Mock Task model for dashboard quick actions
class MockTask {
  final String id;
  final String title;
  final String description;
  final String clientName;
  final String type; // 'follow_up', 'sip_increase', 'portfolio_review', 'insurance'
  final int xpReward;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? dueDate;
  final String priority;
  final Map<String, dynamic>? metadata;

  const MockTask({
    required this.id,
    required this.title,
    required this.description,
    required this.clientName,
    required this.type,
    required this.xpReward,
    required this.isCompleted,
    required this.createdAt,
    this.dueDate,
    this.priority = 'medium',
    this.metadata,
  });

  factory MockTask.fromJson(Map<String, dynamic> json) {
    return MockTask(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      clientName: json['client_name'] as String,
      type: json['type'] as String? ?? 'follow_up',
      xpReward: json['xp_reward'] as int? ?? 25,
      isCompleted: json['is_completed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date'] as String) : null,
      priority: json['priority'] as String? ?? 'medium',
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'client_name': clientName,
      'type': type,
      'xp_reward': xpReward,
      'is_completed': isCompleted,
      'created_at': createdAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'priority': priority,
      'metadata': metadata,
    };
  }

  MockTask copyWith({
    String? id,
    String? title,
    String? description,
    String? clientName,
    String? type,
    int? xpReward,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    String? priority,
    Map<String, dynamic>? metadata,
  }) {
    return MockTask(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      clientName: clientName ?? this.clientName,
      type: type ?? this.type,
      xpReward: xpReward ?? this.xpReward,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      metadata: metadata ?? this.metadata,
    );
  }
}

// Badge categories and definitions
class BadgeDefinitions {
  static const List<Map<String, dynamic>> predefinedBadges = [
    {
      'name': 'Consistency King',
      'description': 'Complete 7 daily missions in a row',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 100,
      'category': 'consistency',
    },
    {
      'name': 'Growth Hacker',
      'description': 'Increase total AUM by 20% in a month',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 150,
      'category': 'growth',
    },
    {
      'name': 'Referral Star',
      'description': 'Get 5 client referrals in a month',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 200,
      'category': 'referral',
    },
    {
      'name': 'Client Hero',
      'description': 'Help 10 clients reach their financial goals',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 300,
      'category': 'service',
    },
    {
      'name': 'SIP Master',
      'description': 'Successfully upsell SIPs worth ₹1L+ in a month',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 250,
      'category': 'sales',
    },
    {
      'name': 'Retention Champion',
      'description': 'Maintain 95%+ client retention rate',
      'iconUrl': 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png',
      'xpValue': 180,
      'category': 'retention',
    },
  ];
}

// Sample data generators
class SampleDataGenerator {
  static List<GamificationMission> getSampleMissions() {
    final now = DateTime.now();
    return [
      GamificationMission(
        id: 'm1',
        title: 'Call 3 clients with SIP top-up opportunities worth ₹18,000',
        description: 'Identify and call 3 clients today who can increase SIPs. Target ₹18,000',
        xpReward: 100,
        isCompleted: false,
        date: now,
        type: 'daily',
        dueDate: now.add(const Duration(days: 1)),
        priority: 'high',
        progress: 33, // 1/3 completed
        category: 'sales',
      ),
      GamificationMission(
        id: 'm2',
        title: 'Rebalance 5 at-risk portfolios',
        description: 'Review allocations and propose switches for clients in red status',
        xpReward: 150,
        isCompleted: false,
        date: now,
        type: 'weekly',
        dueDate: now.add(const Duration(days: 7)),
        priority: 'medium',
        progress: 0,
        category: 'portfolio',
      ),
      GamificationMission(
        id: 'm3',
        title: 'Follow up with 5 dormant clients',
        description: 'Reach out to clients who haven\'t been contacted in 30+ days',
        xpReward: 75,
        isCompleted: true,
        date: now.subtract(const Duration(days: 1)),
        type: 'daily',
        priority: 'medium',
        progress: 100,
        category: 'follow_up',
      ),
    ];
  }

  static List<MockTask> getSampleMockTasks() {
    final now = DateTime.now();
    return [
      MockTask(
        id: 't1',
        title: 'Follow up: SIP increase — Mr. Ramesh',
        description: 'Call and confirm increase by ₹2,000',
        clientName: 'Mr. Ramesh',
        type: 'sip_increase',
        xpReward: 25,
        isCompleted: false,
        createdAt: now,
        dueDate: now.add(const Duration(hours: 4)),
        priority: 'high',
      ),
      MockTask(
        id: 't2',
        title: 'Portfolio review — Ms. Anjali',
        description: 'Schedule quarterly review meeting',
        clientName: 'Ms. Anjali',
        type: 'portfolio_review',
        xpReward: 30,
        isCompleted: false,
        createdAt: now,
        dueDate: now.add(const Duration(days: 2)),
        priority: 'medium',
      ),
      MockTask(
        id: 't3',
        title: 'Insurance proposal — Mr. Kumar',
        description: 'Send term insurance proposal',
        clientName: 'Mr. Kumar',
        type: 'insurance',
        xpReward: 40,
        isCompleted: false,
        createdAt: now,
        dueDate: now.add(const Duration(days: 1)),
        priority: 'high',
      ),
    ];
  }

  static List<Opportunity> getSampleOpportunities() {
    final now = DateTime.now();
    return [
      Opportunity(
        id: 'o1',
        clientId: 'c1',
        clientName: 'Ms. Anjali',
        title: 'Increase SIP — Ms. Anjali',
        description: 'Client expressed interest in increasing monthly SIP by ₹5,000',
        potentialValue: 8000.0,
        priority: 'high',
        status: 'new',
        type: 'sip_increase',
        createdAt: now,
        dueDate: now.add(const Duration(days: 3)),
        currentAum: 250000.0,
        lastTouchpoint: 'Phone call',
        lastContactDate: now.subtract(const Duration(days: 2)),
      ),
      Opportunity(
        id: 'o2',
        clientId: 'c2',
        clientName: 'Mr. Ramesh',
        title: 'Portfolio Rebalancing — Mr. Ramesh',
        description: 'Portfolio needs rebalancing due to market changes',
        potentialValue: 15000.0,
        priority: 'medium',
        status: 'contacted',
        type: 'portfolio_rebalance',
        createdAt: now.subtract(const Duration(days: 1)),
        dueDate: now.add(const Duration(days: 5)),
        currentAum: 180000.0,
        lastTouchpoint: 'Email',
        lastContactDate: now.subtract(const Duration(days: 1)),
      ),
      Opportunity(
        id: 'o3',
        clientId: 'c3',
        clientName: 'Mr. Kumar',
        title: 'New Investment — Mr. Kumar',
        description: 'Client wants to invest ₹50,000 in new mutual funds',
        potentialValue: 50000.0,
        priority: 'urgent',
        status: 'in_progress',
        type: 'new_investment',
        createdAt: now.subtract(const Duration(days: 2)),
        dueDate: now.add(const Duration(days: 1)),
        currentAum: 320000.0,
        lastTouchpoint: 'WhatsApp',
        lastContactDate: now.subtract(const Duration(hours: 6)),
      ),
    ];
  }
}
