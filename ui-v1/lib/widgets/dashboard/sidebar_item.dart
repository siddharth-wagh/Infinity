import 'package:flutter/material.dart';
// import 'package:phosphor_flutter/phosphor_flutter.dart';

class SidebarItem extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isActive;
  final bool isCollapsed;
  final VoidCallback onTap;

  const SidebarItem({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.isActive,
    required this.isCollapsed,
    required this.onTap,
  });

  @override
  State<SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<SidebarItem>
    with TickerProviderStateMixin {
  late AnimationController _hoverController;
  late AnimationController _scaleController;
  late AnimationController _rippleController;
  late Animation<double> _hoverAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;
  
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _hoverAnimation = CurvedAnimation(
      parent: _hoverController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeOutBack,
    );
    _rippleAnimation = CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _hoverController.dispose();
    _scaleController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
        _scaleController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
        _scaleController.reverse();
      },
      child: GestureDetector(
        onTap: () {
          _rippleController.forward().then((_) {
            _rippleController.reset();
          });
          widget.onTap();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _hoverAnimation,
            _scaleAnimation,
            _rippleAnimation,
          ]),
          builder: (context, child) {
            return Transform.scale(
              scale: 1.0 + (_scaleAnimation.value * 0.05),
              child: Container(
                height: 56,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: _getBackgroundColor(),
                  borderRadius: BorderRadius.circular(28), // Pill shape
                  boxShadow: _getBoxShadow(),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(28),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: widget.isCollapsed ? 16 : 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          // Icon with color animation
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            child: Icon(
                              widget.icon,
                              color: _getIconColor(),
                              size: 22,
                            ),
                          ),
                          
                          if (!widget.isCollapsed) ...[
                            const SizedBox(width: 16),
                            
                            // Label with color animation
                            Expanded(
                              child: Text(
                                widget.label,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _getTextColor(),
                                  letterSpacing: 0.2,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    if (widget.isActive) {
      return widget.color;
    } else if (_isHovered) {
      return widget.color.withOpacity(0.18);
    }
    return Colors.transparent;
  }

  Color _getIconColor() {
    if (widget.isActive) {
      return Colors.white;
    } else if (_isHovered) {
      return widget.color;
    }
    return const Color(0xFFF0F4FF);
  }

  Color _getTextColor() {
    if (widget.isActive) {
      return Colors.white;
    } else if (_isHovered) {
      return Colors.white;
    }
    return const Color(0xFFF0F4FF);
  }

  List<BoxShadow> _getBoxShadow() {
    if (widget.isActive) {
      return [
        BoxShadow(
          color: widget.color.withOpacity(0.4),
          blurRadius: 18,
          offset: const Offset(0, 4),
        ),
      ];
    } else if (_isHovered) {
      return [
        BoxShadow(
          color: widget.color.withOpacity(0.35),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
    }
    return [];
  }
}




















