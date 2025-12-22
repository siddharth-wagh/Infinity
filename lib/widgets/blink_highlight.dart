import 'package:flutter/material.dart';

/// A reusable overlay animation that produces a subtle blink/highlight
/// whenever [trigger] increments. Useful for visually confirming that
/// an action (like bulk add) succeeded.
class BlinkHighlight extends StatefulWidget {
  const BlinkHighlight({
    super.key,
    required this.child,
    required this.trigger,
    this.color = const Color(0xFF10B981),
    this.borderRadius,
    this.blinkDuration = const Duration(milliseconds: 260),
    this.blinkCount = 3,
  });

  /// The widget to render beneath the animated overlay.
  final Widget child;

  /// Increment this value to play the blink animation once.
  final int trigger;

  /// Highlight color used for the blink overlay.
  final Color color;

  /// Optional border radius so the overlay matches the child.
  final BorderRadius? borderRadius;

  /// Duration for a single blink (forward animation).
  final Duration blinkDuration;

  /// Number of forward/reverse cycles to play per trigger.
  final int blinkCount;

  @override
  State<BlinkHighlight> createState() => _BlinkHighlightState();
}

class _BlinkHighlightState extends State<BlinkHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late int _lastTrigger;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.blinkDuration,
    );
    _opacityAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _lastTrigger = widget.trigger;
  }

  @override
  void didUpdateWidget(covariant BlinkHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != _lastTrigger) {
      _lastTrigger = widget.trigger;
      if (widget.trigger > 0) {
        _playBlink();
      }
    }
    if (oldWidget.blinkDuration != widget.blinkDuration) {
      _controller.duration = widget.blinkDuration;
    }
  }

  void _playBlink() {
    _controller
      ..stop()
      ..reset()
      ..repeat(reverse: true);

    Future.delayed(widget.blinkDuration * widget.blinkCount, () {
      if (!mounted) return;
      _controller
        ..stop()
        ..value = 0.0;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = widget.borderRadius ?? BorderRadius.circular(12);

    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _opacityAnimation,
                builder: (_, __) {
                  final opacity = _opacityAnimation.value;
                  if (opacity <= 0) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(opacity * 0.6),
                      borderRadius: borderRadius,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}






















