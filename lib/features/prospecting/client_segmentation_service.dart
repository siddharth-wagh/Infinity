import 'package:flutter/material.dart';
import '../../data/models.dart';

/// Represents a segment/bucket of clients based on SIP or AUM value
class ClientSegment {
  final String id;
  final String label;
  final String shortLabel;
  final double minValue;
  final double maxValue;
  final Color color;
  final IconData icon;
  final String description;
  final List<Client> clients;

  ClientSegment({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.minValue,
    required this.maxValue,
    required this.color,
    required this.icon,
    required this.description,
    this.clients = const [],
  });

  int get clientCount => clients.length;
  
  double get totalValue => clients.fold(0, (sum, c) => sum + (c.sipAmount ?? 0));
  
  double get averageValue => clientCount > 0 ? totalValue / clientCount : 0;

  bool containsValue(double? value) {
    if (value == null) return minValue == 0;
    return value >= minValue && (maxValue == double.infinity || value < maxValue);
  }

  ClientSegment copyWith({List<Client>? clients}) {
    return ClientSegment(
      id: id,
      label: label,
      shortLabel: shortLabel,
      minValue: minValue,
      maxValue: maxValue,
      color: color,
      icon: icon,
      description: description,
      clients: clients ?? this.clients,
    );
  }
}

/// Service to segment clients by various criteria
class ClientSegmentationService {
  
  // ============================================================================
  // SIP SEGMENTS
  // ============================================================================
  static final List<ClientSegment> sipSegments = [
    ClientSegment(
      id: 'sip_dormant',
      label: 'No SIP',
      shortLabel: '₹0',
      minValue: 0,
      maxValue: 1,
      color: const Color(0xFF9E9E9E),
      icon: Icons.pause_circle_outline,
      description: 'Clients without active SIP - high potential for activation',
    ),
    ClientSegment(
      id: 'sip_starter',
      label: 'Starter SIP',
      shortLabel: '₹1-5K',
      minValue: 1,
      maxValue: 5000,
      color: const Color(0xFF90CAF9),
      icon: Icons.trending_up,
      description: 'Entry-level investors - nurture for growth',
    ),
    ClientSegment(
      id: 'sip_regular',
      label: 'Regular SIP',
      shortLabel: '₹5K-15K',
      minValue: 5000,
      maxValue: 15000,
      color: const Color(0xFF4CAF50),
      icon: Icons.speed,
      description: 'Consistent investors - good upsell potential',
    ),
    ClientSegment(
      id: 'sip_active',
      label: 'Active SIP',
      shortLabel: '₹15K-30K',
      minValue: 15000,
      maxValue: 30000,
      color: const Color(0xFF2196F3),
      icon: Icons.rocket_launch,
      description: 'Engaged investors - cross-sell opportunities',
    ),
    ClientSegment(
      id: 'sip_premium',
      label: 'Premium SIP',
      shortLabel: '₹30K-50K',
      minValue: 30000,
      maxValue: 50000,
      color: const Color(0xFF9C27B0),
      icon: Icons.star,
      description: 'High-value investors - priority servicing',
    ),
    ClientSegment(
      id: 'sip_elite',
      label: 'Elite SIP',
      shortLabel: '₹50K+',
      minValue: 50000,
      maxValue: double.infinity,
      color: const Color(0xFFFFD700),
      icon: Icons.diamond,
      description: 'Top-tier investors - white-glove treatment',
    ),
  ];

  // ============================================================================
  // AUM SEGMENTS
  // ============================================================================
  static final List<ClientSegment> aumSegments = [
    ClientSegment(
      id: 'aum_prospect',
      label: 'Prospects',
      shortLabel: '₹0-1L',
      minValue: 0,
      maxValue: 100000,
      color: const Color(0xFF9E9E9E),
      icon: Icons.person_add,
      description: 'New or inactive clients - focus on activation',
    ),
    ClientSegment(
      id: 'aum_starter',
      label: 'Starter',
      shortLabel: '₹1L-5L',
      minValue: 100000,
      maxValue: 500000,
      color: const Color(0xFF90CAF9),
      icon: Icons.trending_up,
      description: 'Beginning their wealth journey',
    ),
    ClientSegment(
      id: 'aum_growing',
      label: 'Growing',
      shortLabel: '₹5L-15L',
      minValue: 500000,
      maxValue: 1500000,
      color: const Color(0xFF4CAF50),
      icon: Icons.show_chart,
      description: 'Expanding portfolio - diversification opportunities',
    ),
    ClientSegment(
      id: 'aum_established',
      label: 'Established',
      shortLabel: '₹15L-50L',
      minValue: 1500000,
      maxValue: 5000000,
      color: const Color(0xFF2196F3),
      icon: Icons.account_balance,
      description: 'Solid foundation - wealth planning focus',
    ),
    ClientSegment(
      id: 'aum_affluent',
      label: 'Affluent',
      shortLabel: '₹50L-1Cr',
      minValue: 5000000,
      maxValue: 10000000,
      color: const Color(0xFF9C27B0),
      icon: Icons.star,
      description: 'High net worth - comprehensive solutions',
    ),
    ClientSegment(
      id: 'aum_hnwi',
      label: 'HNI',
      shortLabel: '₹1Cr+',
      minValue: 10000000,
      maxValue: double.infinity,
      color: const Color(0xFFFFD700),
      icon: Icons.diamond,
      description: 'Ultra high net worth - bespoke strategies',
    ),
  ];

  /// Segment clients by SIP value
  static List<ClientSegment> segmentBySip(List<Client> clients) {
    return sipSegments.map((segment) {
      final matchingClients = clients.where((c) => segment.containsValue(c.sipAmount)).toList();
      matchingClients.sort((a, b) => (b.sipAmount ?? 0).compareTo(a.sipAmount ?? 0));
      return segment.copyWith(clients: matchingClients);
    }).toList();
  }

  /// Segment clients by AUM value
  static List<ClientSegment> segmentByAum(List<Client> clients) {
    return aumSegments.map((segment) {
      final matchingClients = clients.where((c) => segment.containsValue(c.aum)).toList();
      matchingClients.sort((a, b) => (b.aum ?? 0).compareTo(a.aum ?? 0));
      return segment.copyWith(clients: matchingClients);
    }).toList();
  }

  /// Get statistics for a segment
  static Map<String, dynamic> getSegmentStats(ClientSegment segment) {
    final clients = segment.clients;
    if (clients.isEmpty) {
      return {
        'count': 0,
        'totalSip': 0.0,
        'totalAum': 0.0,
        'avgSip': 0.0,
        'avgAum': 0.0,
      };
    }

    double totalSip = 0;
    double totalAum = 0;

    for (final c in clients) {
      totalSip += c.sipAmount ?? 0;
      totalAum += c.aum ?? 0;
    }

    return {
      'count': clients.length,
      'totalSip': totalSip,
      'totalAum': totalAum,
      'avgSip': totalSip / clients.length,
      'avgAum': totalAum / clients.length,
    };
  }

  /// Format currency for display
  static String formatCurrency(double value) {
    if (value >= 10000000) {
      return '₹${(value / 10000000).toStringAsFixed(2)}Cr';
    } else if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)}L';
    } else if (value >= 1000) {
      return '₹${(value / 1000).toStringAsFixed(1)}K';
    }
    return '₹${value.toStringAsFixed(0)}';
  }
}


