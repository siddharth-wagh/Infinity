import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../shared/uppercase_text_formatter.dart';

/// A reusable TextFormField that automatically converts all letters to uppercase
/// regardless of Caps Lock state or user input case.
class UppercaseTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? additionalFormatters;
  final int maxLines;
  final String? Function(String?)? validator;
  final String? hint;
  final bool enabled;
  final TextAlign textAlign;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final String? helperText;
  final String? errorText;
  final bool obscureText;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;
  final int? maxLength;
  final bool preserveSelection;

  const UppercaseTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.keyboardType = TextInputType.text,
    this.additionalFormatters,
    this.maxLines = 1,
    this.validator,
    this.hint,
    this.enabled = true,
    this.textAlign = TextAlign.start,
    this.contentPadding,
    this.border,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.helperText,
    this.errorText,
    this.obscureText = false,
    this.onTap,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.autofocus = false,
    this.maxLength,
    this.preserveSelection = true,
  });

  @override
  Widget build(BuildContext context) {
    // Combine uppercase formatter with any additional formatters
    final List<TextInputFormatter> formatters = [
      preserveSelection 
          ? UppercaseTextFormatterPreserveSelection()
          : UppercaseTextFormatter(),
      if (additionalFormatters != null) ...additionalFormatters!,
    ];

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon ?? (icon != null ? Icon(icon) : null),
        suffixIcon: suffixIcon,
        prefixText: prefixText,
        suffixText: suffixText,
        helperText: helperText,
        errorText: errorText,
        border: border ?? const OutlineInputBorder(),
        contentPadding: contentPadding ?? 
            const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      keyboardType: keyboardType,
      inputFormatters: formatters,
      maxLines: maxLines,
      validator: validator,
      enabled: enabled,
      textAlign: textAlign,
      obscureText: obscureText,
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      focusNode: focusNode,
      autofocus: autofocus,
      maxLength: maxLength,
    );
  }
}

/// A specialized uppercase text field for names (allows letters, spaces, and common name characters)
class UppercaseNameField extends UppercaseTextFormField {
  UppercaseNameField({
    super.key,
    required super.controller,
    required super.label,
    super.icon,
    super.validator,
    super.hint,
    super.enabled,
    super.textAlign,
    super.contentPadding,
    super.border,
    super.prefixIcon,
    super.suffixIcon,
    super.prefixText,
    super.suffixText,
    super.helperText,
    super.errorText,
    super.onTap,
    super.onChanged,
    super.onFieldSubmitted,
    super.focusNode,
    super.autofocus,
    super.maxLength,
    super.maxLines,
  }) : super(
          keyboardType: TextInputType.name,
          additionalFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s\.\-]')),
          ],
        );
}

/// A specialized uppercase text field for addresses
class UppercaseAddressField extends UppercaseTextFormField {
  UppercaseAddressField({
    super.key,
    required super.controller,
    required super.label,
    super.icon,
    super.validator,
    super.hint,
    super.enabled,
    super.textAlign,
    super.contentPadding,
    super.border,
    super.prefixIcon,
    super.suffixIcon,
    super.prefixText,
    super.suffixText,
    super.helperText,
    super.errorText,
    super.onTap,
    super.onChanged,
    super.onFieldSubmitted,
    super.focusNode,
    super.autofocus,
    super.maxLength,
    int maxLines = 3,
  }) : super(
          keyboardType: TextInputType.streetAddress,
          maxLines: maxLines,
          additionalFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/]')),
          ],
        );
}

/// A specialized uppercase text field for general text (letters, numbers, basic punctuation)
class UppercaseGeneralField extends UppercaseTextFormField {
  UppercaseGeneralField({
    super.key,
    required super.controller,
    required super.label,
    super.icon,
    super.validator,
    super.hint,
    super.enabled,
    super.textAlign,
    super.contentPadding,
    super.border,
    super.prefixIcon,
    super.suffixIcon,
    super.prefixText,
    super.suffixText,
    super.helperText,
    super.errorText,
    super.onTap,
    super.onChanged,
    super.onFieldSubmitted,
    super.focusNode,
    super.autofocus,
    super.maxLength,
    super.maxLines,
  }) : super(
          keyboardType: TextInputType.text,
          additionalFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s\.\-\,/]')),
          ],
        );
}
