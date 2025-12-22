import 'package:flutter/services.dart';

/// Indian Currency Input Formatter with watermarks and commas
class IndianCurrencyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digit characters except decimal point
    String text = newValue.text.replaceAll(RegExp(r'[^\d.]'), '');
    
    // Prevent multiple decimal points
    if (text.split('.').length > 2) {
      return oldValue;
    }
    
    // Prevent decimal point at the beginning
    if (text.startsWith('.')) {
      return oldValue;
    }
    
    // If empty, return empty
    if (text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    
    // Parse the number
    double? value = double.tryParse(text);
    if (value == null) {
      return oldValue;
    }
    
    // Format with Indian commas only (no watermark in the field)
    String formattedText = _formatWithIndianCommas(value);
    
    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
  
  /// Format number with Indian comma system
  String _formatWithIndianCommas(double value) {
    String text = value.toStringAsFixed(0);
    
    // Indian numbering system: first comma after 3 digits from right, then every 2 digits
    // Examples: 1,23,456 or 1,23,45,678
    if (text.length <= 3) return text;
    
    // Reverse the string to work from right to left
    String reversed = text.split('').reversed.join('');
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
  
  /// Extract numeric value from formatted text
  static double extractValue(String formattedText) {
    // Remove commas and any non-digit characters except decimal point
    String cleanText = formattedText
        .replaceAll(',', '')
        .replaceAll(RegExp(r'[^\d.]'), '');
    
    return double.tryParse(cleanText) ?? 0.0;
  }
}
