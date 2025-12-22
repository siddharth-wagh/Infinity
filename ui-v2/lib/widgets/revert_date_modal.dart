import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/date_history_service.dart';

/// Modal for selecting a date to revert to when multiple dates exist
class RevertDateModal extends StatelessWidget {
  final List<Map<String, dynamic>> dateHistory;
  final DateTime currentDate;
  final Function(DateTime selectedDate) onDateSelected;

  const RevertDateModal({
    super.key,
    required this.dateHistory,
    required this.currentDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Get previous dates (excluding current)
    final previousDates = DateHistoryService.getPreviousDates(dateHistory, currentDate);
    
    // Sort by date (newest first)
    previousDates.sort((a, b) {
      final dateA = DateTime.tryParse(a['date']?.toString() ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['date']?.toString() ?? '') ?? DateTime.now();
      return dateB.compareTo(dateA); // Descending order
    });

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        constraints: const BoxConstraints(maxWidth: 400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: const Color(0xFFF97316), size: 24),
                const SizedBox(width: 12),
                const Text(
                  'Select Date to Revert To',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a previous date to revert this item:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: previousDates.length,
                itemBuilder: (context, index) {
                  final entry = previousDates[index];
                  final dateStr = entry['date']?.toString();
                  final action = entry['action']?.toString() ?? 'unknown';
                  if (dateStr == null) return const SizedBox.shrink();
                  
                  final date = DateTime.tryParse(dateStr);
                  if (date == null) return const SizedBox.shrink();
                  
                  final formattedDate = DateHistoryService.formatDate(date);
                  final actionLabel = _getActionLabel(action);
                  
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF97316).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.calendar_today,
                        color: const Color(0xFFF97316),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      formattedDate,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      actionLabel,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                    onTap: () {
                      onDateSelected(date);
                      // Callback already handles Navigator.pop with return value
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getActionLabel(String action) {
    switch (action) {
      case 'created':
        return 'Original creation date';
      case 'carry_forward':
        return 'Carried forward';
      case 'reschedule':
        return 'Rescheduled';
      default:
        return 'Date changed';
    }
  }
}


