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
      // Enrich with realistic demo PII if missing
      return c.copyWith(
        email: c.email ?? '${c.name.toLowerCase().split(' ').first}@demo.mail',
        phone: c.phone ?? '9876543210',
        address: c.address ?? '221B Baker Street, Mumbai',
        aadhaarNumber: c.aadhaarNumber ?? '1234 5678 9012',
        panNumber: c.panNumber ?? 'ABCDE1234F',
        dateOfBirth: c.dateOfBirth ?? DateTime(1985, 7, 12),
      );
    }).toList();

    // Seed basic mock data for goals/touchpoints/tools
    for (final client in _cachedClients!) {
      _goalsByClient[client.id] = _seedGoalsForClient(client);
      _touchpointsByClient[client.id] = _seedTouchpointsForClient(client);
      _toolsByClient[client.id] = _seedToolsForClient(client);
    }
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
  Future<String> addClient(Client client) async => 'mock_${DateTime.now().millisecondsSinceEpoch}';

  @override
  Future<void> updateClient(Client client) async {}

  @override
  Future<void> deleteClient(String clientId) async {}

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
  Future<List<NCA>> getNCAEntries() async => List<NCA>.from(_ncaEntries);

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
  Future<List<EBU>> getEBUEntries() async => List<EBU>.from(_ebuEntries);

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
  Future<String> addNewsletter(Newsletter newsletter) async => 'mock_newsletter';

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
    return [
      Goal(
        id: 'g_${client.id}_1',
        name: 'Retirement Corpus',
        type: GoalType.retirement,
        targetDate: DateTime(now.year + 10, now.month, now.day),
        targetAmount: latest * 1.5,
        currentAmount: latest * 0.3,
        notes: 'Plan to increase SIP by 10% annually.',
      ),
      Goal(
        id: 'g_${client.id}_2',
        name: 'Child Education',
        type: GoalType.education,
        targetDate: DateTime(now.year + 8, now.month, now.day),
        targetAmount: latest * 0.8,
        currentAmount: latest * 0.25,
      ),
    ];
  }

  List<Touchpoint> _seedTouchpointsForClient(Client client) {
    final now = DateTime.now();
    return [
      Touchpoint(
        id: 'tp_${client.id}_1',
        title: 'Portfolio Review Meeting',
        date: now.add(const Duration(days: 7)),
        type: TouchpointType.review,
        notes: 'Discuss rebalancing and new SIPs',
        status: TouchpointStatus.scheduled,
      ),
      Touchpoint(
        id: 'tp_${client.id}_2',
        title: 'Phone Check-in',
        date: now.subtract(const Duration(days: 10)),
        type: TouchpointType.call,
        notes: 'Shared performance summary',
        status: TouchpointStatus.completed,
      ),
    ];
  }

  List<UsedTool> _seedToolsForClient(Client client) {
    final now = DateTime.now();
    return [
      UsedTool(
        id: 'tool_${client.id}_1',
        type: ToolType.risk,
        date: now.subtract(const Duration(days: 30)),
        notes: 'Risk profile assessed as ${client.riskProfile}',
        results: {'score': client.riskProfile},
      ),
    ];
  }
}


