import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<void> seedClientsFromAssets() async {
    try {
      print('Starting to seed clients...');
      final raw = await rootBundle.loadString('assets/data/clients.json');
      final List data = json.decode(raw) as List;
      print('Found ${data.length} clients to seed');

      // Get current user for assignment
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to seed clients');
      }
      
      for (final c in data) {
        print('Seeding client: ${c['name']}');
        
        // Insert client
        await _client.from('clients').upsert({
          'id': c['id'],
          'name': c['name'],
          'age': c['age'],
          'risk_profile': c['riskProfile'],
          'assigned_mfd_user_id': currentUser.id,
        });
        print('✓ Client ${c['name']} inserted');

        // Insert net worth points
        final List points = (c['netWorthHistory'] as List? ?? const []).map((p) => {
          'client_id': c['id'],
          'period': p['date'],
          'value': p['value'],
        }).toList();
        if (points.isNotEmpty) {
          await _client.from('net_worth_points').upsert(points);
          print('✓ ${points.length} net worth points for ${c['name']}');
        }

        // Insert events
        for (final e in (c['events'] as List? ?? const [])) {
          await _client.from('events').upsert({
            'id': e['id'],
            'client_id': c['id'],
            'date': e['date'],
            'type': e['type'],
            'description': e['description'],
          });
        }
        print('✓ ${(c['events'] as List? ?? const []).length} events for ${c['name']}');

        // Insert tasks
        for (final t in (c['tasks'] as List? ?? const [])) {
          await _client.from('tasks_new').upsert({
            'id': t['id'],
            'client_id': c['id'],
            'title': t['title'],
            'due_date': t['dueDate'],
            'status': t['status'],
          });
        }
        print('✓ ${(c['tasks'] as List? ?? const []).length} tasks for ${c['name']}');
      }
      print('✅ All clients seeded successfully!');
    } catch (e, stackTrace) {
      print('❌ Error seeding clients: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  static Future<void> seedPortfoliosFromAssets() async {
    try {
      print('Starting to seed portfolios...');
      final raw = await rootBundle.loadString('assets/data/portfolios.json');
      final List data = json.decode(raw) as List;
      print('Found ${data.length} portfolios to seed');

      for (final p in data) {
        print('Seeding portfolio for client: ${p['clientId']}');
        
        final inserted = await _client
            .from('portfolios')
            .insert({
              'client_id': p['clientId'],
              'total_value': p['totalValue'],
              'day_change': p['dayChange'],
              'day_change_percent': p['dayChangePercent'],
              'last_updated': p['lastUpdated'],
            })
            .select('id')
            .single();

        final portfolioId = inserted['id'];
        print('✓ Portfolio created with ID: $portfolioId');

        final List investments = (p['investments'] as List? ?? const []).map((i) => {
          'id': i['id'],
          'portfolio_id': portfolioId,
          'name': i['name'],
          'category': i['category'],
          'value': i['value'],
          'units': i['units'],
          'day_change': i['dayChange'],
          'total_returns': i['totalReturns'],
          'purchase_date': i['purchaseDate'],
        }).toList();
        
        if (investments.isNotEmpty) {
          await _client.from('investments').upsert(investments);
          print('✓ ${investments.length} investments for portfolio $portfolioId');
        }
      }
      print('✅ All portfolios seeded successfully!');
    } catch (e, stackTrace) {
      print('❌ Error seeding portfolios: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }
}


