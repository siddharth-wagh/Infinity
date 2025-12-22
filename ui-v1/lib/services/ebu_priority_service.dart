import '../../data/models.dart';

class EbuPriorityService {
  /// Calculate priority score for an EBU entry based on various factors
  static int calculatePriority({
    required EBU ebu,
    required Client client,
    required DateTime currentDate,
  }) {
    int priority = 0;
    
    // Base priority from amount (higher amount = higher priority)
    if (ebu.amount > 1000000) { // 1M+
      priority += 50;
    } else if (ebu.amount > 500000) { // 500K+
      priority += 40;
    } else if (ebu.amount > 100000) { // 100K+
      priority += 30;
    } else if (ebu.amount > 50000) { // 50K+
      priority += 20;
    } else {
      priority += 10;
    }
    
    // Client age factor (younger clients might have higher lifetime value)
    if (client.age < 35) {
      priority += 15;
    } else if (client.age < 50) {
      priority += 10;
    } else {
      priority += 5;
    }
    
    // Risk profile factor (aggressive clients might have higher potential)
    switch (client.riskProfile.toLowerCase()) {
      case 'aggressive':
        priority += 20;
        break;
      case 'moderately aggressive':
        priority += 18;
        break;
      case 'moderate':
        priority += 15;
        break;
      case 'moderately conservative':
        priority += 12;
        break;
      case 'conservative':
        priority += 10;
        break;
      default:
        priority += 5;
    }
    
    // Date factor (more recent entries get higher priority)
    if (ebu.date != null) {
      final daysSince = currentDate.difference(ebu.date!).inDays;
      if (daysSince <= 7) {
        priority += 25;
      } else if (daysSince <= 30) {
        priority += 15;
      } else if (daysSince <= 90) {
        priority += 5;
      }
    }
    
    // Remark factor (entries with detailed remarks might be more important)
    if (ebu.remark != null && ebu.remark!.trim().isNotEmpty) {
      priority += 10;
    }
    
    return priority;
  }
  
  /// Get priority level description based on score
  static String getPriorityLevel(int priority) {
    if (priority >= 80) {
      return 'Critical';
    } else if (priority >= 60) {
      return 'High';
    } else if (priority >= 40) {
      return 'Medium';
    } else if (priority >= 20) {
      return 'Low';
    } else {
      return 'Minimal';
    }
  }
  
  /// Get priority color based on score
  static int getPriorityColor(int priority) {
    if (priority >= 80) {
      return 0xFFEF4444; // Red
    } else if (priority >= 60) {
      return 0xFFF59E0B; // Orange
    } else if (priority >= 40) {
      return 0xFF10B981; // Green
    } else if (priority >= 20) {
      return 0xFF3B82F6; // Blue
    } else {
      return 0xFF6B7280; // Grey
    }
  }
}

