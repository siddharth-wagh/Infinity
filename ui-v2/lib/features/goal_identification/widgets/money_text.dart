import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/indian_currency_utils.dart';

class MoneyText extends StatefulWidget {
  final double value;
  final TextStyle? style;
  final Duration animationDuration;

  const MoneyText({
    super.key,
    required this.value,
    this.style,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<MoneyText> createState() => _MoneyTextState();
}

class _MoneyTextState extends State<MoneyText> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _animation = Tween<double>(
      begin: _previousValue,
      end: widget.value,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
    _previousValue = widget.value;
  }

  @override
  void didUpdateWidget(MoneyText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animation = Tween<double>(
        begin: _previousValue,
        end: widget.value,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ));
      _previousValue = widget.value;
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  String _formatCurrency(double value) {
    return IndianCurrencyUtils.formatCurrency(value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Text(
          _formatCurrency(_animation.value),
          style: widget.style ?? const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFFE6F0FF),
          ),
        );
      },
    );
  }
}
























