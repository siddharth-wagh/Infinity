import 'package:flutter/material.dart';
import '../data/models.dart';

class TimelineWidget extends StatelessWidget {
  final List<Event> events;
  final String title;

  const TimelineWidget({
    super.key,
    required this.events,
    this.title = 'Timeline',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            events.isEmpty ? _buildEmptyState(context) : _buildTimeline(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.timeline,
              size: 48,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 8),
            Text(
              'No events to display',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(BuildContext context) {
    // Sort events by date (oldest first)
    final sortedEvents = List<Event>.from(events)
      ..sort(
        (a, b) => DateTime.parse(a.date).compareTo(DateTime.parse(b.date)),
      );

    // Group by year while keeping chronological order
    final Map<int, List<Event>> eventsByYear = {};
    for (final event in sortedEvents) {
      final year = DateTime.parse(event.date).year;
      eventsByYear.putIfAbsent(year, () => []).add(event);
    }

    final years = eventsByYear.keys.toList()..sort();

    // Build a flat list of items: int year headers and Event items
    final List<Object> items = [];
    for (final year in years) {
      items.add(year);
      items.addAll(eventsByYear[year]!);
    }

    // Build alternating rows around a central axis with year headers
    int eventIndexForSide = 0; // counts only events to alternate left/right
    final children = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      final isFirst = i == 0;
      final isLast = i == items.length - 1;
      final showTopConnector = !isFirst;
      final showBottomConnector = !isLast;

      final item = items[i];
      if (item is int) {
        children.add(
          _buildYearRow(
            context,
            year: item,
            showTopConnector: showTopConnector,
            showBottomConnector: showBottomConnector,
          ),
        );
      } else if (item is Event) {
        final alignLeft = eventIndexForSide % 2 == 0;
        children.add(
          _buildEventRow(
            context,
            event: item,
            alignLeft: alignLeft,
            showTopConnector: showTopConnector,
            showBottomConnector: showBottomConnector,
          ),
        );
        eventIndexForSide++;
      }
    }

    return Column(children: children);
  }

  // Center axis width
  static const double _axisWidth = 56;

  Widget _buildYearRow(
    BuildContext context, {
    required int year,
    required bool showTopConnector,
    required bool showBottomConnector,
  }) {
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(child: SizedBox()),
            SizedBox(
              width: _axisWidth,
              child: _buildAxisColumn(
                context,
                showTopConnector: showTopConnector,
                showBottomConnector: showBottomConnector,
                center: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSecondaryContainer.withOpacity(0.08),
                    ),
                  ),
                  child: Text(
                    '$year',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ) ??
                        TextStyle(
                          color: Theme.of(context).colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }

  Widget _buildEventRow(
    BuildContext context, {
    required Event event,
    required bool alignLeft,
    required bool showTopConnector,
    required bool showBottomConnector,
  }) {
    final eventColor = _getEventTypeColor(event.type);
    return IntrinsicHeight(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left side
            Expanded(
              child: alignLeft
                  ? Align(
                      alignment: Alignment.centerRight,
                      child: _buildEventCard(context, event, alignLeft: true),
                    )
                  : const SizedBox(),
            ),

            // Axis
            SizedBox(
              width: _axisWidth,
              child: _buildAxisColumn(
                context,
                showTopConnector: showTopConnector,
                showBottomConnector: showBottomConnector,
                center: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: eventColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).cardColor, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: eventColor.withOpacity(0.35),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Icon(
                    _getEventTypeIcon(event.type),
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Right side
            Expanded(
              child: !alignLeft
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: _buildEventCard(context, event, alignLeft: false),
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAxisColumn(
    BuildContext context, {
    required bool showTopConnector,
    required bool showBottomConnector,
    required Widget center,
  }) {
    final lineColor = Theme.of(context).dividerColor.withOpacity(0.3);
    return Column(
      children: [
        if (showTopConnector)
          Expanded(
            child: Container(width: 2, color: lineColor),
          )
        else
          const SizedBox(height: 8),
        Center(child: center),
        if (showBottomConnector)
          Expanded(
            child: Container(width: 2, color: lineColor),
          )
        else
          const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, Event event, {required bool alignLeft}) {
    final color = _getEventTypeColor(event.type);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: onSurface.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(_getEventTypeIcon(event.type), size: 16, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getEventTypeLabel(event.type),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatDate(event.date),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: onSurface.withOpacity(0.85),
                  ),
            ),
          ],
        ),
      ),
    );
  }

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
        return Colors.red.shade700;
      case EventType.investment:
        return Colors.green.shade700;
      case EventType.insurance:
        return Colors.blue.shade700;
      case EventType.birth:
        return Colors.blue.shade300;
      case EventType.graduation:
        return Colors.indigo.shade300;
      case EventType.firstJob:
        return Colors.green.shade300;
      case EventType.childBirth:
        return Colors.pink.shade300;
      case EventType.homePurchase:
        return Colors.teal.shade300;
      case EventType.insurancePurchase:
        return Colors.blue.shade300;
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

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}