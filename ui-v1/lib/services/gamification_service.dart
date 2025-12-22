import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/gamification_models.dart';

class GamificationService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  // Mission Management
  static Future<List<GamificationMission>> getTodaysMissions() async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final missions = await getMissions();
      return missions.where((mission) {
        final missionDate = mission.dueDate ?? mission.date;
        return !missionDate.isBefore(startOfDay) &&
            missionDate.isBefore(endOfDay);
      }).toList();
    } catch (e) {
      print('Error fetching today\'s missions: $e');
      return [];
    }
  }

  static Future<List<GamificationMission>> getMissions({
    String? type,
    bool includeCompleted = true,
    int? limit,
  }) async {
    try {
      final query = _supabase.from('gamification_missions').select();

      if (type != null && type.isNotEmpty) {
        query.eq('type', type);
      }
      if (limit != null) {
        query.limit(limit);
      }

      final response = await query;
      final missions = _mapMissionsResponse(
        (response as List)
            .map(
              (item) => Map<String, dynamic>.from(item as Map<String, dynamic>),
            )
            .toList(),
      );
      missions.sort((a, b) {
        final aDate = a.dueDate ?? a.date;
        final bDate = b.dueDate ?? b.date;
        return aDate.compareTo(bDate);
      });

      return _applyUserCompletionState(
        missions,
        includeCompleted: includeCompleted,
      );
    } catch (e) {
      print('Error fetching missions: $e');
      return [];
    }
  }

  static Future<void> completeMission(String missionId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final existingHistoryResponse = await _supabase
          .from('mission_history')
          .select('id')
          .eq('mission_id', missionId)
          .eq('user_id', userId)
          .limit(1);

      final existingHistory =
          (existingHistoryResponse as List<dynamic>?) ?? const [];
      if (existingHistory.isNotEmpty) {
        return;
      }

      final missionResponseData = await _supabase
          .from('gamification_missions')
          .select('xp_reward')
          .eq('id', missionId)
          .limit(1);

      final missionRows = (missionResponseData as List<dynamic>?) ?? const [];
      final xpReward = missionRows.isNotEmpty
          ? (missionRows.first['xp_reward'] as int? ?? 0)
          : 0;

      await _supabase.from('mission_history').insert({
        'mission_id': missionId,
        'user_id': userId,
        'xp_earned': xpReward,
      });

      if (xpReward > 0) {
        await awardXP(xpReward);
      }
    } catch (e) {
      print('Error completing mission: $e');
    }
  }

  static Future<void> createDailyMission({
    required String title,
    required String description,
    required int xpReward,
    String? category,
  }) async {
    try {
      await _supabase.from('gamification_missions').insert({
        'title': title,
        'description': description,
        'xp_reward': xpReward,
        'is_completed': false,
        'date': DateTime.now().toIso8601String(),
        'category': category,
      });
    } catch (e) {
      print('Error creating daily mission: $e');
    }
  }

  static List<GamificationMission> _mapMissionsResponse(
    List<Map<String, dynamic>> response,
  ) {
    return response.map((item) {
      final data = Map<String, dynamic>.from(item);
      final dynamic dateCandidate =
          data['date'] ?? data['created_at'] ?? data['due_date'];
      if (dateCandidate is DateTime) {
        data['date'] = dateCandidate.toIso8601String();
      } else if (dateCandidate is String) {
        data['date'] = dateCandidate;
      } else {
        data['date'] = DateTime.now().toIso8601String();
      }
      return GamificationMission.fromJson(data);
    }).toList();
  }

  static Future<List<GamificationMission>> _applyUserCompletionState(
    List<GamificationMission> missions, {
    required bool includeCompleted,
  }) async {
    if (missions.isEmpty) {
      return missions;
    }

    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      return includeCompleted
          ? missions
          : missions.where((mission) => !mission.isCompleted).toList();
    }

    try {
      final response = await _supabase
          .from('mission_history')
          .select('mission_id')
          .eq('user_id', userId);

      final historyRows =
          (response as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
          const <Map<String, dynamic>>[];

      final completedMissionIds = <String>{};
      for (final entry in historyRows) {
        final missionId = entry['mission_id'] as String?;
        if (missionId != null) {
          completedMissionIds.add(missionId);
        }
      }

      final updatedMissions = missions.map((mission) {
        final isCompleted = completedMissionIds.contains(mission.id);
        return mission.copyWith(
          isCompleted: isCompleted,
          progress: isCompleted ? 100 : mission.progress,
        );
      }).toList();

      if (includeCompleted) {
        return updatedMissions;
      }
      return updatedMissions.where((mission) => !mission.isCompleted).toList();
    } catch (e) {
      print('Error applying mission completion state: $e');
      return includeCompleted
          ? missions
          : missions.where((mission) => !mission.isCompleted).toList();
    }
  }

  // Badge Management
  static Future<List<GamificationBadge>> getAllBadges() async {
    try {
      final response = await _supabase
          .from('gamification_badges')
          .select()
          .order('xp_value', ascending: false);

      return (response as List).map((json) {
        final data = Map<String, dynamic>.from(json as Map<String, dynamic>);
        data['is_earned'] = false;
        return GamificationBadge.fromJson(data);
      }).toList();
    } catch (e) {
      print('Error fetching badges: $e');
      return [];
    }
  }

  static Future<List<GamificationBadge>> getUserBadges({
    bool onlyEarned = false,
  }) async {
    try {
      final badges = await getAllBadges();
      if (badges.isEmpty) {
        return [];
      }

      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        return onlyEarned ? [] : badges;
      }

      final historyResponse = await _supabase
          .from('badge_history')
          .select('badge_id, earned_at, xp_earned')
          .eq('user_id', userId);

      final historyRows =
          (historyResponse as List<dynamic>?)?.cast<Map<String, dynamic>>() ??
          const <Map<String, dynamic>>[];

      final earnedMap = <String, Map<String, dynamic>>{};
      for (final row in historyRows) {
        final badgeId = row['badge_id'] as String?;
        if (badgeId != null) {
          earnedMap[badgeId] = row;
        }
      }

      final enrichedBadges = badges.map((badge) {
        final earnedData = earnedMap[badge.id];
        final earnedAtValue = earnedData?['earned_at'];
        DateTime? earnedAt;
        if (earnedAtValue is String) {
          earnedAt = DateTime.tryParse(earnedAtValue);
        } else if (earnedAtValue is DateTime) {
          earnedAt = earnedAtValue;
        }

        return GamificationBadge(
          id: badge.id,
          name: badge.name,
          description: badge.description,
          iconUrl: badge.iconUrl,
          xpValue: badge.xpValue,
          isEarned: earnedData != null,
          earnedAt: earnedAt,
          category: badge.category,
          requirements: badge.requirements,
        );
      }).toList();

      if (onlyEarned) {
        return enrichedBadges.where((badge) => badge.isEarned).toList();
      }
      return enrichedBadges;
    } catch (e) {
      print('Error fetching user badges: $e');
      return [];
    }
  }

  static Future<List<GamificationBadge>> getEarnedBadges() async {
    return getUserBadges(onlyEarned: true);
  }

  static Future<void> earnBadge(String badgeId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final existingHistoryResponse = await _supabase
          .from('badge_history')
          .select('id')
          .eq('badge_id', badgeId)
          .eq('user_id', userId)
          .limit(1);

      final existingHistory =
          (existingHistoryResponse as List<dynamic>?) ?? const [];
      if (existingHistory.isNotEmpty) {
        return;
      }

      final badgeResponse = await _supabase
          .from('gamification_badges')
          .select('xp_value')
          .eq('id', badgeId)
          .limit(1);

      final badgeRows = (badgeResponse as List<dynamic>?) ?? const [];
      final xpValue = badgeRows.isNotEmpty
          ? (badgeRows.first['xp_value'] as int? ?? 0)
          : 0;

      await _supabase.from('badge_history').insert({
        'badge_id': badgeId,
        'user_id': userId,
        'xp_earned': xpValue,
      });

      if (xpValue > 0) {
        await awardXP(xpValue);
      }
    } catch (e) {
      print('Error earning badge: $e');
    }
  }

  // XP Management
  static Future<UserXP?> getUserXP() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _supabase
          .from('user_xp')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) {
        return null;
      }
      return UserXP.fromJson(response);
    } catch (e) {
      print('Error fetching user XP: $e');
      return null;
    }
  }

  static Future<UserXP> getOrCreateUserXP() async {
    final String? userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      return UserXP(
        userId: 'anonymous',
        xpPoints: 0,
        level: 'Bronze',
        lastUpdated: DateTime.now(),
      );
    }

    final existing = await getUserXP();
    if (existing != null) {
      return existing;
    }

    await initializeUserXP();
    final initialized = await getUserXP();
    if (initialized != null) {
      return initialized;
    }

    return UserXP(
      userId: userId,
      xpPoints: 0,
      level: 'Bronze',
      lastUpdated: DateTime.now(),
    );
  }

  static Future<void> awardXP(int xpAmount) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // Get current XP
      final currentXP = await getUserXP();
      final newXP = (currentXP?.xpPoints ?? 0) + xpAmount;
      final newLevel = XPLevels.getLevelFromXP(newXP);

      await _supabase.from('user_xp').upsert({
        'user_id': userId,
        'xp_points': newXP,
        'level': newLevel,
        'last_updated': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error awarding XP: $e');
    }
  }

  static Future<void> initializeUserXP() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      // Check if user XP exists
      final existingXP = await getUserXP();
      if (existingXP != null) return;

      // Initialize with 0 XP
      await _supabase.from('user_xp').insert({
        'user_id': userId,
        'xp_points': 0,
        'level': 'Bronze',
        'last_updated': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error initializing user XP: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getGamificationHistory({
    int limit = 40,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      return [];
    }

    try {
      final missionHistoryResponse = await _supabase
          .from('mission_history')
          .select(
            'mission_id, completed_at, xp_earned, mission:gamification_missions(title, description, category)',
          )
          .eq('user_id', userId)
          .order('completed_at', ascending: false)
          .limit(limit);

      final badgeHistoryResponse = await _supabase
          .from('badge_history')
          .select(
            'badge_id, earned_at, xp_earned, badge:gamification_badges(name, description, category)',
          )
          .eq('user_id', userId)
          .order('earned_at', ascending: false)
          .limit(limit);

      final history = <Map<String, dynamic>>[];

      final missionRows =
          (missionHistoryResponse as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          const <Map<String, dynamic>>[];
      for (final mapEntry in missionRows) {
        final missionInfo = mapEntry['mission'] as Map<String, dynamic>?;
        final completedAtValue = mapEntry['completed_at'];

        DateTime? completedAt;
        if (completedAtValue is String) {
          completedAt = DateTime.tryParse(completedAtValue);
        } else if (completedAtValue is DateTime) {
          completedAt = completedAtValue;
        }

        history.add({
          'type': 'mission',
          'title': missionInfo?['title'] as String? ?? 'Mission completed',
          'description': missionInfo?['description'] as String? ?? '',
          'date': completedAt ?? DateTime.now(),
          'xp': mapEntry['xp_earned'] as int? ?? 0,
          'status': 'completed',
          'category': missionInfo?['category'],
        });
      }

      final badgeRows =
          (badgeHistoryResponse as List<dynamic>?)
              ?.cast<Map<String, dynamic>>() ??
          const <Map<String, dynamic>>[];
      for (final mapEntry in badgeRows) {
        final badgeInfo = mapEntry['badge'] as Map<String, dynamic>?;
        final earnedAtValue = mapEntry['earned_at'];

        DateTime? earnedAt;
        if (earnedAtValue is String) {
          earnedAt = DateTime.tryParse(earnedAtValue);
        } else if (earnedAtValue is DateTime) {
          earnedAt = earnedAtValue;
        }

        history.add({
          'type': 'achievement',
          'title': badgeInfo?['name'] as String? ?? 'Achievement unlocked',
          'description': badgeInfo?['description'] as String? ?? '',
          'date': earnedAt ?? DateTime.now(),
          'xp': mapEntry['xp_earned'] as int? ?? 0,
          'status': 'earned',
          'category': badgeInfo?['category'],
        });
      }

      history.sort((a, b) {
        final aDate =
            a['date'] as DateTime? ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate =
            b['date'] as DateTime? ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

      return history.length > limit ? history.take(limit).toList() : history;
    } catch (e) {
      print('Error fetching gamification history: $e');
      return [];
    }
  }

  // Client Growth Status
  static Future<List<ClientGrowthStatus>> getClientGrowthStatuses() async {
    try {
      final response = await _supabase
          .from('client_growth_status')
          .select()
          .order('last_updated', ascending: false);

      return (response as List)
          .map((json) => ClientGrowthStatus.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching client growth statuses: $e');
      return [];
    }
  }

  static Future<void> updateClientGrowthStatus({
    required String clientId,
    required String status,
    required double aumChange,
    String? reason,
  }) async {
    try {
      await _supabase.from('client_growth_status').upsert({
        'client_id': clientId,
        'status': status,
        'aum_change': aumChange,
        'last_updated': DateTime.now().toIso8601String(),
        'reason': reason,
      });
    } catch (e) {
      print('Error updating client growth status: $e');
    }
  }

  // Generate sample data for testing
  static Future<void> generateSampleData() async {
    try {
      // Create sample missions
      await createDailyMission(
        title:
            'Call 3 clients today with SIP top-up opportunities worth ₹18,000',
        description:
            'Reach out to clients who haven\'t increased their SIP in the last 6 months',
        xpReward: 100,
        category: 'sales',
      );

      await createDailyMission(
        title: 'Follow up with 5 clients from last week',
        description:
            'Check in with clients you contacted last week to maintain relationships',
        xpReward: 75,
        category: 'follow_up',
      );

      // Initialize badges if they don't exist
      final existingBadges = await getAllBadges();
      if (existingBadges.isEmpty) {
        for (final badgeData in BadgeDefinitions.predefinedBadges) {
          await _supabase.from('gamification_badges').insert({
            'name': badgeData['name'],
            'description': badgeData['description'],
            'icon_url': badgeData['iconUrl'],
            'xp_value': badgeData['xpValue'],
            'is_earned': false,
            'category': badgeData['category'],
          });
        }
      }

      // Initialize user XP
      await initializeUserXP();
    } catch (e) {
      print('Error generating sample data: $e');
    }
  }
}
