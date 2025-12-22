import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../shared/uppercase_text_formatter.dart';

class PriorityRatingDialog extends ConsumerStatefulWidget {
  final EBU ebuEntry;
  final String clientName;

  const PriorityRatingDialog({
    super.key,
    required this.ebuEntry,
    required this.clientName,
  });

  @override
  ConsumerState<PriorityRatingDialog> createState() => _PriorityRatingDialogState();
}

class _PriorityRatingDialogState extends ConsumerState<PriorityRatingDialog> {
  int _selectedPriority = 50; // Default medium priority
  String _priorityReason = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize with existing priority if available
    _selectedPriority = widget.ebuEntry.calculatedPriority ?? 50;
    _priorityReason = widget.ebuEntry.priorityReason ?? '';
  }

  String _getPriorityLevel(int priority) {
    if (priority >= 80) {
      return 'Critical';
    } else if (priority >= 60) {
      return 'High';
    } else if (priority >= 40) {
      return 'Medium';
    } else if (priority >= 20) {
      return 'Low';
    } else {
      return 'Minimal';
    }
  }

  Color _getPriorityColor(int priority) {
    if (priority >= 80) {
      return const Color(0xFFEF4444); // Red
    } else if (priority >= 60) {
      return const Color(0xFFF59E0B); // Orange
    } else if (priority >= 40) {
      return const Color(0xFF10B981); // Green
    } else if (priority >= 20) {
      return const Color(0xFF3B82F6); // Blue
    } else {
      return const Color(0xFF6B7280); // Grey
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            Icons.flag,
            color: _getPriorityColor(_selectedPriority),
            size: 24,
          ),
          const SizedBox(width: 8),
          const Text('Set Priority Rating'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // EBU Entry Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Client: ${widget.clientName}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Amount: ₹${widget.ebuEntry.amount.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Task: ${widget.ebuEntry.taskDescription ?? 'Follow-up'}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Priority Level Display
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _getPriorityColor(_selectedPriority).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _getPriorityColor(_selectedPriority),
                    width: 2,
                  ),
                ),
                child: Text(
                  _getPriorityLevel(_selectedPriority),
                  style: TextStyle(
                    color: _getPriorityColor(_selectedPriority),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Priority Slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Priority Rating: $_selectedPriority',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: _getPriorityColor(_selectedPriority),
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: _getPriorityColor(_selectedPriority),
                    overlayColor: _getPriorityColor(_selectedPriority).withOpacity(0.2),
                    valueIndicatorColor: _getPriorityColor(_selectedPriority),
                    valueIndicatorTextStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Slider(
                    value: _selectedPriority.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 20,
                    label: _selectedPriority.toString(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPriority = value.round();
                      });
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Minimal (0)',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Critical (100)',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Priority Reason
            const Text(
              'Priority Reason (Optional)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: TextEditingController(text: _priorityReason),
              decoration: const InputDecoration(
                hintText: 'Why is this a priority?',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
              maxLines: 2,
              onChanged: (value) {
                _priorityReason = value;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _savePriority,
          style: ElevatedButton.styleFrom(
            backgroundColor: _getPriorityColor(_selectedPriority),
            foregroundColor: Colors.white,
          ),
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Save Priority'),
        ),
      ],
    );
  }

  Future<void> _savePriority() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      
      // Update the EBU entry with new priority
      final updatedEbu = widget.ebuEntry.copyWith(
        calculatedPriority: _selectedPriority,
        priorityReason: _priorityReason.isNotEmpty ? _priorityReason : null,
        isPriority: _selectedPriority >= 55, // Auto-mark as priority if 55 or higher
      );

      // Save to database
      await supabaseService.updateEBUEntry(updatedEbu);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Priority set to ${_getPriorityLevel(_selectedPriority)} for ${widget.clientName}',
            ),
            backgroundColor: _getPriorityColor(_selectedPriority),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving priority: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
