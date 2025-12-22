import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/date_history_service.dart';
import '../../services/date_history_cache.dart';
import '../../services/supabase_data_service.dart';
import '../../widgets/revert_date_modal.dart';

/// Revert date functions for Tasks, NCA, EBU, and Touchpoints
class RevertDateFunctions {
  /// Revert Task date
  static Future<void> revertTaskDate(
    BuildContext context,
    Task task,
    WidgetRef ref,
  ) async {
    try {
      final currentDueDate = task.dueDate != null
          ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
          : null;

      if (currentDueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No valid date found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Check if revert is possible
      if (!DateHistoryService.canRevert(task.dateHistory, currentDueDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No previous date exists'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Get previous dates
      final previousDates = DateHistoryService.getPreviousDates(
        task.dateHistory,
        currentDueDate,
      );

      DateTime? targetDate;

      // If only one previous date, revert directly
      if (previousDates.length == 1) {
        final dateStr = previousDates[0]['date']?.toString();
        if (dateStr != null) {
          targetDate = DateTime.tryParse(dateStr);
        }
      } else {
        // Multiple dates - show modal
        targetDate = await showDialog<DateTime>(
          context: context,
          builder: (context) => RevertDateModal(
            dateHistory: task.dateHistory ?? [],
            currentDate: currentDueDate,
            onDateSelected: (date) => Navigator.pop(context, date),
          ),
        );
      }

      if (targetDate == null) return;

      // Revert date history
      final revertedHistory = DateHistoryService.revertToDate(
        task.dateHistory,
        targetDate,
      );

      // Update task
      final updatedTask = task.copyWith(
        dueDate: DateFormat('yyyy-MM-dd').format(targetDate),
        dateHistory: revertedHistory,
      );

      // Update in database
      await ref.read(updateTaskProvider(updatedTask));

      // Refresh providers
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.refresh(tasksBySelectedDateProvider);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Task reverted to ${DateHistoryService.formatDate(targetDate)}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Revert NCA date
  static Future<void> revertNCADate(
    BuildContext context,
    NCA nca,
    WidgetRef ref,
  ) async {
    try {
      final currentDueDate = nca.dueDate ?? nca.date;

      if (currentDueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No valid date found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(nca.id);
      final taskHistory = cachedHistory ?? nca.dateHistory ?? [];
      
      // Check if revert is possible
      if (!DateHistoryService.canRevert(taskHistory, currentDueDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No previous date exists'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Get previous dates
      final previousDates = DateHistoryService.getPreviousDates(
        taskHistory,
        currentDueDate,
      );

      DateTime? targetDate;

      // If only one previous date, revert directly
      if (previousDates.length == 1) {
        final dateStr = previousDates[0]['date']?.toString();
        if (dateStr != null) {
          targetDate = DateTime.tryParse(dateStr);
        }
      } else {
        // Multiple dates - show modal
        targetDate = await showDialog<DateTime>(
          context: context,
          builder: (context) => RevertDateModal(
            dateHistory: taskHistory,
            currentDate: currentDueDate,
            onDateSelected: (date) => Navigator.pop(context, date),
          ),
        );
      }

      if (targetDate == null) return;

      // Revert date history
      final revertedHistory = DateHistoryService.revertToDate(
        taskHistory,
        targetDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(nca.id, revertedHistory);

      // Update NCA
      final updatedNCA = nca.copyWith(
        dueDate: targetDate,
        dateHistory: revertedHistory,
      );

      // Update in database
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.updateNCAEntry(updatedNCA);

      // Refresh providers
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.refresh(ncaEntriesProvider);
      ref.refresh(ncaBySelectedDateProvider);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ NCA entry reverted to ${DateHistoryService.formatDate(targetDate)}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting NCA: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Revert EBU date
  static Future<void> revertEBUDate(
    BuildContext context,
    EBU ebu,
    WidgetRef ref,
  ) async {
    try {
      final currentDueDate = ebu.dueDate ?? ebu.date;

      if (currentDueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No valid date found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(ebu.id);
      final taskHistory = cachedHistory ?? ebu.dateHistory ?? [];
      
      // Check if revert is possible
      if (!DateHistoryService.canRevert(taskHistory, currentDueDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No previous date exists'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Get previous dates
      final previousDates = DateHistoryService.getPreviousDates(
        taskHistory,
        currentDueDate,
      );

      DateTime? targetDate;

      // If only one previous date, revert directly
      if (previousDates.length == 1) {
        final dateStr = previousDates[0]['date']?.toString();
        if (dateStr != null) {
          targetDate = DateTime.tryParse(dateStr);
        }
      } else {
        // Multiple dates - show modal
        targetDate = await showDialog<DateTime>(
          context: context,
          builder: (context) => RevertDateModal(
            dateHistory: taskHistory,
            currentDate: currentDueDate,
            onDateSelected: (date) => Navigator.pop(context, date),
          ),
        );
      }

      if (targetDate == null) return;

      // Revert date history
      final revertedHistory = DateHistoryService.revertToDate(
        taskHistory,
        targetDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(ebu.id, revertedHistory);

      // Update EBU
      final updatedEBU = ebu.copyWith(
        dueDate: targetDate,
        dateHistory: revertedHistory,
      );

      // Update in database
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.updateEBUEntry(updatedEBU);

      // Refresh providers
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.refresh(ebuEntriesProvider);
      ref.refresh(ebuBySelectedDateProvider);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ EBU entry reverted to ${DateHistoryService.formatDate(targetDate)}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting EBU: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Revert Touchpoint date
  static Future<void> revertTouchpointDate(
    BuildContext context,
    Touchpoint touchpoint,
    WidgetRef ref,
  ) async {
    try {
      final currentDate = touchpoint.date;

      if (currentDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No valid date found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(touchpoint.id);
      final taskHistory = cachedHistory ?? touchpoint.dateHistory ?? [];
      
      // Check if revert is possible
      if (!DateHistoryService.canRevert(taskHistory, currentDate)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No previous date exists'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      // Get previous dates
      final previousDates = DateHistoryService.getPreviousDates(
        taskHistory,
        currentDate,
      );

      DateTime? targetDate;

      // If only one previous date, revert directly
      if (previousDates.length == 1) {
        final dateStr = previousDates[0]['date']?.toString();
        if (dateStr != null) {
          targetDate = DateTime.tryParse(dateStr);
        }
      } else {
        // Multiple dates - show modal
        targetDate = await showDialog<DateTime>(
          context: context,
          builder: (context) => RevertDateModal(
            dateHistory: taskHistory,
            currentDate: currentDate,
            onDateSelected: (date) => Navigator.pop(context, date),
          ),
        );
      }

      if (targetDate == null) return;

      // Revert date history
      final revertedHistory = DateHistoryService.revertToDate(
        taskHistory,
        targetDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(touchpoint.id, revertedHistory);

      // Update Touchpoint
      final updatedTouchpoint = touchpoint.copyWith(
        date: targetDate,
        dateHistory: revertedHistory,
      );

      // Update in database
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.updateTouchpoint(updatedTouchpoint);

      // Refresh providers
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(touchpointsProvider);
      ref.refresh(touchpointsBySelectedDateProvider);
      ref.refresh(touchpointsProvider);

      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Touchpoint reverted to ${DateHistoryService.formatDate(targetDate)}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting touchpoint: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

