import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'data/providers.dart';
import 'config.dart';
import 'data/models.dart';
// import 'services/auth_service.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/modern_auth_screen.dart';
import 'features/clients/clients_screen.dart';
import 'features/clients/import_clients_screen.dart';
import 'features/client_detail/client_profile_screen.dart';
import 'features/client_detail/client_detail_screen.dart';
import 'features/dashboard/nca_ebu_screen_fixed.dart';
import 'features/dashboard/nca_screen.dart';
import 'features/dashboard/ebu_screen.dart';
import 'features/dashboard/nca_ebu_selection_screen.dart';
import 'features/dashboard/notifications_page.dart';
import 'features/splash/splash_screen.dart';
import 'features/broker/broker_profile_screen.dart';
import 'features/home/mobile_home.dart';
import 'features/tools/seed_data_screen.dart';
import 'shared/summary_card.dart';
import 'shared/line_networth_chart.dart';
import 'shared/pie_asset_chart.dart';
import 'shared/task_list.dart';
import 'shared/timeline.dart';
import 'shared/section_card.dart';
import 'shared/sparkline_kpi.dart';
import 'features/dashboard/widgets/nca_widget.dart';
import 'features/dashboard/widgets/ebu_widget.dart';
import 'features/dashboard/widgets/notification_bell.dart';
import 'data/notifications.dart';

// Dashboard Page - Main landing page
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Advisor-360 Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: () => context.go('/clients'),
          ),
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'My Profile',
            onPressed: () => context.go('/broker/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_upload_outlined),
            tooltip: 'Seed to Supabase',
            onPressed: () => context.go('/tools/seed'),
          ),
          NotificationBell(onTap: () => context.go('/notifications')),
        ],
      ),
      body: clientsAsync.when(
        data: (clients) => _buildDashboardLayout(context, clients),
        loading: () => const _DashboardShimmer(),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading dashboard: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(clientsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/clients'),
        child: const Icon(Icons.people),
      ),
    );
  }

  // Simple shimmer while loading
  Widget _kpiShimmerCard() => Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(height: 90, decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: Colors.grey[200])),
      );

  Widget _buildDashboardLayout(BuildContext context, List<Client> clients) {
    // Compute aggregates on the fly
    final totalAum = _computeTotalAum(clients);
    final yoyGrowth = _computeYoyGrowth(clients);
    final tasksDue = _computeTasksDue(clients);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // KPI row with sparklines (responsive)
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 720;
              final cards = [
                SparklineKPI(
                  title: 'Total AUM',
                  value: '₹${(totalAum / 10000000).toStringAsFixed(1)}Cr',
                  color: Colors.green,
                  points: [for (int i = 0; i < 12; i++) (totalAum / 12) * (0.8 + (i / 60))],
                ),
                SparklineKPI(
                  title: 'YoY Growth',
                  value: '${yoyGrowth.toStringAsFixed(1)}%',
                  color: yoyGrowth >= 0 ? Colors.green : Colors.red,
                  points: [for (int i = 0; i < 12; i++) 8 + (i - 6) * 0.3],
                ),
                SparklineKPI(
                  title: 'Tasks Due',
                  value: tasksDue.toString(),
                  color: Colors.orange,
                  points: [for (int i = 0; i < 12; i++) (tasksDue / 2) + (i % 3)],
                ),
              ];
              if (isNarrow) {
                return Column(
                  children: [
                    for (int i = 0; i < cards.length; i++) ...[
                      cards[i],
                      if (i != cards.length - 1) const SizedBox(height: 12),
                    ]
                  ],
                );
              }
              return Row(
                children: [
                  for (int i = 0; i < cards.length; i++) ...[
                    Expanded(child: cards[i]),
                    if (i != cards.length - 1) const SizedBox(width: 16),
                  ]
                ],
              );
            },
          ),

          const SizedBox(height: 16),
          // Highlights Section
          SectionCard(
            title: 'Highlights',
            subtitle: 'Birthdays and upcoming renewals this week',
            child: LayoutBuilder(
              builder: (context, c) {
                final isNarrow = c.maxWidth < 720;
                return isNarrow
                    ? Column(
                        children: [
                          _buildHighlightTile(Icons.cake, 'Birthdays', '3 clients', Colors.pink),
                          const SizedBox(height: 8),
                          _buildHighlightTile(Icons.repeat, 'SIP Renewals', '5 due soon', Colors.blue),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildHighlightTile(Icons.cake, 'Birthdays', '3 clients', Colors.pink)),
                          const SizedBox(width: 12),
                          Expanded(child: _buildHighlightTile(Icons.repeat, 'SIP Renewals', '5 due soon', Colors.blue)),
                        ],
                      );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // NCA/EBU top row
          LayoutBuilder(builder: (context, c) {
            final isNarrow = c.maxWidth < 720;
            final left = GestureDetector(
              onTap: () => context.go('/nca'),
              child: const NcaWidget(),
            );
            final right = GestureDetector(
              onTap: () => context.go('/ebu'),
              child: const EbuWidget(),
            );
            return isNarrow
                ? Column(children: [left, const SizedBox(height: 12), right])
                : Row(children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
          }),

          const SizedBox(height: 16),

          // Charts/Insights - SectionCards
          LayoutBuilder(
            builder: (context, constraints) {
              final halfWidth = (constraints.maxWidth - 16) / 2;
              final isTight = halfWidth < 340;
              final iconSize = isTight ? 40.0 : 56.0;
              final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    fontSize: isTight ? 16 : null,
                  );
              final growth = SectionCard(
                title: 'Portfolio Growth (Aggregate)',
                subtitle: 'Track how your book is growing over time',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.show_chart, size: iconSize, color: Colors.blue[300]),
                      const SizedBox(height: 12),
                      Text(
                        'Total Portfolio: ₹${(totalAum / 10000000).toStringAsFixed(1)}Cr',
                        textAlign: TextAlign.center,
                        style: titleStyle,
                        softWrap: true,
                      ),
                      const SizedBox(height: 8),
                      const Text('Chart implementation in progress', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              );
              final allocation = SectionCard(
                title: 'Asset Allocation',
                subtitle: 'Snapshot of current model mix',
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(Icons.pie_chart, size: iconSize, color: Colors.purple),
                      const SizedBox(height: 12),
                      const Text('Equity: 45%', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      const Text('Debt: 25% • Gold: 15%', style: TextStyle(fontSize: 13)),
                      const SizedBox(height: 4),
                      const Text('Others: 15%', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: growth),
                  const SizedBox(width: 16),
                  Expanded(child: allocation),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // Performance panels: Top performers and Needs attention
          _buildPerformancePanels(context, clients),
        ],
      ),
    );
  }

  Widget _buildReminderPanel(BuildContext context, List<Client> clients) {
    final now = DateTime.now();
    final todayStr = DateFormat('MM-dd').format(now);

    // Birthdays today or upcoming within 7 days
    final birthdays = <String>[];
    // No contact > 7 days (based on events; fallback: tasks)
    final staleContacts = <String>[];
    // Motivational prompts based on ROI/goals
    final cheers = <String>[];
    final nudges = <String>[];

    for (final c in clients) {
      // Birthdays
      if (c.dateOfBirth != null) {
        final dob = c.dateOfBirth!;
        final dobStr = DateFormat('MM-dd').format(dob);
        if (dobStr == todayStr) {
          birthdays.add('It\'s ${c.name.split(' ').first}\'s birthday today! Send wishes.');
        } else {
          // upcoming within 7 days
          final nextDob = DateTime(now.year, dob.month, dob.day);
          final diff = nextDob.difference(now).inDays;
          if (diff >= 0 && diff <= 7) {
            birthdays.add('${c.name.split(' ').first}\'s birthday in $diff days.');
          }
        }
      }

      // Stale contacts: last event older than 7 days
      DateTime? lastTouch;
      if (c.events.isNotEmpty) {
        lastTouch = c.events.map((e) => DateTime.parse(e.date)).reduce((a, b) => a.isAfter(b) ? a : b);
      }
      if (lastTouch == null || now.difference(lastTouch).inDays > 7) {
        staleContacts.add('You have not messaged ${c.name.split(' ').first} for over a week.');
      }

      // Motivation
      final roi = _computeClientRoi(c);
      final gp = _computeGoalsProgress(c);
      if (roi > 12 || gp > 60) {
        cheers.add('Hurrah! ${c.name.split(' ').first} is doing great. Send a congratulations.');
      } else if (roi < -5 || gp < 20) {
        nudges.add('Encourage ${c.name.split(' ').first} to keep investing and stay on track.');
      }
    }

    if (birthdays.isEmpty && staleContacts.isEmpty && cheers.isEmpty && nudges.isEmpty) {
      return const SizedBox.shrink();
    }

    List<Widget> tiles(String title, List<String> items, IconData icon, Color color) {
      if (items.isEmpty) return [];
      return [
        Row(children: [Icon(icon, color: color), const SizedBox(width: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.w600))]),
        const SizedBox(height: 8),
        ...items.take(4).map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 6),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t)),
                ],
              ),
            )),
        const SizedBox(height: 12),
      ];
    }

    return Card(
      color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.25),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reminders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...tiles('Birthdays', birthdays, Icons.cake, Colors.pink),
            ...tiles('Reach out', staleContacts, Icons.message_outlined, Colors.blue),
            ...tiles('Celebrate', cheers, Icons.celebration, Colors.green),
            ...tiles('Encourage', nudges, Icons.lightbulb, Colors.orange),
          ],
        ),
      ),
    );
  }

  // Compute total AUM across all clients
  double _computeTotalAum(List<Client> clients) {
    double total = 0.0;
    for (final client in clients) {
      if (client.netWorthHistory.isNotEmpty) {
        total += client.netWorthHistory.last.value;
      }
    }
    return total;
  }

  // Compute Year-over-Year growth percentage
  double _computeYoyGrowth(List<Client> clients) {
    if (clients.isEmpty) return 0.0;
    
    double currentTotal = 0.0;
    double previousTotal = 0.0;
    
    for (final client in clients) {
      if (client.netWorthHistory.length >= 2) {
        currentTotal += client.netWorthHistory.last.value;
        // Use first point as "previous year" for demo
        previousTotal += client.netWorthHistory.first.value;
      }
    }
    
    if (previousTotal == 0) return 0.0;
    return ((currentTotal - previousTotal) / previousTotal) * 100;
  }

  // Compute tasks due (pending + overdue)
  int _computeTasksDue(List<Client> clients) {
    int count = 0;
    for (final client in clients) {
      count += client.tasks.where((task) => task.status == TaskStatus.pending).length;
    }
    return count;
  }

  Widget _buildHighlightTile(IconData icon, String title, String subtitle, Color color) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.06),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(color: Colors.black54)),
            ]),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  // ROI based performance sections with message composer
  Widget _buildPerformancePanels(BuildContext context, List<Client> clients) {
    if (clients.isEmpty) return const SizedBox.shrink();

    final items = clients.map((c) => _ClientPerf(
      client: c,
      roi: _computeClientRoi(c),
      goalsProgress: _computeGoalsProgress(c),
    )).toList();
    items.sort((a, b) => b.roi.compareTo(a.roi));
    final top = items.take(3).toList();
    final bottom = items.reversed.take(3).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 900;
        final topCard = Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Top Performers', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...top.map((e) => _ClientPerfTile(client: e.client, roi: e.roi, goalsProgress: e.goalsProgress, isTop: true)),
                ],
              ),
            ),
          );
        final needsCard = Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Needs Attention', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...bottom.map((e) => _ClientPerfTile(client: e.client, roi: e.roi, goalsProgress: e.goalsProgress, isTop: false)),
                ],
              ),
            ),
          );
        if (isNarrow) {
          return Column(children: [topCard, const SizedBox(height: 16), needsCard]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: topCard),
            const SizedBox(width: 16),
            Expanded(child: needsCard),
          ],
        );
      },
    );
  }

  double _computeClientRoi(Client c) {
    if (c.netWorthHistory.length < 2) return 0.0;
    final first = c.netWorthHistory.first.value;
    final last = c.netWorthHistory.last.value;
    if (first == 0) return 0.0;
    return ((last - first) / first) * 100.0;
  }

  double _computeGoalsProgress(Client c) {
    if (c.goals == null || c.goals!.isEmpty) return 0.0;
    double totalTarget = 0;
    double totalCurrent = 0;
    for (final g in c.goals!) {
      totalTarget += g.targetAmount;
      totalCurrent += g.currentAmount ?? 0;
    }
    if (totalTarget == 0) return 0.0;
    return (totalCurrent / totalTarget) * 100.0;
  }






}

class _ClientPerf {
  final Client client;
  final double roi;
  final double goalsProgress;
  _ClientPerf({required this.client, required this.roi, required this.goalsProgress});
}

class _ClientPerfTile extends StatelessWidget {
  final Client client;
  final double roi;
  final double goalsProgress;
  final bool isTop;
  const _ClientPerfTile({super.key, required this.client, required this.roi, required this.goalsProgress, required this.isTop});

  String _buildMessage() {
    final roiText = '${roi.toStringAsFixed(1)}%';
    if (isTop) {
      return 'Hi ${client.name.split(' ').first}, fantastic work! Your portfolio grew $roiText. Congratulations on staying on track towards your goals.';
    } else {
      return 'Hi ${client.name.split(' ').first}, a quick check-in. Markets have been choppy and your portfolio change is $roiText. I can suggest a small top-up or rebalancing to stay on track. Shall we discuss?';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = isTop ? Colors.green : Colors.red;
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width <= 500;

    final avatar = CircleAvatar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      child: Text(
        client.name.isNotEmpty ? client.name[0].toUpperCase() : '?',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );

    final info = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            client.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'ROI: ${roi.toStringAsFixed(1)}%',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            'Goals reached: ${goalsProgress.toStringAsFixed(0)}%',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

    final actionsWide = Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () async {
            final msg = _buildMessage();
            await Clipboard.setData(ClipboardData(text: msg));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Draft copied to clipboard')));
          },
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Draft'),
        ),
        TextButton.icon(
          onPressed: () async {
            final msg = _buildMessage();
            final uri = Uri.parse('mailto:${client.email ?? ''}?subject=Quick%20Portfolio%20Update&body=' + Uri.encodeComponent(msg));
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.email_outlined),
          label: const Text('Email'),
        ),
        TextButton.icon(
          onPressed: () async {
            final msg = _buildMessage();
            final phone = (client.phone ?? '').replaceAll(RegExp('[^0-9]'), '');
            final url = phone.isNotEmpty
                ? 'https://wa.me/$phone?text=' + Uri.encodeComponent(msg)
                : 'https://wa.me/?text=' + Uri.encodeComponent(msg);
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.sms),
          label: const Text('WhatsApp'),
        ),
      ],
    );

    final actionsNarrow = Row(
      children: [
        IconButton(
          tooltip: 'Copy Draft',
          onPressed: () async {
            final msg = _buildMessage();
            await Clipboard.setData(ClipboardData(text: msg));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Draft copied to clipboard')));
          },
          icon: const Icon(Icons.chat_bubble_outline),
        ),
        IconButton(
          tooltip: 'Email',
          onPressed: () async {
            final msg = _buildMessage();
            final uri = Uri.parse('mailto:${client.email ?? ''}?subject=Quick%20Portfolio%20Update&body=' + Uri.encodeComponent(msg));
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.email_outlined),
        ),
        IconButton(
          tooltip: 'WhatsApp',
          onPressed: () async {
            final msg = _buildMessage();
            final phone = (client.phone ?? '').replaceAll(RegExp('[^0-9]'), '');
            final url = phone.isNotEmpty
                ? 'https://wa.me/$phone?text=' + Uri.encodeComponent(msg)
                : 'https://wa.me/?text=' + Uri.encodeComponent(msg);
            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
          },
          icon: const Icon(Icons.sms),
        ),
      ],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      ),
      child: isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [avatar, const SizedBox(width: 12), info]),
                const SizedBox(height: 8),
                actionsNarrow,
              ],
            )
          : Row(children: [avatar, const SizedBox(width: 12), info, actionsWide]),
    );
  }

}

class _DashboardShimmer extends StatelessWidget {
  const _DashboardShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(children: const [
            Expanded(child: _ShimmerBox(height: 90)),
            SizedBox(width: 16),
            Expanded(child: _ShimmerBox(height: 90)),
            SizedBox(width: 16),
            Expanded(child: _ShimmerBox(height: 90)),
          ]),
          const SizedBox(height: 16),
          const _ShimmerBox(height: 220),
          const SizedBox(height: 16),
          const _ShimmerBox(height: 220),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double height;
  const _ShimmerBox({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

// Clients List Page - TASK 5B Implementation
class ClientsPage extends HookConsumerWidget {
  const ClientsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    final searchController = useTextEditingController();
    final searchQuery = useState('');
    
    // Debounced search with 300ms delay
    useEffect(() {
      void onSearchChanged() {
        Future.delayed(const Duration(milliseconds: 300), () {
          if (searchController.text == searchController.value.text) {
            searchQuery.value = searchController.text;
          }
        });
      }
      
      searchController.addListener(onSearchChanged);
      return () => searchController.removeListener(onSearchChanged);
    }, [searchController]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients'),
      ),
      body: Column(
        children: [
          // Search TextField with debounce
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search clients by name...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: searchQuery.value.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          searchQuery.value = '';
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          
          // ListView.builder for clients
          Expanded(
            child: clientsAsync.when(
              data: (clients) {
                final filteredClients = _filterClients(clients, searchQuery.value);
                
                if (filteredClients.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          searchQuery.value.isNotEmpty 
                              ? 'No clients found matching "${searchQuery.value}"'
                              : 'No clients found',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredClients.length,
                  itemBuilder: (context, index) {
                    final client = filteredClients[index];
                    return _buildClientCard(context, client);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading clients: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.refresh(clientsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Client> _filterClients(List<Client> clients, String searchQuery) {
    if (searchQuery.isEmpty) return clients;
    
    return clients.where((client) {
      return client.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildClientCard(BuildContext context, Client client) {
    // Get current AUM (latest net worth value)
    final currentAum = client.netWorthHistory.isNotEmpty 
        ? client.netWorthHistory.last.value 
        : 0.0;
    
    // Get last event date
    final lastEventDate = client.events.isNotEmpty 
        ? client.events.map((e) => DateTime.parse(e.date)).reduce((a, b) => a.isAfter(b) ? a : b)
        : null;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Theme.of(context).primaryColor,
          child: Text(
            client.name.split(' ').map((e) => e[0]).take(2).join(),
            style: const TextStyle(
              color: Colors.white, 
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        title: Text(
          client.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 6),
            Text('Age: ${client.age} • Risk: ${client.riskProfile}'),
            const SizedBox(height: 4),
            Text(
              'Current AUM: ₹${(currentAum / 100000).toStringAsFixed(1)}L',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              lastEventDate != null 
                  ? 'Last Event: ${_formatDate(lastEventDate)}'
                  : 'No recent events',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/clients/${client.id}'),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '$difference days ago';
    if (difference < 30) return '${(difference / 7).floor()} weeks ago';
    if (difference < 365) return '${(difference / 30).floor()} months ago';
    
    return '${date.day}/${date.month}/${date.year}';
  }
}

// Client Detail Page
class ClientDetailPage extends ConsumerWidget {
  final String clientId;
  
  const ClientDetailPage({super.key, required this.clientId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final client = ref.watch(selectedClientProvider(clientId));

    if (client == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Client Details')),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('Client not found'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(client.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Implement edit functionality
            },
          ),
        ],
      ),
      body: _buildClientDetail(context, client),
    );
  }

  Widget _buildClientDetail(BuildContext context, Client client) {
    final latestNetWorth = client.netWorthHistory.isNotEmpty 
        ? client.netWorthHistory.last.value 
        : 0.0;
    final allTasks = client.tasks;
    final pendingTasks = allTasks.where((t) => t.status == TaskStatus.pending).toList();
    final overdueTasks = allTasks.where((t) => 
      t.status == TaskStatus.pending && _isTaskOverdue(t.dueDate)
    ).toList();
    
    // Generate portfolio allocation data for pie chart
    final portfolioData = _generatePortfolioAllocation(latestNetWorth);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Client Overview Row
          Row(
            children: [
              // Client Info Card
              Expanded(
                flex: 2,
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Theme.of(context).primaryColor,
                          child: Text(
                            client.name.split(' ').map((e) => e[0]).take(2).join(),
                            style: const TextStyle(
                              color: Colors.white, 
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                client.name,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildInfoRow(Icons.cake, 'Age: ${client.age}'),
                              const SizedBox(height: 4),
                              _buildInfoRow(Icons.trending_up, 'Risk: ${client.riskProfile}'),
                              const SizedBox(height: 4),
                              _buildInfoRow(Icons.task_alt, '${pendingTasks.length} pending tasks'),
                              const SizedBox(height: 12),
                              Text(
                                '₹${(latestNetWorth / 100000).toStringAsFixed(1)}L',
                                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                              const Text('Current Net Worth', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Key Metrics
              Expanded(
                child: Column(
                  children: [
                    SummaryCard(
                      title: 'Portfolio Value',
                      value: '₹${(latestNetWorth / 100000).toStringAsFixed(1)}L',
                      icon: Icons.account_balance_wallet,
                      iconColor: Colors.green,
                    ),
                    const SizedBox(height: 12),
                    SummaryCard(
                      title: 'Risk Level',
                      value: client.riskProfile,
                      icon: _getRiskIcon(client.riskProfile),
                      iconColor: _getRiskColor(client.riskProfile),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Charts Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Net Worth Trend Chart
              Expanded(
                flex: 2,
                child: LineNetworthChart(
                  data: client.netWorthHistory,
                  title: '${client.name}\'s Portfolio Growth',
                  height: 300,
                ),
              ),
              const SizedBox(width: 16),
              
              // Portfolio Allocation
              Expanded(
                child: PieAssetChart(
                  data: portfolioData,
                  title: 'Asset Allocation',
                  size: 300,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Bottom Row: Tasks and Timeline
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tasks Section
              Expanded(
                child: TaskListWidget(
                  tasks: allTasks,
                  title: 'Tasks Overview',
                  onTaskToggle: (task) => _handleTaskToggle(task),
                  onTaskDismissed: (task) => _handleTaskDismissed(task),
                ),
              ),
              const SizedBox(width: 16),
              
              // Life Events Timeline
              Expanded(
                child: TimelineWidget(
                  events: client.events,
                  title: 'Life Events Timeline',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Urgent Items Alert (if any)
          if (overdueTasks.isNotEmpty)
            Card(
              color: Colors.red.shade50,
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Urgent: ${overdueTasks.length} Overdue Tasks',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade700,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...overdueTasks.take(3).map((task) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(Icons.task_alt, size: 16, color: Colors.red.shade600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task.title,
                              style: TextStyle(color: Colors.red.shade700),
                            ),
                          ),
                          Text(
                            'Due: ${task.dueDate}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red.shade600,
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  List<AssetData> _generatePortfolioAllocation(double totalValue) {
    // Generate realistic portfolio allocation based on client data
    return [
      AssetData(category: 'Equity Funds', value: totalValue * 0.50, color: Colors.blue),
      AssetData(category: 'Debt Funds', value: totalValue * 0.25, color: Colors.green),
      AssetData(category: 'Direct Equity', value: totalValue * 0.15, color: Colors.purple),
      AssetData(category: 'Gold/Commodities', value: totalValue * 0.07, color: Colors.amber),
      AssetData(category: 'Cash/FD', value: totalValue * 0.03, color: Colors.grey),
    ];
  }

  IconData _getRiskIcon(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative': return Icons.shield;
      case 'moderate': return Icons.balance;
      case 'aggressive': return Icons.trending_up;
      default: return Icons.help;
    }
  }

  Color _getRiskColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative': return Colors.green;
      case 'moderate': return Colors.orange;
      case 'aggressive': return Colors.red;
      default: return Colors.grey;
    }
  }

  void _handleTaskToggle(Task task) {
    // TODO: Implement task toggle functionality
    print('Task toggled: ${task.title}');
  }

  void _handleTaskDismissed(Task task) {
    // TODO: Implement task dismissal functionality
    print('Task dismissed: ${task.title}');
  }

  bool _isTaskOverdue(String dueDateString) {
    try {
      final dueDate = DateTime.parse(dueDateString);
      return dueDate.isBefore(DateTime.now());
    } catch (e) {
      return false; // Invalid date format
    }
  }


}

// Router provider to handle authentication state
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // Splash
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // Mobile home (bottom navigation)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const MobileHomePage(),
      ),
      // Auth routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const ModernAuthScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // App routes
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/tools/seed',
        name: 'seed-data',
        builder: (context, state) => const SeedDataScreen(),
      ),
      GoRoute(
        path: '/broker/profile',
        name: 'broker-profile',
        builder: (context, state) => const BrokerProfileScreen(),
      ),
      // Notifications list (in-memory)
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: '/clients',
        name: 'clients',
        builder: (context, state) => const ClientsScreen(),
      ),
      GoRoute(
        path: '/clients/import',
        name: 'import-clients',
        builder: (context, state) => const ImportClientsScreen(),
      ),
      GoRoute(
        path: '/clients/new',
        name: 'new-client',
        builder: (context, state) => const ClientProfileScreen(
          clientId: '',
          isNewClient: true,
        ),
      ),

      GoRoute(
        path: '/clients/:id/edit',
        name: 'edit-client',
        builder: (context, state) {
          final clientId = state.pathParameters['id']!;
          return ClientProfileScreen(
            clientId: clientId,
            isNewClient: false,
          );
        },
      ),
      GoRoute(
        path: '/clients/:id',
        name: 'client-detail',
        builder: (context, state) {
          final clientId = state.pathParameters['id']!;
          return ClientDetailScreen(clientId: clientId);
        },
      ),
    GoRoute(
      path: '/nca-ebu-selection',
      name: 'nca-ebu-selection',
      builder: (context, state) {
        return const NcaEbuSelectionScreen();
      },
    ),
    GoRoute(
      path: '/nca',
      name: 'nca',
      builder: (context, state) {
        // Force refresh of data when navigating directly to NCA screen
        return const NcaScreen();
      },
    ),
    GoRoute(
      path: '/ebu',
      name: 'ebu',
      builder: (context, state) {
        // Force refresh of data when navigating directly to EBU screen
        return const EbuScreen();
      },
    ),
    GoRoute(
      path: '/nca-ebu/:tab',
      name: 'nca-ebu',
      builder: (context, state) {
        final tab = int.tryParse(state.pathParameters['tab'] ?? '0') ?? 0;
        final entry = state.extra;
        return NcaEbuScreen(initialTabIndex: tab);
      },
    ),
  ],
);
});

class _NotificationsMockPage extends ConsumerWidget {
  const _NotificationsMockPage();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientsAsync = ref.watch(clientsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: const Text('Notifications (Mock)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: clientsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (clients) {
            // Build reminder buckets
            final now = DateTime.now();
            final todayStr = DateFormat('MM-dd').format(now);
            final birthdays = <Client>[];
            final reachOut = <Client>[];
            final celebrate = <Client>[];
            final encourage = <Client>[];

            for (final c in clients) {
              if (c.dateOfBirth != null) {
                final dobStr = DateFormat('MM-dd').format(c.dateOfBirth!);
                if (dobStr == todayStr || _daysUntilThisYear(now, c.dateOfBirth!) <= 7) {
                  birthdays.add(c);
                }
              }

              // Stale contact if last event older than 7 days
              DateTime? last;
              if (c.events.isNotEmpty) {
                last = c.events.map((e) => DateTime.parse(e.date)).reduce((a, b) => a.isAfter(b) ? a : b);
              }
              if (last == null || now.difference(last).inDays > 7) {
                reachOut.add(c);
              }

              // Performance prompts
              final roi = _computeRoi(c);
              final gp = _computeGoalsProgressLocal(c);
              if (roi > 12 || gp > 60) {
                celebrate.add(c);
              } else if (roi < -5 || gp < 20) {
                encourage.add(c);
              }
            }

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _toast(context, 'Birthday notifications sent (mock).'),
                        icon: const Icon(Icons.cake),
                        label: const Text('Send Birthdays'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _toast(context, 'Premium reminders sent (mock).'),
                        icon: const Icon(Icons.payments),
                        label: const Text('Send Premium Reminders'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _toast(context, 'SIP reminders sent (mock).'),
                        icon: const Icon(Icons.repeat),
                        label: const Text('Send SIP Reminders'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (birthdays.isNotEmpty) _section(context, 'Birthdays', birthdays, _MessageType.birthday),
                  if (reachOut.isNotEmpty) _section(context, 'Reach out (7+ days)', reachOut, _MessageType.reachout),
                  if (celebrate.isNotEmpty) _section(context, 'Celebrate', celebrate, _MessageType.celebrate),
                  if (encourage.isNotEmpty) _section(context, 'Encourage', encourage, _MessageType.encourage),
                ],
              ),
            );
          },
        ),
      ),
    );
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

  Widget _section(BuildContext context, String title, List<Client> clients, _MessageType type) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_iconForType(type), color: _colorForType(type)),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('${clients.length}'),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final perRow = w < 420 ? 1 : (w < 800 ? 2 : 3);
                final tiles = clients.map((c) => _reminderCard(context, c, type)).toList();
                return GridView.builder(
                  itemCount: tiles.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: perRow,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: w < 420 ? 2.6 : (w < 800 ? 3.0 : 3.4),
                  ),
                  itemBuilder: (_, i) => tiles[i],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderCard(BuildContext context, Client c, _MessageType type) {
    String buildMsg() {
      switch (type) {
        case _MessageType.birthday:
          return 'Hi ${c.name.split(' ').first}, many happy returns of the day! Wishing you great health and prosperity. 🎉';
        case _MessageType.celebrate:
          return 'Hi ${c.name.split(' ').first}, fantastic work! Your portfolio is on track. Congratulations on the progress!';
        case _MessageType.encourage:
          return 'Hi ${c.name.split(' ').first}, markets can be volatile. A small top-up or rebalancing can help you stay on track—shall we plan it?';
        case _MessageType.reachout:
          return 'Hi ${c.name.split(' ').first}, just checking in. Let me know if you\'d like a quick portfolio review this week.';
      }
    }

    final msg = buildMsg();
    final phone = (c.phone ?? '').replaceAll(RegExp('[^0-9]'), '');
    final emailUri = Uri.parse('mailto:${c.email ?? ''}?subject=Greetings&body=' + Uri.encodeComponent(msg));
    final waUrl = phone.isNotEmpty ? 'https://wa.me/$phone?text=' + Uri.encodeComponent(msg) : 'https://wa.me/?text=' + Uri.encodeComponent(msg);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final narrow = constraints.maxWidth < 420;
        final left = [
          CircleAvatar(radius: 20, child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(_subtitleForType(type, c), style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ];

        final actionsWide = Wrap(
          spacing: 8,
          children: [
            ElevatedButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: msg));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Draft copied')));
              },
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Draft'),
            ),
            OutlinedButton.icon(
              onPressed: () => launchUrl(emailUri, mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.email_outlined, size: 16),
              label: const Text('Email'),
            ),
            OutlinedButton.icon(
              onPressed: () => launchUrl(Uri.parse(waUrl), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.sms, size: 16),
              label: const Text('WhatsApp'),
            ),
          ],
        );

        final actionsNarrow = Row(
          children: [
            IconButton(
              tooltip: 'Copy Draft',
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: msg));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Draft copied')));
              },
              icon: const Icon(Icons.chat_bubble_outline),
            ),
            IconButton(
              tooltip: 'Email',
              onPressed: () => launchUrl(emailUri, mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.email_outlined),
            ),
            IconButton(
              tooltip: 'WhatsApp',
              onPressed: () => launchUrl(Uri.parse(waUrl), mode: LaunchMode.externalApplication),
              icon: const Icon(Icons.sms),
            ),
          ],
        );

        return narrow
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: left), const SizedBox(height: 8), actionsNarrow])
            : Row(children: [...left, actionsWide]);
      }),
    );
  }

  IconData _iconForType(_MessageType t) {
    switch (t) {
      case _MessageType.birthday: return Icons.cake;
      case _MessageType.reachout: return Icons.message_outlined;
      case _MessageType.celebrate: return Icons.celebration;
      case _MessageType.encourage: return Icons.lightbulb;
    }
  }

  Color _colorForType(_MessageType t) {
    switch (t) {
      case _MessageType.birthday: return Colors.pink;
      case _MessageType.reachout: return Colors.blue;
      case _MessageType.celebrate: return Colors.green;
      case _MessageType.encourage: return Colors.orange;
    }
  }

  String _subtitleForType(_MessageType t, Client c) {
    switch (t) {
      case _MessageType.birthday:
        return 'Birthday wishes';
      case _MessageType.reachout:
        return 'No contact in 7+ days';
      case _MessageType.celebrate:
        return 'Top performer';
      case _MessageType.encourage:
        return 'Keep investing';
    }
  }

  static void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

enum _MessageType { birthday, reachout, celebrate, encourage }