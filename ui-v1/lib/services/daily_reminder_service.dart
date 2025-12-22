import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models.dart';
import '../data/providers.dart';
import 'reschedule_service.dart';

class DailyReminderService {
  static final DailyReminderService _instance = DailyReminderService._internal();
  factory DailyReminderService() => _instance;
  DailyReminderService._internal();

  Timer? _dailyTimer;
  ProviderContainer? _container;

  // Method to stop all reminders
  void stopAllReminders() {
    _dailyTimer?.cancel();
    _dailyTimer = null;
    print('DEBUG: DailyReminderService - All reminders stopped');
  }

  Future<void> initialize(BuildContext context) async {
    // Get the ProviderContainer from the context
    _container = ProviderScope.containerOf(context);
    _scheduleDailyReminder();
  }

  void _scheduleDailyReminder() {
    // Cancel existing timer
    _dailyTimer?.cancel();
    
    // Calculate next 9 PM IST
    final now = DateTime.now();
    final istNow = now.toUtc().add(const Duration(hours: 5, minutes: 30)); // Convert to IST
    var next9PM = DateTime(istNow.year, istNow.month, istNow.day, 21, 0); // 9 PM IST
    
    // If it's already past 9 PM today, schedule for tomorrow
    if (istNow.hour >= 21) {
      next9PM = next9PM.add(const Duration(days: 1));
    }
    
    // Convert back to UTC for scheduling
    final next9PMUTC = next9PM.subtract(const Duration(hours: 5, minutes: 30));
    
    final duration = next9PMUTC.difference(now);
    
    _dailyTimer = Timer(duration, () {
      _checkAndShowRescheduleReminder();
      _scheduleDailyReminder(); // Schedule next day
    });
    
    print('DEBUG: Scheduled next 9 PM IST reminder in ${duration.inHours}h ${duration.inMinutes % 60}m');
  }

  Future<void> _checkAndShowRescheduleReminder() async {
    if (_container == null) return;
    
    print('DEBUG: 9 PM IST reminder triggered - checking for incomplete items');
    
    try {
      // Get incomplete EBU, NCA, and Touchpoints for today
      final rescheduleItems = <RescheduleItem>[];
      
      // Check EBU entries
      final ebuEntries = await _getIncompleteEBUEntries();
      for (final ebu in ebuEntries) {
        rescheduleItems.add(RescheduleItem(
          id: ebu.id,
          title: 'EBU: ${ebu.taskDescription ?? "No description"}',
          description: 'Client: ${await _getClientName(ebu.clientId)}',
          type: RescheduleItemType.ebu,
          originalItem: ebu,
        ));
      }
      
      // Check NCA entries
      final ncaEntries = await _getIncompleteNCAEntries();
      for (final nca in ncaEntries) {
        rescheduleItems.add(RescheduleItem(
          id: nca.id,
          title: 'NCA: ${nca.taskDescription ?? "No description"}',
          description: 'Client: ${await _getClientName(nca.clientId)}',
          type: RescheduleItemType.nca,
          originalItem: nca,
        ));
      }
      
      // Check Touchpoints
      final touchpoints = await _getIncompleteTouchpoints();
      for (final touchpoint in touchpoints) {
        rescheduleItems.add(RescheduleItem(
          id: touchpoint.id,
          title: 'Touchpoint: ${touchpoint.type}',
          description: 'Client: ${await _getClientName(touchpoint.clientId)}',
          type: RescheduleItemType.touchpoint,
          originalItem: touchpoint,
        ));
      }
      
      // Show reschedule dialog if there are incomplete items
      if (rescheduleItems.isNotEmpty) {
        await _showRescheduleDialog(rescheduleItems);
      }
    } catch (e) {
      print('ERROR: Failed to check incomplete items: $e');
    }
  }

  Future<List<EBU>> _getIncompleteEBUEntries() async {
    // Get EBU entries that are not completed and due today
    final today = DateTime.now();
    final ebuEntries = await _container!.read(ebuEntriesProvider.future);
    
    return ebuEntries.where((ebu) {
      final dueDate = ebu.dueDate ?? ebu.date;
      final isToday = dueDate.year == today.year && 
                     dueDate.month == today.month && 
                     dueDate.day == today.day;
      
      final isIncomplete = ebu.status != EbuStatus.closedBySelf && 
                          ebu.status != EbuStatus.closedByOther;
      
      return isToday && isIncomplete;
    }).toList();
  }

  Future<List<NCA>> _getIncompleteNCAEntries() async {
    // Get NCA entries that are not completed and due today
    final today = DateTime.now();
    final ncaEntries = await _container!.read(ncaEntriesProvider.future);
    
    return ncaEntries.where((nca) {
      final dueDate = nca.dueDate ?? nca.date;
      final isToday = dueDate.year == today.year && 
                     dueDate.month == today.month && 
                     dueDate.day == today.day;
      
      final isIncomplete = nca.closingDate == null;
      
      return isToday && isIncomplete;
    }).toList();
  }

  Future<List<Touchpoint>> _getIncompleteTouchpoints() async {
    // Get Touchpoints that are not completed and due today
    final today = DateTime.now();
    final touchpoints = await _container!.read(touchpointsProvider.future);
    
    return touchpoints.where((touchpoint) {
      final dueDate = touchpoint.date;
      final isToday = dueDate.year == today.year && 
                     dueDate.month == today.month && 
                     dueDate.day == today.day;
      
      final isIncomplete = touchpoint.status != TouchpointStatus.completed;
      
      return isToday && isIncomplete;
    }).toList();
  }

  Future<String> _getClientName(String clientId) async {
    try {
      final clients = await _container!.read(clientsProvider.future);
      final client = clients.firstWhere((c) => c.id == clientId, orElse: () => throw Exception('Client not found'));
      return client.name;
    } catch (e) {
      return 'Unknown Client';
    }
  }

  Future<void> _showRescheduleDialog(List<RescheduleItem> items) async {
    if (_container == null) return;
    
    final rescheduleService = RescheduleService();
    
    // We need a BuildContext for the dialog, but we don't have one in this service
    // For now, we'll skip showing the dialog and just log the reminder
    print('DEBUG: Would show reschedule dialog for ${items.length} items');
    print('Items: ${items.map((item) => item.title).join(', ')}');
    
    // TODO: Implement proper dialog showing mechanism
    /*
    await rescheduleService.showRescheduleDialog(
      context: _context!,
      title: 'Daily Reminder - 9 PM IST',
      message: 'You have ${items.length} incomplete items for today. Would you like to reschedule them?',
      items: items,
      onReschedule: (item, newDate) async {
        await _rescheduleItem(item, newDate);
      },
    );
    */
  }

  Future<void> _rescheduleItem(RescheduleItem item, DateTime newDate) async {
    try {
      switch (item.type) {
        case RescheduleItemType.ebu:
          final ebu = item.originalItem as EBU;
          final updatedEBU = ebu.copyWith(dueDate: newDate);
          await _container!.read(updateEBUProvider(updatedEBU).future);
          break;
          
        case RescheduleItemType.nca:
          final nca = item.originalItem as NCA;
          final updatedNCA = nca.copyWith(dueDate: newDate);
          await _container!.read(updateNCAProvider(updatedNCA).future);
          break;
          
        case RescheduleItemType.touchpoint:
          final touchpoint = item.originalItem as Touchpoint;
          final updatedTouchpoint = touchpoint.copyWith(date: newDate);
          await _container!.read(updateTouchpointProvider(updatedTouchpoint).future);
          break;
      }
      
      // Refresh providers by invalidating them
      _container!.invalidate(ebuEntriesProvider);
      _container!.invalidate(ncaEntriesProvider);
      _container!.invalidate(touchpointsProvider);
      
      print('DEBUG: Rescheduled ${item.title} to ${newDate.toIso8601String()}');
    } catch (e) {
      print('ERROR: Failed to reschedule item: $e');
    }
  }

  void dispose() {
    _dailyTimer?.cancel();
  }
}
