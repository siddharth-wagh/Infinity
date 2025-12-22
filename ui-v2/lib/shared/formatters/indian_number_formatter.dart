import 'package:flutter/services.dart';

/// Indian number formatter for displaying numbers in lakhs, crores format
class IndianNumberFormatter {
  static String format(double value) {
    if (value >= 10000000) {
      // Crores
      return '₹${(value / 10000000).toStringAsFixed(2)}Cr';
    } else if (value >= 100000) {
      // Lakhs
      return '₹${(value / 100000).toStringAsFixed(2)}L';
    } else {
      // Use Indian comma system (no K suffix)
      return formatWithCommas(value);
    }
  }

  static String formatWithCommas(double value) {
    // Format with Indian comma system (lakhs, crores)
    if (value >= 10000000) {
      // For crores and above, show full amount with Indian comma system
      return '₹${value.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,2})(\d{2})(\d{2})(\d{2})'),
        (Match m) => '${m[1]},${m[2]},${m[3]},${m[4]}',
      )}';
    } else if (value >= 100000) {
      // For lakhs, show full amount with Indian comma system
      return '₹${value.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,2})(\d{2})(\d{2})'),
        (Match m) => '${m[1]},${m[2]},${m[3]}',
      )}';
    } else if (value >= 1000) {
      // For thousands, show with regular comma formatting
      return '₹${value.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      )}';
    } else {
      return '₹${value.toStringAsFixed(0)}';
    }
  }

  static String formatReadable(double value) {
    if (value >= 10000000) {
      // Crores
      final crores = value / 10000000;
      return '₹${crores.toStringAsFixed(2)}Cr';
    } else if (value >= 100000) {
      // Lakhs
      final lakhs = value / 100000;
      return '₹${lakhs.toStringAsFixed(2)}L';
    } else {
      // Use Indian comma system (no K suffix)
      return formatWithCommas(value);
    }
  }

  static String formatDetailed(double value) {
    if (value >= 10000000) {
      final crores = (value / 10000000).toStringAsFixed(2);
      final remainingLakhs = ((value % 10000000) / 100000).toStringAsFixed(0);
      if (remainingLakhs == '0') {
        return '₹${crores}Cr';
      } else {
        return '₹${crores}Cr ${remainingLakhs}L';
      }
    } else if (value >= 100000) {
      final lakhs = (value / 100000).toStringAsFixed(2);
      final remainingAmount = value % 100000;
      if (remainingAmount == 0) {
        return '₹${lakhs}L';
      } else {
        // Use Indian comma system for remaining amount (no K suffix)
        return '₹${lakhs}L ${formatWithCommas(remainingAmount).replaceAll('₹', '')}';
      }
    } else {
      // Use Indian comma system (no K suffix)
      return formatWithCommas(value);
    }
  }
}

/// Text input formatter for Indian currency
class IndianCurrencyFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Remove all non-digit characters
    String newText = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    
    if (newText.isEmpty) {
      return const TextEditingValue(text: '');
    }
    
    // Convert to number and format
    final number = int.tryParse(newText) ?? 0;
    
    // Format with Indian comma system
    String formatted;
    if (number >= 10000000) {
      // For crores
      final lakhs = number / 100000;
      formatted = lakhs.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,2})(\d{2})(\d{2})'),
        (Match m) => '${m[1]},${m[2]},${m[3]}',
      );
    } else if (number >= 100000) {
      // For lakhs
      final lakhs = number / 100000;
      formatted = lakhs.toStringAsFixed(0).replaceAllMapped(
        RegExp(r'(\d{1,2})(\d{2})'),
        (Match m) => '${m[1]},${m[2]}',
      );
    } else {
      // For thousands and below
      formatted = number.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
    }
    
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
