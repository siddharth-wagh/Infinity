import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../shared/indian_currency_formatter.dart';
import '../shared/indian_currency_utils.dart';

/// A wrapper widget that adds Indian text representation below any money input field
class MoneyFieldWithText extends StatefulWidget {
  final Widget child;
  final TextEditingController controller;
  final bool showText;

  const MoneyFieldWithText({
    super.key,
    required this.child,
    required this.controller,
    this.showText = true,
  });

  @override
  State<MoneyFieldWithText> createState() => _MoneyFieldWithTextState();
}

class _MoneyFieldWithTextState extends State<MoneyFieldWithText> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
    
    // Listen to controller changes
    widget.controller.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Wrap the child widget with focus detection
        Focus(
          focusNode: _focusNode,
          child: widget.child,
        ),
        // Show Indian text representation below the field (always show when there's a value)
        if (widget.showText && widget.controller.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _getIndianText(),
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
      ],
    );
  }

  String _getIndianText() {
    final value = IndianCurrencyFormatter.extractValue(widget.controller.text);
    if (value == 0) return '';
    return IndianCurrencyUtils.convertToIndianText(value.toInt());
  }
}

/// Helper widget to create a money input field with Indian text representation
class MoneyInputField extends StatelessWidget {
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final bool showText;

  const MoneyInputField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.onChanged,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return MoneyFieldWithText(
      controller: controller,
      showText: showText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E3A8A), // deepBlue
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [IndianCurrencyFormatter()],
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: const Color(0xFFD4AF37)), // primaryGold
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2), // primaryGold
              ),
              filled: true,
              fillColor: const Color(0xFFF8FAFC), // softWhite
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}



























