import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NavigationArrows extends StatefulWidget {
  final ScrollController? controller;
  final double scrollFactor;
  final Duration duration;

  const NavigationArrows({
    super.key,
    this.controller,
    this.scrollFactor = 0.85,
    this.duration = const Duration(milliseconds: 350),
  });

  @override
  State<NavigationArrows> createState() => _NavigationArrowsState();
}

class _NavigationArrowsState extends State<NavigationArrows> {
  ScrollController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _detectController();
    });
  }

  void _detectController() {
    // Priority: passed controller → primary scroll → scrollable position
    _controller = widget.controller ?? PrimaryScrollController.maybeOf(context);
    
    if (_controller == null) {
      // Try to find Scrollable.of(context) and use its position directly
      final scrollable = Scrollable.maybeOf(context);
      if (scrollable != null && scrollable.position.axis == Axis.vertical) {
        // We'll use the scrollable's position directly in _scroll method
        _controller = ScrollController();
      } else {
        // Fallback: create a new controller
        _controller = ScrollController();
      }
    }
    setState(() {});
  }

  void _scroll(double offset) {
    // Try to use the controller first
    final c = _controller;
    if (c != null && c.hasClients) {
      final pos = c.position;
      final target = (pos.pixels + offset)
          .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      c.animateTo(
        target,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
      );
      return;
    }
    
    // Fallback: use Scrollable.of(context) directly
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null && scrollable.position.axis == Axis.vertical) {
      final pos = scrollable.position;
      final target = (pos.pixels + offset)
          .clamp(pos.minScrollExtent, pos.maxScrollExtent);
      pos.animateTo(
        target,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _scrollUp() {
    // Try to use the controller first
    final c = _controller;
    if (c != null && c.hasClients) {
      final amount = c.position.viewportDimension * widget.scrollFactor;
      _scroll(-amount);
      return;
    }
    
    // Fallback: use Scrollable.of(context) directly
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null && scrollable.position.axis == Axis.vertical) {
      final amount = scrollable.position.viewportDimension * widget.scrollFactor;
      _scroll(-amount);
    }
  }

  void _scrollDown() {
    // Try to use the controller first
    final c = _controller;
    if (c != null && c.hasClients) {
      final amount = c.position.viewportDimension * widget.scrollFactor;
      _scroll(amount);
      return;
    }
    
    // Fallback: use Scrollable.of(context) directly
    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null && scrollable.position.axis == Axis.vertical) {
      final amount = scrollable.position.viewportDimension * widget.scrollFactor;
      _scroll(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20,
      bottom: MediaQuery.of(context).size.height * 0.35,
      child: KeyboardListener(
        focusNode: FocusNode()..requestFocus(),
        onKeyEvent: (KeyEvent e) {
          if (e is KeyDownEvent) {
            if (e.logicalKey == LogicalKeyboardKey.arrowUp) _scrollUp();
            if (e.logicalKey == LogicalKeyboardKey.arrowDown) _scrollDown();
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _navButton(Icons.keyboard_arrow_up, _scrollUp),
            const SizedBox(height: 10),
            _navButton(Icons.keyboard_arrow_down, _scrollDown),
          ],
        ),
      ),
    );
  }

  Widget _navButton(IconData icon, VoidCallback onTap) {
    return Material(
      elevation: 5,
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 50,
          height: 50,
          child: Icon(icon, size: 30, color: Colors.blueAccent),
        ),
      ),
    );
  }
}