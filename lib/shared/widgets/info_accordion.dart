import 'package:flutter/material.dart';

/// Accordion widget for organizing information in collapsible sections
class InfoAccordion extends StatefulWidget {
  final List<AccordionSection> sections;
  final bool allowMultipleExpanded;
  final Duration animationDuration;
  final EdgeInsets padding;
  final ScrollController? scrollController;

  const InfoAccordion({
    super.key,
    required this.sections,
    this.allowMultipleExpanded = false,
    this.animationDuration = const Duration(milliseconds: 300),
    this.padding = const EdgeInsets.all(16),
    this.scrollController,
  });

  @override
  State<InfoAccordion> createState() => _InfoAccordionState();
}

class _InfoAccordionState extends State<InfoAccordion> {
  final Set<int> _expandedSections = <int>{};
  final Map<int, GlobalKey> _sectionKeys = {};

  @override
  void initState() {
    super.initState();
    // Create GlobalKeys for each section
    for (int i = 0; i < widget.sections.length; i++) {
      _sectionKeys[i] = GlobalKey();
    }
  }

  void _toggleSection(int index) {
    final wasExpanded = _expandedSections.contains(index);
    
    setState(() {
      if (wasExpanded) {
        _expandedSections.remove(index);
      } else {
        if (!widget.allowMultipleExpanded) {
          _expandedSections.clear();
        }
        _expandedSections.add(index);
      }
    });

    // Auto-scroll to the opened section
    if (!wasExpanded && widget.scrollController != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSection(index);
      });
    }
  }

  void _scrollToSection(int index) {
    final key = _sectionKeys[index];
    if (key?.currentContext != null) {
      // Use Scrollable.ensureVisible for automatic scrolling
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: widget.animationDuration,
        curve: Curves.easeInOut,
        alignment: 0.1, // Position the section at 10% from top
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding,
      child: Column(
        children: widget.sections.asMap().entries.map((entry) {
          final index = entry.key;
          final section = entry.value;
          final isExpanded = _expandedSections.contains(index);

          return Container(
            key: _sectionKeys[index],
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: isExpanded 
                    ? section.accentColor.withOpacity(0.3)
                    : Colors.grey.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                // Header
                InkWell(
                  onTap: () => _toggleSection(index),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isExpanded ? LinearGradient(
                        colors: [
                          section.accentColor.withOpacity(0.1),
                          section.accentColor.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ) : null,
                    ),
                    child: Row(
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: section.accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Icon(
                            section.icon,
                            color: section.accentColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 14),
                        
                        // Title and subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                section.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                              if (section.subtitle != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  section.subtitle!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        // Expand/Collapse icon
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: widget.animationDuration,
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: section.accentColor,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Content
                AnimatedContainer(
                  duration: widget.animationDuration,
                  curve: Curves.easeInOut,
                  height: isExpanded ? null : 0,
                  child: AnimatedOpacity(
                    duration: widget.animationDuration,
                    opacity: isExpanded ? 1.0 : 0.0,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: section.content,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Individual accordion section
class AccordionSection {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget content;

  const AccordionSection({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.content,
  });
}

/// Quick stats card for accordion content with animated highlighting
class QuickStatsCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isHighlighted;
  final bool showAnimation;

  const QuickStatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.isHighlighted = false,
    this.showAnimation = true,
  });

  @override
  State<QuickStatsCard> createState() => _QuickStatsCardState();
}

class _QuickStatsCardState extends State<QuickStatsCard>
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
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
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
  void didUpdateWidget(QuickStatsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && widget.showAnimation) {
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: widget.isHighlighted && _glowAnimation.value > 0
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.3 * _glowAnimation.value),
                      blurRadius: 15 * _glowAnimation.value,
                      spreadRadius: 2 * _glowAnimation.value,
                    ),
                  ]
                : null,
          ),
          child: child,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isHighlighted 
              ? widget.color.withOpacity(0.1)
              : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isHighlighted 
                ? widget.color.withOpacity(0.3)
                : Colors.grey.withOpacity(0.2),
            width: widget.isHighlighted ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.icon,
                color: widget.color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Text(
                      widget.value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: widget.isHighlighted ? widget.color : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

