import 'package:flutter/material.dart';

class ExpandableActivitySection extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color accentColor;
  final List<Widget> items;
  final String emptyMessage;
  final int pendingCount;
  final int completedCount;
  final Widget Function()? pendingItemsBuilder;
  final Widget Function()? completedItemsBuilder;
  final VoidCallback? onCarryForward;
  final bool showCarryForwardButton;

  const ExpandableActivitySection({
    Key? key,
    required this.title,
    required this.icon,
    required this.color,
    required this.accentColor,
    this.items = const [],
    this.emptyMessage = 'No items',
    this.pendingCount = 0,
    this.completedCount = 0,
    this.pendingItemsBuilder,
    this.completedItemsBuilder,
    this.onCarryForward,
    this.showCarryForwardButton = false,
  }) : super(key: key);

  @override
  State<ExpandableActivitySection> createState() => _ExpandableActivitySectionState();
}

class _ExpandableActivitySectionState extends State<ExpandableActivitySection>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false; // Start collapsed by default
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    // Start with collapsed state
    _animationController.value = 0.0;
    
    // Add listener to auto-scroll when animation completes
    _expandAnimation.addListener(() {
      if (_expandAnimation.value >= 1.0 && _isExpanded) {
        // Animation completed, scroll to show this section
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            alignment: 0.1, // Position near top of viewport
          );
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasItems = widget.items.isNotEmpty || 
                     widget.pendingCount > 0 || 
                     widget.completedCount > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      key: ValueKey('activity-section-${widget.title}'),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: widget.accentColor.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color.withOpacity(0.1),
                    widget.accentColor.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
                    child: Row(
                children: [
                  // Icon Container
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [widget.color, widget.accentColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: widget.color.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                      child: Icon(
                      widget.icon,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  
                  // Title and Counts
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E3A8A),
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (widget.pendingCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: widget.color.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${widget.pendingCount} Pending',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: widget.color,
                                  ),
                                ),
                              ),
                            if (widget.pendingCount > 0 && widget.completedCount > 0)
                              const SizedBox(width: 8),
                            if (widget.completedCount > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${widget.completedCount} Completed',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                            if (!hasItems)
                              Text(
                                widget.emptyMessage,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B).withOpacity(0.7),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Expand/Collapse Icon

                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: widget.accentColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: widget.accentColor,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Expanded Content with Animation
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: hasItems
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        if (widget.pendingItemsBuilder != null) ...[
                          widget.pendingItemsBuilder!(),
                        ],
                        if (widget.completedItemsBuilder != null) ...[
                          const SizedBox(height: 12),
                          widget.completedItemsBuilder!(),
                        ],
                        if (widget.items.isNotEmpty) ...[
                          ...widget.items,
                        ],
                      ],
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.icon,
                            size: 48,
                            color: Color(0xFF64748B).withOpacity(0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.emptyMessage,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

