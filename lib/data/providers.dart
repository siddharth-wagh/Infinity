import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'models.dart';
import '../services/firestore_service.dart';
import '../services/mock_firestore_service.dart';
import '../config.dart';

// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  if (AppConfig.useMockData) {
    return MockFirestoreService();
  }
  return FirestoreService();
});

// Clients data provider
final clientsProvider = FutureProvider<List<Client>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClients();
});

// Selected client provider (by ID)
final selectedClientProvider = Provider.family<Client?, String>((ref, clientId) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      try {
        return clients.firstWhere((client) => client.id == clientId);
      } catch (e) {
        return null; // Client not found
      }
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// Helper provider to get clients by risk profile
final clientsByRiskProfileProvider = Provider.family<List<Client>, String>((ref, riskProfile) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) => clients.where((client) => client.riskProfile == riskProfile).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for total AUM across all clients
final totalAumProvider = Provider<double>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      double totalAum = 0.0;
      for (final client in clients) {
        if (client.netWorthHistory.isNotEmpty) {
          totalAum += client.netWorthHistory.last.value;
        }
      }
      return totalAum;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Provider for pending tasks count across all clients
final pendingTasksCountProvider = Provider<int>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      int pendingCount = 0;
      for (final client in clients) {
        pendingCount += client.tasks.where((task) => task.status == TaskStatus.pending).length;
      }
      return pendingCount;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for overdue tasks count across all clients
final overdueTasksCountProvider = Provider<int>((ref) {
  final clientsAsync = ref.watch(clientsProvider);
  
  return clientsAsync.when(
    data: (clients) {
      int overdueCount = 0;
      final now = DateTime.now();
      for (final client in clients) {
        overdueCount += client.tasks.where((task) {
          try {
            final dueDate = DateTime.parse(task.dueDate);
            return task.status == TaskStatus.pending && dueDate.isBefore(now);
          } catch (e) {
            return false; // Invalid date format
          }
        }).length;
      }
      return overdueCount;
    },
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for client goals
final clientGoalsProvider = FutureProvider.family<List<Goal>, String>((ref, clientId) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientGoals(clientId);
});

// Provider for client touchpoints
final clientTouchpointsProvider = FutureProvider.family<List<Touchpoint>, String>((ref, clientId) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientTouchpoints(clientId);
});

// Provider for client insurances
final clientInsurancesProvider = FutureProvider.family<List<Insurance>, String>((ref, clientId) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientInsurances(clientId);
});

// Provider for client used tools
final clientUsedToolsProvider = FutureProvider.family<List<UsedTool>, String>((ref, clientId) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getClientUsedTools(clientId);
});

// Provider for NCA entries
final ncaEntriesProvider = FutureProvider<List<NCA>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getNCAEntries();
});

// Provider for EBU entries
final ebuEntriesProvider = FutureProvider<List<EBU>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getEBUEntries();
});

// Provider for newsletters
final newslettersProvider = FutureProvider<List<Newsletter>>((ref) async {
  final firestoreService = ref.read(firestoreServiceProvider);
  return firestoreService.getNewsletters();
});