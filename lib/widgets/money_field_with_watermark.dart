import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../shared/indian_currency_formatter.dart';
import '../shared/indian_currency_utils.dart';

/// Money field widget with number watermark (shows number in words)
class MoneyFieldWithWatermark extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData? icon;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;

  const MoneyFieldWithWatermark({
    super.key,
    required this.controller,
    required this.label,
    this.hint = 'Enter amount',
    this.icon,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  State<MoneyFieldWithWatermark> createState() => _MoneyFieldWithWatermarkState();
}

class _MoneyFieldWithWatermarkState extends State<MoneyFieldWithWatermark> {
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
            color: Color(0xFF1E3A8A),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          keyboardType: TextInputType.number,
          inputFormatters: [IndianCurrencyFormatter()],
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: widget.icon != null
                ? Icon(widget.icon, color: const Color(0xFFD4AF37))
                : null,
            prefixText: '₹ ',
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
              borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2),
            ),
            filled: true,
            fillColor: const Color(0xFFF8FAFC),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onChanged: (value) {
            if (widget.onChanged != null) {
              widget.onChanged!(value);
            }
            setState(() {}); // Trigger rebuild to update watermark
          },
          validator: widget.validator,
        ),
        // Number watermark (always show when there's a value)
        SizedBox(
          height: 20,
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







