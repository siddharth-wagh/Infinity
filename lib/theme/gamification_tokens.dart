import 'package:flutter/material.dart';

/// Design tokens for the Infinity Gamification system
/// Based on the provided design requirements with enhanced visual appeal
class GamificationTokens {
  // Core Colors - Enhanced from requirements
  static const Color primary = Color(0xFF3552A3); // Deep indigo
  static const Color accent = Color(0xFFF6C343); // Warm gold
  static const Color success = Color(0xFF24B47E); // Success green
  static const Color muted = Color(0xFF6B7280); // Muted gray
  static const Color bg = Color(0xFFF7F9FC); // Light background
  static const Color card = Color(0xFFFFFFFF); // Card background
  static const Color glass = Color(0xCCFFFFFF); // Glass effect
  static const Color danger = Color(0xFFE04F5F); // Danger red
  
  // Extended color palette for gamification
  static const Color gold = Color(0xFFFFD700); // Pure gold
  static const Color silver = Color(0xFFC0C0C0); // Silver
  static const Color bronze = Color(0xFFCD7F32); // Bronze
  static const Color platinum = Color(0xFFE5E4E2); // Platinum
  
  // Priority colors
  static const Color priorityHigh = Color(0xFFE04F5F); // Red
  static const Color priorityMedium = Color(0xFFFFB84D); // Orange
  static const Color priorityLow = Color(0xFF24B47E); // Green
  static const Color priorityUrgent = Color(0xFF8B0000); // Dark red
  
  // Status colors
  static const Color statusNew = Color(0xFF3552A3); // Primary blue
  static const Color statusContacted = Color(0xFFF6C343); // Gold
  static const Color statusInProgress = Color(0xFF24B47E); // Green
  static const Color statusCompleted = Color(0xFF6B7280); // Muted
  static const Color statusLost = Color(0xFFE04F5F); // Red
  
  // Gradient definitions
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF4A5BB8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, Color(0xFFF4B942)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [success, Color(0xFF2ECC71)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient glassGradient = LinearGradient(
    colors: [card, bg],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Typography - SF Pro Display font family
  static const String fontFamily = 'SF Pro Display';
  
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: primary,
  );
  
  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: primary,
  );
  
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Color(0xFF1A1A1A),
  );
  
  static const TextStyle mutedText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: Color(0xFF6B7280),
  );
  
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: Color(0xFF9CA3AF),
  );
  
  // Spacing system (8px base unit)
  static const double spacing1 = 4.0; // 0.5x
  static const double spacing2 = 8.0; // 1x
  static const double spacing3 = 12.0; // 1.5x
  static const double spacing4 = 16.0; // 2x
  static const double spacing5 = 20.0; // 2.5x
  static const double spacing6 = 24.0; // 3x
  static const double spacing8 = 32.0; // 4x
  static const double spacing10 = 40.0; // 5x
  static const double spacing12 = 48.0; // 6x
  
  // Border radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 24.0;
  static const double radiusXLarge = 32.0;
  
  // Shadows
  static const BoxShadow shadowSubtle = BoxShadow(
    color: Color(0x145355A3), // 8% opacity of primary
    blurRadius: 20,
    offset: Offset(0, 8),
  );
  
  static const BoxShadow shadowMedium = BoxShadow(
    color: Color(0x1A5355A3), // 10% opacity of primary
    blurRadius: 24,
    offset: Offset(0, 12),
  );
  
  static const BoxShadow shadowLarge = BoxShadow(
    color: Color(0x205355A3), // 12% opacity of primary
    blurRadius: 32,
    offset: Offset(0, 16),
  );
  
  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // Animation curves
  static const Curve curveEaseInOut = Curves.easeInOut;
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseOutCubic = Curves.easeOutCubic;
  static const Curve curveBounceOut = Curves.bounceOut;
  
  // Component-specific tokens
  static const double missionBannerHeight = 140.0;
  static const double mockTaskCardHeight = 80.0;
  static const double achievementsCardHeight = 120.0;
  static const double opportunitiesBannerHeight = 160.0;
  static const double opportunityCardHeight = 140.0;
  
  // Badge colors by category
  static const Map<String, Color> badgeCategoryColors = {
    'consistency': Color(0xFF4CAF50),
    'growth': Color(0xFF2196F3),
    'referral': Color(0xFF9C27B0),
    'service': Color(0xFFFF9800),
    'sales': Color(0xFFF44336),
    'retention': Color(0xFF607D8B),
  };
  
  // Priority pill colors
  static const Map<String, Color> priorityColors = {
    'low': priorityLow,
    'medium': priorityMedium,
    'high': priorityHigh,
    'urgent': priorityUrgent,
  };
  
  // Status pill colors
  static const Map<String, Color> statusColors = {
    'new': statusNew,
    'contacted': statusContacted,
    'in_progress': statusInProgress,
    'completed': statusCompleted,
    'lost': statusLost,
  };
  
  // XP level colors
  static const Map<String, Color> levelColors = {
    'Bronze': bronze,
    'Silver': silver,
    'Gold': gold,
    'Platinum': platinum,
    'Diamond': Color(0xFFB9F2FF), // Diamond blue
  };
  
  // Glass morphism effect
  static BoxDecoration get glassEffect => BoxDecoration(
    color: glass,
    borderRadius: BorderRadius.circular(radiusMedium),
    border: Border.all(
      color: Colors.white.withOpacity(0.2),
      width: 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ],
  );
  
  // Card decoration with subtle shadow
  static BoxDecoration get cardDecoration => BoxDecoration(
    color: card,
    borderRadius: BorderRadius.circular(radiusMedium),
    boxShadow: [shadowSubtle],
  );
  
  // Gradient card decoration
  static BoxDecoration get gradientCardDecoration => BoxDecoration(
    gradient: glassGradient,
    borderRadius: BorderRadius.circular(radiusMedium),
    boxShadow: [shadowSubtle],
  );
  
  // Priority pill decoration
  static BoxDecoration getPriorityPillDecoration(String priority) {
    final color = priorityColors[priority] ?? priorityMedium;
    return BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(radiusSmall),
      border: Border.all(
        color: color.withOpacity(0.3),
        width: 1,
      ),
    );
  }
  
  // Status pill decoration
  static BoxDecoration getStatusPillDecoration(String status) {
    final color = statusColors[status] ?? statusNew;
    return BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(radiusSmall),
      border: Border.all(
        color: color.withOpacity(0.3),
        width: 1,
      ),
    );
  }
  
  // XP level decoration
  static BoxDecoration getLevelDecoration(String level) {
    final color = levelColors[level] ?? bronze;
    return BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(radiusSmall),
      border: Border.all(
        color: color.withOpacity(0.3),
        width: 1,
      ),
    );
  }
  
  // Animated pulse decoration for today's mission
  static BoxDecoration getPulseDecoration() {
    return BoxDecoration(
      gradient: accentGradient,
      borderRadius: BorderRadius.circular(radiusLarge),
      boxShadow: [
        BoxShadow(
          color: accent.withOpacity(0.3),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
  
  // 3D effect for opportunity cards
  static BoxDecoration get3DCardDecoration() {
    return BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(radiusMedium),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.8),
          blurRadius: 1,
          offset: const Offset(0, -1),
        ),
      ],
    );
  }
  
  // Confetti colors for XP celebrations
  static const List<Color> confettiColors = [
    Color(0xFFFF6B6B), // Red
    Color(0xFF4ECDC4), // Teal
    Color(0xFF45B7D1), // Blue
    Color(0xFFFFA07A), // Light salmon
    Color(0xFF98D8C8), // Mint
    Color(0xFFF7DC6F), // Yellow
    Color(0xFFBB8FCE), // Purple
    Color(0xFF85C1E9), // Sky blue
  ];
}
