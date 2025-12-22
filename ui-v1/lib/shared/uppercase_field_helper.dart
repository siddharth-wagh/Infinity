import 'package:flutter/services.dart';
import 'uppercase_text_formatter.dart';

/// Utility class to help apply uppercase formatting to text fields across the app
class UppercaseFieldHelper {
  /// Creates a list of input formatters with uppercase conversion
  static List<TextInputFormatter> getUppercaseFormatters({
    List<TextInputFormatter>? additionalFormatters,
  }) {
    final formatters = <TextInputFormatter>[UppercaseTextFormatter()];
    if (additionalFormatters != null) {
      formatters.addAll(additionalFormatters);
    }
    return formatters;
  }

  /// Creates input formatters for name fields (letters, spaces, apostrophes, hyphens)
  static List<TextInputFormatter> getNameFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s\.\-]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Creates input formatters for address fields (letters, numbers, common punctuation)
  static List<TextInputFormatter> getAddressFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Creates input formatters for general text fields
  static List<TextInputFormatter> getGeneralTextFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/!?]')),
      UppercaseTextFormatter(),
    ];
  }

  /// Creates input formatters for description/notes fields
  static List<TextInputFormatter> getDescriptionFormatters() {
    return [
      FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/!?()]')),
      UppercaseTextFormatter(),
    ];
  }
}
