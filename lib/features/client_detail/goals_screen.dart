import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/firestore_service.dart';
import '../../shared/timeline_infographic.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  final String clientId;
  final bool embedded;

  const GoalsScreen({
    super.key,
    required this.clientId,
    this.embedded = false,
  });

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  @override
  Widget build(BuildContext context) {
    final goalsAsync = ref.watch(clientGoalsProvider(widget.clientId));
    final client = ref.watch(selectedClientProvider(widget.clientId));

    final content = goalsAsync.when(
        data: (goals) {
          // Filter to only high-priority consumer goals (no technical)
          final filtered = goals.where((g) =>
              g.type == GoalType.retirement ||
              g.type == GoalType.education ||
              g.type == GoalType.car ||
              g.type == GoalType.house ||
              g.type == GoalType.marriage ||
              g.type == GoalType.vacation).toList();

          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.flag,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No goals yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add financial goals for this client',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddGoalDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Goal'),
                  ),
                ],
              ),
            );
          }

          // Sort goals by target date
          final sortedGoals = List<Goal>.from(filtered)
            ..sort((a, b) => a.targetDate.compareTo(b.targetDate));

          return Column(
            children: [
              // Infographic horizontal timeline (multi-row responsive)
              _buildInfographicTimeline(sortedGoals, client),
              const SizedBox(height: 8),
              // Progress summary card (reduced padding)
              _buildProgressSummaryCard(sortedGoals),
              
              // Goals list
              ListView.builder(
                itemCount: sortedGoals.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemBuilder: (context, index) {
                  final goal = sortedGoals[index];
                  return _buildGoalCard(goal);
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading goals: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(clientGoalsProvider(widget.clientId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );

    final body = SingleChildScrollView(child: content);

    if (widget.embedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Goals'),
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        heroTag: 'goalsFab_${widget.clientId}',
        onPressed: () => _showAddGoalDialog(context),
        child: const Icon(Icons.add),
        tooltip: 'Add Goal',
      ),
    );
  }

  Widget _buildCompactTimeline(List<Goal> goals, Client? client) {
    // Backwards-compatible builder kept; not used in current UI
    // Compose unified flow items from goals and client events (incl. birthday)
    final flowItems = <_FlowItem>[];

    for (final g in goals) {
      if (g.type == GoalType.education && (g.milestones?.isNotEmpty ?? false)) {
        for (final m in g.milestones!) {
          flowItems.add(_FlowItem(
            date: m.date,
            title: g.name,
            subtitle: '${m.label} • ₹${NumberFormat('#,##,###').format(m.amountNeeded)}',
            color: _getGoalTypeColor(g.type),
            icon: _getGoalTypeIcon(g.type),
          ));
        }
      } else {
        flowItems.add(_FlowItem(
          date: g.targetDate,
          title: g.name,
          subtitle: 'Target • ₹${NumberFormat('#,##,###').format(g.targetAmount)}',
          color: _getGoalTypeColor(g.type),
          icon: _getGoalTypeIcon(g.type),
        ));
      }
    }

    // Add birthday from dateOfBirth and merge any structured client.events
    if (client?.dateOfBirth != null) {
      final dob = client!.dateOfBirth!;
      flowItems.add(_FlowItem(
        date: dob,
        title: 'Birthday',
        subtitle: DateFormat('MMM yyyy').format(dob),
        color: Colors.pink,
        icon: Icons.cake,
      ));
    }

    // Merge client.events if present
    if (client?.events.isNotEmpty ?? false) {
      for (final e in client!.events) {
        final eventDate = _parseEventDate(e.date);
        if (eventDate == null) continue;
        final evColor = _getEventTypeColor(e.type);
        final evIcon = _getEventTypeIcon(e.type);
        final evLabel = _getEventTypeLabel(e.type);
        flowItems.add(_FlowItem(
          date: eventDate,
          title: evLabel,
          subtitle: e.description,
          color: evColor,
          icon: evIcon,
        ));
      }
    }

    // Sort chronological
    flowItems.sort((a, b) => a.date.compareTo(b.date));

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Timeline',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 6),
            _buildFlowTimeline(flowItems),
          ],
        ),
      ),
    );
  }

  Widget _buildInfographicTimeline(List<Goal> goals, Client? client) {
    final items = <InfographicTimelineItem>[];

    // Map goals and milestones
    for (final g in goals) {
      if (g.type == GoalType.education && (g.milestones?.isNotEmpty ?? false)) {
        for (final m in g.milestones!) {
          items.add(InfographicTimelineItem(
            date: m.date,
            title: g.name,
            description: '${m.label} • ₹${NumberFormat('#,##,###').format(m.amountNeeded)}',
            icon: _getGoalTypeIcon(g.type),
            color: _getGoalTypeColor(g.type),
          ));
        }
      } else {
        items.add(InfographicTimelineItem(
          date: g.targetDate,
          title: g.name,
          description: 'Target • ₹${NumberFormat('#,##,###').format(g.targetAmount)}',
          icon: _getGoalTypeIcon(g.type),
          color: _getGoalTypeColor(g.type),
        ));
      }
    }

    // Birthday and events
    if (client?.dateOfBirth != null) {
      final dob = client!.dateOfBirth!;
      items.add(InfographicTimelineItem(
        date: dob,
        title: 'Birthday',
        description: DateFormat('MMM yyyy').format(dob),
        icon: Icons.cake,
        color: Colors.pink,
      ));
    }
    if (client?.events.isNotEmpty ?? false) {
      for (final e in client!.events) {
        final d = _parseEventDate(e.date);
        if (d == null) continue;
        items.add(InfographicTimelineItem(
          date: d,
          title: _getEventTypeLabel(e.type),
          description: e.description,
          icon: _getEventTypeIcon(e.type),
          color: _getEventTypeColor(e.type),
        ));
      }
    }

    items.sort((a, b) => a.date.compareTo(b.date));

    return InfographicTimeline(
      items: items,
      title: 'Timeline',
    );
  }

  DateTime? _parseEventDate(String s) {
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  // Reuse event color/icon/label mappings consistent with shared timeline
  Color _getEventTypeColor(EventType type) {
    switch (type) {
      case EventType.birthday:
        return Colors.blue;
      case EventType.turned50:
        return Colors.orange;
      case EventType.newChild:
        return Colors.pink;
      case EventType.premiumDue:
        return Colors.red;
      case EventType.jobChange:
        return Colors.green;
      case EventType.marriage:
        return Colors.purple;
      case EventType.retirement:
        return Colors.brown;
      case EventType.education:
        return Colors.indigo;
      case EventType.property:
        return Colors.teal;
      case EventType.travel:
        return Colors.amber;
      case EventType.medical:
        return Colors.redAccent;
      case EventType.investment:
        return Colors.green;
      case EventType.insurance:
        return Colors.blueAccent;
      case EventType.birth:
        return Colors.lightBlue;
      case EventType.graduation:
        return Colors.indigoAccent;
      case EventType.firstJob:
        return Colors.lightGreen;
      case EventType.childBirth:
        return Colors.pinkAccent;
      case EventType.homePurchase:
        return Colors.tealAccent;
      case EventType.insurancePurchase:
        return Colors.lightBlueAccent;
      case EventType.majorIllness:
        return Colors.red.shade300;
      case EventType.other:
        return Colors.grey;
    }
  }

  IconData _getEventTypeIcon(EventType type) {
    switch (type) {
      case EventType.birthday:
        return Icons.cake;
      case EventType.turned50:
        return Icons.celebration;
      case EventType.newChild:
        return Icons.child_care;
      case EventType.premiumDue:
        return Icons.payment;
      case EventType.jobChange:
        return Icons.work;
      case EventType.marriage:
        return Icons.favorite;
      case EventType.retirement:
        return Icons.beach_access;
      case EventType.birth:
        return Icons.child_friendly;
      case EventType.graduation:
        return Icons.school;
      case EventType.firstJob:
        return Icons.work_outline;
      case EventType.childBirth:
        return Icons.family_restroom;
      case EventType.homePurchase:
        return Icons.home;
      case EventType.insurancePurchase:
        return Icons.security;
      case EventType.majorIllness:
        return Icons.healing;
      case EventType.education:
        return Icons.school;
      case EventType.property:
        return Icons.home;
      case EventType.travel:
        return Icons.flight;
      case EventType.medical:
        return Icons.medical_services;
      case EventType.investment:
        return Icons.trending_up;
      case EventType.insurance:
        return Icons.security;
      case EventType.other:
        return Icons.event;
    }
  }

  String _getEventTypeLabel(EventType type) {
    switch (type) {
      case EventType.birthday:
        return 'Birthday';
      case EventType.turned50:
        return 'Milestone';
      case EventType.newChild:
        return 'New Child';
      case EventType.premiumDue:
        return 'Premium Due';
      case EventType.jobChange:
        return 'Job Change';
      case EventType.marriage:
        return 'Marriage';
      case EventType.retirement:
        return 'Retirement';
      case EventType.education:
        return 'Education';
      case EventType.property:
        return 'Property';
      case EventType.travel:
        return 'Travel';
      case EventType.medical:
        return 'Medical';
      case EventType.investment:
        return 'Investment';
      case EventType.insurance:
        return 'Insurance';
      case EventType.birth:
        return 'Birth';
      case EventType.graduation:
        return 'Graduation';
      case EventType.firstJob:
        return 'First Job';
      case EventType.childBirth:
        return 'Child Birth';
      case EventType.homePurchase:
        return 'Home Purchase';
      case EventType.insurancePurchase:
        return 'Insurance Purchase';
      case EventType.majorIllness:
        return 'Major Illness';
      case EventType.other:
        return 'Event';
    }
  }

  Widget _buildFlowTimeline(List<_FlowItem> items) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('No timeline items')),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < items.length; i++)
          _buildFlowRow(items[i], isFirst: i == 0, isLast: i == items.length - 1),
      ],
    );
  }

  Widget _buildFlowRow(_FlowItem item, {required bool isFirst, required bool isLast}) {
    final lineColor = Colors.grey.withOpacity(0.25);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Axis with icon node
          Column(
            children: [
              if (!isFirst)
                Expanded(child: Container(width: 1.5, color: lineColor)),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: item.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).cardColor, width: 1.5),
                  boxShadow: [
                    BoxShadow(color: item.color.withOpacity(0.28), blurRadius: 4, spreadRadius: 0.5, offset: const Offset(0, 1)),
                  ],
                ),
                child: Icon(item.icon, size: 10, color: Colors.white),
              ),
              if (!isLast)
                Expanded(child: Container(width: 1.5, color: lineColor)),
            ],
          ),
          const SizedBox(width: 10),
          // Content card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.black.withOpacity(0.05)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 1)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: item.color),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          DateFormat('MMM yyyy').format(item.date),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: Theme.of(context).colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  

  Widget _buildTimelineSection({required String title, required List<String> entries, required Color color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 6, height: 6, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                ...entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(e, style: const TextStyle(color: Colors.black87)),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSummaryCard(List<Goal> goals) {
    // Calculate total target amount and current progress
    double totalTargetAmount = 0;
    double totalCurrentAmount = 0;
    
    for (final goal in goals) {
      totalTargetAmount += goal.targetAmount;
      totalCurrentAmount += goal.currentAmount ?? 0;
    }
    
    final double progressPercentage = totalTargetAmount > 0
        ? ((totalCurrentAmount / totalTargetAmount * 100).clamp(0, 100)).toDouble()
        : 0.0;
    
    // Format currency values
    final currencyFormat = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
      locale: 'en_IN',
    );
    
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goals Progress',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        currencyFormat.format(totalTargetAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        currencyFormat.format(totalCurrentAmount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      Text(
                        '${progressPercentage.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _getProgressColor(progressPercentage),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressPercentage / 100,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getProgressColor(progressPercentage),
                ),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    // Calculate progress percentage
    final double progressPercentage = goal.targetAmount > 0 && goal.currentAmount != null
        ? (((goal.currentAmount! / goal.targetAmount) * 100).clamp(0, 100)).toDouble()
        : 0.0;
    
    // Calculate time remaining
    final daysRemaining = goal.targetDate.difference(DateTime.now()).inDays;
    final yearsRemaining = daysRemaining / 365;
    
    // Format time remaining text
    String timeRemainingText;
    if (daysRemaining < 0) {
      timeRemainingText = 'Overdue';
    } else if (daysRemaining < 30) {
      timeRemainingText = '$daysRemaining days left';
    } else if (daysRemaining < 365) {
      final months = (daysRemaining / 30).round();
      timeRemainingText = '$months months left';
    } else {
      timeRemainingText = '${yearsRemaining.toStringAsFixed(1)} years left';
    }
    
    // Format currency values
    final currencyFormat = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 0,
      locale: 'en_IN',
    );
    
    // Get goal type icon
    IconData goalIcon = _getGoalTypeIcon(goal.type);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      child: InkWell(
        onTap: () => _showEditGoalDialog(context, goal),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _getGoalTypeColor(goal.type).withOpacity(0.2),
                    child: Icon(
                      goalIcon,
                      color: _getGoalTypeColor(goal.type),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          goal.type.name.toUpperCase(),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: _getGoalTypeColor(goal.type),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _showDeleteGoalDialog(context, goal),
                    color: Colors.red,
                    tooltip: 'Delete Goal',
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'map') {
                        await _showGoalMappingDialog(context, goal);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'map',
                        child: Row(
                          children: [
                            Icon(Icons.share_arrival_time),
                            SizedBox(width: 8),
                            Text('Map Investments'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Target date and amount
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Target Date',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              DateFormat('dd MMM yyyy').format(goal.targetDate),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Target Amount',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance_wallet,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              currencyFormat.format(goal.targetAmount),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Progress bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progress: ${progressPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getProgressColor(progressPercentage),
                        ),
                      ),
                      Text(
                        timeRemainingText,
                        style: TextStyle(
                          color: daysRemaining < 0 ? Colors.red : Colors.grey[600],
                          fontWeight: daysRemaining < 0 ? FontWeight.bold : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                   ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progressPercentage / 100,
                      backgroundColor: Colors.grey[200],
                 valueColor: AlwaysStoppedAnimation<Color>(
                   _getProgressColor(progressPercentage),
                 ),
                      minHeight: 6,
                    ),
                  ),
                  if (goal.notes != null && goal.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      goal.notes!,
                      style: TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getProgressColor(double percentage) {
    if (percentage < 25) {
      return Colors.red;
    } else if (percentage < 50) {
      return Colors.orange;
    } else if (percentage < 75) {
      return Colors.amber;
    } else {
      return Colors.green;
    }
  }

  IconData _getGoalTypeIcon(GoalType type) {
    switch (type) {
      case GoalType.retirement:
        return Icons.beach_access;
      case GoalType.education:
        return Icons.school;
      case GoalType.house:
        return Icons.home;
      case GoalType.car:
        return Icons.directions_car;
      case GoalType.vacation:
        return Icons.flight;
      case GoalType.marriage:
        return Icons.favorite;
      case GoalType.other:
        return Icons.flag;
    }
  }

  Color _getGoalTypeColor(GoalType type) {
    switch (type) {
      case GoalType.retirement:
        return Colors.blue;
      case GoalType.education:
        return Colors.purple;
      case GoalType.house:
        return Colors.green;
      case GoalType.car:
        return Colors.red;
      case GoalType.vacation:
        return Colors.amber;
      case GoalType.marriage:
        return Colors.pink;
      case GoalType.other:
        return Colors.grey;
    }
  }

  Future<void> _showGoalMappingDialog(BuildContext context, Goal goal) async {
    final allocations = <Map<String, dynamic>>[];
    final formKey = GlobalKey<FormState>();
    final schemeController = TextEditingController();
    final amountController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Map Investments to "${goal.name}"'),
              content: Form(
                key: formKey,
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: schemeController,
                              decoration: const InputDecoration(
                                labelText: 'Scheme / Source',
                                border: OutlineInputBorder(),
                              ),
                              validator: (v) => (v == null || v.isEmpty) ? 'Enter scheme' : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: amountController,
                              decoration: const InputDecoration(
                                labelText: 'Amount',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                              validator: (v) => (v == null || double.tryParse(v) == null) ? 'Enter amount' : null,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              if (formKey.currentState!.validate()) {
                                setState(() {
                                  allocations.add({
                                    'scheme': schemeController.text,
                                    'amount': double.parse(amountController.text),
                                  });
                                  schemeController.clear();
                                  amountController.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (allocations.isEmpty)
                        const Text('No allocations yet. Add one above.')
                      else
                        SizedBox(
                          height: 180,
                          child: ListView.builder(
                            itemCount: allocations.length,
                            itemBuilder: (context, index) {
                              final a = allocations[index];
                              return ListTile(
                                dense: true,
                                title: Text(a['scheme'] as String),
                                trailing: Text('₹${(a['amount'] as double).toStringAsFixed(0)}'),
                                leading: const Icon(Icons.label),
                                onLongPress: () {
                                  setState(() {
                                    allocations.removeAt(index);
                                  });
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Goal mapping saved (mock).')),
                    );
                  },
                  child: const Text('Save Mapping'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showAddGoalDialog(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final targetAmountController = TextEditingController();
    final currentAmountController = TextEditingController();
    final notesController = TextEditingController();
    
    GoalType selectedType = GoalType.retirement;
    DateTime selectedDate = DateTime.now().add(const Duration(days: 365 * 5)); // Default to 5 years from now
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add New Goal'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Goal name
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Goal Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a goal name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Goal type
                      DropdownButtonFormField<GoalType>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Goal Type',
                          border: OutlineInputBorder(),
                        ),
                        items: GoalType.values.map((type) {
                          return DropdownMenuItem<GoalType>(
                            value: type,
                            child: Text(type.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedType = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Target date
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Target Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Target amount
                      TextFormField(
                        controller: targetAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Target Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter target amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Current amount
                      TextFormField(
                        controller: currentAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Current Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      
                      // Notes
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      
                      try {
                        final firestoreService = ref.read(firestoreServiceProvider);
                        
                        final goal = Goal(
                          id: '', // Will be assigned by Firestore
                          name: nameController.text,
                          type: selectedType,
                          targetDate: selectedDate,
                          targetAmount: double.parse(targetAmountController.text),
                          currentAmount: currentAmountController.text.isNotEmpty
                              ? double.parse(currentAmountController.text)
                              : 0,
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );
                        
                        await firestoreService.addGoal(widget.clientId, goal);
                        
                        // Refresh goals list
                        ref.refresh(clientGoalsProvider(widget.clientId));
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Goal added successfully')),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error adding goal: $e')),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Add Goal'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditGoalDialog(BuildContext context, Goal goal) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: goal.name);
    final targetAmountController = TextEditingController(text: goal.targetAmount.toString());
    final currentAmountController = TextEditingController(
      text: goal.currentAmount?.toString() ?? '',
    );
    final notesController = TextEditingController(text: goal.notes ?? '');
    
    GoalType selectedType = goal.type;
    DateTime selectedDate = goal.targetDate;
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Goal'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Goal name
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Goal Name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a goal name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Goal type
                      DropdownButtonFormField<GoalType>(
                        value: selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Goal Type',
                          border: OutlineInputBorder(),
                        ),
                        items: GoalType.values.map((type) {
                          return DropdownMenuItem<GoalType>(
                            value: type,
                            child: Text(type.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedType = value;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Target date
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Target Date',
                            border: OutlineInputBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // Target amount
                      TextFormField(
                        controller: targetAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Target Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter target amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Current amount
                      TextFormField(
                        controller: currentAmountController,
                        decoration: const InputDecoration(
                          labelText: 'Current Amount',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      
                      // Notes
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(context);
                      
                      try {
                        final firestoreService = ref.read(firestoreServiceProvider);
                        
                        final updatedGoal = Goal(
                          id: goal.id,
                          name: nameController.text,
                          type: selectedType,
                          targetDate: selectedDate,
                          targetAmount: double.parse(targetAmountController.text),
                          currentAmount: currentAmountController.text.isNotEmpty
                              ? double.parse(currentAmountController.text)
                              : 0,
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );
                        
                        await firestoreService.updateGoal(updatedGoal);
                        
                        // Refresh goals list
                        ref.refresh(clientGoalsProvider(widget.clientId));
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Goal updated successfully')),
                          );
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Error updating goal: $e')),
                          );
                        }
                      }
                    }
                  },
                  child: const Text('Update Goal'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showDeleteGoalDialog(BuildContext context, Goal goal) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Goal'),
          content: Text('Are you sure you want to delete the goal "${goal.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                
                try {
                  final firestoreService = ref.read(firestoreServiceProvider);
                  await firestoreService.deleteGoal(goal.id);
                  
                  // Refresh goals list
                  ref.refresh(clientGoalsProvider(widget.clientId));
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Goal deleted successfully')),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error deleting goal: $e')),
                    );
                  }
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }
}

class _FlowItem {
  final DateTime date;
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  _FlowItem({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });
}