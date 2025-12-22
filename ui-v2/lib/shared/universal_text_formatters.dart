import 'package:flutter/services.dart';
import 'uppercase_text_formatter.dart';

/// Universal text formatters that can be applied to all text fields
class UniversalTextFormatters {
  /// Get formatters for all text fields (always uppercase)
  /// This should be applied to ALL text input fields unless they are numbers/emails
  static List<TextInputFormatter> getTextFormatters({
    List<TextInputFormatter>? additionalFormatters,
  }) {
    final formatters = <TextInputFormatter>[
      UppercaseTextFormatter(),
    ];
    if (additionalFormatters != null) {
      formatters.addAll(additionalFormatters);
    }
    return formatters;
  }

  /// Get formatters for name fields (letters, spaces, apostrophes, hyphens) - ALL CAPS
  static List<TextInputFormatter> getNameFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s\.\-\']")),
      UppercaseTextFormatter(),
    ];
  }

  /// Get formatters for address fields (letters, numbers, common punctuation) - ALL CAPS
  static List<TextInputFormatter> getAddressFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Get formatters for general text fields (letters, numbers, spaces, punctuation) - ALL CAPS
  static List<TextInputFormatter> getGeneralTextFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/!?]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Get formatters for description/notes fields - ALL CAPS
  static List<TextInputFormatter> getDescriptionFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/!?()]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Get formatters for PAN/Aadhaar/ID fields (alphanumeric) - ALL CAPS
  static List<TextInputFormatter> getIDFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Get formatters for email fields (keep lowercase, but allow uppercase for domain)
  /// Note: Email fields should NOT use uppercase, but we'll keep this for consistency
  static List<TextInputFormatter> getEmailFormatters() {
    // Email fields should remain as-is (case-sensitive domains)
    return [];
  }

  /// Get formatters for phone number fields (numbers only)
  static List<TextInputFormatter> getPhoneFormatters() {
    return [
      FilteringTextInputFormatter.digitsOnly,
    ];
  }

  /// Get formatters for currency/money fields (numbers only, with watermark)
  static List<TextInputFormatter> getMoneyFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
    ];
  }
}

