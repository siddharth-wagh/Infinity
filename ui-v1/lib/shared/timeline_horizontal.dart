import 'package:flutter/material.dart';
import '../data/models.dart';

class HorizontalTimelineWidget extends StatelessWidget {
  final List<Event> events;
  final String title;

  const HorizontalTimelineWidget({
    super.key,
    required this.events,
    this.title = 'Timeline',
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            const SizedBox(height: 12),
            if (events.isEmpty)
              _buildEmptyState(context)
            else
              _buildHorizontalTimeline(context),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.timeline, size: 40, color: Theme.of(context).hintColor),
            const SizedBox(height: 8),
            Text('No events to display', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalTimeline(BuildContext context) {
    final sortedEvents = List<Event>.from(events)
      ..sort((a, b) => DateTime.parse(a.date).compareTo(DateTime.parse(b.date)));

    // Build horizontally scrollable row of nodes and cards
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 8),
          for (int i = 0; i < sortedEvents.length; i++) ...[
            _buildEventColumn(context, sortedEvents[i], isFirst: i == 0, isLast: i == sortedEvents.length - 1),
            if (i != sortedEvents.length - 1) _buildConnector(context),
          ],
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildConnector(BuildContext context) {
    final color = Theme.of(context).dividerColor.withOpacity(0.4);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(width: 48, height: 2, color: color),
    );
  }

  Widget _buildEventColumn(BuildContext context, Event event, {required bool isFirst, required bool isLast}) {
    final color = _getEventTypeColor(event.type);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Node
        Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).cardColor, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.35),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(_getEventTypeIcon(event.type), size: 12, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildEventCard(context, event, color),
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, Event event, Color accentColor) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280, minWidth: 220),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: onSurface.withOpacity(0.08)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(color: accentColor.withOpacity(0.12), shape: BoxShape.circle),
                  child: Icon(_getEventTypeIcon(event.type), size: 14, color: accentColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getEventTypeLabel(event.type),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: accentColor),
                    overflow: TextOverflow.ellipsis,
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: onSurface.withOpacity(0.85)),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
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
        return Colors.redAccent;
      case EventType.investment:
        return Colors.greenAccent.shade700;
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

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return dateString;
    }
  }
}


