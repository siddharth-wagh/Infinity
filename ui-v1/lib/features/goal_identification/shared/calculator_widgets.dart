import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/section_card.dart';
import '../../../shared/uppercase_text_formatter.dart';
import '../../../shared/universal_text_formatters.dart';
import '../../../shared/indian_currency_formatter.dart';
import '../../../shared/indian_currency_utils.dart';
import '../../../widgets/indian_currency_field.dart';
import '../../../widgets/money_field_with_watermark.dart';

/// Shared widgets for calculator UIs that mirror Excel structure

class CalculatorInputSection extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> fields;
  final Color? headerColor;
  
  const CalculatorInputSection({
    super.key,
    required this.title,
    this.subtitle,
    required this.fields,
    this.headerColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      subtitle: subtitle,
      child: Column(
        children: fields,
      ),
    );
  }
}

class CalculatorResultCard extends StatelessWidget {
  final String title;
  final String mainValue;
  final List<ResultStat>? stats;
  final Color? backgroundColor;
  final Color? textColor;
  
  const CalculatorResultCard({
    super.key,
    required this.title,
    required this.mainValue,
    this.stats,
    this.backgroundColor,
    this.textColor,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mainValue,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: textColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (stats != null && stats!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: stats!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? textColor;
  final bool isHighlight;
  
  const ResultStat({
    super.key,
    required this.label,
    required this.value,
    this.textColor,
    this.isHighlight = false,
  });
  
  @override
  Widget build(BuildContext context) {
    if (isHighlight) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: textColor?.withOpacity(0.2) ?? Colors.amber.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: textColor ?? Colors.amber,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: textColor?.withOpacity(0.9) ?? Colors.amber.shade900,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: textColor ?? Colors.amber.shade900,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textColor?.withOpacity(0.7) ?? Colors.grey.shade600,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class CurrencyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final bool enabled;
  
  const CurrencyField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.enabled = true,
  });
  
  @override
  Widget build(BuildContext context) {
    return MoneyFieldWithWatermark(
      controller: controller,
      label: label,
      hint: 'Enter amount',
      icon: Icons.account_balance_wallet,
      onChanged: onChanged,
      enabled: enabled,
    );
  }
}

class NumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final String? suffix;
  final bool enabled;
  
  const NumberField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.suffix,
    this.enabled = true,
  });
  
  @override
  Widget build(BuildContext context) {
    return TextFormField(
controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        TextInputFormatter.withFunction((oldValue, newValue) {
          // Prevent multiple decimal points
          if (newValue.text.split('.').length > 2) {
            return oldValue;
          }
          // Prevent decimal point at the beginning
          if (newValue.text.startsWith('.')) {
            return oldValue;
          }
          return newValue;
        }),
      ],
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        helperText: helperText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) return null;
        if (double.tryParse(value) == null) {
          return 'Please enter a valid number';
        }
        return null;
      },
    );
  }
}

class PercentField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  final String? helperText;
  final bool enabled;
  final double? min;
  final double? max;
  
  const PercentField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.helperText,
    this.enabled = true,
    this.min,
    this.max,
  });
  
  @override
  Widget build(BuildContext context) {
    return TextFormField(
controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        TextInputFormatter.withFunction((oldValue, newValue) {
          // Prevent multiple decimal points
          if (newValue.text.split('.').length > 2) {
            return oldValue;
          }
          // Prevent decimal point at the beginning
          if (newValue.text.startsWith('.')) {
            return oldValue;
          }
          return newValue;
        }),
      ],
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        suffixText: '%',
        helperText: helperText,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) return null;
        final num = double.tryParse(value);
        if (num == null) {
          return 'Please enter a valid percentage';
        }
        if (min != null && num < min!) {
          return 'Minimum value is ${min!}%';
        }
        if (max != null && num > max!) {
          return 'Maximum value is ${max!}%';
        }
        return null;
      },
    );
  }
}

class SectionDivider extends StatelessWidget {
  final String title;
  final Color? color;
  
  const SectionDivider({
    super.key,
    required this.title,
    this.color,
  });
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: color ?? Theme.of(context).primaryColor,
              thickness: 1,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: color ?? Theme.of(context).primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: color ?? Theme.of(context).primaryColor,
              thickness: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class TwoFieldRow extends StatelessWidget {
  final Widget leftField;
  final Widget rightField;
  final double spacing;
  
  const TwoFieldRow({
    super.key,
    required this.leftField,
    required this.rightField,
    this.spacing = 16.0,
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

/// Utility class for currency formatting
class CurrencyFormatter {
  static String formatIndian(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(amount);
    }
  }
  
  static String formatExact(double amount) {
    return '₹${amount.toStringAsFixed(0)}';
  }
}
