import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../router.dart' show DashboardPage; // reuse existing dashboard widget
import '../clients/clients_screen.dart';
import '../goal_identification/retirement_calculator.dart';
import '../broker/broker_profile_screen.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../widgets/uppercase_text_field.dart';

class MobileHomePage extends ConsumerStatefulWidget {
  const MobileHomePage({super.key});

  @override
  ConsumerState<MobileHomePage> createState() => _MobileHomePageState();
}

class _MobileHomePageState extends ConsumerState<MobileHomePage> {
  int _index = 0;
  Timer? _searchDebounceTimer;

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPhone = MediaQuery.of(context).size.shortestSide < 600;
    final pages = <Widget>[
      const DashboardPage(),
      const ClientsScreen(),
      const RetirementCalculatorScreen(),
      const BrokerProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () => _openOmniBox(context),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                const Icon(Icons.search, size: 20),
                const SizedBox(width: 8),
                Text('Search clients, PAN, phone...', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Quick Actions',
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _openQuickActions(context),
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      floatingActionButton: _fabForIndex(context, _index),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.people_alt_outlined), selectedIcon: Icon(Icons.people_alt), label: 'Clients'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Goal ID'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  void _openQuickActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              runSpacing: 12,
              children: [
                _qaTile(context, Icons.person_add, 'New Client', () => context.go('/clients/new')),
                _qaTile(context, Icons.event, 'New Touchpoint', () => context.go('/new-touchpoint')),
                _qaTile(context, Icons.task_alt, 'New Task', () => context.go('/clients')),
                _qaTile(context, Icons.flag, 'New Goal', () => context.go('/clients')),
                _qaTile(context, Icons.forum, 'MFD Community', () => context.go('/community')),
                _qaTile(context, Icons.chat, 'WA Onboarding', () => context.go('/wa-onboarding')),
                _qaTile(context, Icons.document_scanner, 'Diary Digitizer', () => context.go('/diary-digitizer')),
                _qaTile(context, Icons.folder_special, 'Documents', () => context.go('/documents')),
                _qaTile(context, Icons.mic, 'Voice Journal', () => context.go('/voice-journal')),
                _qaTile(context, Icons.wb_sunny, 'Daily Updates', () => context.go('/daily-updates')),
                _qaTile(context, Icons.card_giftcard, 'Rewards', () => context.go('/rewards')),
                _qaTile(context, Icons.chat, 'Smart WhatsApp', () => context.go('/smart-whatsapp')),
                _qaTile(context, Icons.insights, 'Growth Analysis', () => context.go('/growth-analysis')),
                _qaTile(context, Icons.sync_alt, 'Folio Recon', () => context.go('/folio-reconciliation')),
                _qaTile(context, Icons.auto_stories, 'Client Stories', () => context.go('/client-stories')),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _qaTile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _openOmniBox(BuildContext context) async {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
controller: controller,
                    autofocus: true,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search,

),
                      hintText: 'Name, Phone, PAN...',
                    ),
                    onChanged: (value) {
                      // Cancel previous timer
                      _searchDebounceTimer?.cancel();
                      
                      // Set new timer for debounced search
                      _searchDebounceTimer = Timer(const Duration(milliseconds: 200), () {
                        if (mounted) {
                          setState(() {});
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _buildSearchResults(controller.text, scrollController),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSearchResults(String query, ScrollController sc) {
    // Minimal placeholder: route to Clients for now; can integrate real search provider.
    return ListView(
      controller: sc,
      children: [
        if (query.isEmpty) const ListTile(title: Text('Type to search clients...')),
        if (query.isNotEmpty) ...[
          ListTile(
            leading: const Icon(Icons.person),
            title: Text('Find "$query" in clients'),
            onTap: () => context.go('/clients'),
          ),
        ],
      ],
    );
  }

  String _titleForIndex(int i) {
    switch (i) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Clients';
      case 2:
        return 'Plan Your Retirement';
      case 3:
        return 'My Profile';
      default:
        return 'Advisor-360';
    }
  }

  Widget? _fabForIndex(BuildContext context, int i) {
    switch (i) {
      case 0:
      case 1:
        return FloatingActionButton(
          onPressed: () => context.go('/clients/new'),
          tooltip: 'Add Client',
          child: const Icon(Icons.add),
        );
      default:
        return null;
    }
  }
}




