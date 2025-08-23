import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import '../../config.dart';

class SeedDataScreen extends StatefulWidget {
  const SeedDataScreen({super.key});

  @override
  State<SeedDataScreen> createState() => _SeedDataScreenState();
}

class _SeedDataScreenState extends State<SeedDataScreen> {
  bool _busy = false;
  String? _status;

  Future<void> _runSeed(bool clients, bool portfolios) async {
    if (AppConfig.supabaseUrl.isEmpty) {
      setState(() => _status = 'Supabase URL/key not configured in AppConfig.');
      return;
    }
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      // Ensure Supabase is initialized
      if (Supabase.instance.client == null) {
        setState(() => _status = 'Supabase not initialized.');
        return;
      }
      if (clients) {
        await SupabaseService.seedClientsFromAssets();
      }
      if (portfolios) {
        await SupabaseService.seedPortfoliosFromAssets();
      }
      setState(() => _status = 'Seeding completed successfully.');
    } catch (e) {
      setState(() => _status = 'Error: $e');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seed Data to Supabase'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Project: ${AppConfig.supabaseUrl.isEmpty ? 'Not configured' : AppConfig.supabaseUrl}',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: _busy ? null : () => _runSeed(true, false),
                  icon: const Icon(Icons.people),
                  label: const Text('Seed Clients, Events, Tasks'),
                ),
                ElevatedButton.icon(
                  onPressed: _busy ? null : () => _runSeed(false, true),
                  icon: const Icon(Icons.account_balance_wallet),
                  label: const Text('Seed Portfolios & Investments'),
                ),
                ElevatedButton.icon(
                  onPressed: _busy ? null : () => _runSeed(true, true),
                  icon: const Icon(Icons.playlist_add_check),
                  label: const Text('Seed All'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_busy) const LinearProgressIndicator(),
            if (_status != null) ...[
              const SizedBox(height: 12),
              Text(_status!, style: TextStyle(color: _status!.startsWith('Error') ? Colors.red : Colors.green)),
            ],
            const SizedBox(height: 12),
            const Text(
              'Note: If you enabled RLS, ensure insert/select policies allow your session to write.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            )
          ],
        ),
      ),
    );
  }
}


