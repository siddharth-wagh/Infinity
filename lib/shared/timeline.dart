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
    // Sort events by date (newest first)
    final sortedEvents = List<Event>.from(events)
      ..sort((a, b) => DateTime.parse(b.date).compareTo(DateTime.parse(a.date)));

    return Column(
      children: sortedEvents.asMap().entries.map((entry) {
        final index = entry.key;
        final event = entry.value;
        final isLast = index == sortedEvents.length - 1;
        
        return _buildTimelineItem(context, event, isLast);
      }).toList(),
    );
  }

  Widget _buildTimelineItem(BuildContext context, Event event, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: _getEventTypeColor(event.type),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  _getEventTypeIcon(event.type),
                  size: 8,
                  color: Colors.white,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor.withOpacity(0.3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          
          // Event content
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _getEventTypeLabel(event.type),
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: _getEventTypeColor(event.type),
                          ),
                        ),
                      ),
                      Text(
                        _formatDate(event.date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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