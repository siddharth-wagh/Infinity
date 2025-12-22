import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class TestBackendConnection extends StatelessWidget {
  const TestBackendConnection({Key? key}) : super(key: key);

  Future<void> _testConnection(BuildContext context) async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:8000/health'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      final message = response.statusCode == 200 
        ? '✅ Backend is running! Status: ${response.statusCode}\nBody: ${response.body}'
        : '⚠️ Backend returned status: ${response.statusCode}';
        
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: Duration(seconds: 3)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Backend connection failed: $e'), 
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Backend Connection')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _testConnection(context),
          child: Text('Test Backend Connection'),
        ),
      ),
    );
  }
}






