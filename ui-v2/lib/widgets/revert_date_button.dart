import 'package:flutter/material.dart';
import '../services/date_history_service.dart';
import 'package:intl/intl.dart';

/// Orange curved back button for reverting to previous dates
class RevertDateButton extends StatefulWidget {
  final List<Map<String, dynamic>>? dateHistory;
  final DateTime? currentDate;
  final VoidCallback onPressed;
  final bool isEnabled;

  const RevertDateButton({
    super.key,
    required this.dateHistory,
    required this.currentDate,
    required this.onPressed,
    this.isEnabled = true,
  });

  @override
  State<RevertDateButton> createState() => _RevertDateButtonState();
}

class _RevertDateButtonState extends State<RevertDateButton>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canRevert = DateHistoryService.canRevert(
      widget.dateHistory,
      widget.currentDate,
    ) && widget.isEnabled;
    final orangeColor = const Color(0xFFF97316);
    final hoverColor = const Color(0xFFEA580C);
    final disabledColor = const Color(0xFFD1D5DB);

    return Tooltip(
      message: canRevert ? 'Revert to Previous Date' : 'No previous date to revert',
      child: MouseRegion(
        onEnter: (_) {
          if (canRevert) {
            setState(() => _isPressed = false);
          }
        },
        onExit: (_) {
          setState(() => _isPressed = false);
        },
        child: GestureDetector(
          onTapDown: (_) {
            if (canRevert) {
              setState(() => _isPressed = true);
              _animationController.forward();
            }
          },
          onTapUp: (_) {
            if (canRevert) {
              setState(() => _isPressed = false);
              _animationController.reverse();
              widget.onPressed();
            }
          },
          onTapCancel: () {
            if (canRevert) {
              setState(() => _isPressed = false);
              _animationController.reverse();
            }
          },
            child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: canRevert
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: _isPressed
                            ? [hoverColor, orangeColor]
                            : [orangeColor, hoverColor],
                      )
                    : null,
                color: canRevert ? null : disabledColor,
                shape: BoxShape.circle,
                boxShadow: canRevert
                    ? [
                        BoxShadow(
                          color: orangeColor.withOpacity(_isPressed ? 0.5 : 0.4),
                          blurRadius: _isPressed ? 12 : 8,
                          offset: Offset(0, _isPressed ? 3 : 2),
                          spreadRadius: _isPressed ? 1 : 0,
                        ),
                      ]
                    : [],
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

