import '../data/models.dart';

class SegmentationService {
  // Define segmentation categories
  static const List<String> availableSegments = [
    'No Goals',
    'No Touchpoints', 
    'Referral',
    'High Value',
    'New Client',
    'At Risk',
    'Engaged',
  ];

  /// Maps a client profile to appropriate segmentation categories
  static List<String> getClientSegments(Client client) {
    final segments = <String>[];

    // No Goals segment
    if (client.goals == null || client.goals!.isEmpty) {
      segments.add('No Goals');
    }

    // No Touchpoints segment
    if (client.touchpoints == null || client.touchpoints!.isEmpty) {
      segments.add('No Touchpoints');
    }

    // Referral segment
    if (client.source?.toLowerCase().contains('referral') == true ||
        client.sourcedBy?.toLowerCase().contains('referral') == true) {
      segments.add('Referral');
    }

    // High Value segment - based on AUM and SIP
    final aum = client.aum ?? 0;
    final sip = client.sipAmount ?? 0;
    if (aum > 1000000 || sip > 10000) { // 10L+ AUM or 10K+ SIP
      segments.add('High Value');
    }

    // New Client segment - based on creation date or lack of touchpoints
    if (client.touchpoints == null || client.touchpoints!.isEmpty) {
      // Check if client was created recently (within last 30 days)
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      
      // If we have creation date, use it; otherwise assume new if no touchpoints
      if (client.touchpoints == null || client.touchpoints!.isEmpty) {
        segments.add('New Client');
      }
    }

    // At Risk segment - clients with no recent touchpoints
    if (client.touchpoints != null && client.touchpoints!.isNotEmpty) {
      final lastTouchpoint = client.touchpoints!.last;
      final lastTouchpointDate = lastTouchpoint.date;
      final now = DateTime.now();
      final daysSinceLastTouchpoint = now.difference(lastTouchpointDate).inDays;
      
      if (daysSinceLastTouchpoint > 90) { // No touchpoint in 90+ days
        segments.add('At Risk');
      }
    }

    // Engaged segment - clients with recent activity
    if (client.touchpoints != null && client.touchpoints!.isNotEmpty) {
      final lastTouchpoint = client.touchpoints!.last;
      final lastTouchpointDate = lastTouchpoint.date;
      final now = DateTime.now();
      final daysSinceLastTouchpoint = now.difference(lastTouchpointDate).inDays;
      
      if (daysSinceLastTouchpoint <= 30) { // Touchpoint within 30 days
        segments.add('Engaged');
      }
    }

    return segments;
  }

  /// Get all available segments
  static List<String> getAvailableSegments() {
    return List.from(availableSegments);
  }

  /// Check if a client matches specific segments
  static bool clientMatchesSegments(Client client, List<String> selectedSegments) {
    if (selectedSegments.isEmpty) return true;
    
    final clientSegments = getClientSegments(client);
    
    // Check if ALL of the selected segments match the client's segments (AND logic)
    return selectedSegments.every((segment) => clientSegments.contains(segment));
  }

  /// Get segment description for UI display
  static String getSegmentDescription(String segment) {
    switch (segment) {
      case 'No Goals':
        return 'Clients without any financial goals';
      case 'No Touchpoints':
        return 'Clients without any interaction history';
      case 'Referral':
        return 'Clients sourced through referrals';
      case 'High Value':
        return 'High-value clients (10L+ AUM or 10K+ SIP)';
      case 'New Client':
        return 'Recently added clients';
      case 'At Risk':
        return 'Clients with no recent touchpoints (90+ days)';
      case 'Engaged':
        return 'Clients with recent activity (30 days)';
      default:
        return 'Unknown segment';
    }
  }

  /// Get segment color for UI display
  static int getSegmentColor(String segment) {
    switch (segment) {
      case 'No Goals':
        return 0xFFEF4444; // Red
      case 'No Touchpoints':
        return 0xFFF59E0B; // Orange
      case 'Referral':
        return 0xFF10B981; // Green
      case 'High Value':
        return 0xFF8B5CF6; // Purple
      case 'New Client':
        return 0xFF06B6D4; // Cyan
      case 'At Risk':
        return 0xFFEF4444; // Red
      case 'Engaged':
        return 0xFF10B981; // Green
      default:
        return 0xFF64748B; // Gray
    }
  }
}






