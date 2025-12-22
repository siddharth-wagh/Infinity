import 'package:flutter/material.dart';

/// Premium dropdown widget with consistent styling across the app
class PremiumDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? labelText;
  final String? hintText;
  final bool isExpanded;
  final String? Function(T?)? validator;
  final EdgeInsetsGeometry? contentPadding;

  const PremiumDropdown({
    super.key,
    required this.value,
    required this.items,
    this.onChanged,
    this.labelText,
    this.hintText,
    this.isExpanded = true,
    this.validator,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items.asMap().entries.map((entry) {
        final item = entry.value;
        
        return DropdownMenuItem<T>(
          value: item.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.transparent,
              // Full border around each option
              border: Border.all(
                color: Colors.black,
                width: 0.5,
              ),
            ),
            child: item.child,
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: validator,
      isExpanded: isExpanded,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        // Soft white background
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        // Border styling
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFE2E8F0).withOpacity(0.5),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: const Color(0xFFE2E8F0).withOpacity(0.5),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFD8B04E),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Colors.red,
            width: 1.5,
          ),
        ),
        // Padding
        contentPadding: contentPadding ?? const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        // Label style
        labelStyle: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        // Floating label style
        floatingLabelStyle: const TextStyle(
          color: Color(0xFFD8B04E),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      // Text style
      style: const TextStyle(
        color: Color(0xFF1E3A8A),
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      // Dropdown menu properties
      dropdownColor: Colors.white,
      borderRadius: BorderRadius.circular(12),
      // Icon styling
      icon: const Icon(
        Icons.keyboard_arrow_down,
        color: Color(0xFFD8B04E),
        size: 18,
      ),
      // Menu item styling
      menuMaxHeight: 300,
      // Menu item style
      selectedItemBuilder: (BuildContext context) {
        return items.map((DropdownMenuItem<T> item) {
          return Container(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              item.child is Text ? (item.child as Text).data ?? '' : '',
              style: const TextStyle(
                color: Color(0xFF1E3A8A),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList();
      },
    );
  }
}

/// Premium dropdown menu item widget
class PremiumDropdownMenuItem<T> extends DropdownMenuItem<T> {
  final Widget child;
  final T? value;

  const PremiumDropdownMenuItem({
    super.key,
    required this.value,
    required this.child,
  }) : super(
          value: value,
          child: child,
        );

  factory PremiumDropdownMenuItem.text({
    required T value,
    required String text,
    bool isSelected = false,
  }) {
    return PremiumDropdownMenuItem<T>(
      value: value,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop(value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: value == value ? const Color(0xFFD8B04E).withOpacity(0.08) : Colors.transparent,
        ),
        child: child,
      ),
    );
  }
}

/// Helper widget to wrap dropdown items for consistent styling
Widget buildPremiumDropdownItem<T>({
  required T value,
  required String text,
  required T selectedValue,
  bool isHovered = false,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: value == selectedValue 
        ? const Color(0xFFD8B04E).withOpacity(0.1)
        : isHovered 
          ? const Color(0xFFF8FAFC)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: value == selectedValue ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
        fontSize: 13,
        fontWeight: value == selectedValue ? FontWeight.w600 : FontWeight.w500,
      ),
    ),
  );
}

