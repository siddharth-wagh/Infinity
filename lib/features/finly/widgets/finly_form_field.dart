import 'package:flutter/material.dart';
import '../models/shardul_models.dart' as shardul;

class ShardulFormFieldWidget extends StatelessWidget {
  final shardul.ShardulFormField field;
  final Function(String) onValueChanged;

  const ShardulFormFieldWidget({
    super.key,
    required this.field,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: field.filled ? Colors.green : Colors.grey[300]!,
          width: field.filled ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (field.filled)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
              if (field.filled) const SizedBox(width: 8),
              Text(
                field.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: field.filled ? Colors.green : Colors.black87,
                ),
              ),
              if (field.required)
                const Text(
                  ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
          if (field.value != null) ...[
            const SizedBox(height: 8),
            Text(
              field.value.toString(),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}



class ShardulFormFieldWidget extends StatelessWidget {
  final shardul.ShardulFormField field;
  final Function(String) onValueChanged;

  const ShardulFormFieldWidget({
    super.key,
    required this.field,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: field.filled ? Colors.green : Colors.grey[300]!,
          width: field.filled ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (field.filled)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
              if (field.filled) const SizedBox(width: 8),
              Text(
                field.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: field.filled ? Colors.green : Colors.black87,
                ),
              ),
              if (field.required)
                const Text(
                  ' *',
                  style: TextStyle(color: Colors.red),
                ),
            ],
          ),
          if (field.value != null) ...[
            const SizedBox(height: 8),
            Text(
              field.value.toString(),
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}





















