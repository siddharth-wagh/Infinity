import 'dart:convert';
import 'package:flutter/services.dart';
import 'models.dart';

class ClientRepository {
  static Future<List<Client>> loadClients() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/clients.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Client.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load clients: $e');
    }
  }
}