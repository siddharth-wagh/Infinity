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
    // Sort events by date (oldest first, starting with birth date)
    final sortedEvents = List<Event>.from(events)
      ..sort((a, b) => DateTime.parse(a.date).compareTo(DateTime.parse(b.date)));

    // Ensure birth date is first if available
    Event? birthEvent;
    if (sortedEvents.isNotEmpty) {
      final birthEvents = sortedEvents.where((e) => e.type == EventType.birthday && 
          e.description.toLowerCase().contains('birth')).toList();
      if (birthEvents.isNotEmpty) {
        birthEvent = birthEvents.first;
        sortedEvents.remove(birthEvent);
        sortedEvents.insert(0, birthEvent);
      }
    }

    return Column(
      children: sortedEvents.asMap().entries.map((entry) {
        final index = entry.key;
        final event = entry.value;
        final isLast = index == sortedEvents.length - 1;
        final isBirth = event == birthEvent;
        
        return _buildTimelineItem(context, event, isLast, isBirth: isBirth);
      }).toList(),
    );
  }

  Widget _buildTimelineItem(BuildContext context, Event event, bool isLast, {bool isBirth = false}) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: isBirth ? 24 : 20,
                height: isBirth ? 24 : 20,
                decoration: BoxDecoration(
                  color: _getEventTypeColor(event.type),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                  boxShadow: isBirth ? [
                    BoxShadow(
                      color: _getEventTypeColor(event.type).withOpacity(0.4),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ] : null,
                ),
                child: Icon(
                  _getEventTypeIcon(event.type),
                  size: isBirth ? 14 : 12,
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