import 'package:flutter/material.dart';
import 'universal_original_wrapper.dart';

/// Specialized wrapper for pages that need original scroll arrows but not floating buttons
/// Arrows are centered vertically on the right edge
class ScrollOnlyWrapper extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final double scrollStep;
  final Duration scrollDuration;

  const ScrollOnlyWrapper({
    super.key,
    required this.child,
    this.scrollController,
    this.scrollStep = 100.0,
    this.scrollDuration = const Duration(milliseconds: 100),
  });

  @override
  Widget build(BuildContext context) {
    return UniversalOriginalWrapper.dashboard(
      scrollController: scrollController,
      child: child,
    );
  }
}
