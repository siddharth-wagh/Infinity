import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../shared/indian_currency_formatter.dart';
import '../shared/indian_currency_utils.dart';

/// Custom TextFormField with Indian currency formatting and grey watermark
class IndianCurrencyField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;

  const IndianCurrencyField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.onChanged,
    this.validator,
  });

  @override
  State<IndianCurrencyField> createState() => _IndianCurrencyFieldState();
}

class _IndianCurrencyFieldState extends State<IndianCurrencyField> {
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
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E3A8A), // deepBlue
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 48, // Fixed height to prevent expansion
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            keyboardType: TextInputType.number,
            inputFormatters: [IndianCurrencyFormatter()],
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: Icon(widget.icon, color: const Color(0xFFD4AF37)), // primaryGold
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              isDense: true, // Reduces internal padding
            ),
            onChanged: (value) {
              if (widget.onChanged != null) {
                widget.onChanged!(value);
              }
              setState(() {}); // Trigger rebuild to update watermark
            },
            validator: widget.validator,
          ),
        ),
        // Always show watermark when there's a value (number in words)
        SizedBox(
          height: 20, // Fixed height for watermark area
          child: widget.controller.text.isNotEmpty
              ? Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _getWatermarkText(),
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                )
              : null,
        ),
      ],
    );
  }

  String _getWatermarkText() {
    final value = IndianCurrencyFormatter.extractValue(widget.controller.text);
    if (value == 0) return '';
    return IndianCurrencyUtils.convertToIndianText(value.toInt());
  }

}
