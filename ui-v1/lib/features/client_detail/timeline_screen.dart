import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:timeline_tile/timeline_tile.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class TimelineScreen extends ConsumerWidget {
  final String clientId;

  const TimelineScreen({
    super.key,
    required this.clientId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Refresh data when screen is built to ensure latest goals appear
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(clientGoalsProvider(clientId));
      ref.invalidate(clientTouchpointsProvider(clientId));
      ref.invalidate(selectedClientProvider(clientId));
    });

    final goalsAsync = ref.watch(clientGoalsProvider(clientId));
    final touchpointsAsync = ref.watch(clientTouchpointsProvider(clientId));
    final clientAsync = ref.watch(selectedClientProvider(clientId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Timeline'),
      ),
      body: clientAsync == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(clientGoalsProvider(clientId));
                ref.invalidate(clientTouchpointsProvider(clientId));
                ref.invalidate(selectedClientProvider(clientId));
              },
              child: goalsAsync.when(
                data: (goals) {
                  return touchpointsAsync.when(
                    data: (touchpoints) {
                      // Combine goals, touchpoints, and events into a single timeline
                      final timelineItems = _buildTimelineItems(
                        context,
                        goals,
                        touchpoints,
                        clientAsync.events,
                      );

                      if (timelineItems.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.timeline,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Timeline is empty',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Add goals, touchpoints, or events to see them here',
                                style: TextStyle(color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: timelineItems.length,
                        itemBuilder: (context, index) {
                          final item = timelineItems[index];
                          return _buildTimelineTile(
                            context,
                            item,
                            isFirst: index == 0,
                            isLast: index == timelineItems.length - 1,
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(
                      child: Text('Error loading touchpoints: $error'),
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading goals: $error'),
                ),
              ),
            ),
    );
  }

  List<TimelineItem> _buildTimelineItems(
    BuildContext context,
    List<Goal> goals,
    List<Touchpoint> touchpoints,
    List<Event> events,
  ) {
    final List<TimelineItem> items = [];

    // Add goals
    for (final goal in goals) {
      items.add(TimelineItem(
        date: goal.targetDate,
        title: goal.name,
        subtitle: 'Target: ₹${NumberFormat('#,##,###').format(goal.targetAmount)}',
        icon: _getGoalTypeIcon(goal.type),
        color: _getGoalTypeColor(goal.type),
        type: TimelineItemType.goal,
      ));
    }

    // Add touchpoints
    for (final touchpoint in touchpoints) {
      items.add(TimelineItem(
        date: touchpoint.date,
        title: touchpoint.title,
        subtitle: touchpoint.notes ?? '',
        icon: _getTouchpointTypeIcon(touchpoint.type),
        color: _getTouchpointTypeColor(touchpoint.type),
        type: TimelineItemType.touchpoint,
        status: touchpoint.status,
      ));
    }

    // Add events
    for (final event in events) {
      items.add(TimelineItem(
        date: DateTime.parse(event.date),
        title: event.description,
        subtitle: event.type.name,
        icon: _getEventTypeIcon(event.type),
        color: _getEventTypeColor(event.type),
        type: TimelineItemType.event,
        eventType: event.type,
      ));
    }

    // Sort timeline items by date (chronological order)
    items.sort((a, b) => a.date.compareTo(b.date));

    // Find birth event if exists and move to the top
    final birthEvents = items.where((item) => 
        item.type == TimelineItemType.event && 
        item.eventType == EventType.birthday && 
        (item.title.toLowerCase().contains('birth') || item.title.toLowerCase().contains('born'))
    ).toList();
    
    if (birthEvents.isNotEmpty) {
      final birthEvent = birthEvents.first;
      items.remove(birthEvent);
      items.insert(0, birthEvent);
    }

    return items;
  }

  Widget _buildTimelineTile(
    BuildContext context,
    TimelineItem item,
    {required bool isFirst, required bool isLast}
  ) {
    // Format date
    final dateFormat = DateFormat('dd MMM yyyy');
    final formattedDate = dateFormat.format(item.date);
    
    // Check if date is in the past
    final isPast = item.date.isBefore(DateTime.now());
    
    // Check if this is a birth event
    final isBirthEvent = item.type == TimelineItemType.event && 
                        item.eventType == EventType.birthday && 
                        (item.title.toLowerCase().contains('birth') || 
                         item.title.toLowerCase().contains('born'));
    
    // Determine status indicator color
    Color indicatorColor = item.color;
    if (item.type == TimelineItemType.touchpoint && item.status != null) {
      final status = item.status!;
      if (status.name == 'completed') {
        indicatorColor = Colors.green;
      } else if (status.name == 'cancelled') {
        indicatorColor = Colors.red;
      } else if (status.name == 'scheduled') {
        indicatorColor = Colors.blue;
      }
    }
    
    return TimelineTile(
      isFirst: isFirst,
      isLast: isLast,
      indicatorStyle: IndicatorStyle(
        width: isBirthEvent ? 36 : 30,
        height: isBirthEvent ? 36 : 30,
        indicator: Container(
          decoration: BoxDecoration(
            color: indicatorColor.withOpacity(isBirthEvent ? 0.3 : 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: indicatorColor,
              width: isBirthEvent ? 3 : 2,
            ),
            boxShadow: isBirthEvent ? [
              BoxShadow(
                color: indicatorColor.withOpacity(0.4),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ] : null,
          ),
          child: Icon(
            item.icon,
            size: isBirthEvent ? 20 : 16,
            color: isBirthEvent ? indicatorColor : indicatorColor,
          ),
        ),
      ),
      beforeLineStyle: LineStyle(
        color: Colors.grey.shade300,
      ),
      afterLineStyle: LineStyle(
        color: Colors.grey.shade300,
      ),
      endChild: Container(
        constraints: const BoxConstraints(
          minHeight: 100,
        ),
        margin: const EdgeInsets.only(left: 16, right: 0, top: 8, bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isBirthEvent 
            ? item.color.withOpacity(0.05) 
            : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: isBirthEvent 
            ? Border.all(color: item.color.withOpacity(0.3), width: 1.5) 
            : null,
          boxShadow: [
            BoxShadow(
              color: isBirthEvent
                ? item.color.withOpacity(0.15)
                : Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getItemTypeLabel(item.type),
                    style: TextStyle(
                      color: item.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (item.subtitle.isNotEmpty) ...[
              Text(
                item.subtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  formattedDate,
                  style: TextStyle(
                    color: isPast ? Colors.grey : Colors.black87,
                    fontStyle: isPast ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
                if (isPast) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.check_circle,
                    size: 14,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Past',
                    style: TextStyle(
                      color: Colors.green,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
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

  IconData _getTouchpointTypeIcon(TouchpointType type) {
    switch (type) {
      case TouchpointType.meeting:
        return Icons.people;
      case TouchpointType.call:
        return Icons.phone;
      case TouchpointType.email:
        return Icons.email;
      case TouchpointType.review:
        return Icons.rate_review;
      case TouchpointType.birthday:
        return Icons.cake;
      case TouchpointType.anniversary:
        return Icons.celebration;
      case TouchpointType.other:
        return Icons.event;
    }
  }

  Color _getTouchpointTypeColor(TouchpointType type) {
    switch (type) {
      case TouchpointType.meeting:
        return Colors.blue;
      case TouchpointType.call:
        return Colors.green;
      case TouchpointType.email:
        return Colors.orange;
      case TouchpointType.review:
        return Colors.purple;
      case TouchpointType.birthday:
        return Colors.pink;
      case TouchpointType.anniversary:
        return Colors.red;
      case TouchpointType.other:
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
    }
  }

  Color _getEventTypeColor(EventType type) {
    switch (type) {
      case EventType.birthday:
        return Colors.pink;
      case EventType.turned50:
        return Colors.purple;
      case EventType.newChild:
        return Colors.lightBlue;
      case EventType.premiumDue:
        return Colors.red;
      case EventType.jobChange:
        return Colors.teal;
      case EventType.marriage:
        return Colors.deepOrange;
      case EventType.retirement:
        return Colors.blue;
    }
  }

  String _getItemTypeLabel(TimelineItemType type) {
    switch (type) {
      case TimelineItemType.goal:
        return 'GOAL';
      case TimelineItemType.touchpoint:
        return 'TOUCHPOINT';
      case TimelineItemType.event:
        return 'EVENT';
    }
  }
}

enum TimelineItemType {
  goal,
  touchpoint,
  event,
}

class TimelineItem {
  final DateTime date;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final TimelineItemType type;
  final TouchpointStatus? status;
  final EventType? eventType;

  TimelineItem({
    required this.date,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.type,
    this.status,
    this.eventType,
  });
}