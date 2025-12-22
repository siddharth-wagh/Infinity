import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models.dart';
import 'supabase_data_service.dart';
import '../config.dart';
import 'daily_task_service.dart';

/// Service to handle midnight carry-forward of incomplete tasks, touchpoints, EBUs, and NCAs
class MidnightCarryForwardService {
  static final MidnightCarryForwardService _instance = MidnightCarryForwardService._internal();
  factory MidnightCarryForwardService() => _instance;
  MidnightCarryForwardService._internal();

  Timer? _midnightTimer;

  Future<void> initialize() async {
    _scheduleMidnightCheck();
  }

  void _scheduleMidnightCheck() {
    // Cancel existing timer
    _midnightTimer?.cancel();
    
    // Calculate next midnight
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0);
    final duration = nextMidnight.difference(now);
    
    _midnightTimer = Timer(duration, () {
      _processMidnightCarryForward();
      _scheduleMidnightCheck(); // Schedule next midnight
    });
    
    print('🕛 Scheduled next midnight carry-forward in ${duration.inHours}h ${duration.inMinutes % 60}m');
  }

  Future<void> _processMidnightCarryForward() async {
    print('🔄 Processing midnight carry-forward at 12:00 AM for Tasks, Touchpoints, EBUs, and NCAs');
    
    try {
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1);
      
      if (AppConfig.supabaseUrl.isEmpty || AppConfig.supabaseAnonKey.isEmpty) {
        print('⚠️ Supabase not configured - skipping carry-forward');
        return;
      }

      final supabaseService = SupabaseDataService();
      
      // Process all four types
      await _carryForwardTasks(supabaseService, yesterday, today);
      await _carryForwardTouchpoints(supabaseService, yesterday, today);
      await _carryForwardEBUs(supabaseService, yesterday, today);
      await _carryForwardNCAs(supabaseService, yesterday, today);
      
      print('✅ Midnight carry-forward completed successfully');
    } catch (e) {
      print('❌ ERROR: Failed to process midnight carry-forward: $e');
    }
  }

  /// Carry forward incomplete tasks
  Future<void> _carryForwardTasks(SupabaseDataService supabaseService, DateTime yesterday, DateTime today) async {
    try {
      final yesterdayTasks = await supabaseService.getDailyTasks(yesterday);
      final incompleteTasks = yesterdayTasks.where((task) => !task.isCompleted).toList();
      
      if (incompleteTasks.isEmpty) {
        print('📋 No incomplete tasks to carry forward');
        return;
      }

      print('📋 Found ${incompleteTasks.length} incomplete tasks from yesterday to carry forward');
      
      final todayTasks = await supabaseService.getDailyTasks(today);
      
      // Create new tasks for today with new IDs
      final carriedForwardTasks = incompleteTasks.map((task) {
        return DailyTask(
          id: 'task_${DateTime.now().millisecondsSinceEpoch}_${task.id.hashCode}',
          title: task.title,
          time: task.time,
          isCompleted: false,
          notes: task.notes,
          priority: task.priority,
          carriedForward: true,
          dueDate: today,
        );
      }).toList();
      
      // Add carried forward tasks to today's tasks
      final allTodayTasks = [...todayTasks, ...carriedForwardTasks];
      await supabaseService.saveDailyTasks(allTodayTasks, today);
      
      // DELETE incomplete tasks from yesterday (MOVE operation)
      final completedTasks = yesterdayTasks.where((task) => task.isCompleted).toList();
      await supabaseService.saveDailyTasks(completedTasks, yesterday);
      
      print('✅ MOVED ${carriedForwardTasks.length} incomplete tasks from ${yesterday.toIso8601String().split('T')[0]} to ${today.toIso8601String().split('T')[0]}');
    } catch (e) {
      print('❌ ERROR: Failed to carry forward tasks: $e');
    }
  }

  /// Carry forward incomplete touchpoints (status != completed)
  Future<void> _carryForwardTouchpoints(SupabaseDataService supabaseService, DateTime yesterday, DateTime today) async {
    try {
      final allTouchpoints = await supabaseService.getTouchpoints();
      
      // Filter touchpoints from yesterday that are not completed
      final yesterdayStart = DateTime(yesterday.year, yesterday.month, yesterday.day);
      final yesterdayEnd = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
      
      final yesterdayTouchpoints = allTouchpoints.where((tp) {
        final tpDate = tp.date;
        return tpDate.isAfter(yesterdayStart.subtract(const Duration(seconds: 1))) &&
               tpDate.isBefore(yesterdayEnd.add(const Duration(seconds: 1))) &&
               tp.status != TouchpointStatus.completed;
      }).toList();
      
      if (yesterdayTouchpoints.isEmpty) {
        print('📞 No incomplete touchpoints to carry forward');
        return;
      }

      print('📞 Found ${yesterdayTouchpoints.length} incomplete touchpoints from yesterday to carry forward');
      
      // Create new touchpoints for today with updated dates
      for (final touchpoint in yesterdayTouchpoints) {
        final newTouchpoint = Touchpoint(
          id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}_${touchpoint.id.hashCode}',
          clientId: touchpoint.clientId,
          title: touchpoint.title,
          date: DateTime(today.year, today.month, today.day, touchpoint.date.hour, touchpoint.date.minute),
          type: touchpoint.type,
          notes: touchpoint.notes,
          status: touchpoint.status, // Keep status (scheduled/cancelled)
          tags: touchpoint.tags,
          assignedMfdUserId: touchpoint.assignedMfdUserId,
          createdAt: touchpoint.createdAt,
          dateHistory: touchpoint.dateHistory,
          time: touchpoint.time,
          isAllDay: touchpoint.isAllDay,
        );
        
        // Add new touchpoint for today
        await supabaseService.addTouchpoint(newTouchpoint);
        
        // DELETE original touchpoint from yesterday
        await supabaseService.deleteClientTouchpoint(touchpoint.clientId, touchpoint.id);
      }
      
      print('✅ MOVED ${yesterdayTouchpoints.length} incomplete touchpoints from ${yesterday.toIso8601String().split('T')[0]} to ${today.toIso8601String().split('T')[0]}');
    } catch (e) {
      print('❌ ERROR: Failed to carry forward touchpoints: $e');
    }
  }

  /// Carry forward incomplete EBUs (status != closedBySelf && status != closedByOther)
  Future<void> _carryForwardEBUs(SupabaseDataService supabaseService, DateTime yesterday, DateTime today) async {
    try {
      final allEBUs = await supabaseService.getEBUEntries();
      
      // Filter EBUs from yesterday that are not completed
      final yesterdayStart = DateTime(yesterday.year, yesterday.month, yesterday.day);
      final yesterdayEnd = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
      
      final yesterdayEBUs = allEBUs.where((ebu) {
        final ebuDate = ebu.date;
        final isYesterday = ebuDate.isAfter(yesterdayStart.subtract(const Duration(seconds: 1))) &&
                           ebuDate.isBefore(yesterdayEnd.add(const Duration(seconds: 1)));
        final isIncomplete = ebu.status != EbuStatus.closedBySelf && 
                           ebu.status != EbuStatus.closedByOther;
        return isYesterday && isIncomplete;
      }).toList();
      
      if (yesterdayEBUs.isEmpty) {
        print('💼 No incomplete EBUs to carry forward');
        return;
      }

      print('💼 Found ${yesterdayEBUs.length} incomplete EBUs from yesterday to carry forward');
      
      // Create new EBUs for today with updated dates
      for (final ebu in yesterdayEBUs) {
        final newEBU = EBU(
          id: 'ebu_${DateTime.now().millisecondsSinceEpoch}_${ebu.id.hashCode}',
          clientId: ebu.clientId,
          date: DateTime(today.year, today.month, today.day),
          amount: ebu.amount,
          month: ebu.month,
          process: ebu.process,
          taskMedium: ebu.taskMedium,
          taskSubType: ebu.taskSubType,
          taskType: ebu.taskType,
          taskDescription: ebu.taskDescription,
          remark: ebu.remark,
          closingDate: ebu.closingDate,
          dueDate: DateTime(today.year, today.month, today.day), // Update due date
          businessOpportunityOpened: ebu.businessOpportunityOpened,
          businessOpportunityType: ebu.businessOpportunityType,
          status: ebu.status, // Keep status
          product: ebu.product,
          notes: ebu.notes,
          isPriority: ebu.isPriority,
          calculatedPriority: ebu.calculatedPriority,
          priorityReason: ebu.priorityReason,
          assignedMfdUserId: ebu.assignedMfdUserId,
        );
        
        // Add new EBU for today
        await supabaseService.addEBUEntry(newEBU);
        
        // DELETE original EBU from yesterday
        await supabaseService.deleteEBUEntry(ebu.id);
      }
      
      print('✅ MOVED ${yesterdayEBUs.length} incomplete EBUs from ${yesterday.toIso8601String().split('T')[0]} to ${today.toIso8601String().split('T')[0]}');
    } catch (e) {
      print('❌ ERROR: Failed to carry forward EBUs: $e');
    }
  }

  /// Carry forward incomplete NCAs (closingDate == null)
  Future<void> _carryForwardNCAs(SupabaseDataService supabaseService, DateTime yesterday, DateTime today) async {
    try {
      final allNCAs = await supabaseService.getNCAEntries();
      
      // Filter NCAs from yesterday that are not completed (no closing date)
      final yesterdayStart = DateTime(yesterday.year, yesterday.month, yesterday.day);
      final yesterdayEnd = DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59);
      
      final yesterdayNCAs = allNCAs.where((nca) {
        final ncaDate = nca.date;
        final isYesterday = ncaDate.isAfter(yesterdayStart.subtract(const Duration(seconds: 1))) &&
                           ncaDate.isBefore(yesterdayEnd.add(const Duration(seconds: 1)));
        final isIncomplete = nca.closingDate == null;
        return isYesterday && isIncomplete;
      }).toList();
      
      if (yesterdayNCAs.isEmpty) {
        print('📝 No incomplete NCAs to carry forward');
        return;
      }

      print('📝 Found ${yesterdayNCAs.length} incomplete NCAs from yesterday to carry forward');
      
      // Create new NCAs for today with updated dates
      for (final nca in yesterdayNCAs) {
        final newNCA = NCA(
          id: 'nca_${DateTime.now().millisecondsSinceEpoch}_${nca.id.hashCode}',
          clientId: nca.clientId,
          date: DateTime(today.year, today.month, today.day),
          amount: nca.amount,
          month: nca.month,
          process: nca.process,
          productType: nca.productType,
          taskType: nca.taskType,
          taskDescription: nca.taskDescription,
          taskMedium: nca.taskMedium,
          remark: nca.remark,
          closingDate: nca.closingDate,
          dueDate: DateTime(today.year, today.month, today.day), // Update due date
          turnaroundTime: nca.turnaroundTime,
          product: nca.product,
          notes: nca.notes,
          prospectName: nca.prospectName,
          status: nca.status,
          isPriority: nca.isPriority,
          calculatedPriority: nca.calculatedPriority,
          priorityReason: nca.priorityReason,
          assignedMfdUserId: nca.assignedMfdUserId,
          ageGroup: nca.ageGroup,
          gender: nca.gender,
          maritalStatus: nca.maritalStatus,
          occupation: nca.occupation,
          incomeGroup: nca.incomeGroup,
          contact: nca.contact,
          area: nca.area,
          source: nca.source,
          sourceDescription: nca.sourceDescription,
          conversionDate: nca.conversionDate,
          toolsUsed: nca.toolsUsed,
        );
        
        // Add new NCA for today
        await supabaseService.addNCAEntry(newNCA);
        
        // DELETE original NCA from yesterday
        await supabaseService.deleteNCAEntry(nca.id);
      }
      
      print('✅ MOVED ${yesterdayNCAs.length} incomplete NCAs from ${yesterday.toIso8601String().split('T')[0]} to ${today.toIso8601String().split('T')[0]}');
    } catch (e) {
      print('❌ ERROR: Failed to carry forward NCAs: $e');
    }
  }

  void dispose() {
    _midnightTimer?.cancel();
  }
}

