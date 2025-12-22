import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Generic accordion widget for displaying expandable content lists
class GenericAccordion<T> extends StatefulWidget {
  final String title;
  final List<T> entries;
  final Color color;
  final WidgetRef ref;
  final Widget Function(T entry, WidgetRef ref) buildCompletedEBUCard;
  final Widget Function(T entry, int priority, WidgetRef ref) buildPriorityCard;

  const GenericAccordion({
    super.key,
    required this.title,
    required this.entries,
    required this.color,
    required this.ref,
    required this.buildCompletedEBUCard,
    required this.buildPriorityCard,
  });

  @override
  State<GenericAccordion<T>> createState() => _GenericAccordionState<T>();
}

class _GenericAccordionState<T> extends State<GenericAccordion<T>> {
  bool isExpanded = false;

  int? _getPriority(T entry) {
    // Try to get priority from entry if it has a calculatedPriority field
    try {
      final dynamic dynamicEntry = entry;
      return dynamicEntry.calculatedPriority as int?;
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          // Header
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                isExpanded = !isExpanded;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: widget.color,
                  ),
                ],
              ),
            ),
          ),

          // Content
          if (isExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: widget.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: widget.color == Colors.green
                        ? widget.buildCompletedEBUCard(entry, widget.ref)
                        : widget.buildPriorityCard(
                            entry, _getPriority(entry) ?? 0, widget.ref)
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}









