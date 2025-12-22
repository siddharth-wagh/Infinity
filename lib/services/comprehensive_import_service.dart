import 'dart:async';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models.dart';

// Progress callback type
typedef ProgressCallback = void Function(String stage, int current, int total, String details);

class ComprehensiveImportService {
  final SupabaseClient _client = Supabase.instance.client;
  final Random _random = Random();

  // Performance-optimized batch sizes
  static const int _clientBatchSize = 1000;
  static const int _ncaBatchSize = 2000;
  static const int _ebuBatchSize = 2000;
  static const int _touchpointBatchSize = 2000;
  static const int _taskBatchSize = 2000;

  /// Import all data with maximum performance optimization
  Future<ImportResults> importAllData({
    required ProgressCallback onProgress,
    int clientCount = 10000,
    int ncaCount = 5000,
    int ebuCount = 5000,
    int touchpointCount = 5000,
    int taskCount = 5000,
  }) async {
    final results = ImportResults();
    
    try {
      onProgress('Starting comprehensive import', 0, 100, 'Initializing...');
      
      // Step 1: Import Clients (most important)
      onProgress('Importing Clients', 0, 100, 'Generating client data...');
      final clients = await _generateClients(clientCount);
      results.clientsImported = await _importClients(clients, onProgress);
      
      // Step 2: Import NCA entries
      onProgress('Importing NCA Entries', 25, 100, 'Generating NCA data...');
      final ncaEntries = await _generateNCAEntries(ncaCount, clients);
      results.ncaImported = await _importNCAEntries(ncaEntries, onProgress);
      
      // Step 3: Import EBU entries
      onProgress('Importing EBU Entries', 50, 100, 'Generating EBU data...');
      final ebuEntries = await _generateEBUEntries(ebuCount, clients);
      results.ebuImported = await _importEBUEntries(ebuEntries, onProgress);
      
      // Step 4: Import Touchpoints
      onProgress('Importing Touchpoints', 75, 100, 'Generating touchpoint data...');
      final touchpoints = await _generateTouchpoints(touchpointCount, clients);
      results.touchpointsImported = await _importTouchpoints(touchpoints, onProgress);
      
      // Step 5: Import Tasks
      onProgress('Importing Tasks', 90, 100, 'Generating task data...');
      final tasks = await _generateTasks(taskCount, clients);
      results.tasksImported = await _importTasks(tasks, onProgress);
      
      onProgress('Import Complete', 100, 100, 'All data imported successfully!');
      
      return results;
    } catch (e) {
      onProgress('Import Failed', 0, 100, 'Error: $e');
      results.error = e.toString();
      return results;
    }
  }

  /// Generate realistic client data
  Future<List<Map<String, dynamic>>> _generateClients(int count) async {
    final clients = <Map<String, dynamic>>[];
    final firstNames = ['John', 'Jane', 'Michael', 'Sarah', 'David', 'Lisa', 'Robert', 'Emily', 'James', 'Ashley'];
    final lastNames = ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Garcia', 'Miller', 'Davis', 'Rodriguez', 'Martinez'];
    final cities = ['Mumbai', 'Delhi', 'Bangalore', 'Chennai', 'Kolkata', 'Hyderabad', 'Pune', 'Ahmedabad', 'Jaipur', 'Surat'];
    final states = ['Maharashtra', 'Delhi', 'Karnataka', 'Tamil Nadu', 'West Bengal', 'Telangana', 'Gujarat', 'Rajasthan'];
    
    for (int i = 0; i < count; i++) {
      final firstName = firstNames[_random.nextInt(firstNames.length)];
      final lastName = lastNames[_random.nextInt(lastNames.length)];
      final email = '${firstName.toLowerCase()}.${lastName.toLowerCase()}${i}@email.com';
      final phone = '+91${_random.nextInt(9000000000) + 1000000000}';
      final pan = '${_random.nextInt(90000) + 10000}${String.fromCharCode(65 + _random.nextInt(26))}${String.fromCharCode(65 + _random.nextInt(26))}${_random.nextInt(9000) + 1000}${String.fromCharCode(65 + _random.nextInt(26))}';
      
      clients.add({
        'id': 'client_${DateTime.now().millisecondsSinceEpoch}_$i',
        'name': '$firstName $lastName',
        'email': email,
        'phone': phone,
        'age': _random.nextInt(50) + 25,
        'risk_profile': ['conservative', 'moderate', 'aggressive'][_random.nextInt(3)],
        'pan_number': pan,
        'address': '${_random.nextInt(999) + 1} Street, ${cities[_random.nextInt(cities.length)]}, ${states[_random.nextInt(states.length)]}',
        'created_at': DateTime.now().subtract(Duration(days: _random.nextInt(365))).toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    return clients;
  }

  /// Generate NCA entries
  Future<List<Map<String, dynamic>>> _generateNCAEntries(int count, List<Map<String, dynamic>> clients) async {
    final entries = <Map<String, dynamic>>[];
    final taskTypes = ['Follow-up', 'Documentation', 'Review', 'Meeting', 'Call', 'Email'];
    final products = ['Life Insurance', 'Health Insurance', 'Term Insurance', 'ULIP', 'Pension Plan'];
    final processes = ['New Application', 'Renewal', 'Claim', 'Modification', 'Cancellation'];
    
    for (int i = 0; i < count; i++) {
      final client = clients[_random.nextInt(clients.length)];
      final date = DateTime.now().subtract(Duration(days: _random.nextInt(365)));
      final dueDate = date.add(Duration(days: _random.nextInt(30) + 1));
      
      entries.add({
        'id': 'nca_${DateTime.now().millisecondsSinceEpoch}_$i',
        'client_id': client['id'],
        'date': date.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'amount': (_random.nextDouble() * 500000) + 10000,
        'month': date.month.toString(),
        'process': processes[_random.nextInt(processes.length)],
        'product_type': products[_random.nextInt(products.length)],
        'task_type': taskTypes[_random.nextInt(taskTypes.length)],
        'task_description': 'NCA task description ${i + 1}',
        'task_medium': ['Phone', 'Email', 'Meeting', 'WhatsApp'][_random.nextInt(4)],
        'remark': 'Remark for NCA entry ${i + 1}',
        'closing_date': _random.nextBool() ? dueDate.add(Duration(days: _random.nextInt(10))).toIso8601String() : null,
        'turnaround_time': _random.nextInt(10) + 1,
        'product': products[_random.nextInt(products.length)],
        'notes': 'Notes for NCA entry ${i + 1}',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    return entries;
  }

  /// Generate EBU entries
  Future<List<Map<String, dynamic>>> _generateEBUEntries(int count, List<Map<String, dynamic>> clients) async {
    final entries = <Map<String, dynamic>>[];
    final taskTypes = ['Follow-up', 'Proposal', 'Presentation', 'Meeting', 'Call', 'Email'];
    final products = ['Mutual Fund', 'SIP', 'ELSS', 'Equity', 'Debt', 'Hybrid'];
    final processes = ['New Investment', 'SIP Setup', 'Redemption', 'Switch', 'Top-up'];
    final businessOpportunities = ['High Value', 'Regular', 'Premium', 'VIP'];
    
    for (int i = 0; i < count; i++) {
      final client = clients[_random.nextInt(clients.length)];
      final date = DateTime.now().subtract(Duration(days: _random.nextInt(365)));
      final dueDate = date.add(Duration(days: _random.nextInt(30) + 1));
      
      entries.add({
        'id': 'ebu_${DateTime.now().millisecondsSinceEpoch}_$i',
        'client_id': client['id'],
        'date': date.toIso8601String(),
        'due_date': dueDate.toIso8601String(),
        'amount': (_random.nextDouble() * 1000000) + 50000,
        'month': date.month.toString(),
        'process': processes[_random.nextInt(processes.length)],
        'task_medium': ['Phone', 'Email', 'Meeting', 'WhatsApp'][_random.nextInt(4)],
        'task_sub_type': 'Investment',
        'task_type': taskTypes[_random.nextInt(taskTypes.length)],
        'task_description': 'EBU task description ${i + 1}',
        'remark': 'Remark for EBU entry ${i + 1}',
        'closing_date': _random.nextBool() ? dueDate.add(Duration(days: _random.nextInt(10))).toIso8601String() : null,
        'business_opportunity_opened': _random.nextBool(),
        'business_opportunity_type': businessOpportunities[_random.nextInt(businessOpportunities.length)],
        'status': ['followup', 'completed', 'cancelled', 'pending'][_random.nextInt(4)],
        'product': products[_random.nextInt(products.length)],
        'notes': 'Notes for EBU entry ${i + 1}',
        'is_priority': _random.nextBool(),
        'calculated_priority': _random.nextInt(10) + 1,
        'priority_reason': 'High value client',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    return entries;
  }

  /// Generate Touchpoints
  Future<List<Map<String, dynamic>>> _generateTouchpoints(int count, List<Map<String, dynamic>> clients) async {
    final touchpoints = <Map<String, dynamic>>[];
    final types = ['Meeting', 'Call', 'Email', 'WhatsApp', 'Birthday', 'Other'];
    final statuses = ['scheduled', 'completed', 'cancelled', 'rescheduled'];
    final channels = ['In-person', 'Phone', 'Video', 'Email', 'WhatsApp'];
    
    for (int i = 0; i < count; i++) {
      final client = clients[_random.nextInt(clients.length)];
      final date = DateTime.now().subtract(Duration(days: _random.nextInt(365)));
      
      touchpoints.add({
        'id': 'touchpoint_${DateTime.now().millisecondsSinceEpoch}_$i',
        'client_id': client['id'],
        'title': 'Touchpoint ${i + 1}',
        'type': types[_random.nextInt(types.length)],
        'date': date.toIso8601String(),
        'status': statuses[_random.nextInt(statuses.length)],
        'channel': channels[_random.nextInt(channels.length)],
        'notes': 'Touchpoint notes ${i + 1}',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    return touchpoints;
  }

  /// Generate Tasks
  Future<List<Map<String, dynamic>>> _generateTasks(int count, List<Map<String, dynamic>> clients) async {
    final tasks = <Map<String, dynamic>>[];
    final titles = ['Follow up call', 'Send documents', 'Schedule meeting', 'Review proposal', 'Update records'];
    final priorities = ['High', 'Medium', 'Low'];
    final statuses = ['Pending', 'In Progress', 'Completed', 'Cancelled'];
    
    for (int i = 0; i < count; i++) {
      final client = clients[_random.nextInt(clients.length)];
      final dueDate = DateTime.now().add(Duration(days: _random.nextInt(30) + 1));
      
      tasks.add({
        'id': 'task_${DateTime.now().millisecondsSinceEpoch}_$i',
        'client_id': client['id'],
        'title': titles[_random.nextInt(titles.length)],
        'description': 'Task description ${i + 1}',
        'due_date': dueDate.toIso8601String(),
        'priority': priorities[_random.nextInt(priorities.length)],
        'status': statuses[_random.nextInt(statuses.length)],
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    }
    
    return tasks;
  }

  /// Import clients with maximum performance
  Future<int> _importClients(List<Map<String, dynamic>> clients, ProgressCallback onProgress) async {
    int imported = 0;
    int total = clients.length;
    
    // Get current user for assignment
    final currentUser = _client.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User must be authenticated to import clients');
    }
    
    for (int i = 0; i < clients.length; i += _clientBatchSize) {
      final batch = clients.skip(i).take(_clientBatchSize).toList();
      
      // Ensure all clients have assigned_mfd_user_id set
      final batchWithAssignment = batch.map((client) => {
        ...client,
        'assigned_mfd_user_id': client['assigned_mfd_user_id'] ?? currentUser.id,
      }).toList();
      
      try {
        await _client.from('clients').upsert(batchWithAssignment);
        imported += batch.length;
        onProgress('Importing Clients', (i + batch.length) * 25 ~/ total, 25, 'Imported ${i + batch.length}/$total clients');
      } catch (e) {
        print('Error importing client batch: $e');
      }
      
      // Small delay to prevent overwhelming the database
      await Future.delayed(const Duration(milliseconds: 10));
    }
    
    return imported;
  }

  /// Import NCA entries with maximum performance
  Future<int> _importNCAEntries(List<Map<String, dynamic>> entries, ProgressCallback onProgress) async {
    int imported = 0;
    int total = entries.length;
    
    for (int i = 0; i < entries.length; i += _ncaBatchSize) {
      final batch = entries.skip(i).take(_ncaBatchSize).toList();
      
      try {
        await _client.from('nca').upsert(batch);
        imported += batch.length;
        onProgress('Importing NCA Entries', 25 + (i + batch.length) * 25 ~/ total, 50, 'Imported ${i + batch.length}/$total NCA entries');
      } catch (e) {
        print('Error importing NCA batch: $e');
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
    
    return imported;
  }

  /// Import EBU entries with maximum performance
  Future<int> _importEBUEntries(List<Map<String, dynamic>> entries, ProgressCallback onProgress) async {
    int imported = 0;
    int total = entries.length;
    
    for (int i = 0; i < entries.length; i += _ebuBatchSize) {
      final batch = entries.skip(i).take(_ebuBatchSize).toList();
      
      try {
        await _client.from('ebu').upsert(batch);
        imported += batch.length;
        onProgress('Importing EBU Entries', 50 + (i + batch.length) * 25 ~/ total, 75, 'Imported ${i + batch.length}/$total EBU entries');
      } catch (e) {
        print('Error importing EBU batch: $e');
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
    
    return imported;
  }

  /// Import Touchpoints with maximum performance
  Future<int> _importTouchpoints(List<Map<String, dynamic>> touchpoints, ProgressCallback onProgress) async {
    int imported = 0;
    int total = touchpoints.length;
    
    for (int i = 0; i < touchpoints.length; i += _touchpointBatchSize) {
      final batch = touchpoints.skip(i).take(_touchpointBatchSize).toList();
      
      try {
        await _client.from('touchpoints').upsert(batch);
        imported += batch.length;
        onProgress('Importing Touchpoints', 75 + (i + batch.length) * 15 ~/ total, 90, 'Imported ${i + batch.length}/$total touchpoints');
      } catch (e) {
        print('Error importing touchpoint batch: $e');
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
    
    return imported;
  }

  /// Import Tasks with maximum performance
  Future<int> _importTasks(List<Map<String, dynamic>> tasks, ProgressCallback onProgress) async {
    int imported = 0;
    int total = tasks.length;
    
    for (int i = 0; i < tasks.length; i += _taskBatchSize) {
      final batch = tasks.skip(i).take(_taskBatchSize).toList();
      
      try {
        await _client.from('tasks_new').upsert(batch);
        imported += batch.length;
        onProgress('Importing Tasks', 90 + (i + batch.length) * 10 ~/ total, 100, 'Imported ${i + batch.length}/$total tasks');
      } catch (e) {
        print('Error importing task batch: $e');
      }
      
      await Future.delayed(const Duration(milliseconds: 10));
    }
    
    return imported;
  }
}

class ImportResults {
  int clientsImported = 0;
  int ncaImported = 0;
  int ebuImported = 0;
  int touchpointsImported = 0;
  int tasksImported = 0;
  String? error;
  
  int get totalImported => clientsImported + ncaImported + ebuImported + touchpointsImported + tasksImported;
  
  @override
  String toString() {
    return '''
Import Results:
- Clients: $clientsImported
- NCA Entries: $ncaImported
- EBU Entries: $ebuImported
- Touchpoints: $touchpointsImported
- Tasks: $tasksImported
- Total: $totalImported
- Error: ${error ?? 'None'}
''';
  }
}
