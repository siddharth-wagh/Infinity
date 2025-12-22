import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'data/providers.dart';
import 'config.dart';
import 'data/models.dart';
import 'utils/pluralization.dart';
import 'services/auth_service.dart';
import 'features/auth/simple_auth_screen.dart';
import 'features/auth/mfd_profile_setup.dart';
import 'features/profile/mfd_profile_page.dart';
import 'features/auth/welcome_animation_screen.dart';
import 'features/clients/clients_screen.dart';
import 'features/clients/import_clients_screen.dart';
import 'features/clients/duplicate_management_screen.dart';
import 'features/clients/comprehensive_import_screen.dart';
import 'features/reminders/goal_reminders_screen.dart';
import 'features/clients/add_client_screen.dart';
import 'features/client_detail/client_profile_screen.dart';
import 'features/client_detail/client_detail_screen.dart';
import 'features/client_detail/goals_screen.dart';
import 'features/dashboard/notifications_page.dart';
import 'features/dashboard/broker_diary_dashboard.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/dashboard/nca_screen.dart';
import 'features/dashboard/ebu_screen.dart';
import 'features/dashboard/nca_ebu_screen.dart';
import 'features/dashboard/nca_ebu_selection_screen.dart';
import 'features/touchpoints/new_touchpoint_screen.dart';
import 'features/opportunities/opportunities_dashboard_screen.dart';
import 'features/workdesk/workdesk_screen.dart';
import 'features/calculators/faq_calculators_screen.dart';
import 'features/activity_calendar/activity_calendar_page.dart';
import 'features/dashboard/market_news_page.dart';
import 'features/fund_bank/fund_bank_screen.dart';
import 'features/fund_bank/fund_search_screen.dart';
import 'features/fund_bank/fund_detail_screen.dart';
import 'features/fund_bank/sip_calculator_screen.dart';
// Shardul is now a floating button, not a separate route
// import 'features/shardul/screens/shardul_screen.dart';
import 'shared/shardul_wrapper.dart';
import 'shared/universal_original_wrapper.dart';
import 'features/shardul/screens/shardul_assistant_screen.dart';
import 'features/diary_digitizer/diary_digitizer_screen.dart';
import 'features/community/community_home_screen.dart';
import 'features/wa_onboarding/wa_onboarding_screen.dart';
import 'features/amc_meetings/amc_meetings_screen.dart';
import 'features/amc_meetings/create_meeting_screen.dart';
import 'features/amc_meetings/meeting_detail_screen.dart';
import 'features/prospecting/client_segments_screen.dart';
import 'features/documents/documents_screen.dart';
import 'features/voice_journal/voice_journal_screen.dart';
import 'features/daily_updates/daily_updates_screen.dart';
import 'features/rewards/rewards_screen.dart';
import 'features/smart_whatsapp/smart_whatsapp_screen.dart';
import 'features/growth_analysis/growth_analysis_screen.dart';
import 'features/folio_reconciliation/folio_reconciliation_screen.dart';
import 'features/client_stories/client_stories_screen.dart';

import 'features/splash/splash_screen.dart';
import 'features/broker/broker_profile_screen.dart';
import 'features/home/mobile_home.dart';
import 'features/goal_identification/seed_data_screen.dart';
import 'features/goal_identification/tools_screen.dart';
import 'features/goal_identification/calculators/las/las_page.dart';
import 'features/gamification/achievements_page.dart';
import 'features/settings/settings_screen.dart';
import 'features/resources/resources_page.dart';
import 'features/goals/mfd_goals_screen.dart';
import 'features/admin/admin_auth_screen.dart';
import 'features/admin/admin_dashboard.dart';
import 'features/admin/admin_settings_screen.dart';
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
import 'services/navigation_service.dart';

// Dashboard Page - Main landing page
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  bool _diaryModalClickedToday = false;
  String? _lastDiaryClickDate;

  @override
  void initState() {
    super.initState();
    _checkDiaryModalStatus();
  }

  void _checkDiaryModalStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD format
    final lastClickDate = prefs.getString('lastDiaryClickDate');
    
    if (lastClickDate != today) {
      setState(() {
        _diaryModalClickedToday = false;
        _lastDiaryClickDate = lastClickDate;
      });
    } else {
      setState(() {
        _diaryModalClickedToday = true;
        _lastDiaryClickDate = lastClickDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientsProvider);

    return Scaffold(
      body: Stack(
        children: [
          clientsAsync.when(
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
          // Diary Prompt Modal - Only show if not clicked today
          if (!_diaryModalClickedToday)
            Positioned(
              top: 20,
              right: 20,
              child: _buildDiaryPromptModal(context),
            ),
        ],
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

  // ✅ AUM Metric Card helper (uses context)
  Widget _buildAumMetricCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardLayout(BuildContext context, List<Client> clients) {
    // Compute aggregates on the fly
    final totalAum = _computeTotalAum(clients);
    final totalSip = _computeTotalSip(clients);
    final aumGrowth = _computeAumGrowth(clients);
    final averageAum = _computeAverageAum(clients);
    final clientsWithAum = _countClientsWithAum(clients);
    final totalClients = clients.length;
    final tasksDue = _computeTasksDue(clients);
    final yoyGrowth = _computeYoyGrowth(clients);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // AUM Overview Section
          SectionCard(
            title: 'AUM Overview',
            subtitle: 'Total Assets Under Management: ₹${(totalAum / 10000000).toStringAsFixed(1)}Cr',
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Main AUM KPI
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '₹${(totalAum / 10000000).toStringAsFixed(1)}Cr',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                        ),
                        const Text('Total AUM', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // AUM Metrics Grid
                  Row(
                    children: [
                      Expanded(
                        child: _buildAumMetricCard(
                          context,
                          'Monthly SIP',
                          '₹${(totalSip / 100000).toStringAsFixed(1)}L',
                          Icons.trending_up,
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAumMetricCard(
                          context,
                          'Avg AUM/Client',
                          '₹${(averageAum / 100000).toStringAsFixed(1)}L',
                          Icons.person,
                          Colors.purple,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildAumMetricCard(
                          context,
                          'Growth',
                          '${aumGrowth >= 0 ? '+' : ''}${aumGrowth.toStringAsFixed(1)}%',
                          Icons.show_chart,
                          aumGrowth >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildAumMetricCard(
                          context,
                          'Active Clients',
                          '$clientsWithAum/$totalClients',
                          Icons.people,
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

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
                  title: 'Monthly SIP',
                  value: '₹${(totalSip / 100000).toStringAsFixed(1)}L',
                  color: Colors.blue,
                  points: [for (int i = 0; i < 12; i++) (totalSip / 12) * (0.8 + (i / 60))],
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
                          _buildHighlightTile(Icons.cake, 'Birthdays', Pluralization.pluralizeClient(3, 'client'), Colors.pink),
                          const SizedBox(height: 8),
                          _buildHighlightTile(Icons.repeat, 'SIP Renewals', '5 due soon', Colors.blue),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(child: _buildHighlightTile(Icons.cake, 'Birthdays', Pluralization.pluralizeClient(3, 'client'), Colors.pink)),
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
              onTap: () {
                print('Main Dashboard: Navigating to NCA with source=dashboard');
                NavigationService.setNavigationSource('dashboard');
                context.go('/nca');
              },
              child: const NcaWidget(),
            );
            final right = GestureDetector(
              onTap: () {
                print('Main Dashboard: Navigating to EBU with source=dashboard');
                NavigationService.setNavigationSource('dashboard');
                context.go('/ebu');
              },
              child: const EbuWidget(),
            );
            return isNarrow
                ? Column(children: [left, const SizedBox(height: 12), right])
                : Row(children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
          }),

          const SizedBox(height: 16),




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
      if (client.aum != null && client.aum! > 0) {
        total += client.aum!;
      }
    }
    return total;
  }

  // Compute total SIP amount across all clients
  double _computeTotalSip(List<Client> clients) {
    double total = 0.0;
    for (final client in clients) {
      if (client.sipAmount != null && client.sipAmount! > 0) {
        total += client.sipAmount!;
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

  // Compute AUM growth percentage (using netWorthHistory as fallback)
  double _computeAumGrowth(List<Client> clients) {
    if (clients.isEmpty) return 0.0;

    double currentAum = 0.0;
    double previousAum = 0.0;

    for (final client in clients) {
      // Use AUM field if available, otherwise fallback to netWorthHistory
      if (client.aum != null && client.aum! > 0) {
        currentAum += client.aum!;
      } else if (client.netWorthHistory.isNotEmpty) {
        currentAum += client.netWorthHistory.last.value;
      }

      // For previous AUM, use netWorthHistory if available
      if (client.netWorthHistory.length >= 2) {
        previousAum += client.netWorthHistory.first.value;
      }
    }

    if (previousAum == 0) return 0.0;
    return ((currentAum - previousAum) / previousAum) * 100;
  }

  // Compute average AUM per client
  double _computeAverageAum(List<Client> clients) {
    if (clients.isEmpty) return 0.0;

    final clientsWithAum = clients.where((c) => c.aum != null && c.aum! > 0).toList();
    if (clientsWithAum.isEmpty) return 0.0;

    final totalAum = _computeTotalAum(clients);
    return totalAum / clientsWithAum.length;
  }

  // Count clients with AUM data
  int _countClientsWithAum(List<Client> clients) {
    return clients.where((c) => c.aum != null && c.aum! > 0).length;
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

    final items = clients
        .map((c) => _ClientPerf(
              client: c,
              roi: _computeClientRoi(c),
              goalsProgress: _computeGoalsProgress(c),
            ))
        .toList();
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

  // Diary Prompt Modal
  Widget _buildDiaryPromptModal(BuildContext context) {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: const Color(0xFFD4AF37), // Gold border
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final today = DateTime.now().toIso8601String().split('T')[0];
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('lastDiaryClickDate', today);
            
            setState(() {
              _diaryModalClickedToday = true;
              _lastDiaryClickDate = today;
            });
            context.go('/broker-diary');
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.book,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Check Your Diary Today! 📅',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tap to review your priority tasks, schedule, and notes',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Click to Open Diary',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
            await launchUrl(uri, mode: LaunchMode.platformDefault);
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
            await launchUrl(uri, mode: LaunchMode.platformDefault);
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
            // ✅ make inner widgets const to satisfy const list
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
                          searchQuery.value.isNotEmpty ? 'No clients found matching "${searchQuery.value}"' : 'No clients found',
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
      return client.name.toLowerCase().startsWith(searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildClientCard(BuildContext context, Client client) {
    // Get current AUM (latest net worth value)
    final currentAum = client.netWorthHistory.isNotEmpty ? client.netWorthHistory.last.value : 0.0;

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
              lastEventDate != null ? 'Last Event: ${_formatDate(lastEventDate)}' : 'No recent events',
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
    final latestNetWorth = client.netWorthHistory.isNotEmpty ? client.netWorthHistory.last.value : 0.0;
    final allTasks = client.tasks;
    final pendingTasks = allTasks.where((t) => t.status == TaskStatus.pending).toList();
    final overdueTasks = allTasks.where((t) => t.status == TaskStatus.pending && _isTaskOverdue(t.dueDate)).toList();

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
                              _buildInfoRow(Icons.timeline, 'Risk: ${client.riskProfile}'),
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
      case 'conservative':
        return Icons.shield_outlined;
      case 'moderately conservative':
        return Icons.shield_outlined;
      case 'moderate':
        return Icons.timeline; // safer icon than balance
      case 'moderately aggressive':
        return Icons.trending_up;
      case 'aggressive':
        return Icons.trending_up;
      default:
        return Icons.help_outline;
    }
  }

  Color _getRiskColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return Colors.green;
      case 'moderately conservative':
        return const Color(0xFF8BC34A); // Light green
      case 'moderate':
        return Colors.orange;
      case 'moderately aggressive':
        return const Color(0xFFFF9800); // Orange
      case 'aggressive':
        return Colors.red;
      default:
        return Colors.grey;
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
  final authState = ref.watch(authStateProvider);
  
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final isAuthenticated = authState.when(
        data: (authState) => authState.session?.user != null,
        loading: () => false,
        error: (_, __) => false,
      );
      
      final isAuthRoute = state.uri.path.startsWith('/login') || state.uri.path.startsWith('/mfd-admin-login');
      final isAdminRoute = state.uri.path.startsWith('/mfd-admin');
      final isMfdRoute = state.uri.path.startsWith('/dashboard') || state.uri.path.startsWith('/clients') || state.uri.path.startsWith('/touchpoints') || state.uri.path.startsWith('/resources') || state.uri.path.startsWith('/calculators') || state.uri.path.startsWith('/mfd-goals');
      final isProfileSetupRoute = state.uri.path == '/mfd-profile-setup';
      final isWelcomeRoute = state.uri.path == '/welcome';
      
      print('🚦 ROUTER DEBUG: Current path: ${state.uri.path}');
      print('🚦 ROUTER DEBUG: isAuthenticated: $isAuthenticated');
      print('🚦 ROUTER DEBUG: isWelcomeRoute: $isWelcomeRoute');
      print('🚦 ROUTER DEBUG: isAuthRoute: $isAuthRoute');
      
      // If bypass auth is enabled, allow access to all routes
      if (AppConfig.bypassAuth) {
        return null;
      }
      
      // Check for admin logout flag FIRST - this should take priority
      if (!isAuthenticated) {
        try {
          final prefs = await SharedPreferences.getInstance();
          final isAdminLogout = prefs.getBool('is_admin_logout') ?? false;
          
          print('Router: Checking admin logout flag: $isAdminLogout');
          
          if (isAdminLogout) {
            print('Router: Admin logout detected, redirecting to admin login');
            // Clear the flag
            await prefs.remove('is_admin_logout');
            return '/mfd-admin-login';
          }
        } catch (e) {
          print('Router: Error checking admin logout flag: $e');
        }
      }
      
      // If not authenticated and trying to access protected route, redirect to appropriate login
      // But don't redirect if we're already on splash screen (/) to avoid loops
      if (!isAuthenticated && !isAuthRoute && !isWelcomeRoute && state.uri.path != '/') {
        if (isAdminRoute) {
          return '/mfd-admin-login';
        }
        return '/login';
      }
      
      // If authenticated and trying to access splash screen, redirect to welcome
      if (isAuthenticated && state.uri.path == '/') {
        print('Router: Authenticated user accessing splash, redirecting to welcome');
        return '/welcome';
      }
      
      // If authenticated and on auth route, check user type and redirect appropriately
      if (isAuthenticated && isAuthRoute) {
        // Check if user is on admin auth route
        if (state.uri.path.startsWith('/mfd-admin-login')) {
          // Check if user is actually an admin
          try {
            final adminState = await ref.read(adminAuthStateProvider.future);
            if (adminState != null) {
              print('Router: User is admin, redirecting to admin dashboard');
              return '/mfd-admin-dashboard';
            } else {
              // Try direct database check as fallback
              try {
                final supabase = Supabase.instance.client;
                final user = supabase.auth.currentUser;
                if (user != null) {
                  final directAdminCheck = await supabase
                      .from('mfd_admin_users')
                      .select('id, admin_name, admin_role, is_active')
                      .eq('user_id', user.id)
                      .eq('is_active', true)
                      .maybeSingle();
                  
                  if (directAdminCheck != null) {
                    print('Router: Direct admin check successful, redirecting to admin dashboard');
                    return '/mfd-admin-dashboard';
                  }
                }
              } catch (e) {
                print('Router: Error in direct admin check: $e');
              }
              
              print('Router: User is not admin, staying on admin login');
              return null; // Stay on admin login page
            }
          } catch (e) {
            print('Router: Error checking admin status: $e');
            return null; // Stay on admin login page
          }
        }
        
        // For regular MFD auth routes, check if user is MFD
        try {
          print('🚦 ROUTER DEBUG: Checking MFD status for authenticated user');
          final mfdState = await ref.read(mfdAuthStateProvider.future);
          if (mfdState != null) {
            print('🚦 ROUTER DEBUG: User is MFD, redirecting to welcome screen');
            return '/welcome';
          } else {
            print('🚦 ROUTER DEBUG: User is not MFD, staying on MFD login');
            return null; // Stay on MFD login page
          }
        } catch (e) {
          print('🚦 ROUTER ERROR: Error checking MFD status: $e');
          return null; // Stay on MFD login page
        }
      }
      
      // First, check if user is an admin (outside the route-specific checks)
      bool isAdmin = false;
      if (isAuthenticated) {
        try {
          // Try to get admin state
          final adminState = await ref.read(adminAuthStateProvider.future);
          isAdmin = adminState != null;
          print('Router: User admin status: $isAdmin');
          
          // If admin state is null, try a more direct approach
          if (!isAdmin) {
            print('Router: Admin state null, trying direct database check...');
            try {
              final supabase = Supabase.instance.client;
              final user = supabase.auth.currentUser;
              if (user != null) {
                final directAdminCheck = await supabase
                    .from('mfd_admin_users')
                    .select('id, admin_name, admin_role, is_active')
                    .eq('user_id', user.id)
                    .eq('is_active', true)
                    .maybeSingle();
                
                isAdmin = directAdminCheck != null;
                print('Router: Direct admin check result: $isAdmin');
              }
            } catch (e) {
              print('Router: Error in direct admin check: $e');
            }
          }
        } catch (e) {
          print('Router: Error checking admin status: $e');
          isAdmin = false;
        }
      }
      
      // Route-specific auth checks
      if (isAuthenticated) {
        // Admin routes - check admin auth state
        if (isAdminRoute) {
          if (!isAdmin) {
            print('Router: User not admin, redirecting to admin login');
            return '/mfd-admin-login';
          }
        }
        
        // MFD routes - check MFD auth state (but NOT if user is admin)
        if (isMfdRoute && !isAdmin) {
          try {
            final mfdState = await ref.read(mfdAuthStateProvider.future);
            if (mfdState == null) {
              print('Router: User not MFD, redirecting to MFD login');
              return '/login';
            }
          } catch (e) {
            print('Router: Error checking MFD status for MFD route: $e');
            return '/login';
          }
        }
        
        // CRITICAL: If user is admin and trying to access MFD routes, redirect to admin dashboard
        if (isAdmin && (isMfdRoute || state.uri.path == '/dashboard')) {
          print('Router: Admin user trying to access MFD route, redirecting to admin dashboard');
          return '/mfd-admin-dashboard';
        }
      }
      
      // Check if user needs to complete profile setup (only for MFD users, NOT admins)
      if (isAuthenticated && !isProfileSetupRoute && !isAuthRoute && !isWelcomeRoute && isMfdRoute) {
        // Only check MFD profile completeness for non-admin users
        if (!isAdmin) {
          try {
            final supabaseService = ref.read(supabaseDataServiceProvider);
            final isProfileComplete = await supabaseService.isMfdProfileComplete();
            
            // If profile is not complete, redirect to profile setup
            if (!isProfileComplete) {
              print('Router: Profile incomplete, redirecting to profile setup');
              return '/mfd-profile-setup';
            }
          } catch (e) {
            print('Router: Error checking profile completeness: $e');
            // On error, allow access but log the issue
          }
        } else {
          print('Router: User is admin, skipping MFD profile completeness check');
        }
      }
      
      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const ShardulWrapper(child: SplashScreen()),
      ),
      // Mobile home (bottom navigation)
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const ShardulWrapper(child: MobileHomePage()),
      ),
      // Auth routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const SimpleAuthScreen(),
      ),
      GoRoute(
        path: '/mfd-profile-setup',
        name: 'mfd-profile-setup',
        builder: (context, state) => const MfdProfileSetupScreen(),
      ),
      GoRoute(
        path: '/mfd-profile',
        name: 'mfd-profile',
        builder: (context, state) => const MfdProfilePage(),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        builder: (context, state) {
          print('🎬 WELCOME ROUTE: Building welcome screen');
          print('🎬 WELCOME ROUTE: State path: ${state.uri.path}');
          return const WelcomeAnimationScreen();
        },
      ),

      // Admin routes
        GoRoute(
          path: '/mfd-admin-login',
          name: 'mfd-admin-login',
          builder: (context, state) => const AdminAuthScreen(),
        ),
        GoRoute(
          path: '/mfd-admin-dashboard',
          name: 'mfd-admin-dashboard',
          builder: (context, state) => UniversalOriginalWrapper.full(child: AdminDashboard()),
        ),
        GoRoute(
          path: '/mfd-admin-settings',
          name: 'mfd-admin-settings',
          builder: (context, state) => UniversalOriginalWrapper.full(child: AdminSettingsScreen()),
        ),

      // App routes
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) {
          return const DashboardScreen();
        },
      ),
      GoRoute(
        path: '/goal-identification',
        name: 'goal-identification',
        builder: (context, state) => const ShardulWrapper(child: GoalIdentificationScreen()),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const ShardulWrapper(child: SettingsScreen()),
      ),
      GoRoute(
        path: '/goal-identification/seed',
        name: 'seed-data',
        builder: (context, state) => UniversalOriginalWrapper.full(child: SeedDataScreen()),
      ),
      GoRoute(
        path: '/achievements',
        name: 'achievements',
        builder: (context, state) => UniversalOriginalWrapper.full(child: AchievementsPage()),
        routes: [
          GoRoute(
            path: 'missions',
            name: 'achievements-missions',
            builder: (context, state) => UniversalOriginalWrapper.full(child: AchievementsPage()),
          ),
          GoRoute(
            path: 'badges',
            name: 'achievements-badges',
            builder: (context, state) => UniversalOriginalWrapper.full(child: AchievementsPage()),
          ),
          GoRoute(
            path: 'history',
            name: 'achievements-history',
            builder: (context, state) => UniversalOriginalWrapper.full(child: AchievementsPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/broker/profile',
        name: 'broker-profile',
        builder: (context, state) => UniversalOriginalWrapper.full(child: BrokerProfileScreen()),
      ),
      // Notifications list (in-memory)
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const ShardulWrapper(child: NotificationsPage()),
      ),
      GoRoute(
        path: '/clients',
        name: 'clients',
        builder: (context, state) => const ShardulWrapper(child: ClientsScreen()),
      ),
        GoRoute(
          path: '/clients/duplicates',
          name: 'duplicate-management',
          builder: (context, state) => UniversalOriginalWrapper.full(child: DuplicateManagementScreen()),
        ),
        GoRoute(
          path: '/clients/comprehensive-import',
          name: 'comprehensive-import',
          builder: (context, state) => UniversalOriginalWrapper.full(child: ComprehensiveImportScreen()),
        ),
        GoRoute(
          path: '/goal-reminders',
          name: 'goal-reminders',
          builder: (context, state) => UniversalOriginalWrapper.full(child: GoalRemindersScreen()),
        ),
      GoRoute(
        path: '/clients/import',
        name: 'import-clients',
        builder: (context, state) => UniversalOriginalWrapper.full(child: ImportClientsScreen()),
      ),
      GoRoute(
        path: '/clients/new',
        name: 'new-client',
        builder: (context, state) => UniversalOriginalWrapper.full(child: AddClientScreen()),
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
          final returnRoute = state.uri.queryParameters['returnRoute'];
          return ShardulWrapper(
            child: ClientDetailScreen(
              clientId: clientId,
              returnRoute: returnRoute,
            ),
          );
        },
        routes: [
          GoRoute(
            path: 'goals',
            name: 'client-goals',
            builder: (context, state) {
              final clientId = state.pathParameters['id']!;
              return ShardulWrapper(
                child: GoalsScreen(clientId: clientId, embedded: false),
              );
            },
          ),
        ],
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
          final source = state.uri.queryParameters['source'];
          print('NCA Route: Source parameter = $source');
          print('NCA Route: Full URI = ${state.uri}');
          print('NCA Route: Query parameters = ${state.uri.queryParameters}');
          return ShardulWrapper(child: NcaScreen(source: source));
        },
      ),
      GoRoute(
        path: '/ebu',
        name: 'ebu',
        builder: (context, state) {
          // Force refresh of data when navigating directly to EBU screen
          final source = state.uri.queryParameters['source'];
          final returnRoute = state.uri.queryParameters['returnRoute'];
          final dateParam = state.uri.queryParameters['date'];
          
          DateTime? initialDate;
          if (dateParam != null) {
            try {
              initialDate = DateTime.parse(dateParam);
            } catch (e) {
              print('Error parsing date parameter: $e');
            }
          }
          
          print('EBU Route: Source parameter = $source');
          print('EBU Route: Return route = $returnRoute');
          print('EBU Route: Full URI = ${state.uri}');
          print('EBU Route: Query parameters = ${state.uri.queryParameters}');
          return ShardulWrapper(
            child: EbuScreen(
              source: source,
              initialDate: initialDate,
              returnRoute: returnRoute,
            ),
          );
        },
      ),
      GoRoute(
        path: '/broker-diary',
        name: 'broker-diary',
        builder: (context, state) {
          final brokerId = state.uri.queryParameters['brokerId'];
          final dateParam = state.uri.queryParameters['date'];
          final returnRoute = state.uri.queryParameters['returnRoute'];
          
          DateTime? initialDate;
          if (dateParam != null) {
            try {
              initialDate = DateTime.parse(dateParam);
            } catch (e) {
              print('Error parsing date parameter: $e');
            }
          }
          
          return BrokerDiaryDashboard(
            brokerId: brokerId,
            initialDate: initialDate,
            returnRoute: returnRoute,
          );
        },
      ),
      GoRoute(
        path: '/new-touchpoint',
        name: 'new-touchpoint',
        builder: (context, state) {
          final clientId = state.uri.queryParameters['clientId'];
          return NewTouchpointScreen(clientId: clientId);
        },
      ),
      GoRoute(
        path: '/opportunities',
        name: 'opportunities',
        builder: (context, state) => UniversalOriginalWrapper.full(child: OpportunitiesDashboardScreen()),
      ),
      GoRoute(
        path: '/calculators',
        name: 'calculators',
        builder: (context, state) => UniversalOriginalWrapper.full(child: FAQCalculatorsScreen()),
      ),
      GoRoute(
        path: '/mfd-goals',
        name: 'mfd-goals',
        builder: (context, state) => UniversalOriginalWrapper.full(child: const MfdGoalsScreen()),
      ),
      GoRoute(
        path: '/resources',
        name: 'resources',
        builder: (context, state) => UniversalOriginalWrapper.full(child: const ResourcesPage()),
      ),
      GoRoute(
        path: '/fund-bank',
        name: 'fund-bank',
        builder: (context, state) => const ShardulWrapper(child: FundBankScreen()),
        routes: [
          GoRoute(
            path: 'search',
            name: 'fund-search',
            builder: (context, state) {
              final category = state.uri.queryParameters['category'];
              return FundSearchScreen(initialCategory: category);
            },
          ),
          GoRoute(
            path: ':schemeCode',
            name: 'fund-detail',
            builder: (context, state) {
              final schemeCode = state.pathParameters['schemeCode']!;
              return FundDetailScreen(schemeCode: schemeCode);
            },
            routes: [
              GoRoute(
                path: 'sip-calculator',
                name: 'fund-sip-calculator',
                builder: (context, state) {
                  final schemeCode = state.pathParameters['schemeCode']!;
                  return SipCalculatorScreen(schemeCode: schemeCode);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/calendar',
        name: 'calendar',
        builder: (context, state) => UniversalOriginalWrapper.full(child: const ActivityCalendarPage()),
      ),
      GoRoute(
        path: '/goals/calculators/las',
        name: 'las-calculator',
        builder: (context, state) {
          final clientId = state.uri.queryParameters['clientId'];
          return UniversalOriginalWrapper.full(
            child: LasPage(clientId: clientId),
          );
        },
      ),
      GoRoute(
        path: '/market-news',
        name: 'market-news',
        builder: (context, state) => const MarketNewsPage(),
      ),
      // Shardul AI Workdesk
      GoRoute(
        path: '/workdesk',
        name: 'workdesk',
        builder: (context, state) => const WorkdeskScreen(),
      ),
      // Shardul AI Assistant Screen
      GoRoute(
        path: '/shardul',
        name: 'shardul-assistant',
        builder: (context, state) => const ShardulAssistantScreen(),
      ),
      // Diary Notes Digitizer
      GoRoute(
        path: '/diary-digitizer',
        name: 'diary-digitizer',
        builder: (context, state) => const ShardulWrapper(child: DiaryDigitizerScreen()),
      ),
      // Client Segments / Prospecting
      GoRoute(
        path: '/client-segments',
        name: 'client-segments',
        builder: (context, state) => const ShardulWrapper(child: ClientSegmentsScreen()),
      ),
      // AMC Meeting Recorder
      GoRoute(
        path: '/amc-meetings',
        name: 'amc-meetings',
        builder: (context, state) => const ShardulWrapper(child: AmcMeetingsScreen()),
      ),
      GoRoute(
        path: '/amc-meetings/new',
        name: 'amc-meetings-new',
        builder: (context, state) => const ShardulWrapper(child: CreateMeetingScreen()),
      ),
      GoRoute(
        path: '/amc-meetings/:id',
        name: 'amc-meetings-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ShardulWrapper(child: MeetingDetailScreen(meetingId: id));
        },
      ),
      // MFD Community Forum
      GoRoute(
        path: '/community',
        name: 'community',
        builder: (context, state) => const CommunityHomeScreen(),
      ),
      // WhatsApp Onboarding
      GoRoute(
        path: '/wa-onboarding',
        name: 'wa-onboarding',
        builder: (context, state) => const WaOnboardingScreen(),
      ),
      // Documents - KYC, Cheques, SIP Renewals
      GoRoute(
        path: '/documents',
        name: 'documents',
        builder: (context, state) {
          final tabParam = state.uri.queryParameters['tab'];
          int initialTab = 0;
          if (tabParam == 'cheques') initialTab = 1;
          if (tabParam == 'sip-renewals') initialTab = 2;
          return ShardulWrapper(child: DocumentsScreen(initialTab: initialTab));
        },
      ),
      // Voice Journal - Quick voice diary
      GoRoute(
        path: '/voice-journal',
        name: 'voice-journal',
        builder: (context, state) => const ShardulWrapper(child: VoiceJournalScreen()),
      ),
      // Daily Updates - Everyday metrics and insights
      GoRoute(
        path: '/daily-updates',
        name: 'daily-updates',
        builder: (context, state) => const ShardulWrapper(child: DailyUpdatesScreen()),
      ),
      // Rewards & Perks - Gamification system
      GoRoute(
        path: '/rewards',
        name: 'rewards',
        builder: (context, state) => const ShardulWrapper(child: RewardsScreen()),
      ),
      // Smart WhatsApp - Drafts, SOPs, Proposals
      GoRoute(
        path: '/smart-whatsapp',
        name: 'smart-whatsapp',
        builder: (context, state) => const ShardulWrapper(child: SmartWhatsAppScreen()),
      ),
      // Growth Analysis - Segmented analysis & opportunity finder
      GoRoute(
        path: '/growth-analysis',
        name: 'growth-analysis',
        builder: (context, state) => const ShardulWrapper(child: GrowthAnalysisScreen()),
      ),
      // Folio Reconciliation
      GoRoute(
        path: '/folio-reconciliation',
        name: 'folio-reconciliation',
        builder: (context, state) => const ShardulWrapper(child: FolioReconciliationScreen()),
      ),
      // Client Stories - Animated engagement
      GoRoute(
        path: '/client-stories',
        name: 'client-stories',
        builder: (context, state) {
          final clientId = state.uri.queryParameters['clientId'];
          return ClientStoriesScreen(clientId: clientId);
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
              onPressed: () => launchUrl(emailUri, mode: LaunchMode.platformDefault),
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

        return narrow ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: left), const SizedBox(height: 8), actionsNarrow]) : Row(children: [...left, actionsWide]);
      }),
    );
  }

  IconData _iconForType(_MessageType t) {
    switch (t) {
      case _MessageType.birthday:
        return Icons.cake;
      case _MessageType.reachout:
        return Icons.message_outlined;
      case _MessageType.celebrate:
        return Icons.celebration;
      case _MessageType.encourage:
        return Icons.lightbulb;
    }
  }

  Color _colorForType(_MessageType t) {
    switch (t) {
      case _MessageType.birthday:
        return Colors.pink;
      case _MessageType.reachout:
        return Colors.blue;
      case _MessageType.celebrate:
        return Colors.green;
      case _MessageType.encourage:
        return Colors.orange;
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

