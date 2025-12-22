import 'package:flutter/material.dart';
import '../widgets/enhanced_scroll_arrows.dart';
import '../features/shardul/widgets/shardul_floating_button.dart';
import '../widgets/home_floating_button.dart';

/// Universal wrapper with enhanced scroll arrows - always visible on every page
/// Arrows are centered vertically on the right edge with improved functionality
class UniversalOriginalWrapper extends StatelessWidget {
  final Widget child;
  final ScrollController? scrollController;
  final bool enableScrollArrows;
  final bool enableShardulButton;
  final bool enableHomeButton;

  const UniversalOriginalWrapper({
    super.key,
    required this.child,
    this.scrollController,
    this.enableScrollArrows = true,
    this.enableShardulButton = true,
    this.enableHomeButton = true,
  });

  /// Convenience constructor for dashboard (scroll arrows + shardul button)
  UniversalOriginalWrapper.dashboard({
    super.key,
    required this.child,
    this.scrollController,
  }) : enableScrollArrows = true,
       enableShardulButton = true,
       enableHomeButton = false;

  /// Convenience constructor for full features (scroll arrows + floating buttons)
  UniversalOriginalWrapper.full({
    super.key,
    required this.child,
    this.scrollController,
    this.enableScrollArrows = true,
    this.enableShardulButton = true,
    this.enableHomeButton = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        enableScrollArrows 
          ? EnhancedScrollArrows(
              scrollController: scrollController,
              scrollStep: 85.0,
              scrollDuration: const Duration(milliseconds: 350),
              arrowPadding: const EdgeInsets.only(
                right: 20.0,
              ),
              child: child,
            )
          : child,
        if (enableShardulButton) const ShardulFloatingButton(),
        if (enableHomeButton) const HomeFloatingButton(),
      ],
    );
  }
}
