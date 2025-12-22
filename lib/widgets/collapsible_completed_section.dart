import 'package:flutter/material.dart';

class CollapsibleCompletedSection extends StatefulWidget {
  final int completedCount;
  final String itemType; // e.g., "Tasks", "Touchpoints", "EBUs", "NCAs"
  final List<Widget> completedItems;
  final Color accentColor;

  const CollapsibleCompletedSection({
    Key? key,
    required this.completedCount,
    required this.itemType,
    required this.completedItems,
    this.accentColor = const Color(0xFF10B981),
  }) : super(key: key);

  @override
  State<CollapsibleCompletedSection> createState() => _CollapsibleCompletedSectionState();
}

class _CollapsibleCompletedSectionState extends State<CollapsibleCompletedSection> 
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  int _previousCompletedCount = 0;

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
    // Start collapsed - only expand manually
    _animationController.value = 0.0;
    _previousCompletedCount = widget.completedCount;
  }

  @override
  void didUpdateWidget(CollapsibleCompletedSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Don't auto-expand - only expand manually
    _previousCompletedCount = widget.completedCount;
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
    if (widget.completedCount == 0) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Collapsed header bar
        InkWell(
          onTap: _toggleExpanded,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: widget.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: widget.accentColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Checkmark icon
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: widget.accentColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                
                // Completed count text
                Expanded(
                  child: Text(
                    '${widget.completedCount} Completed',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: widget.accentColor,
                    ),
                  ),
                ),
                
                // Expand/collapse icon
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: widget.accentColor,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Expanded content
        SizeTransition(
          sizeFactor: _expandAnimation,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: widget.completedItems,
            ),
          ),
        ),
      ],
    );
  }
}






