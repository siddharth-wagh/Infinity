import 'package:flutter/material.dart';
import '../data/models.dart';

class RescheduleService {
  static final RescheduleService _instance = RescheduleService._internal();
  factory RescheduleService() => _instance;
  RescheduleService._internal();

  Future<void> showRescheduleDialog({
    required BuildContext context,
    required String title,
    required String message,
    required List<RescheduleItem> items,
    required Function(RescheduleItem, DateTime) onReschedule,
  }) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                const SizedBox(height: 16),
                ...items.map((item) => _buildRescheduleItem(context, item, onReschedule)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip for Today'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRescheduleItem(
    BuildContext context,
    RescheduleItem item,
    Function(RescheduleItem, DateTime) onReschedule,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(item.title),
        subtitle: Text(item.description),
        trailing: PopupMenuButton<DateTime>(
          icon: const Icon(Icons.schedule),
          tooltip: 'Reschedule',
          onSelected: (DateTime newDate) {
            onReschedule(item, newDate);
            Navigator.of(context).pop();
          },
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: DateTime.now().add(const Duration(days: 1)),
              child: const Text('Tomorrow'),
            ),
            PopupMenuItem(
              value: DateTime.now().add(const Duration(days: 2)),
              child: const Text('Day After Tomorrow'),
            ),
            PopupMenuItem(
              value: DateTime.now().add(const Duration(days: 7)),
              child: const Text('Next Week'),
            ),
            PopupMenuItem(
              value: DateTime.now().add(const Duration(days: 30)),
              child: const Text('Next Month'),
            ),
          ],
        ),
      ),
    );
  }

  Future<DateTime?> showDatePickerDialog(BuildContext context) async {
    return showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
  }
}

class RescheduleItem {
  final String id;
  final String title;
  final String description;
  final RescheduleItemType type;
  final dynamic originalItem; // EBU, NCA, or Touchpoint object

  RescheduleItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.originalItem,
  });
}

enum RescheduleItemType {
  ebu,
  nca,
  touchpoint,
}
