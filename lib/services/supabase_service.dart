import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  static Future<void> seedClientsFromAssets() async {
    final raw = await rootBundle.loadString('assets/data/clients.json');
    final List data = json.decode(raw) as List;

    for (final c in data) {
      await _client.from('clients').upsert({
        'id': c['id'],
        'name': c['name'],
        'age': c['age'],
        'risk_profile': c['riskProfile'],
      });

      final List points = (c['netWorthHistory'] as List? ?? const []).map((p) => {
        'client_id': c['id'],
        'period': p['date'],
        'value': p['value'],
      }).toList();
      if (points.isNotEmpty) {
        await _client.from('net_worth_points').upsert(points);
      }

      for (final e in (c['events'] as List? ?? const [])) {
        await _client.from('events').upsert({
          'id': e['id'],
          'client_id': c['id'],
          'date': e['date'],
          'type': e['type'],
          'description': e['description'],
        });
      }

      for (final t in (c['tasks'] as List? ?? const [])) {
        await _client.from('tasks').upsert({
          'id': t['id'],
          'client_id': c['id'],
          'title': t['title'],
          'due_date': t['dueDate'],
          'status': t['status'],
        });
      }
    }
  }

  static Future<void> seedPortfoliosFromAssets() async {
    final raw = await rootBundle.loadString('assets/data/portfolios.json');
    final List data = json.decode(raw) as List;

    for (final p in data) {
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
      }
    }
  }
}


