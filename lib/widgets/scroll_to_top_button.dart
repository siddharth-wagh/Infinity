import 'package:flutter/material.dart';

class ScrollToTopButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  
  const ScrollToTopButton({
    super.key,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      onPressed: onPressed,
      backgroundColor: backgroundColor ?? const Color(0xFFD4AF37),
      heroTag: 'scrollToTop',
      child: Icon(
        Icons.keyboard_arrow_up,
        color: iconColor ?? Colors.white,
      ),
      tooltip: 'Scroll to top',
    );
  }
}





