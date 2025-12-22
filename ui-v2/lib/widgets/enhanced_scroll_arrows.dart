import 'package:flutter/material.dart';

/// Enhanced scroll navigation arrows that work with any scrollable content
/// Automatically detects scrollable widgets and positions arrows correctly
class EnhancedScrollArrows extends StatefulWidget {
  final Widget child;
  final ScrollController? scrollController;
  final double scrollStep;
  final Duration scrollDuration;
  final EdgeInsets arrowPadding;
  final bool enableScrollArrows;

  const EnhancedScrollArrows({
    super.key,
    required this.child,
    this.scrollController,
    this.scrollStep = 100.0,
    this.scrollDuration = const Duration(milliseconds: 100),
    this.arrowPadding = const EdgeInsets.all(16.0),
    this.enableScrollArrows = true,
  });

  @override
  State<EnhancedScrollArrows> createState() => _EnhancedScrollArrowsState();
}

class _EnhancedScrollArrowsState extends State<EnhancedScrollArrows>
    with TickerProviderStateMixin {
  late AnimationController _upArrowController;
  late AnimationController _downArrowController;
  late Animation<double> _upArrowAnimation;
  late Animation<double> _downArrowAnimation;
  
  bool _isScrollingUp = false;
  bool _isScrollingDown = false;
  bool _canScrollUp = true;
  bool _canScrollDown = true;
  ScrollController? _detectedController;
  ScrollMetrics? _scrollMetrics;
  int _detectionAttempts = 0;
  static const int _maxDetectionAttempts = 10;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers
    _upArrowController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _downArrowController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _upArrowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _upArrowController, curve: Curves.easeInOut),
    );
    _downArrowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _downArrowController, curve: Curves.easeInOut),
    );
    
    // Start with arrows visible
    _upArrowController.forward();
    _downArrowController.forward();
    
    // Initial state check
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _detectScrollController();
      _updateScrollState();
    });
  }

  @override
  void dispose() {
    _upArrowController.dispose();
    _downArrowController.dispose();
    _detectedController?.removeListener(_updateScrollState);
    super.dispose();
  }

  void _detectScrollController() {
    // Try to get the scroll controller from the widget first
    if (widget.scrollController != null) {
      _detectedController = widget.scrollController;
      _detectedController!.addListener(_updateScrollState);
      // Schedule a check after frame build
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollState());
      return;
    }
    
    // Otherwise, try to detect it from the context using PrimaryScrollController
    final primaryController = PrimaryScrollController.maybeOf(context);
    if (primaryController != null) {
      _detectedController = primaryController;
      _detectedController!.addListener(_updateScrollState);
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollState());
      return;
    }
    
    // Try to find ScrollableState and get its controller
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scrollableState = context.findAncestorStateOfType<ScrollableState>();
      if (scrollableState != null && scrollableState.widget.controller != null) {
        _detectedController = scrollableState.widget.controller;
        _detectedController!.addListener(_updateScrollState);
        _updateScrollState();
        return;
      }
      
      // Schedule periodic checks if controller not yet found
      _attemptControllerDetection();
    });
  }

  void _attemptControllerDetection() {
    // Retry detection periodically until controller is found (with max attempts)
    if (_detectedController == null && mounted && _detectionAttempts < _maxDetectionAttempts) {
      _detectionAttempts++;
      final primaryController = PrimaryScrollController.maybeOf(context);
      if (primaryController != null) {
        _detectedController = primaryController;
        _detectedController!.addListener(_updateScrollState);
        _updateScrollState();
        return;
      }
      // Schedule another check
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _attemptControllerDetection();
      });
    }
  }

  void _updateScrollState() {
    // If no controller detected yet, keep arrows visible (optimistic)
    if (_detectedController == null) {
      setState(() {
        _canScrollUp = true;
        _canScrollDown = true;
      });
      _upArrowController.forward();
      _downArrowController.forward();
      return;
    }
    
    final controller = _detectedController!;
    
    // If controller not attached yet, keep arrows visible and check again
    if (!controller.hasClients) {
      if (mounted) {
        setState(() {
          _canScrollUp = true;
          _canScrollDown = true;
        });
        _upArrowController.forward();
        _downArrowController.forward();
        // Schedule another check after frame
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _updateScrollState();
        });
      }
      return;
    }
    
    // Controller is attached - check actual scroll state
    final position = controller.position;
    final canScrollUp = position.pixels > 0;
    final canScrollDown = position.pixels < position.maxScrollExtent;
    
    if (canScrollUp != _canScrollUp || canScrollDown != _canScrollDown) {
      setState(() {
        _canScrollUp = canScrollUp;
        _canScrollDown = canScrollDown;
      });
      if (_canScrollUp) {
        _upArrowController.forward();
      } else {
        _upArrowController.reverse();
      }
      if (_canScrollDown) {
        _downArrowController.forward();
      } else {
        _downArrowController.reverse();
      }
    }
  }

  void _startScrollingUp() {
    if (!_canScrollUp || _isScrollingUp) return;
    setState(() => _isScrollingUp = true);
    _scrollUp();
  }

  void _stopScrollingUp() {
    setState(() => _isScrollingUp = false);
  }

  void _startScrollingDown() {
    if (!_canScrollDown || _isScrollingDown) return;
    setState(() => _isScrollingDown = true);
    _scrollDown();
  }

  void _stopScrollingDown() {
    setState(() => _isScrollingDown = false);
  }

  ScrollController? _findScrollController() {
    // Priority 1: Explicitly passed controller
    if (widget.scrollController != null) {
      return widget.scrollController;
    }
    
    // Priority 2: PrimaryScrollController from context
    final primaryController = PrimaryScrollController.maybeOf(context);
    if (primaryController != null && primaryController.hasClients) {
      return primaryController;
    }
    
    // Priority 3: Find ScrollableState and get its controller
    final scrollableState = context.findAncestorStateOfType<ScrollableState>();
    if (scrollableState != null && scrollableState.widget.controller != null) {
      final controller = scrollableState.widget.controller;
      if (controller != null && controller.hasClients) {
        return controller;
      }
    }
    
    // Priority 4: Try to find any ScrollController in the widget tree
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null) {
      // Try to get controller from Scrollable
      final scrollableState = Scrollable.maybeOf(context);
      if (scrollableState != null) {
        // Use the position directly if available
        try {
          final position = scrollableState.position;
          if (position != null) {
            // Create a temporary controller attached to this position
            return _detectedController;
          }
        } catch (e) {
          // Position not available yet
        }
      }
    }
    
    return _detectedController;
  }

  void _scrollUp() {
    if (!_isScrollingUp || !_canScrollUp) return;
    final controller = _findScrollController();
    if (controller == null || !controller.hasClients) {
      // Try again after a short delay
      Future.delayed(const Duration(milliseconds: 50), () {
        if (_isScrollingUp && mounted) _scrollUp();
      });
      return;
    }
    controller.animateTo(
      (controller.offset - widget.scrollStep).clamp(0.0, controller.position.maxScrollExtent),
      duration: widget.scrollDuration,
      curve: Curves.easeOut,
    );
    Future.delayed(widget.scrollDuration, () {
      if (_isScrollingUp && controller.hasClients && mounted) _scrollUp();
    });
  }

  void _scrollDown() {
    if (!_isScrollingDown || !_canScrollDown) return;
    final controller = _findScrollController();
    if (controller == null || !controller.hasClients) {
      // Try again after a short delay
      Future.delayed(const Duration(milliseconds: 50), () {
        if (_isScrollingDown && mounted) _scrollDown();
      });
      return;
    }
    controller.animateTo(
      (controller.offset + widget.scrollStep).clamp(0.0, controller.position.maxScrollExtent),
      duration: widget.scrollDuration,
      curve: Curves.easeOut,
    );
    Future.delayed(widget.scrollDuration, () {
      if (_isScrollingDown && controller.hasClients && mounted) _scrollDown();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enableScrollArrows) {
      return widget.child;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            // Try to detect controller from scroll notifications when scrolling occurs
            if (_detectedController == null || !_detectedController!.hasClients) {
              // Find ScrollableState from the widget's context
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) return;
                final scrollableState = context.findAncestorStateOfType<ScrollableState>();
                if (scrollableState != null && scrollableState.widget.controller != null) {
                  final controller = scrollableState.widget.controller;
                  if (controller != null && controller.hasClients) {
                    if (_detectedController != controller) {
                      _detectedController?.removeListener(_updateScrollState);
                      _detectedController = controller;
                      _detectedController!.addListener(_updateScrollState);
                      _updateScrollState();
                    }
                  }
                }
              });
            }
            
            if (notification is ScrollUpdateNotification) {
              if (notification.metrics is ScrollMetrics) {
                final metrics = notification.metrics;
                _scrollMetrics = metrics;
                final canScrollUp = metrics.pixels > 0;
                final canScrollDown = metrics.pixels < metrics.maxScrollExtent;
                
                if (canScrollUp != _canScrollUp || canScrollDown != _canScrollDown) {
                  setState(() {
                    _canScrollUp = canScrollUp;
                    _canScrollDown = canScrollDown;
                  });
                  
                  if (_canScrollUp) {
                    _upArrowController.forward();
                  } else {
                    _upArrowController.reverse();
                  }
                  
                  if (_canScrollDown) {
                    _downArrowController.forward();
                  } else {
                    _downArrowController.reverse();
                  }
                }
              }
            }
            return false;
          },
          child: widget.child,
        ),
        // Positioned column with both arrows - at top level of Stack
        Positioned(
          right: widget.arrowPadding.right,
          bottom: MediaQuery.of(context).size.height * 0.35,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Up arrow
              AnimatedBuilder(
                animation: _upArrowAnimation,
                builder: (context, child) {
                  // Show arrow if we can scroll up OR if controller not yet detected (optimistic)
                  final shouldShow = _canScrollUp || _detectedController == null || !_detectedController!.hasClients;
                  return Opacity(
                    opacity: shouldShow ? (_upArrowAnimation.value.clamp(0.3, 1.0)) : 0.0,
                    child: IgnorePointer(
                      ignoring: !_canScrollUp,
                      child: GestureDetector(
                        onTapDown: (_) => _startScrollingUp(),
                        onTapUp: (_) => _stopScrollingUp(),
                        onTapCancel: () => _stopScrollingUp(),
                        child: Material(
                          elevation: 8,
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Icon(
                              Icons.keyboard_arrow_up,
                              size: 30,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              // Down arrow
              AnimatedBuilder(
                animation: _downArrowAnimation,
                builder: (context, child) {
                  // Show arrow if we can scroll down OR if controller not yet detected (optimistic)
                  final shouldShow = _canScrollDown || _detectedController == null || !_detectedController!.hasClients;
                  return Opacity(
                    opacity: shouldShow ? (_downArrowAnimation.value.clamp(0.3, 1.0)) : 0.0,
                    child: IgnorePointer(
                      ignoring: !_canScrollDown,
                      child: GestureDetector(
                        onTapDown: (_) => _startScrollingDown(),
                        onTapUp: (_) => _stopScrollingDown(),
                        onTapCancel: () => _stopScrollingDown(),
                        child: Material(
                          elevation: 8,
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              size: 30,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}















