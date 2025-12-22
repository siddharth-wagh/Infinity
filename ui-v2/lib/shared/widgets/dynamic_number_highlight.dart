import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Dynamic highlighting widget for important numbers
/// Creates visual impact through animations and color changes
class DynamicNumberHighlight extends StatefulWidget {
  final String value;
  final String? label;
  final Color? baseColor;
  final Color? highlightColor;
  final double fontSize;
  final FontWeight fontWeight;
  final bool isImportant;
  final bool showAnimation;
  final Duration animationDuration;
  final String? prefix;
  final String? suffix;

  const DynamicNumberHighlight({
    super.key,
    required this.value,
    this.label,
    this.baseColor,
    this.highlightColor,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w600,
    this.isImportant = false,
    this.showAnimation = true,
    this.animationDuration = const Duration(milliseconds: 2000),
    this.prefix,
    this.suffix,
  });

  @override
  State<DynamicNumberHighlight> createState() => _DynamicNumberHighlightState();
}

class _DynamicNumberHighlightState extends State<DynamicNumberHighlight>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _scaleController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _scaleAnimation;
  
  bool _isHighlighted = false;
  Color? _currentColor;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _determineHighlightState();
  }

  void _initializeAnimations() {
    // Pulse animation for breathing effect
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Glow animation for color intensity
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    // Scale animation for emphasis
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    // Listen to animations
    _pulseAnimation.addListener(() => setState(() {}));
    _glowAnimation.addListener(() => setState(() {}));
    _scaleAnimation.addListener(() => setState(() {}));
  }

  void _determineHighlightState() {
    // Determine if this number should be highlighted based on value
    final numericValue = _parseNumericValue(widget.value);
    
    if (numericValue != null) {
      // Highlight based on magnitude or special values
      _isHighlighted = _shouldHighlight(numericValue);
      
      if (_isHighlighted && widget.showAnimation) {
        _startAnimations();
      }
    }
    
    _currentColor = _isHighlighted 
        ? (widget.highlightColor ?? _getDynamicHighlightColor(numericValue))
        : (widget.baseColor ?? Colors.black87);
  }

  double? _parseNumericValue(String value) {
    // Remove currency symbols, commas, and other formatting
    final cleanValue = value.replaceAll(RegExp(r'[₹,\s%]'), '');
    return double.tryParse(cleanValue);
  }

  bool _shouldHighlight(double value) {
    // Highlight rules for different scenarios
    if (widget.isImportant) return true;
    
    // Highlight large amounts (over 1 lakh)
    if (value >= 100000) return true;
    
    // Highlight negative values (deficits)
    if (value < 0) return true;
    
    // Highlight high percentages (over 20%)
    if (widget.value.contains('%') && value >= 20) return true;
    
    // Highlight zero values (might be important)
    if (value == 0) return true;
    
    return false;
  }

  Color _getDynamicHighlightColor(double? value) {
    if (value == null) return Colors.blue;
    
    if (value < 0) {
      // Red for negative values
      return Colors.red.shade600;
    } else if (value >= 1000000) {
      // Gold for very large amounts (1M+)
      return const Color(0xFFD4AF37);
    } else if (value >= 100000) {
      // Green for large amounts (1L+)
      return Colors.green.shade600;
    } else if (value == 0) {
      // Orange for zero values
      return Colors.orange.shade600;
    } else {
      // Blue for other important values
      return Colors.blue.shade600;
    }
  }

  void _startAnimations() {
    if (widget.showAnimation) {
      _pulseController.repeat(reverse: true);
      _glowController.repeat(reverse: true);
      
      // Trigger scale animation once
      _scaleController.forward().then((_) {
        _scaleController.reverse();
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnimation, _glowAnimation, _scaleAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _isHighlighted ? _scaleAnimation.value : 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: _isHighlighted ? LinearGradient(
                colors: [
                  _currentColor!.withOpacity(0.1),
                  _currentColor!.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ) : null,
              border: _isHighlighted ? Border.all(
                color: _currentColor!.withOpacity(0.3),
                width: 1.5,
              ) : null,
              boxShadow: _isHighlighted ? [
                BoxShadow(
                  color: _currentColor!.withOpacity(0.2),
                  blurRadius: 8 * _glowAnimation.value,
                  spreadRadius: 2 * _glowAnimation.value,
                ),
              ] : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.label != null) ...[
                  Text(
                    widget.label!,
                    style: TextStyle(
                      fontSize: widget.fontSize * 0.7,
                      fontWeight: FontWeight.w500,
                      color: _currentColor!.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.prefix != null) ...[
                      Text(
                        widget.prefix!,
                        style: TextStyle(
                          fontSize: widget.fontSize * 0.8,
                          fontWeight: widget.fontWeight,
                          color: _currentColor,
                        ),
                      ),
                      const SizedBox(width: 2),
                    ],
                    Transform.scale(
                      scale: _isHighlighted ? _pulseAnimation.value : 1.0,
                      child: Text(
                        widget.value,
                        style: TextStyle(
                          fontSize: widget.fontSize,
                          fontWeight: widget.fontWeight,
                          color: _currentColor,
                          shadows: _isHighlighted ? [
                            Shadow(
                              color: _currentColor!.withOpacity(0.3),
                              blurRadius: 4,
                            ),
                          ] : null,
                        ),
                      ),
                    ),
                    if (widget.suffix != null) ...[
                      const SizedBox(width: 2),
                      Text(
                        widget.suffix!,
                        style: TextStyle(
                          fontSize: widget.fontSize * 0.8,
                          fontWeight: widget.fontWeight,
                          color: _currentColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Specialized widget for currency amounts
class DynamicCurrencyHighlight extends StatelessWidget {
  final double amount;
  final String? label;
  final bool isImportant;
  final bool showAnimation;

  const DynamicCurrencyHighlight({
    super.key,
    required this.amount,
    this.label,
    this.isImportant = false,
    this.showAnimation = true,
  });

  String _formatCurrency(double amount) {
    // Import IndianCurrencyUtils for formatting
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(1)}Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(1)}L';
    } else {
      // Use Indian comma system (no K suffix)
      return _formatIndianNumber(amount.toStringAsFixed(0));
    }
  }

  String _formatIndianNumber(String number) {
    if (number.length <= 3) return number;
    
    // Reverse the string to work from right to left
    String reversed = number.split('').reversed.join('');
    List<String> parts = [];
    
    // Take first 3 digits
    parts.add(reversed.substring(0, 3));
    
    // Take remaining digits in groups of 2
    for (int i = 3; i < reversed.length; i += 2) {
      int end = (i + 2 <= reversed.length) ? i + 2 : reversed.length;
      parts.add(reversed.substring(i, end));
    }
    
    // Join with commas and reverse back
    String result = parts.join(',');
    return result.split('').reversed.join('');
  }

  @override
  Widget build(BuildContext context) {
    return DynamicNumberHighlight(
      value: _formatCurrency(amount),
      label: label,
      prefix: '₹',
      isImportant: isImportant,
      showAnimation: showAnimation,
      fontSize: 20,
      fontWeight: FontWeight.w700,
    );
  }
}

/// Specialized widget for percentages
class DynamicPercentageHighlight extends StatelessWidget {
  final double percentage;
  final String? label;
  final bool isImportant;
  final bool showAnimation;

  const DynamicPercentageHighlight({
    super.key,
    required this.percentage,
    this.label,
    this.isImportant = false,
    this.showAnimation = true,
  });

  @override
  Widget build(BuildContext context) {
    return DynamicNumberHighlight(
      value: '${percentage.toStringAsFixed(1)}%',
      label: label,
      isImportant: isImportant,
      showAnimation: showAnimation,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    );
  }
}

