import 'package:flutter/material.dart';
import 'calculator_disclaimer.dart';
import 'scroll_to_top_button.dart';

/// A wrapper widget that adds disclaimer header and scroll buttons to calculators
class CalculatorLayoutWithDisclaimer extends StatefulWidget {
  final Widget body;
  final ScrollController? scrollController;
  final Color? scrollButtonColor;
  
  const CalculatorLayoutWithDisclaimer({
    super.key,
    required this.body,
    this.scrollController,
    this.scrollButtonColor,
  });

  @override
  State<CalculatorLayoutWithDisclaimer> createState() => _CalculatorLayoutWithDisclaimerState();
}

class _CalculatorLayoutWithDisclaimerState extends State<CalculatorLayoutWithDisclaimer> {
  late ScrollController _internalScrollController;
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _internalScrollController = widget.scrollController ?? ScrollController();
    _internalScrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _internalScrollController.dispose();
    } else {
      _internalScrollController.removeListener(_onScroll);
    }
    super.dispose();
  }

  void _onScroll() {
    if (_internalScrollController.hasClients) {
      final shouldShow = _internalScrollController.offset > 100;
      if (_showScrollToTop != shouldShow) {
        setState(() {
          _showScrollToTop = shouldShow;
        });
      }
    }
  }

  void _scrollToTop() {
    _internalScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const CalculatorDisclaimer(),
            Expanded(
              child: widget.body,
            ),
          ],
        ),
        if (_showScrollToTop)
          Positioned(
            bottom: 24,
            right: 24,
            child: ScrollToTopButton(
              onPressed: _scrollToTop,
              backgroundColor: widget.scrollButtonColor,
            ),
          ),
      ],
    );
  }
}





