import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../shared/uppercase_text_formatter.dart';
import '../../../widgets/indian_currency_field.dart';

// Custom rectangular slider thumb shape
class RectangularSliderThumbShape extends SliderComponentShape {
  const RectangularSliderThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(20, 20);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;
    final Paint paint = Paint()
      ..color = sliderTheme.thumbColor ?? Colors.blue
      ..style = PaintingStyle.fill;

    final Rect thumbRect = Rect.fromCenter(
      center: center,
      width: 20,
      height: 20,
    );

    final RRect roundedRect = RRect.fromRectAndRadius(
      thumbRect,
      const Radius.circular(4),
    );

    canvas.drawRRect(roundedRect, paint);
  }
}

// Custom rectangular slider overlay shape
class RectangularSliderOverlayShape extends SliderComponentShape {
  const RectangularSliderOverlayShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(40, 40);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;
    final Paint paint = Paint()
      ..color = sliderTheme.overlayColor ?? Colors.blue.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final Rect overlayRect = Rect.fromCenter(
      center: center,
      width: 40,
      height: 40,
    );

    final RRect roundedRect = RRect.fromRectAndRadius(
      overlayRect,
      const Radius.circular(8),
    );

    canvas.drawRRect(roundedRect, paint);
  }
}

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
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      decoration: InputDecoration(
        labelText: label, 
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      ),
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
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
    return IndianCurrencyField(
      controller: controller,
      label: label,
      hint: 'Enter amount',
      icon: Icons.account_balance_wallet,
      onChanged: onChanged,
    );
  }
}

class PercentSliderField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;
  final double? fixedDisplayWidth;
  const PercentSliderField({
    super.key,
    required this.label,
    required this.controller,
    this.min = 0,
    this.max = 20,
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
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  thumbShape: const RectangularSliderThumbShape(),
                  trackHeight: 4.0,
                  activeTrackColor: Theme.of(context).primaryColor,
                  inactiveTrackColor: Colors.grey.shade400,
                  thumbColor: Theme.of(context).primaryColor,
                  overlayColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  overlayShape: const RectangularSliderOverlayShape(),
                ),
                child: Slider(
                  value: val,
                  min: min,
                  max: max,
                  label: '${val.toStringAsFixed(2)}%',
                  onChanged: (v) {
                    controller.text = v.toStringAsFixed(2);
                    onChanged?.call(v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: fixedDisplayWidth ?? 100,
              child: TextField(
controller: controller,
                decoration: InputDecoration(
                  suffixText: '%', 
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8)

),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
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
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        ],
      ),
    );
  }
}




