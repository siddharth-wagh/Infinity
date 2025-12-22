import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Animated value display widget with dynamic highlighting
/// Shows smooth transitions and visual feedback when values change
class AnimatedValueDisplay extends StatefulWidget {
  final String value;
  final String? label;
  final IconData? icon;
  final Color color;
  final Color? backgroundColor;
  final bool highlightOnPositive;
  final bool highlightOnNegative;
  final double threshold;
  final Duration animationDuration;
  final TextStyle? valueStyle;
  final TextStyle? labelStyle;
  final double? width;
  final double? height;
  final Alignment? alignment;

  const AnimatedValueDisplay({
    super.key,
    required this.value,
    this.label,
    this.icon,
    required this.color,
    this.backgroundColor,
    this.highlightOnPositive = false,
    this.highlightOnNegative = false,
    this.threshold = 0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.valueStyle,
    this.labelStyle,
    this.width,
    this.height,
    this.alignment,
  });

  @override
  State<AnimatedValueDisplay> createState() => _AnimatedValueDisplayState();
}

class _AnimatedValueDisplayState extends State<AnimatedValueDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;
  String _previousValue = '';

  @override
  void initState() {
    super.initState();
    _previousValue = widget.value;
    
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void didUpdateWidget(AnimatedValueDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _previousValue = oldWidget.value;
      _controller.forward(from: 0).then((_) {
        _controller.reverse();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getGradientColor() {
    if (widget.highlightOnPositive) {
      return widget.color;
    } else if (widget.highlightOnNegative) {
      return Colors.red;
    }
    return widget.color;
  }

  bool _shouldHighlight() {
    try {
      final numericValue = double.parse(widget.value.replaceAll(RegExp(r'[₹,\s]'), ''));
      if (widget.highlightOnPositive && numericValue > widget.threshold) {
        return true;
      }
      if (widget.highlightOnNegative && numericValue < widget.threshold) {
        return true;
      }
    } catch (e) {
      // Not a numeric value
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final shouldHighlight = _shouldHighlight();
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: shouldHighlight && _glowAnimation.value > 0
                ? [
                    BoxShadow(
                      color: _getGradientColor().withOpacity(0.3 * _glowAnimation.value),
                      blurRadius: 20 * _glowAnimation.value,
                      spreadRadius: 2 * _glowAnimation.value,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: shouldHighlight && _glowAnimation.value > 0
              ? LinearGradient(
                  colors: [
                    _getGradientColor().withOpacity(0.15 * _glowAnimation.value),
                    Colors.white,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: widget.backgroundColor ?? Colors.white,
          border: Border.all(
            color: shouldHighlight
                ? _getGradientColor().withOpacity(0.3)
                : Colors.grey.withOpacity(0.3),
            width: shouldHighlight ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.label != null) ...[
              Row(
                children: [
                  if (widget.icon != null) ...[
                    Icon(
                      widget.icon,
                      size: 16,
                      color: widget.color.withOpacity(0.7),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      widget.label!,
                      style: widget.labelStyle ??
                          TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade600,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Text(
                widget.value,
                style: widget.valueStyle ??
                    TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: widget.color,
                      letterSpacing: 0.5,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated gradient box for displaying metrics with shimmer effect
class AnimatedGradientBox extends StatefulWidget {
  final Widget child;
  final List<Color> colors;
  final Duration duration;
  final bool animate;

  const AnimatedGradientBox({
    super.key,
    required this.child,
    required this.colors,
    this.duration = const Duration(seconds: 2),
    this.animate = true,
  });

  @override
  State<AnimatedGradientBox> createState() => _AnimatedGradientBoxState();
}

class _AnimatedGradientBoxState extends State<AnimatedGradientBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.colors,
              begin: Alignment(-1 - _controller.value * 2, 0),
              end: Alignment(1 - _controller.value * 2, 0),
            ),
          ),
          child: widget.child,
        );
      },
    );
  }
}






















