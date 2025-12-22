import 'package:flutter/material.dart';
import 'universal_original_wrapper.dart';

/// Wrapper widget that adds floating buttons and original scroll navigation to any screen
/// Uses the original scroll arrows - centered vertically on the right edge
class ShardulWrapper extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final bool enableScrollArrows;

  const ShardulWrapper({
    super.key, 
    required this.child,
    this.scrollController,
    this.enableScrollArrows = true,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalOriginalWrapper.full(
      scrollController: scrollController,
      enableScrollArrows: enableScrollArrows,
      child: child,
    );
  }
}












/// Wrapper widget that adds floating buttons and original scroll navigation to any screen
/// Uses the original scroll arrows - centered vertically on the right edge
class ShardulWrapper extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final bool enableScrollArrows;

  const ShardulWrapper({
    super.key, 
    required this.child,
    this.scrollController,
    this.enableScrollArrows = true,
  });

  @override
  Widget build(BuildContext context) {
    return UniversalOriginalWrapper.full(
      scrollController: scrollController,
      enableScrollArrows: enableScrollArrows,
      child: child,
    );
  }
}






























