import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/notifications.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'package:intl/intl.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final clientsAsync = ref.watch(clientsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => ref.read(notificationsProvider.notifier).markAllRead(),
            child: const Text('Mark all read', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => _showSnack(context, 'Birthday wishes sent (mock).'),
                    icon: const Icon(Icons.cake),
                    label: const Text('Send Birthday Wishes'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showSnack(context, 'Congrats notes sent (mock).'),
                    icon: const Icon(Icons.celebration),
                    label: const Text('Congratulate Top Performers'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showSnack(context, 'Encouragement sent (mock).'),
                    icon: const Icon(Icons.lightbulb),
                    label: const Text('Encourage Underperformers'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              clientsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (clients) {
                  final sections = _buildReminderBuckets(clients);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (sections.birthdays.isNotEmpty)
                        _section(context, 'Birthdays', sections.birthdays, Icons.cake, Colors.pink),
                      if (sections.celebrate.isNotEmpty)
                        _section(context, 'Celebrate (Top performers)', sections.celebrate, Icons.celebration, Colors.green),
                      if (sections.encourage.isNotEmpty)
                        _section(context, 'Encourage (Needs attention)', sections.encourage, Icons.lightbulb, Colors.orange),
                      if (sections.reachOut.isNotEmpty)
                        _section(context, 'Reach out (7+ days idle)', sections.reachOut, Icons.message_outlined, Colors.blue),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text('All Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Text('No notifications yet')
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final n = items[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: n.type == 'EBU_CREATED' ? Colors.green : Colors.blue,
                        child: Icon(n.type == 'EBU_CREATED' ? Icons.add : Icons.edit, color: Colors.white),
                      ),
                      title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                      trailing: n.isRead ? null : const Icon(Icons.circle, size: 10, color: Colors.red),
                      onTap: () {
                        ref.read(notificationsProvider.notifier).markRead(n.id);
                        context.go('/nca-ebu-selection');
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  _Buckets _buildReminderBuckets(List<Client> clients) {
    final now = DateTime.now();
    final todayStr = DateFormat('MM-dd').format(now);
    final birthdays = <Client>[];
    final celebrate = <Client>[];
    final encourage = <Client>[];
    final reachOut = <Client>[];

    for (final c in clients) {
      if (c.dateOfBirth != null) {
        final dobStr = DateFormat('MM-dd').format(c.dateOfBirth!);
        if (dobStr == todayStr || _daysUntilThisYear(now, c.dateOfBirth!) <= 7) {
          birthdays.add(c);
        }
      }

      DateTime? last;
      if (c.events.isNotEmpty) {
        last = c.events.map((e) => DateTime.parse(e.date)).reduce((a, b) => a.isAfter(b) ? a : b);
      }
      if (last == null || now.difference(last).inDays > 7) {
        reachOut.add(c);
      }

      final roi = _computeRoi(c);
      final gp = _computeGoalsProgressLocal(c);
      if (roi > 12 || gp > 60) {
        celebrate.add(c);
      } else if (roi < -5 || gp < 20) {
        encourage.add(c);
      }
    }

    return _Buckets(birthdays: birthdays, celebrate: celebrate, encourage: encourage, reachOut: reachOut);
  }

  static int _daysUntilThisYear(DateTime now, DateTime dob) {
    final nextDob = DateTime(now.year, dob.month, dob.day);
    return nextDob.difference(now).inDays;
  }

  static double _computeRoi(Client c) {
    if (c.netWorthHistory.length < 2) return 0.0;
    final first = c.netWorthHistory.first.value;
    final last = c.netWorthHistory.last.value;
    if (first == 0) return 0.0;
    return ((last - first) / first) * 100.0;
  }

  static double _computeGoalsProgressLocal(Client c) {
    if (c.goals == null || c.goals!.isEmpty) return 0.0;
    double totalTarget = 0, totalCurrent = 0;
    for (final g in c.goals!) {
      totalTarget += g.targetAmount;
      totalCurrent += g.currentAmount ?? 0;
    }
    if (totalTarget == 0) return 0.0;
    return (totalCurrent / totalTarget) * 100.0;
  }

  Widget _section(BuildContext context, String title, List<Client> clients, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(icon, color: color), const SizedBox(width: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.w700))]),
            const SizedBox(height: 8),
            ...clients.take(5).map((c) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 2),
                  leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
                  title: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('Risk: ${c.riskProfile}'),
                )),
          ],
        ),
      ),
    );
  }
}

class _Buckets {
  final List<Client> birthdays;
  final List<Client> celebrate;
  final List<Client> encourage;
  final List<Client> reachOut;
  _Buckets({required this.birthdays, required this.celebrate, required this.encourage, required this.reachOut});
}



