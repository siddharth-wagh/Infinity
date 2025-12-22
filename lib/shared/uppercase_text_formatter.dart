import 'package:flutter/services.dart';

/// A text input formatter that converts all input to uppercase
class UppercaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

/// A text input formatter that converts to uppercase while preserving cursor position
class UppercaseTextFormatterPreserveSelection extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.toUpperCase();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: newValue.selection.baseOffset,
      ),
    );
  }
}

/// A smart uppercase formatter that can filter characters based on a pattern
class SmartUppercaseTextFormatter extends TextInputFormatter {
  final RegExp? allowedPattern;

  SmartUppercaseTextFormatter({this.allowedPattern});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String processedText = newValue.text.toUpperCase();

    // Apply pattern filtering if provided
    if (allowedPattern != null) {
      processedText = processedText.replaceAll(RegExp('[^${allowedPattern!.pattern}]'), '');
    }

    return TextEditingValue(
      text: processedText,
      selection: TextSelection.collapsed(
        offset: processedText.length,
      ),
    );
  }
}
