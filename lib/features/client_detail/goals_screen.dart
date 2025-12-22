import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/section_card.dart';
import '../../shared/timeline_infographic.dart';
import '../../shared/uppercase_text_formatter.dart';
import 'widgets/lifeline_card.dart';


class GoalsScreen extends ConsumerStatefulWidget {
  final String clientId;
  final bool embedded;
  final String? heroTagSuffix;

  const GoalsScreen({
    super.key,
    required this.clientId,
    this.embedded = false,
    this.heroTagSuffix,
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

          // Sort goals by target date
          final sortedGoals = List<Goal>.from(filtered)
            ..sort((a, b) => a.targetDate.compareTo(b.targetDate));

          return Column(
            children: [
              // Lifeline Card - Always visible at the top
              LifelineCard(clientId: widget.clientId),
              
              // Infographic horizontal timeline (multi-row responsive) - ALWAYS SHOWN
              _buildInfographicTimeline(sortedGoals, client),
              const SizedBox(height: 8),
              
              if (filtered.isEmpty)
                // Empty state when no goals
                Center(
              child: Container(
                padding: const EdgeInsets.all(48),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: const Icon(
                        Icons.flag,
                        size: 64,
                        color: Color(0xFFFF6B35),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No goals yet',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Add financial goals for this client',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () => _showAddGoalDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6B35),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Goal'),
                    ),
                  ],
                ),
              ),
                )
              else ...[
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

    if (widget.embedded) {
      final heroTag = widget.heroTagSuffix != null
          ? 'embeddedGoalsFab_${widget.clientId}_${widget.heroTagSuffix}'
          : 'embeddedGoalsFab_${widget.clientId}';
      
      return Stack(
        children: [
          body,
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              heroTag: heroTag,
              onPressed: () => _showAddGoalDialog(context),
              backgroundColor: const Color(0xFFFF6B35),
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
              tooltip: 'Add New Goal',
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
            ),
            title: const Text('Financial Goals'),
          ),
          body: body,
          floatingActionButton: FloatingActionButton(
            heroTag: 'goalsFab_${widget.clientId}',
            onPressed: () => _showAddGoalDialog(context),
            child: const Icon(Icons.add),
            tooltip: 'Add Goal',
          ),
        ),
        

      ],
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

    // Always calculate birthday date - use defaults if not available
    DateTime birthdayDate;
    if (client?.dateOfBirth != null) {
      birthdayDate = client!.dateOfBirth!;
    } else if (client?.age != null) {
      // Calculate birthday from age if dateOfBirth is not available
      final currentYear = DateTime.now().year;
      final birthYear = currentYear - client!.age;
      birthdayDate = DateTime(birthYear, 1, 1); // Use January 1st as default
    } else {
      // Default: assume age 30 if no age or DOB available
      final currentYear = DateTime.now().year;
      birthdayDate = DateTime(currentYear - 30, 1, 1);
    }
    
    // Always add Birth marker
      items.add(InfographicTimelineItem(
        date: birthdayDate,
      title: 'Birth',
        description: DateFormat('MMM yyyy').format(birthdayDate),
        icon: Icons.cake,
        color: Colors.pink,
      ));

    // Always add retirement age marker (editable if client exists)
    final retirementAge = client?.retirementAge ?? 60;
    final retirementDate = DateTime(
      birthdayDate.year + retirementAge,
      birthdayDate.month,
      birthdayDate.day,
    );
    
    items.add(InfographicTimelineItem(
      date: retirementDate,
      title: 'Retirement Age',
      description: 'Age $retirementAge',
      icon: Icons.work_off,
      color: Colors.orange,
      onTap: client != null ? () => _showEditRetirementAgeDialog(context, client) : null,
    ));

    // Group education goals by timeline_group
    final groupedEducationGoals = <String, List<Goal>>{};
    final ungroupedGoals = <Goal>[];
    
    for (final g in goals) {
      // Check if it's a grouped education goal
      if (g.timelineGroup != null && g.timelineGroup!.isNotEmpty && g.parentGoal != null) {
        groupedEducationGoals.putIfAbsent(g.timelineGroup!, () => []).add(g);
      } else {
        ungroupedGoals.add(g);
      }
    }
    
    // Add grouped education goals as separate pins with icons
    for (final group in groupedEducationGoals.values) {
      // Sort by target year or target date
      group.sort((a, b) => (a.targetYear ?? a.targetDate.year).compareTo(b.targetYear ?? b.targetDate.year));
      
      for (final g in group) {
        // Get stage color based on stage name
        Color stageColor = _getGoalTypeColor(g.type);
        if (g.stage != null) {
          if (g.stage!.contains('8th') || g.stage!.contains('10th')) {
            stageColor = const Color(0xFFFFC107); // Amber/Yellow
          } else if (g.stage!.contains('11th') || g.stage!.contains('12th')) {
            stageColor = const Color(0xFFFF7043); // Deep Orange
          } else if (g.stage!.contains('Graduation') && !g.stage!.contains('Post')) {
            stageColor = const Color(0xFF42A5F5); // Blue
          } else if (g.stage!.contains('Post')) {
            stageColor = const Color(0xFF8E24AA); // Purple
          }
        }
        
        // Create description with SIP and age range
        String description = 'Target • ₹${NumberFormat('#,##,###').format(g.targetAmount)}';
        if (g.monthlySip != null) {
          description += ' | SIP ₹${NumberFormat('#,##,###').format(g.monthlySip)}';
        }
        if (g.targetAgeRange != null) {
          description += ' | Age ${g.targetAgeRange}';
        }
        
        items.add(InfographicTimelineItem(
          date: g.targetDate,
          title: g.name,
          description: description,
          icon: _getGoalTypeIcon(g.type),
          color: stageColor,
          iconString: g.icon, // Pass emoji icon if available
          onTap: () => _showGoalDetails(g, client),
        ));
      }
    }
    
    // Map ungrouped goals and milestones with distinct styling for same-year goals
    final goalsByYear = <int, List<Goal>>{};
    for (final g in ungroupedGoals) {
      final year = g.targetDate.year;
      goalsByYear.putIfAbsent(year, () => []).add(g);
    }

    for (final g in ungroupedGoals) {
      if (g.type == GoalType.education && (g.milestones?.isNotEmpty ?? false)) {
        for (final m in g.milestones!) {
          items.add(InfographicTimelineItem(
            date: m.date,
            title: g.name,
            description: '${m.label} • ₹${NumberFormat('#,##,###').format(m.amountNeeded)}',
            icon: _getGoalTypeIcon(g.type),
            color: _getGoalTypeColor(g.type),
            onTap: () => _showGoalDetails(g, client),
          ));
        }
      } else {
        // Make goals distinct when multiple goals exist in same year
        final yearGoals = goalsByYear[g.targetDate.year] ?? [];
        final goalIndex = yearGoals.indexOf(g);
        final isMultipleInYear = yearGoals.length > 1;
        
        String distinctTitle = g.name;
        Color distinctColor = _getGoalTypeColor(g.type);
        
        if (isMultipleInYear) {
          // Add numbering or different styling for same-year goals
          distinctTitle = '${g.name} (${goalIndex + 1})';
          distinctColor = _getDistinctGoalColor(g.type, goalIndex);
        }
        
        items.add(InfographicTimelineItem(
          date: g.targetDate,
          title: distinctTitle,
          description: 'Target • ₹${NumberFormat('#,##,###').format(g.targetAmount)}',
          icon: _getGoalTypeIcon(g.type),
          color: distinctColor,
          iconString: g.icon,
          onTap: () => _showGoalDetails(g, client),
        ));
      }
    }

    // Add other events (excluding birthday since it's already added first)
    if (client?.events.isNotEmpty ?? false) {
      for (final e in client!.events) {
        // Skip birthday events since we already added the dateOfBirth
        if (e.type.name.toLowerCase().contains('birthday') || 
            e.type.name.toLowerCase().contains('birth')) {
          continue;
        }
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

    // Always add 100 years marker at the end
    final hundredYearsDate = DateTime(
      birthdayDate.year + 100,
      birthdayDate.month,
      birthdayDate.day,
    );
    items.add(InfographicTimelineItem(
      date: hundredYearsDate,
      title: '100 Years',
      description: 'Century milestone',
      icon: Icons.celebration,
      color: Colors.purple,
    ));

    // Sort items by date with special handling for fixed markers
    items.sort((a, b) {
      // Fixed markers priority: Birth (1) → Retirement (2) → Goals/Events → 100 Years (3)
      final aIsBirth = a.title.toLowerCase() == 'birth';
      final bIsBirth = b.title.toLowerCase() == 'birth';
      final aIsRetirement = a.title.toLowerCase().contains('retirement');
      final bIsRetirement = b.title.toLowerCase().contains('retirement');
      final aIs100Years = a.title.toLowerCase().contains('100');
      final bIs100Years = b.title.toLowerCase().contains('100');
      
      // Birth always first
      if (aIsBirth && !bIsBirth) return -1;
      if (!aIsBirth && bIsBirth) return 1;
      
      // 100 Years always last
      if (aIs100Years && !bIs100Years) return 1;
      if (!aIs100Years && bIs100Years) return -1;
      
      // Retirement comes after birth but before goals
      if (aIsRetirement && !bIsRetirement && !bIsBirth) return -1;
      if (!aIsRetirement && bIsRetirement && !aIsBirth) return 1;
      
      // Otherwise, sort by date
      return a.date.compareTo(b.date);
    });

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
    
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showEditGoalDialog(context, goal),
            borderRadius: BorderRadius.circular(12),
            hoverColor: _getGoalTypeColor(goal.type).withOpacity(0.05),
            splashColor: _getGoalTypeColor(goal.type).withOpacity(0.1),
            highlightColor: _getGoalTypeColor(goal.type).withOpacity(0.05),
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

  // Get distinct colors for multiple goals in same year
  Color _getDistinctGoalColor(GoalType type, int index) {
    final shadeVariations = [
      Colors.blue.shade300,
      Colors.blue.shade500,
      Colors.blue.shade700,
      Colors.blue.shade900,
      Colors.green.shade300,
      Colors.green.shade500,
      Colors.green.shade700,
      Colors.orange.shade300,
      Colors.orange.shade500,
      Colors.orange.shade700,
      Colors.purple.shade300,
      Colors.purple.shade500,
      Colors.purple.shade700,
      Colors.red.shade300,
      Colors.red.shade500,
      Colors.red.shade700,
      Colors.teal.shade300,
      Colors.teal.shade500,
      Colors.teal.shade700,
      Colors.indigo.shade300,
      Colors.indigo.shade500,
      Colors.indigo.shade700,
      Colors.amber.shade300,
      Colors.amber.shade500,
      Colors.amber.shade700,
      Colors.pink.shade300,
      Colors.pink.shade500,
      Colors.pink.shade700,
    ];
    
    return shadeVariations[index % shadeVariations.length];
  }

  // Show goal details dialog
  void _showGoalDetails(Goal goal, Client? client) {
    final currentDate = DateTime.now();
    final daysRemaining = goal.targetDate.difference(currentDate).inDays;
    final yearsRemaining = daysRemaining / 365.25;
    final monthsRemaining = yearsRemaining * 12;
    
    // Calculate progress if current amount is available
    final currentAmount = goal.currentAmount ?? 0;
    final targetAmount = goal.targetAmount;
    final progressPercentage = targetAmount > 0 ? (currentAmount / targetAmount * 100).clamp(0, 100) : 0;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: _getGoalTypeColor(goal.type).withOpacity(0.2),
              child: Icon(
                _getGoalTypeIcon(goal.type),
                color: _getGoalTypeColor(goal.type),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    goal.type.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: _getGoalTypeColor(goal.type),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Target Amount
              _buildDetailRow('Target Amount', '₹${NumberFormat('#,##,###').format(targetAmount)}', Icons.account_balance_wallet),
              
              // Current Amount
              if (currentAmount > 0)
                _buildDetailRow('Current Amount', '₹${NumberFormat('#,##,###').format(currentAmount)}', Icons.monetization_on),
              
              // Progress
              if (currentAmount > 0) ...[
                const SizedBox(height: 12),
                Text(
                  'Progress: ${progressPercentage.toStringAsFixed(1)}%',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progressPercentage / 100,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(_getGoalTypeColor(goal.type)),
                ),
                const SizedBox(height: 8),
              ],
              
              // Target Date
              _buildDetailRow('Target Date', DateFormat('MMM dd, yyyy').format(goal.targetDate), Icons.calendar_today),
              
              // Time Remaining
              _buildDetailRow(
                'Time Remaining',
                daysRemaining < 0 
                  ? 'Overdue by ${(-daysRemaining).toString()} days'
                  : '${daysRemaining.toString()} days (${monthsRemaining.toStringAsFixed(1)} months)',
                Icons.schedule,
              ),
              
              // Required Monthly Investment
              if (yearsRemaining > 0 && targetAmount > currentAmount) ...[
                _buildDetailRow(
                  'Required Monthly Investment',
                  '₹${NumberFormat('#,##,###').format((targetAmount - currentAmount) / (yearsRemaining * 12))}',
                  Icons.trending_up,
                ),
              ],
              
              // Notes
              if (goal.notes != null && goal.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Notes',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    goal.notes!,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              ],
              
              // Milestones (for education goals)
              if (goal.type == GoalType.education && goal.milestones != null && goal.milestones!.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  'Milestones',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 8),
                ...goal.milestones!.map((milestone) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getGoalTypeColor(goal.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getGoalTypeColor(goal.type).withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        milestone.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _getGoalTypeColor(goal.type),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${DateFormat('MMM dd, yyyy').format(milestone.date)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Amount: ₹${NumberFormat('#,##,###').format(milestone.amountNeeded)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                )).toList(),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showEditGoalDialog(context, goal);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _getGoalTypeColor(goal.type),
              foregroundColor: Colors.white,
            ),
            child: const Text('Edit Goal'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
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
                                    'amount': double.tryParse(amountController.text) ?? 0.0,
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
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
                        final goal = Goal(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          clientId: widget.clientId, // Add this line
                          name: nameController.text,
                          type: selectedType,
                          targetDate: selectedDate,
                          targetAmount: double.tryParse(targetAmountController.text) ?? 0.0,
                          currentAmount: currentAmountController.text.isNotEmpty
                              ? (double.tryParse(currentAmountController.text) ?? 0.0)
                              : 0,
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );
                        
                        // Check if widget is still mounted before using ref
                        if (!mounted) return;
                        
                        await ref.read(addGoalProvider(goal).future);
                        
                        // Check if widget is still mounted before using ref
                        if (mounted) {
                          // Refresh goals list
                          ref.refresh(clientGoalsProvider(widget.clientId));
                        }
                        
                        if (mounted) {
                          // Show post-save steps dialog
                          await _showPostSaveStepsDialog(context, goal);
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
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
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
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
                        final updatedGoal = Goal(
                          id: goal.id,
                          clientId: goal.clientId, // Add this line
                          name: nameController.text,
                          type: selectedType,
                          targetDate: selectedDate,
                          targetAmount: double.tryParse(targetAmountController.text) ?? 0.0,
                          currentAmount: currentAmountController.text.isNotEmpty
                              ? (double.tryParse(currentAmountController.text) ?? 0.0)
                              : 0,
                          notes: notesController.text.isNotEmpty
                              ? notesController.text
                              : null,
                        );
                        
                        // Check if widget is still mounted before using ref
                        if (!mounted) return;
                        
                        await ref.read(updateGoalProvider(updatedGoal).future);
                        
                        // Check if widget is still mounted before using ref
                        if (mounted) {
                          // Refresh goals list
                          ref.refresh(clientGoalsProvider(widget.clientId));
                        }
                        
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

  Future<void> _showPostSaveStepsDialog(BuildContext context, Goal goal) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Goal Added Successfully!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Next steps to complete your goal setup:'),
              const SizedBox(height: 16),
              _buildStepItem('1', 'Set Birthday', 'Add client birthday for milestone tracking'),
              _buildStepItem('2', 'Current Creation Date', 'Set when this goal was created'),
              _buildStepItem('3', 'Goal Date', 'Confirm your target completion date'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Skip'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _showGoalSetupWizard(context, goal);
              },
              child: const Text('Continue Setup'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStepItem(String step, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B35),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showGoalSetupWizard(BuildContext context, Goal goal) async {
    int currentStep = 0;
    DateTime? birthday;
    DateTime? creationDate;
    DateTime? goalDate = goal.targetDate;
    
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Goal Setup - Step ${currentStep + 1}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (currentStep == 0) ...[
                    const Text('Set Client Birthday'),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: birthday ?? DateTime(1990),
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            birthday = picked;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Birthday',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(birthday != null 
                                ? DateFormat('dd/MM/yyyy').format(birthday!)
                                : 'Select birthday'),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ] else if (currentStep == 1) ...[
                    const Text('Set Creation Date'),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: creationDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            creationDate = picked;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Creation Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(creationDate != null 
                                ? DateFormat('dd/MM/yyyy').format(creationDate!)
                                : 'Select creation date'),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ] else if (currentStep == 2) ...[
                    const Text('Confirm Goal Date'),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: goalDate ?? DateTime.now().add(const Duration(days: 365)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            goalDate = picked;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Goal Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(goalDate != null 
                                ? DateFormat('dd/MM/yyyy').format(goalDate!)
                                : 'Select goal date'),
                            const Icon(Icons.calendar_today),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                if (currentStep > 0)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        currentStep--;
                      });
                    },
                    child: const Text('Previous'),
                  ),
                if (currentStep < 2)
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        currentStep++;
                      });
                    },
                    child: const Text('Next'),
                  )
                else
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Goal setup completed!')),
                      );
                    },
                    child: const Text('Complete'),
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
                  // Check if widget is still mounted before using ref
                  if (!mounted) return;
                  
                  await ref.read(deleteGoalProvider(goal.id).future);
                  
                  // Check if widget is still mounted before using ref
                  if (mounted) {
                    // Refresh goals list
                    ref.refresh(clientGoalsProvider(widget.clientId));
                  }
                  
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

  Future<void> _showEditRetirementAgeDialog(BuildContext context, Client client) async {
    final retirementAgeController = TextEditingController(
      text: (client.retirementAge ?? 60).toString(),
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Retirement Age'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Set the retirement age for this client. This will be displayed on the timeline.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: retirementAgeController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Retirement Age',
                    hintText: '60',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter retirement age';
                    }
                    final age = int.tryParse(value);
                    if (age == null) {
                      return 'Please enter a valid number';
                    }
                    if (age < 50 || age > 70) {
                      return 'Retirement age must be between 50 and 70';
                    }
                    // Check if retirement age is greater than current age
                    if (client.dateOfBirth != null) {
                      final now = DateTime.now();
                      int currentAge = now.year - client.dateOfBirth!.year;
                      if (now.month < client.dateOfBirth!.month || 
                          (now.month == client.dateOfBirth!.month && now.day < client.dateOfBirth!.day)) {
                        currentAge--;
                      }
                      if (age <= currentAge) {
                        return 'Retirement age must be greater than current age ($currentAge)';
                      }
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final retirementAge = int.parse(retirementAgeController.text);
                  
                  try {
                    final updatedClient = client.copyWith(retirementAge: retirementAge);
                    // Use provider to trigger auto-sync
                    await ref.read(updateClientProvider(updatedClient).future);
                    
                    // Refresh client data
                    ref.invalidate(selectedClientProvider(widget.clientId));
                    ref.invalidate(clientsProvider);
                    ref.refresh(clientGoalsProvider(widget.clientId));
                    
                    if (mounted) {
                      Navigator.pop(dialogContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Retirement age updated to $retirementAge'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error updating retirement age: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text('Save'),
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
