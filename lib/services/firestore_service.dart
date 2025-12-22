// Firestore disabled in UI-only build
import '../data/models.dart';

class FirestoreService {

  // Client CRUD operations
  Future<List<Client>> getClients() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<Client> getClient(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addClient(Client client) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateClient(Client client) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteClient(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Goal CRUD operations
  Future<List<Goal>> getGoals() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<List<Goal>> getClientGoals(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addGoal(String clientId, Goal goal) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateGoal(Goal goal) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteGoal(String goalId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Touchpoint CRUD operations
  Future<List<Touchpoint>> getTouchpoints() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<List<Touchpoint>> getClientTouchpoints(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addTouchpoint(String clientId, Touchpoint touchpoint) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateTouchpoint(Touchpoint touchpoint) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteTouchpoint(String touchpointId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Insurance CRUD operations
  Future<List<Insurance>> getInsurance() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<List<Insurance>> getClientInsurances(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addInsurance(String clientId, Insurance insurance) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateInsurance(Insurance insurance) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteInsurance(String insuranceId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Used Tool CRUD operations
  Future<List<UsedTool>> getUsedTools() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<List<UsedTool>> getClientUsedTools(String clientId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addUsedTool(String clientId, UsedTool usedTool) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateUsedTool(UsedTool usedTool) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteUsedTool(String usedToolId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Client-specific methods for subcollections
  Future<String> addClientTouchpoint(String clientId, Touchpoint touchpoint) async {
    try {
      final Map<String, dynamic> data = touchpoint.toJson();
      data['clientId'] = clientId;
      // In UI-only mode, just return a mock ID
      return 'touchpoint_${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      throw Exception('Failed to add client touchpoint: $e');
    }
  }

  Future<void> updateClientTouchpoint(String clientId, Touchpoint touchpoint) async {
    try {
      // In UI-only mode, just return success
      return;
    } catch (e) {
      throw Exception('Failed to update client touchpoint: $e');
    }
  }

  Future<void> deleteClientTouchpoint(String clientId, String touchpointId) async {
    try {
      throw UnimplementedError('Disabled in UI-only mode');
    } catch (e) {
      throw Exception('Failed to delete client touchpoint: $e');
    }
  }

  Future<String> addClientUsedTool(String clientId, UsedTool usedTool) async {
    try {
      final Map<String, dynamic> data = usedTool.toJson();
      data['clientId'] = clientId;
      throw UnimplementedError('Disabled in UI-only mode');
    } catch (e) {
      throw Exception('Failed to add client used tool: $e');
    }
  }

  Future<void> updateClientUsedTool(String clientId, UsedTool usedTool) async {
    try {
      throw UnimplementedError('Disabled in UI-only mode');
    } catch (e) {
      throw Exception('Failed to update client used tool: $e');
    }
  }

  Future<void> deleteClientUsedTool(String clientId, String usedToolId) async {
    try {
      throw UnimplementedError('Disabled in UI-only mode');
    } catch (e) {
      throw Exception('Failed to delete client used tool: $e');
    }
  }

  // NCA CRUD operations
  Future<List<NCA>> getNCAEntries() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addNCAEntry(NCA nca) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateNCAEntry(NCA nca) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteNCAEntry(String ncaId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // EBU CRUD operations
  Future<List<EBU>> getEBUEntries() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addEBUEntry(EBU ebu) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateEBUEntry(EBU ebu) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteEBUEntry(String ebuId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  // Newsletter CRUD operations
  Future<List<Newsletter>> getNewsletters() async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<String> addNewsletter(Newsletter newsletter) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> updateNewsletter(Newsletter newsletter) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }

  Future<void> deleteNewsletter(String newsletterId) async {
    throw UnimplementedError('Disabled in UI-only mode');
  }
}