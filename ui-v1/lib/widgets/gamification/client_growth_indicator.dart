import 'package:flutter/material.dart';
import '../../data/gamification_models.dart';

class ClientGrowthIndicator extends StatelessWidget {
  final String status;
  final double? aumChange;
  final double size;

  const ClientGrowthIndicator({
    super.key,
    required this.status,
    this.aumChange,
    this.size = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    Color indicatorColor;
    IconData indicatorIcon;
    String tooltipText;

    switch (status.toLowerCase()) {
      case 'growing':
        indicatorColor = const Color(0xFF4CAF50); // Green
        indicatorIcon = Icons.trending_up;
        tooltipText = 'Growing (AUM ↑ this month)';
        break;
      case 'stagnant':
        indicatorColor = const Color(0xFFF6C343); // Yellow
        indicatorIcon = Icons.trending_flat;
        tooltipText = 'Stagnant (No AUM change in 3 months)';
        break;
      case 'at_risk':
        indicatorColor = const Color(0xFFEF4444); // Red
        indicatorIcon = Icons.trending_down;
        tooltipText = 'At Risk (AUM ↓ this quarter)';
        break;
      default:
        indicatorColor = const Color(0xFF9CA3AF); // Gray
        indicatorIcon = Icons.help_outline;
        tooltipText = 'Status unknown';
    }

    return Tooltip(
      message: tooltipText,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: indicatorColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: indicatorColor.withOpacity(0.3),
              blurRadius: 4,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(
          indicatorIcon,
          color: Colors.white,
          size: size * 0.6,
        ),
      ),
    );
  }
}

class ClientGrowthBadge extends StatelessWidget {
  final String status;
  final double? aumChange;
  final bool showChange;

  const ClientGrowthBadge({
    super.key,
    required this.status,
    this.aumChange,
    this.showChange = true,
  });

  @override
  Widget build(BuildContext context) {
    Color badgeColor;
    String badgeText;
    IconData badgeIcon;

    switch (status.toLowerCase()) {
      case 'growing':
        badgeColor = const Color(0xFF4CAF50);
        badgeText = 'Growing';
        badgeIcon = Icons.trending_up;
        break;
      case 'stagnant':
        badgeColor = const Color(0xFFF6C343);
        badgeText = 'Stagnant';
        badgeIcon = Icons.trending_flat;
        break;
      case 'at_risk':
        badgeColor = const Color(0xFFEF4444);
        badgeText = 'At Risk';
        badgeIcon = Icons.trending_down;
        break;
      default:
        badgeColor = const Color(0xFF9CA3AF);
        badgeText = 'Unknown';
        badgeIcon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: badgeColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeIcon,
            color: badgeColor,
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            badgeText,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
          if (showChange && aumChange != null) ...[
            const SizedBox(width: 4),
            Text(
              '${aumChange! > 0 ? '+' : ''}${aumChange!.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: badgeColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ClientGrowthStatusHelper {
  static String determineGrowthStatus({
    required double currentAum,
    required double previousAum,
    required DateTime lastUpdate,
  }) {
    final now = DateTime.now();
    final daysSinceUpdate = now.difference(lastUpdate).inDays;
    final aumChange = ((currentAum - previousAum) / previousAum) * 100;

    // If no update in last 3 months, consider stagnant
    if (daysSinceUpdate > 90) {
      return 'stagnant';
    }

    // If AUM decreased significantly (more than 5%), consider at risk
    if (aumChange < -5) {
      return 'at_risk';
    }

    // If AUM increased, consider growing
    if (aumChange > 0) {
      return 'growing';
    }

    // Default to stagnant for small changes
    return 'stagnant';
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'growing':
        return const Color(0xFF4CAF50);
      case 'stagnant':
        return const Color(0xFFF6C343);
      case 'at_risk':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF9CA3AF);
    }
  }

  static String getStatusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'growing':
        return 'Client AUM is increasing';
      case 'stagnant':
        return 'Client AUM is stable';
      case 'at_risk':
        return 'Client AUM is decreasing';
      default:
        return 'Growth status unknown';
    }
  }
}



































