import 'package:flutter/material.dart';

/// Consistent action button widget for EBU, NCA, Tasks, and Touchpoints
/// Matches the design system with specific colors and backgrounds
class ConsistentActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final ActionButtonType type;
  final double size;

  const ConsistentActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    required this.type,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    // Colors based on the design system
    final Color iconColor;
    final Color? backgroundColor;
    final double iconSize = size;

    switch (type) {
      case ActionButtonType.forward:
        // Gold/brown arrow with light beige background
        iconColor = const Color(0xFFD4A574); // Muted gold/brown
        backgroundColor = const Color(0xFFF5F0E8); // Light beige/cream
        break;
      case ActionButtonType.calendar:
        // Purple calendar icon with light lavender background
        iconColor = const Color(0xFF9C27B0); // Vibrant purple
        backgroundColor = const Color(0xFFF3E5F5); // Light lavender
        break;
      case ActionButtonType.edit:
        // Dark grey pencil (no background)
        iconColor = const Color(0xFF616161); // Dark grey/slate
        backgroundColor = null; // No background
        break;
      case ActionButtonType.delete:
        // Reddish-orange trash (no background)
        iconColor = const Color(0xFFFF6B35); // Reddish-orange
        backgroundColor = null; // No background
        break;
    }

    Widget buttonContent = Icon(
      icon,
      color: iconColor,
      size: iconSize,
    );

    // Wrap with background if specified, or use transparent container for consistent sizing
    if (backgroundColor != null) {
      buttonContent = Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: buttonContent,
      );
    } else {
      // Use transparent container with same padding to ensure equisized buttons
      buttonContent = Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: buttonContent,
      );
    }

    return IconButton(
      onPressed: onPressed,
      icon: buttonContent,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 32,
        minHeight: 32,
      ),
    );
  }
}

enum ActionButtonType {
  forward, // Carry forward button
  calendar, // Reschedule/calendar button
  edit, // Edit button
  delete, // Delete button
}





