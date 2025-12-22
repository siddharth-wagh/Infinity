/// Utility class for Indian currency formatting
/// Provides consistent formatting across the app using Indian number system
class IndianCurrencyUtils {
  /// Format currency with Indian number system (Cr, L) - NO K suffix
  /// Examples: ₹1.25 Cr, ₹50.5 L, ₹1,500, ₹500
  static String formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system for all amounts (no K suffix)
      return formatCurrencyFull(amount);
    }
  }

  /// Format currency with Indian number system without rupee symbol - NO K suffix
  /// Examples: 1.25 Cr, 50.5 L, 1,500, 500
  static String formatNumber(double amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system for all amounts (no K suffix)
      return formatNumberFull(amount);
    }
  }

  /// Format currency with full Indian comma system
  /// Examples: ₹1,23,456 or ₹1,23,45,678
  static String formatCurrencyFull(double amount) {
    String number = amount.toStringAsFixed(0);
    String formattedNumber = _formatIndianNumber(number);
    return '₹$formattedNumber';
  }

  /// Format number with full Indian comma system without rupee symbol
  /// Examples: 1,23,456 or 1,23,45,678
  static String formatNumberFull(double amount) {
    String number = amount.toStringAsFixed(0);
    return _formatIndianNumber(number);
  }

  /// Convert number to Indian English text representation
  /// Examples: "One Lakh Twenty Five Thousand", "Fifty Thousand"
  static String convertToIndianText(int number) {
    if (number == 0) return '';
    
    List<String> ones = [
      '', 'One', 'Two', 'Three', 'Four', 'Five', 'Six', 'Seven', 'Eight', 'Nine',
      'Ten', 'Eleven', 'Twelve', 'Thirteen', 'Fourteen', 'Fifteen', 'Sixteen',
      'Seventeen', 'Eighteen', 'Nineteen'
    ];
    
    List<String> tens = [
      '', '', 'Twenty', 'Thirty', 'Forty', 'Fifty', 'Sixty', 'Seventy', 'Eighty', 'Ninety'
    ];
    
    if (number < 20) {
      return ones[number];
    }
    
    if (number < 100) {
      return tens[number ~/ 10] + (number % 10 != 0 ? ' ${ones[number % 10]}' : '');
    }
    
    if (number < 1000) {
      return ones[number ~/ 100] + ' Hundred' + 
             (number % 100 != 0 ? ' ${convertToIndianText(number % 100)}' : '');
    }
    
    if (number < 100000) {
      return convertToIndianText(number ~/ 1000) + ' Thousand' + 
             (number % 1000 != 0 ? ' ${convertToIndianText(number % 1000)}' : '');
    }
    
    if (number < 10000000) {
      return convertToIndianText(number ~/ 100000) + ' Lakh' + 
             (number % 100000 != 0 ? ' ${convertToIndianText(number % 100000)}' : '');
    }
    
    return convertToIndianText(number ~/ 10000000) + ' Crore' + 
           (number % 10000000 != 0 ? ' ${convertToIndianText(number % 10000000)}' : '');
  }

  /// Format number with Indian comma system
  /// Indian numbering system: first comma after 3 digits from right, then every 2 digits
  /// Examples: 1,23,456 or 1,23,45,678
  static String _formatIndianNumber(String number) {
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
}



























