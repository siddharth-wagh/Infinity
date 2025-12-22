import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/indian_currency_utils.dart';
import '../../../widgets/indian_currency_field.dart';
import '../../../widgets/money_field_with_watermark.dart';

/// Clean, minimal, elegant futuristic calculator widgets

class FuturisticInputSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> fields;
  final Color accentColor;
  final IconData? icon;
  
  const FuturisticInputSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.fields,
    required this.accentColor,
    this.icon,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 18),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey.shade900,
                    letterSpacing: -0.5,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...fields,
        ],
      ),
    );
  }
}

class FuturisticResultCard extends StatelessWidget {
  final String title;
  final String mainValue;
  final String? subtitle;
  final List<FuturisticStat>? stats;
  final Color accentColor;
  final IconData? icon;
  final bool isPrimary;
  
  const FuturisticResultCard({
    super.key,
    required this.title,
    required this.mainValue,
    this.subtitle,
    this.stats,
    required this.accentColor,
    this.icon,
    this.isPrimary = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary 
            ? accentColor.withOpacity(0.08)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPrimary
              ? accentColor.withOpacity(0.2)
              : Colors.grey.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    letterSpacing: -0.2,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            mainValue,
            style: TextStyle(
              fontSize: isPrimary ? 26 : 24,
              fontWeight: FontWeight.w800,
              color: accentColor,
              letterSpacing: -1.0,
              fontFamily: 'SF Pro Display',
              height: 1.1,
            ),
          ),
          if (stats != null && stats!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: stats!,
            ),
          ],
        ],
      ),
    );
  }
}

class FuturisticStat extends StatelessWidget {
  final String label;
  final String value;
  final Color accentColor;
  
  const FuturisticStat({
    super.key,
    required this.label,
    required this.value,
    required this.accentColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.3,
              fontFamily: 'SF Pro Display',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: accentColor,
              letterSpacing: -0.3,
              fontFamily: 'SF Pro Display',
            ),
          ),
        ],
      ),
    );
  }
}

class FuturisticCurrencyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final bool enabled;
  final Color accentColor;
  
  const FuturisticCurrencyField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.enabled = true,
    required this.accentColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: MoneyFieldWithWatermark(
        controller: controller,
        label: label,
        hint: 'Enter amount',
        icon: Icons.account_balance_wallet,
        onChanged: onChanged,
        enabled: enabled,
      ),
    );
  }
}

class FuturisticNumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final String? suffix;
  final bool enabled;
  final Color accentColor;
  
  const FuturisticNumberField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.suffix,
    this.enabled = true,
    required this.accentColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          TextInputFormatter.withFunction((oldValue, newValue) {
            if (newValue.text.split('.').length > 2) return oldValue;
            if (newValue.text.startsWith('.')) return oldValue;
            return newValue;
          }),
        ],
        enabled: enabled,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade900,
          fontFamily: 'SF Pro Display',
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
            fontFamily: 'SF Pro Display',
            fontSize: 13,
          ),
          suffixText: suffix,
          suffixStyle: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          helperText: helperText,
          helperStyle: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontFamily: 'SF Pro Display',
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: accentColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: Colors.grey.shade50,
          isDense: true,
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class FuturisticPercentField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final bool enabled;
  final double? min;
  final double? max;
  final Color accentColor;
  
  const FuturisticPercentField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.enabled = true,
    this.min,
    this.max,
    required this.accentColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          TextInputFormatter.withFunction((oldValue, newValue) {
            if (newValue.text.split('.').length > 2) return oldValue;
            if (newValue.text.startsWith('.')) return oldValue;
            return newValue;
          }),
        ],
        enabled: enabled,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade900,
          fontFamily: 'SF Pro Display',
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
            fontFamily: 'SF Pro Display',
            fontSize: 13,
          ),
          suffixText: '%',
          suffixStyle: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          helperText: helperText,
          helperStyle: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontFamily: 'SF Pro Display',
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: accentColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          filled: true,
          fillColor: Colors.grey.shade50,
          isDense: true,
        ),
        onChanged: onChanged,
        validator: (value) {
          if (value == null || value.isEmpty) return null;
          final num = double.tryParse(value);
          if (num == null) return 'Please enter a valid percentage';
          if (min != null && num < min!) return 'Minimum value is ${min!}%';
          if (max != null && num > max!) return 'Maximum value is ${max!}%';
          return null;
        },
      ),
    );
  }
}

class FuturisticTwoFieldRow extends StatelessWidget {
  final Widget leftField;
  final Widget rightField;
  final double spacing;
  
  const FuturisticTwoFieldRow({
    super.key,
    required this.leftField,
    required this.rightField,
    this.spacing = 10.0,
  });
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(child: leftField),
              SizedBox(width: spacing),
              Expanded(child: rightField),
            ],
          );
        } else {
          return Column(
            children: [
              leftField,
              SizedBox(height: spacing),
              rightField,
            ],
          );
        }
      },
    );
  }
}

/// Accordion widget for optional sections
class FuturisticAccordion extends StatefulWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final Color accentColor;
  final bool initiallyExpanded;
  
  const FuturisticAccordion({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    required this.accentColor,
    this.initiallyExpanded = false,
  });
  
  @override
  State<FuturisticAccordion> createState() => _FuturisticAccordionState();
}

class _FuturisticAccordionState extends State<FuturisticAccordion> {
  late bool _isExpanded;
  
  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(widget.icon, color: widget.accentColor, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade900,
                        letterSpacing: -0.2,
                        fontFamily: 'SF Pro Display',
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey.shade600,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Divider(height: 1, color: Colors.grey.shade200, indent: 12, endIndent: 12),
            Padding(
              padding: const EdgeInsets.all(12),
              child: widget.child,
            ),
          ],
        ],
      ),
    );
  }
}
