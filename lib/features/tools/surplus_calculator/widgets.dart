import 'package:flutter/material.dart';
import 'models.dart';

// Reusing the same widget components from other calculators
class NumberField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  const NumberField({super.key, required this.label, required this.controller, this.onChanged});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      onChanged: onChanged,
    );
  }
}

class CurrencyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final Function(String)? onChanged;
  const CurrencyField({super.key, required this.label, required this.controller, this.onChanged});
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, prefixText: '₹', border: const OutlineInputBorder()),
      onChanged: onChanged,
    );
  }
}

class PercentSliderField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double>? onChanged;
  final double? fixedDisplayWidth;
  const PercentSliderField({
    super.key,
    required this.label,
    required this.controller,
    this.min = 0,
    this.max = 20,
    this.divisions = 40,
    this.onChanged,
    this.fixedDisplayWidth,
  });

  double _parse() => double.tryParse(controller.text.trim()) ?? (min + max) / 2;

  @override
  Widget build(BuildContext context) {
    final val = _parse().clamp(min, max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Slider(
                value: val,
                min: min,
                max: max,
                divisions: divisions,
                label: '${val.toStringAsFixed(2)}%',
                onChanged: (v) {
                  controller.text = v.toStringAsFixed(2);
                  onChanged?.call(v);
                },
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: fixedDisplayWidth ?? 72,
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(suffixText: '%', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                onChanged: (_) => onChanged?.call(_parse()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class KeyValueTile extends StatelessWidget {
  final String label;
  final String value;
  const KeyValueTile({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class SummaryStat extends StatelessWidget {
  final String label;
  final String value;
  const SummaryStat({super.key, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ],
      ),
    );
  }
}

class ProjectionTable extends StatelessWidget {
  final List<YearlyProjection> projections;
  final String Function(double) formatCurrency;
  
  const ProjectionTable({
    super.key,
    required this.projections,
    required this.formatCurrency,
  });
  
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
        columns: const [
          DataColumn(label: Text('Year')),
          DataColumn(label: Text('Income')),
          DataColumn(label: Text('Expenses')),
          DataColumn(label: Text('Surplus')),
          DataColumn(label: Text('Cumulative')),
        ],
        rows: projections.map((proj) {
          return DataRow(
            cells: [
              DataCell(Text('Year ${proj.year}')),
              DataCell(Text(formatCurrency(proj.income))),
              DataCell(Text(formatCurrency(proj.expenses))),
              DataCell(Text(formatCurrency(proj.surplus))),
              DataCell(Text(formatCurrency(proj.cumulativeSavings))),
            ],
          );
        }).toList(),
      ),
    );
  }
}
