import 'dart:convert';
import 'package:flutter/services.dart';
import '../data/models.dart';
import 'firestore_service.dart';

// A lightweight mock service that implements a subset of FirestoreService
// using local JSON/dummy data for UI development.
class MockFirestoreService extends FirestoreService {
  List<Client>? _cachedClients;
  final Map<String, List<Goal>> _goalsByClient = {};
  final Map<String, List<Touchpoint>> _touchpointsByClient = {};
  final Map<String, List<UsedTool>> _toolsByClient = {};
  final List<NCA> _ncaEntries = [];
  final List<EBU> _ebuEntries = [];
  final Map<String, List<Map<String, dynamic>>> _goalMappingsByGoalId = {};

  Future<void> _ensureLoaded() async {
    if (_cachedClients != null) return;
    final jsonString = await rootBundle.loadString('assets/data/clients.json');
    final List<dynamic> list = json.decode(jsonString);
    _cachedClients = list.map((e) {
      final c = Client.fromJson(e);
      final zeroSipFlag = c.zeroSip ?? ((c.sipAmount ?? 0) <= 0);
      final zeroAumFlag = c.zeroAum ?? ((c.aum ?? 0) <= 0);
      final noGoalsFlag = c.noGoals ?? (c.goals == null || c.goals!.isEmpty);
      // Enrich with realistic demo PII if missing
      return c.copyWith(
        email: c.email ?? '${c.name.toLowerCase().split(' ').first}@demo.mail',
        phone: c.phone ?? '9876543210',
        address: c.address ?? '221B Baker Street, Mumbai',
        aadhaarNumber: c.aadhaarNumber ?? '1234 5678 9012',
        panNumber: c.panNumber ?? 'ABCDE1234F',
        dematAccountNumber: c.dematAccountNumber ?? '1208160012345678',
        dateOfBirth: c.dateOfBirth ?? DateTime(1985, 7, 12),
        area: c.area ?? 'Mumbai South',
        source: c.source ?? 'Natural Market',
        sourcedBy: c.sourcedBy ?? 'Team A',
        hlv: c.hlv ?? 5000000,
        mediclaimNeed: c.mediclaimNeed ?? 2000000,
        zeroSip: zeroSipFlag,
        zeroAum: zeroAumFlag,
        noGoals: noGoalsFlag,
      );
    }).toList();

    // Seed basic mock data for goals/touchpoints/tools
    for (final client in _cachedClients!) {
      _goalsByClient[client.id] = _seedGoalsForClient(client);
      _touchpointsByClient[client.id] = _seedTouchpointsForClient(client);
      _toolsByClient[client.id] = _seedToolsForClient(client);
    }

    // Seed NCA/EBU demo data (only once)
    _seedNcaEbuIfEmpty();
  }

  @override
  Future<List<Client>> getClients() async {
    await _ensureLoaded();
    return List<Client>.from(_cachedClients!);
  }

  @override
  Future<Client> getClient(String clientId) async {
    await _ensureLoaded();
    final c = _cachedClients!.firstWhere((c) => c.id == clientId);
    return c;
  }

  // No-ops for CRUD in mock mode
  @override
  Future<String> addClient(Client client) async {
    await _ensureLoaded();
    final id = 'client_${DateTime.now().millisecondsSinceEpoch}';
    final created = client.copyWith(
      id: id,
      zeroSip: client.zeroSip ?? ((client.sipAmount ?? 0) <= 0),
      zeroAum: client.zeroAum ?? ((client.aum ?? 0) <= 0),
      noGoals: client.noGoals ?? (client.goals == null || client.goals!.isEmpty),
    );
    _cachedClients!.add(created);
    // Seed empty related collections for the new client
    _goalsByClient.putIfAbsent(id, () => []);
    _touchpointsByClient.putIfAbsent(id, () => []);
    _toolsByClient.putIfAbsent(id, () => []);
    return id;
  }

  @override
  Future<void> updateClient(Client client) async {
    await _ensureLoaded();
    final idx = _cachedClients!.indexWhere((c) => c.id == client.id);
    if (idx != -1) {
      _cachedClients![idx] = client.copyWith(
        zeroSip: client.zeroSip ?? ((client.sipAmount ?? 0) <= 0),
        zeroAum: client.zeroAum ?? ((client.aum ?? 0) <= 0),
        noGoals: client.noGoals ?? (client.goals == null || client.goals!.isEmpty),
      );
    }
  }

  @override
  Future<void> deleteClient(String clientId) async {
    await _ensureLoaded();
    _cachedClients!.removeWhere((c) => c.id == clientId);
    _goalsByClient.remove(clientId);
    _touchpointsByClient.remove(clientId);
    _toolsByClient.remove(clientId);
  }

  // Goals/touchpoints/tools return empty lists in mock mode for now
  @override
  Future<List<Goal>> getClientGoals(String clientId) async {
    await _ensureLoaded();
    return List<Goal>.from(_goalsByClient[clientId] ?? []);
  }

  @override
  Future<String> addGoal(String clientId, Goal goal) async {
    await _ensureLoaded();
    final id = 'goal_${DateTime.now().millisecondsSinceEpoch}';
    final created = goal.copyWith(id: id);
    _goalsByClient.putIfAbsent(clientId, () => []);
    _goalsByClient[clientId]!.add(created);
    return id;
  }

  @override
  Future<void> updateGoal(Goal goal) async {
    await _ensureLoaded();
    for (final entry in _goalsByClient.entries) {
      final idx = entry.value.indexWhere((g) => g.id == goal.id);
      if (idx != -1) {
        entry.value[idx] = goal;
        break;
      }
    }
  }

  @override
  Future<void> deleteGoal(String goalId) async {
    await _ensureLoaded();
    for (final entry in _goalsByClient.entries) {
      entry.value.removeWhere((g) => g.id == goalId);
    }
    _goalMappingsByGoalId.remove(goalId);
  }

  @override
  Future<List<Touchpoint>> getClientTouchpoints(String clientId) async {
    await _ensureLoaded();
    return List<Touchpoint>.from(_touchpointsByClient[clientId] ?? []);
  }

  @override
  Future<String> addTouchpoint(String clientId, Touchpoint touchpoint) async {
    await _ensureLoaded();
    final id = 'tp_${DateTime.now().millisecondsSinceEpoch}';
    final created = touchpoint.copyWith(id: id);
    _touchpointsByClient.putIfAbsent(clientId, () => []);
    _touchpointsByClient[clientId]!.add(created);
    return id;
  }

  @override
  Future<void> updateTouchpoint(Touchpoint touchpoint) async {
    await _ensureLoaded();
    for (final entry in _touchpointsByClient.entries) {
      final idx = entry.value.indexWhere((t) => t.id == touchpoint.id);
      if (idx != -1) {
        entry.value[idx] = touchpoint;
        break;
      }
    }
  }

  @override
  Future<void> deleteTouchpoint(String touchpointId) async {
    await _ensureLoaded();
    for (final entry in _touchpointsByClient.entries) {
      entry.value.removeWhere((t) => t.id == touchpointId);
    }
  }

  @override
  Future<List<Insurance>> getClientInsurances(String clientId) async => [];

  @override
  Future<String> addInsurance(String clientId, Insurance insurance) async => 'mock_ins';

  @override
  Future<void> updateInsurance(Insurance insurance) async {}

  @override
  Future<void> deleteInsurance(String insuranceId) async {}

  @override
  Future<List<UsedTool>> getClientUsedTools(String clientId) async {
    await _ensureLoaded();
    return List<UsedTool>.from(_toolsByClient[clientId] ?? []);
  }

  @override
  Future<String> addUsedTool(String clientId, UsedTool usedTool) async {
    await _ensureLoaded();
    final id = 'tool_${DateTime.now().millisecondsSinceEpoch}';
    final created = usedTool.copyWith(id: id);
    _toolsByClient.putIfAbsent(clientId, () => []);
    _toolsByClient[clientId]!.add(created);
    return id;
  }

  @override
  Future<void> updateUsedTool(UsedTool usedTool) async {
    await _ensureLoaded();
    for (final entry in _toolsByClient.entries) {
      final idx = entry.value.indexWhere((t) => t.id == usedTool.id);
      if (idx != -1) {
        entry.value[idx] = usedTool;
        break;
      }
    }
  }

  @override
  Future<void> deleteUsedTool(String usedToolId) async {
    await _ensureLoaded();
    for (final entry in _toolsByClient.entries) {
      entry.value.removeWhere((t) => t.id == usedToolId);
    }
  }

  @override
  Future<List<NCA>> getNCAEntries() async {
    await _ensureLoaded();
    // Make sure we have seed data
    _seedNcaEbuIfEmpty();
    return List<NCA>.from(_ncaEntries);
  }

  @override
  Future<String> addNCAEntry(NCA nca) async {
    final id = 'nca_${DateTime.now().millisecondsSinceEpoch}';
    _ncaEntries.add(nca.copyWith(id: id));
    return id;
  }

  @override
  Future<void> updateNCAEntry(NCA nca) async {
    final idx = _ncaEntries.indexWhere((e) => e.id == nca.id);
    if (idx != -1) _ncaEntries[idx] = nca;
  }

  @override
  Future<void> deleteNCAEntry(String ncaId) async {
    _ncaEntries.removeWhere((e) => e.id == ncaId);
  }

  @override
  Future<List<EBU>> getEBUEntries() async {
    await _ensureLoaded();
    // Make sure we have seed data
    _seedNcaEbuIfEmpty();
    return List<EBU>.from(_ebuEntries);
  }

  @override
  Future<String> addEBUEntry(EBU ebu) async {
    final id = 'ebu_${DateTime.now().millisecondsSinceEpoch}';
    _ebuEntries.add(ebu.copyWith(id: id));
    return id;
  }

  @override
  Future<void> updateEBUEntry(EBU ebu) async {
    final idx = _ebuEntries.indexWhere((e) => e.id == ebu.id);
    if (idx != -1) _ebuEntries[idx] = ebu;
  }

  @override
  Future<void> deleteEBUEntry(String ebuId) async {
    _ebuEntries.removeWhere((e) => e.id == ebuId);
  }

  @override
  Future<List<Newsletter>> getNewsletters() async => [];

  @override
  Future<String> addNewsletter(Newsletter newsletter) async => 'mock_newsletter_id';

  @override
  Future<void> updateNewsletter(Newsletter newsletter) async {}

  @override
  Future<void> deleteNewsletter(String newsletterId) async {}

  // --- Goal mapping helpers (mock-only) ---
  List<Map<String, dynamic>> getGoalMapping(String goalId) {
    return List<Map<String, dynamic>>.from(_goalMappingsByGoalId[goalId] ?? []);
  }

  void saveGoalMapping(String goalId, List<Map<String, dynamic>> allocations) {
    _goalMappingsByGoalId[goalId] = allocations;
  }

  // --- Seeding helpers ---
  List<Goal> _seedGoalsForClient(Client client) {
    final now = DateTime.now();
    final latest = client.netWorthHistory.isNotEmpty ? client.netWorthHistory.last.value : 1000000;

    final List<Goal> goals = [];

    // Determine variation seed per client (stable, no randomness at runtime)
    final seed = client.id.hashCode.abs();

    // 1) Retirement goal for most adult clients
    final yearsToRetirement = (() {
      // Aim for age 60 if possible; keep reasonable bounds
      final target = 60 - client.age;
      return target.clamp(5, 25);
    })();
    goals.add(
      Goal(
        id: 'g_${client.id}_ret',
        clientId: client.id,
        name: 'Retirement Corpus',
        type: GoalType.retirement,
        targetDate: DateTime(now.year + yearsToRetirement, now.month, now.day),
        targetAmount: latest * (1.2 + (seed % 40) / 100), // 1.2x – 1.6x of latest NW
        currentAmount: latest * (0.20 + (seed % 20) / 100), // 20% – 40%
        notes: 'Planned step-up contributions annually.',
      ),
    );

    // Helper to add a car goal for some clients
    void maybeAddCar() {
      final includeCar = client.age <= 45 && seed % 2 == 1;
      if (!includeCar) return;
      goals.add(
        Goal(
          id: 'g_${client.id}_car',
          clientId: client.id,
          name: 'Car Upgrade',
          type: GoalType.car,
          targetDate: DateTime(now.year + 1 + (seed % 3), now.month, now.day),
          targetAmount: latest * (0.08 + (seed % 10) / 100), // 8% – 18%
          currentAmount: latest * (0.02 + (seed % 5) / 100), // 2% – 7%
        ),
      );
    }

    // Helper to add a home goal for some clients
    void maybeAddHouse() {
      final includeHouse = client.age >= 28 && client.age <= 55 && seed % 4 == 0;
      if (!includeHouse) return;
      goals.add(
        Goal(
          id: 'g_${client.id}_house',
          clientId: client.id,
          name: 'New Home',
          type: GoalType.house,
          targetDate: DateTime(now.year + 3 + (seed % 4), now.month, now.day),
          targetAmount: latest * (0.6 + (seed % 50) / 100), // 60% – 110%
          currentAmount: latest * (0.10 + (seed % 15) / 100), // 10% – 25%
        ),
      );
    }

    // Helper to add an education goal for clients likely to have children
    void maybeAddEducation() {
      final likelyHasChild = client.age >= 30 && client.age <= 50 && seed % 3 != 0;
      if (!likelyHasChild) return;
      // Pick a child name deterministically from a small pool
      const maleNames = ['Aarav', 'Vivaan', 'Aditya', 'Ishaan', 'Arjun'];
      const femaleNames = ['Anaya', 'Siya', 'Aadhya', 'Myra', 'Kiara'];
      final pickMale = seed % 2 == 0;
      final names = pickMale ? maleNames : femaleNames;
      final childName = names[seed % names.length];
      final horizon = 6 + (seed % 5); // 6–10 years
      final milestones = [
        GoalMilestone(label: '10th', date: DateTime(now.year + (horizon - 6), now.month, now.day), amountNeeded: latest * 0.05),
        GoalMilestone(label: '12th', date: DateTime(now.year + (horizon - 4), now.month, now.day), amountNeeded: latest * 0.08),
        GoalMilestone(label: 'College', date: DateTime(now.year + (horizon - 2), now.month, now.day), amountNeeded: latest * 0.22),
        GoalMilestone(label: 'Post Grad', date: DateTime(now.year + horizon, now.month, now.day), amountNeeded: latest * 0.35),
      ];
      goals.add(
        Goal(
          id: 'g_${client.id}_edu',
          clientId: client.id,
          name: 'Child Education of $childName',
          type: GoalType.education,
          targetDate: DateTime(now.year + horizon, now.month, now.day),
          targetAmount: milestones.fold<double>(0, (s, m) => s + m.amountNeeded),
          currentAmount: latest * (0.18 + (seed % 10) / 100),
          milestones: milestones,
        ),
      );
    }

    // Helper to add a vacation goal for some clients
    void maybeAddVacation() {
      final includeVacation = seed % 5 == 0;
      if (!includeVacation) return;
      goals.add(
        Goal(
          id: 'g_${client.id}_vac',
          clientId: client.id,
          name: 'Family Vacation',
          type: GoalType.vacation,
          targetDate: DateTime(now.year + 2, now.month, now.day),
          targetAmount: latest * 0.05,
          currentAmount: latest * 0.01,
        ),
      );
    }

    // Apply variations
    maybeAddCar();
    maybeAddHouse();
    maybeAddEducation();
    maybeAddVacation();

    return goals;
  }

  List<Touchpoint> _seedTouchpointsForClient(Client client) {
    final now = DateTime.now();
    return [
      Touchpoint(
        id: 'tp_${client.id}_1',
        clientId: client.id,
        title: 'Review Meeting',
        date: now.add(const Duration(days: 7)),
        type: 'meeting',
        notes: 'Discuss rebalancing and SIP updates',
        status: TouchpointStatus.scheduled,
        tags: ['review', 'rebalancing'],
      ),
      Touchpoint(
        id: 'tp_${client.id}_2',
        clientId: client.id,
        title: 'Phone Check-in',
        date: now.subtract(const Duration(days: 10)),
        type: 'call',
        notes: 'Shared performance summary',
        status: TouchpointStatus.completed,
        tags: ['check-in', 'performance'],
      ),
    ];
  }

  List<UsedTool> _seedToolsForClient(Client client) {
    final now = DateTime.now();
    return [
      UsedTool(
        id: 'tool_${client.id}_1',
        clientId: client.id,
        type: ToolType.risk,
        date: now.subtract(const Duration(days: 30)),
        notes: 'Risk profile assessed as ${client.riskProfile}',
        results: {'score': client.riskProfile},
      ),
    ];
  }

  void _seedNcaEbuIfEmpty() {
    if (_cachedClients == null) return;
    // Always ensure we have some data for demo purposes
    if (_ncaEntries.isNotEmpty && _ebuEntries.isNotEmpty) return;

    final now = DateTime.now();
    // Pick up to first 3 clients for demo
    final ids = _cachedClients!.map((c) => c.id).take(4).toList();
    if (ids.isEmpty) return;

    // NCAs (3 records)
    _ncaEntries.addAll([
      NCA(
        id: 'nca_seed_1',
        clientId: ids[0],
        date: now.subtract(const Duration(days: 1)),
        amount: 25000,
        product: 'Mutual Fund SIP',
        notes: 'New SIP registration initiated',
      ),
      NCA(
        id: 'nca_seed_2',
        clientId: ids.length > 1 ? ids[1] : ids[0],
        date: now.subtract(const Duration(days: 3)),
        amount: 150000,
        product: 'Lump Sum MF',
        notes: 'Referral from existing client',
      ),
      NCA(
        id: 'nca_seed_3',
        clientId: ids.length > 2 ? ids[2] : ids[0],
        date: now.subtract(const Duration(days: 6)),
        amount: 500000,
        product: 'ULIP',
        notes: 'High priority lead',
      ),
    ]);

    // EBUs (4 records)
    _ebuEntries.addAll([
      EBU(
        id: 'ebu_seed_1',
        clientId: ids[0],
        date: now.subtract(const Duration(hours: 6)),
        amount: 10000,
        product: 'SIP Top-up',
        notes: 'Monthly top-up processed',
      ),
      EBU(
        id: 'ebu_seed_2',
        clientId: ids.length > 1 ? ids[1] : ids[0],
        date: now.subtract(const Duration(days: 2)),
        amount: 200000,
        product: 'Debt MF Switch',
        notes: 'Rebalanced to lower duration',
      ),
      EBU(
        id: 'ebu_seed_3',
        clientId: ids.length > 2 ? ids[2] : ids[0],
        date: now.subtract(const Duration(days: 4)),
        amount: 75000,
        product: 'Term Insurance Renewal',
        notes: 'Premium paid, policy active',
      ),
      EBU(
        id: 'ebu_seed_4',
        clientId: ids.length > 3 ? ids[3] : ids[0],
        date: now.subtract(const Duration(days: 8)),
        amount: 50000,
        product: 'Gold ETF Buy',
        notes: 'Tactical allocation',
      ),
    ]);
  }
}


