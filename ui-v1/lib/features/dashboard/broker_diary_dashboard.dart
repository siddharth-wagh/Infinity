import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/ebu_priority_service.dart';
import '../../services/photo_picker_service.dart';
import '../../config.dart';
import '../../services/daily_reminder_service.dart';
import '../../services/daily_task_service.dart';
import '../../services/supabase_data_service.dart';
import '../../services/daily_email_scheduler.dart';
import '../../services/daily_summary_service.dart';
import '../../services/recycle_bin_service.dart';
import '../../services/auth_service.dart';
import '../../utils/pluralization.dart';
import '../../services/google_calendar_service.dart';
import '../../services/export_service.dart';
import '../../widgets/voice_ui_components.dart';
import '../../widgets/export_dropdown_button.dart';
import '../../widgets/time_picker_clock.dart';
import '../../widgets/voice_task_input.dart';
import '../../widgets/voice_record_button.dart';
import '../../services/date_history_service.dart';
import '../../services/date_history_cache.dart';
import '../../widgets/revert_date_button.dart';
import '../../widgets/revert_date_modal.dart';
import '../../widgets/consistent_action_button.dart';
import 'revert_date_functions.dart';

import 'birthday_messaging_screen.dart';
import 'ebu_screen.dart';
import 'nca_dialog.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../widgets/uppercase_text_field.dart';
import '../../widgets/seven_day_date_picker.dart';
import '../../widgets/collapsible_completed_section.dart';
import '../../widgets/expandable_activity_section.dart';
import '../../widgets/blink_highlight.dart';
import '../../services/google_sync_service.dart';
import '../activity_calendar/activity_calendar_page.dart';
import '../touchpoints/new_touchpoint_screen.dart';
// import 'widgets/client_segments_widget.dart'; // unplugged from diary

class BrokerDiaryDashboard extends ConsumerStatefulWidget {
  final String? brokerId;
  final DateTime? initialDate;
  final String? returnRoute;

  const BrokerDiaryDashboard({
    super.key,
    this.brokerId,
    this.initialDate,
    this.returnRoute,
  });

  @override
  ConsumerState<BrokerDiaryDashboard> createState() =>
      _BrokerDiaryDashboardState();
}

class _BrokerDiaryDashboardState extends ConsumerState<BrokerDiaryDashboard>
    with TickerProviderStateMixin {
  RealtimeChannel? _dailyTasksChannel;
  late TabController _tabController;
  bool _isRefreshing = false;
  // Remove local _selectedDate - now using selectedDateProvider

  // Search debounce timer
  Timer? _searchDebounceTimer;

  // Cache is no longer needed - using real-time providers instead

  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color subtleGrey = Color(0xFF64748B);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color premiumPurple = Color(0xFF8B5CF6);

  String? _recentlyAddedTaskId;
  int _taskBlinkCounter = 0;
  String? _recentlyAddedNcaId;
  int _ncaBlinkCounter = 0;
  String? _recentlyAddedEbuId;
  int _ebuBlinkCounter = 0;

  void _ensureDailyTasksRealtime() {
    if (_dailyTasksChannel != null) return;
    final client = Supabase.instance.client;
    final selectedDate = ref.read(selectedDateProvider);
    final dateStr = selectedDate.toIso8601String().split('T')[0];

    _dailyTasksChannel = client
        .channel('daily_tasks_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'daily_tasks',
          callback: (payload) {
            try {
              final newRecord = payload.newRecord ?? {};
              final oldRecord = payload.oldRecord ?? {};
              final taskDate =
                  (newRecord['task_date'] ?? oldRecord['task_date']) as String?;
              if (taskDate == null) return;
              final selected = ref
                  .read(selectedDateProvider)
                  .toIso8601String()
                  .split('T')[0];
              if (taskDate == selected) {
                // Reload schedule for the selected date
                ref
                    .read(dailyScheduleProvider.notifier)
                    .loadScheduleForDate(ref.read(selectedDateProvider));
              }
            } catch (_) {}
          },
        )
        .subscribe();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    // Initialize daily schedule for today
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _initializeDailySchedule();
      _initializeDailyReminderService();
    });
  }

  void _triggerTaskBlink(String taskId) {
    setState(() {
      _recentlyAddedTaskId = taskId;
      _taskBlinkCounter++;
    });

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_recentlyAddedTaskId == taskId) {
        setState(() {
          _recentlyAddedTaskId = null;
        });
      }
    });
  }

  void _triggerNcaBlink(String entryId) {
    setState(() {
      _recentlyAddedNcaId = entryId;
      _ncaBlinkCounter++;
    });

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_recentlyAddedNcaId == entryId) {
        setState(() {
          _recentlyAddedNcaId = null;
        });
      }
    });
  }

  void _triggerEbuBlink(String entryId) {
    setState(() {
      _recentlyAddedEbuId = entryId;
      _ebuBlinkCounter++;
    });

    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      if (_recentlyAddedEbuId == entryId) {
        setState(() {
          _recentlyAddedEbuId = null;
        });
      }
    });
  }

  void _showTodaySummaryDialog(
    BuildContext context,
    WidgetRef ref, {
    required bool isNca,
  }) async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));

    // Fetch today's entries from providers
    final ncaAsync = ref.read(ncaBySelectedDateProvider);
    final ebuAsync = ref.read(ebuEntriesProvider);

    List entries = [];
    if (isNca) {
      entries = ncaAsync.when(
        data: (list) => list
            .where(
              (e) =>
                  e.date.isAfter(
                    todayStart.subtract(const Duration(seconds: 1)),
                  ) &&
                  e.date.isBefore(todayEnd),
            )
            .toList(),
        loading: () => <dynamic>[],
        error: (_, __) => <dynamic>[],
      );
    } else {
      entries = ebuAsync.when(
        data: (list) => list
            .where(
              (e) =>
                  e.date.isAfter(
                    todayStart.subtract(const Duration(seconds: 1)),
                  ) &&
                  e.date.isBefore(todayEnd),
            )
            .toList(),
        loading: () => <dynamic>[],
        error: (_, __) => <dynamic>[],
      );
    }

    // Compute summary metrics
    final int total = entries.length;
    final int closed = entries
        .where(
          (e) => (isNca
              ? e.closingDate != null
              : (e.status == EbuStatus.closedBySelf ||
                    e.status == EbuStatus.closedByOther)),
        )
        .length;
    final int pending = total - closed;
    final double avgTatDays = () {
      final tatValues = entries
          .map((e) {
            final created = e.date;
            // For EBU, use closingDate if present, else dueDate else created date
            final completed = isNca
                ? (e.closingDate ?? e.dueDate ?? e.date)
                : (e.closingDate ?? e.dueDate ?? e.date);
            return completed.difference(created).inHours / 24.0;
          })
          .where((d) => d >= 0 && d < 365)
          .toList();
      if (tatValues.isEmpty) return 0.0;
      return tatValues.reduce((a, b) => a + b) / tatValues.length;
    }();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Today's ${isNca ? 'Prospects/Leads' : 'EBU'} Summary"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total added today: $total'),
            const SizedBox(height: 6),
            Text('Pending: $pending'),
            const SizedBox(height: 6),
            Text('Closed: $closed'),
            const SizedBox(height: 6),
            Text('Avg TAT: ${avgTatDays.toStringAsFixed(1)} days'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _handleReturnNavigation() {
    if (widget.returnRoute != null) {
      context.go(widget.returnRoute!);
    } else {
      // Default behavior - go back or to dashboard
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        context.go('/dashboard');
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Reload schedule when returning to this route
    // This ensures tasks are always fresh when navigating back from other screens
    final selectedDate = ref.read(selectedDateProvider);
    final currentSchedule = ref.read(dailyScheduleProvider);

    print('DEBUG: didChangeDependencies called');
    print(
      'DEBUG: - selectedDate from provider: ${selectedDate.toIso8601String().split('T')[0]}',
    );
    print(
      'DEBUG: - currentSchedule date: ${currentSchedule?.date.toIso8601String().split('T')[0] ?? 'null'}',
    );
    print(
      'DEBUG: - currentSchedule task count: ${currentSchedule?.tasks.length ?? 0}',
    );

    // Only reload if schedule is null or stale (not for the current date)
    if (currentSchedule == null ||
        !_isSameDay(currentSchedule.date, selectedDate)) {
      print(
        'DEBUG: Route re-entered - reloading schedule for ${selectedDate.toIso8601String().split('T')[0]}',
      );
      Future.microtask(() {
        if (mounted) {
          ref
              .read(dailyScheduleProvider.notifier)
              .loadScheduleForDate(selectedDate);
        }
      });
    } else {
      print(
        'DEBUG: Schedule already loaded for selected date, skipping reload',
      );
    }
  }

  void _initializeDailySchedule() {
    Future.microtask(() async {
      if (mounted) {
        // Use passed initialDate if provided, otherwise use selectedDateProvider
        DateTime targetDate;
        if (widget.initialDate != null) {
          targetDate = widget.initialDate!;
          // Update the selected date provider to the passed date
          ref.read(selectedDateProvider.notifier).state = targetDate;
        } else {
          targetDate = ref.read(selectedDateProvider);
        }

        print(
          'DEBUG: Initializing daily schedule for date: ${targetDate.toIso8601String().split('T')[0]}',
        );
        if (widget.brokerId != null) {
          print('DEBUG: Broker ID: ${widget.brokerId}');
        }

        // Load schedule for the target date from database, including any carried forward tasks
        await ref
            .read(dailyScheduleProvider.notifier)
            .loadScheduleForDate(targetDate);

        print(
          'DEBUG: Daily schedule initialized successfully for ${targetDate.toIso8601String().split('T')[0]}',
        );

        // Auto-refresh all data when entering broker diary (but NOT the daily schedule, already loaded)
        _refreshAllData();
      }
    });
  }

  /// Comprehensive refresh of all data when entering broker diary
  void _refreshAllData() async {
    if (!mounted) {
      throw StateError('BrokerDiaryDashboard no longer mounted');
    }

    setState(() {
      _isRefreshing = true;
    });

    print('🔄 Auto-refreshing all data for broker diary...');

    try {
      // Refresh all providers to ensure fresh data
      ref.invalidate(clientsProvider);
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.invalidate(priorityTasksProvider);

      // Wait a moment for the refresh to complete
      await Future.delayed(const Duration(milliseconds: 500));

      print('✅ All data refreshed for broker diary');
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _refreshDailySchedule() {
    // This will be called to refresh the daily schedule from the database
    final selectedDate = ref.read(selectedDateProvider);
    final notifier = ref.read(dailyScheduleProvider.notifier);

    // Always reload from database to get the latest tasks (including restored ones)
    notifier.loadScheduleForDate(selectedDate);
    print(
      'DEBUG: Refreshed daily schedule for ${selectedDate.toIso8601String().split('T')[0]} from database',
    );
  }

  void _initializeDailyReminderService() {
    // DISABLED: Annoying 9 PM reminder dialogs
    // Initialize the daily reminder service for 9 PM IST rescheduling popups
    // DailyReminderService().initialize(context);
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  bool _isToday(DateTime date) {
    return _isSameDay(date, DateTime.now());
  }

  Widget _buildAutoCarryForwardIndicator() {
    return Tooltip(
      message: 'Automatic Task Carry-Forward\n\nIncomplete daily tasks will be automatically carried forward to the next day at 12:00 AM. Please ensure all important tasks are completed before midnight.',
      preferBelow: true,
      padding: const EdgeInsets.all(12),
      textStyle: const TextStyle(
        fontSize: 13,
        color: Colors.white,
        height: 1.4,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF92400E),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: warningOrange.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(
          Icons.schedule,
          color: warningOrange,
          size: 20,
        ),
      ),
    );
  }

  // Indian holidays and festivals
  bool _isIndianHoliday(DateTime date) {
    final holidays = _getIndianHolidays(date.year);
    return holidays.any((holiday) => _isSameDay(holiday, date));
  }

  String _getHolidayName(DateTime date) {
    final holidays = _getIndianHolidays(date.year);
    final holidayDates = holidays.asMap();

    // Check each holiday
    for (var entry in holidayDates.entries) {
      if (_isSameDay(entry.value, date)) {
        return _getHolidayNameByIndex(entry.key, date.year);
      }
    }
    return '';
  }

  String _getHolidayNameByIndex(int index, int year) {
    final holidayNames = [
      'New Year',
      'Republic Day',
      'Independence Day',
      'Gandhi Jayanti',
      'Christmas',
      'Diwali',
      'Diwali',
      'Holi',
      'Eid',
      'Eid Al-Adha',
      'Dussehra',
      'Raksha Bandhan',
      'Janmashtami',
      'Ganesh Chaturthi',
      'Navratri',
      'Dussehra',
    ];

    if (index < holidayNames.length) {
      return holidayNames[index];
    }
    return 'Holiday';
  }

  List<DateTime> _getIndianHolidays(int year) {
    final holidays = <DateTime>[];

    // Fixed date holidays
    holidays.add(DateTime(year, 1, 1)); // New Year
    holidays.add(DateTime(year, 1, 26)); // Republic Day
    holidays.add(DateTime(year, 8, 15)); // Independence Day
    holidays.add(DateTime(year, 10, 2)); // Gandhi Jayanti
    holidays.add(DateTime(year, 12, 25)); // Christmas

    // Calculated holidays (approximate lunar calendar dates)
    // Diwali - usually in October/November
    if (year == 2024) {
      holidays.add(DateTime(2024, 10, 31)); // Diwali
      holidays.add(DateTime(2024, 11, 1)); // Diwali (continued)
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 10, 20)); // Diwali
      holidays.add(DateTime(2025, 10, 21)); // Diwali (continued)
    }

    // Holi - usually in March
    if (year == 2024) {
      holidays.add(DateTime(2024, 3, 25)); // Holi
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 3, 14)); // Holi
    }

    // Eid al-Fitr (approximate)
    if (year == 2024) {
      holidays.add(DateTime(2024, 4, 11)); // Eid
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 3, 31)); // Eid
    }

    // Eid al-Adha (approximate)
    if (year == 2024) {
      holidays.add(DateTime(2024, 6, 17)); // Eid al-Adha
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 6, 7)); // Eid al-Adha
    }

    // Dussehra - usually in October
    if (year == 2024) {
      holidays.add(DateTime(2024, 10, 12)); // Dussehra
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 10, 2)); // Dussehra
    }

    // Raksha Bandhan - usually in August
    if (year == 2024) {
      holidays.add(DateTime(2024, 8, 19)); // Raksha Bandhan
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 8, 9)); // Raksha Bandhan
    }

    // Janmashtami - usually in August/September
    if (year == 2024) {
      holidays.add(DateTime(2024, 8, 26)); // Janmashtami
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 8, 15)); // Janmashtami
    }

    // Ganesh Chaturthi - usually in August/September
    if (year == 2024) {
      holidays.add(DateTime(2024, 9, 7)); // Ganesh Chaturthi
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 8, 27)); // Ganesh Chaturthi
    }

    // Navratri - usually in October
    if (year == 2024) {
      holidays.add(DateTime(2024, 10, 3)); // Navratri start
      holidays.add(DateTime(2024, 10, 12)); // Dussehra (end of Navratri)
    } else if (year == 2025) {
      holidays.add(DateTime(2025, 9, 23)); // Navratri start
      holidays.add(DateTime(2025, 10, 2)); // Dussehra (end of Navratri)
    }

    return holidays;
  }

  bool _isAllDayLabel(String? label) {
    if (label == null) return false;
    return label.trim().toLowerCase() == 'all day';
  }

  TimeOfDay? _parseDailyPlannerTime(String? label) {
    if (label == null || label.trim().isEmpty) return null;
    if (_isAllDayLabel(label)) return null;
    try {
      final parsed = DateFormat.jm().parse(label);
      return TimeOfDay(hour: parsed.hour, minute: parsed.minute);
    } catch (_) {
      return null;
    }
  }

  String _formatTimeFromString(String timeString, BuildContext context) {
    if (timeString.isEmpty) return '';
    final timeParts = timeString.split(':');
    if (timeParts.length == 2) {
      final hour = int.tryParse(timeParts[0]);
      final minute = int.tryParse(timeParts[1]);
      if (hour != null && minute != null) {
        final timeOfDay = TimeOfDay(hour: hour, minute: minute);
        final localizations = MaterialLocalizations.of(context);
        return localizations.formatTimeOfDay(timeOfDay, alwaysUse24HourFormat: false);
      }
    }
    return '';
  }

  String _formatDailyPlannerTime(
    BuildContext context,
    TimeOfDay? time,
    bool isAllDay,
  ) {
    if (isAllDay) {
      return 'All Day';
    }
    if (time == null) {
      return '';
    }
    final localizations = MaterialLocalizations.of(context);
    return localizations.formatTimeOfDay(time, alwaysUse24HourFormat: false);
  }

  @override
  void dispose() {
    // Unsubscribe realtime channel
    try {
      _dailyTasksChannel?.unsubscribe();
    } catch (_) {}
    _searchDebounceTimer?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ensure realtime subscription (idempotent)
    _ensureDailyTasksRealtime();
    // Listen for recycle bin refresh to reload daily schedule when tasks are restored
    ref.listen<int>(recycleBinRefreshProvider, (previous, next) {
      if (previous != null && next > previous) {
        print('DEBUG: Recycle bin refresh detected - reloading daily schedule');
        _refreshDailySchedule();
      }
    });

    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.book, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              "Broker's Digital Diary",
              // avoid const TextStyle here to prevent const eval issues with class consts
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
            const Spacer(),
            // Refresh Button
            IconButton(
              onPressed: _isRefreshing ? null : _refreshAllData,
              icon: _isRefreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
                      ),
                    )
                  : const Icon(Icons.refresh, color: deepBlue),
              tooltip: 'Refresh All Data',
            ),
            const SizedBox(width: 8),
            // Profile Picture Section
            GestureDetector(
              onTap: () => _showProfilePictureDialog(context),
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: primaryGold.withOpacity(0.2),
                  child: _buildProfilePicture(),
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: deepBlue,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        actions: [
          // Diary Notes Digitizer
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.document_scanner, color: Colors.white),
              onPressed: () => context.push('/diary-digitizer'),
              tooltip: 'Digitize Physical Diary Notes',
            ),
          ),
          const SizedBox(width: 8),
          // AMC Meeting Recorder
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF00D9A5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.mic, color: Colors.black),
              onPressed: () => context.push('/amc-meetings'),
              tooltip: 'AMC Meeting Recorder',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: softWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: subtleGrey.withOpacity(0.2)),
            ),
            child: IconButton(
              icon: const Icon(Icons.calendar_today, color: deepBlue),
              onPressed: _selectDate,
              tooltip: 'Select Date',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: primaryGold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.today, color: Colors.white),
              onPressed: () {
                final now = DateTime.now();
                final today = DateTime(now.year, now.month, now.day);
                ref.read(selectedDateProvider.notifier).state = today;
              },
              tooltip: 'Today',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: successGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.email, color: Colors.white),
              onPressed: () => _sendDailySummaryEmail(context, ref),
              tooltip: 'Send Today\'s Summary',
            ),
          ),
          // Google Drive Sync Status Indicator
          ValueListenableBuilder<DateTime?>(
            valueListenable: GoogleSyncService.instance.lastSyncedAt,
            builder: (context, lastSynced, _) {
              final service = GoogleSyncService.instance;
              return Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ValueListenableBuilder<bool>(
                      valueListenable: service.isSyncing,
                      builder: (_, syncing, __) {
                        if (syncing) {
                          return const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7C3AED)),
                            ),
                          );
                        }
                        return const Icon(Icons.sync, size: 14, color: Color(0xFF7C3AED));
                      },
                    ),
                    const SizedBox(width: 6),
                    Text(
                      lastSynced == null
                          ? 'Never synced'
                          : 'Synced ${_formatSyncTime(lastSynced)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: 0,
                ),
              ],
              border: Border.all(color: subtleGrey.withOpacity(0.1), width: 1),
            ),
            child: TabBar(
              controller: _tabController,
              tabs: const [
                Tab(
                  icon: Icon(Icons.schedule, size: 18),
                  text: "Today's Schedule",
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.priority_high, size: 18),
                  text: 'Priority Tasks',
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.calendar_today, size: 18),
                  text: 'Daily Planner',
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.notes, size: 18),
                  text: 'Quick Notes',
                  height: 50,
                ),
                Tab(
                  icon: Icon(Icons.calendar_month, size: 18),
                  text: 'Activity Calendar',
                  height: 50,
                ),
              ],
              indicator: BoxDecoration(
                color: primaryGold,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryGold.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              labelColor: Colors.white,
              unselectedLabelColor: subtleGrey,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.5,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
              overlayColor: MaterialStateProperty.all(Colors.transparent),
              splashFactory: NoSplash.splashFactory,
              dividerColor: Colors.transparent,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F7FB), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Stack(
          children: [
            TabBarView(
              controller: _tabController,
              physics:
                  const NeverScrollableScrollPhysics(), // Disable swipe navigation
              children: [
                _buildTodayScheduleTab(),
                _buildPriorityTasksTab(),
                _buildDailyPlannerTab(),
                _buildQuickNotesTab(),
                _buildActivityCalendarTab(),
              ],
            ),
            // Refresh overlay
            if (_isRefreshing)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              primaryGold,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Refreshing data...',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: deepBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQuickAddDialog(context, ref),
        backgroundColor: primaryGold,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Quick Add'),
        tooltip: 'Quick Add',
      ),
    );
  }
  /* ------------------------ Priority Tasks Tab ------------------------ */

  Widget _buildPriorityTasksTab() {
    return Consumer(
      builder: (context, ref, _) {
        final ebuAsync = ref.watch(ebuEntriesProvider);
        final ncaAsync = ref.watch(ncaEntriesProvider);
        final dailySchedule = ref.watch(dailyScheduleProvider);
        // Removed persistent priority tasks from this tab per new requirements

        return ebuAsync.when(
          data: (ebuEntries) {
            return ncaAsync.when(
              data: (ncaEntries) {
                {
                  // Filter EBU entries that are manually marked as priority
                  // Include active EBUs (followup or null status) and exclude only permanently completed ones
                  print('DEBUG: Total EBU entries: ${ebuEntries.length}');
                  print(
                    'DEBUG: EBU entries with isPriority: ${ebuEntries.where((e) => e.isPriority == true).length}',
                  );
                  print(
                    'DEBUG: EBU entries details: ${ebuEntries.map((e) => 'ID: ${e.id}, isPriority: ${e.isPriority}, status: ${e.status}').join(', ')}',
                  );

                  // Only include EBUs explicitly marked as priority
                  final manualPriorityEntries = ebuEntries
                      .where((entry) => entry.isPriority == true)
                      .toList();

                  print(
                    'DEBUG: Manual priority EBU entries found: ${manualPriorityEntries.length}',
                  );
                  print(
                    'DEBUG: Priority EBU details: ${manualPriorityEntries.map((e) => 'ID: ${e.id}, isPriority: ${e.isPriority}, status: ${e.status}').join(', ')}',
                  );

                  // Sort manual priority entries by date (most recent first)
                  manualPriorityEntries.sort(
                    (a, b) => b.date.compareTo(a.date),
                  );

                  // Only include NCAs explicitly marked as priority
                  final manualPriorityNcaEntries = ncaEntries
                      .where((entry) => entry.isPriority == true)
                      .toList();

                  // Sort manual priority NCA entries by date (most recent first)
                  manualPriorityNcaEntries.sort(
                    (a, b) => b.date.compareTo(a.date),
                  );

                  print(
                    'DEBUG: Manual priority NCA entries found: ${manualPriorityNcaEntries.length}',
                  );
                  print(
                    'DEBUG: Priority NCA details: ${manualPriorityNcaEntries.map((e) => 'ID: ${e.id}, isPriority: ${e.isPriority}, status: ${e.status}').join(', ')}',
                  );

                  // Get daily tasks with high priority (P0 or P1)
                  print(
                    'DEBUG: Daily schedule tasks: ${dailySchedule?.tasks.length ?? 0}',
                  );
                  print(
                    'DEBUG: Daily tasks details: ${dailySchedule?.tasks.map((t) => 'ID: ${t.id}, priority: ${t.priority}, title: ${t.title}').join(', ') ?? 'No tasks'}',
                  );

                  // Only include Daily Tasks explicitly marked as priority (P0)
                  final priorityDailyTasks =
                      dailySchedule?.tasks
                          .where((task) => task.priority == TaskPriority.p0)
                          .toList() ??
                      [];

                  print(
                    'DEBUG: Priority daily tasks found: ${priorityDailyTasks.length}',
                  );

                  // Sort daily tasks by priority (P0 first, then P1), then by time
                  priorityDailyTasks.sort((a, b) {
                    if (a.priority != b.priority) {
                      return a.priority.index.compareTo(
                        b.priority.index,
                      ); // P0 (0) comes before P1 (1)
                    }
                    return a.time.compareTo(b.time); // Earlier time first
                  });

                  if (manualPriorityEntries.isEmpty &&
                      manualPriorityNcaEntries.isEmpty &&
                      priorityDailyTasks.isEmpty) {
                    return Column(
                      children: [
                        _buildEmptyState(
                          icon: Icons.priority_high,
                          title: 'No Priority Tasks',
                          subtitle:
                              'Only manually marked priority EBU entries and daily tasks with P0/P1 priority will appear here',
                          color: subtleGrey,
                        ),
                        const SizedBox(height: 20),
                        // Test button to create sample EBU entries
                        ElevatedButton.icon(
                          onPressed: () => _createSampleEBUEntries(ref),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Create Sample Business Opportunities'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGold,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.all(20),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Manual Priority System Message
                          Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.priority_high,
                                  color: Colors.green.shade600,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Manual Priority System',
                                        style: TextStyle(
                                          color: Colors.green.shade800,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Only manually marked priority EBU entries and daily tasks with P0/P1 priority appear here.',
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [deepBlue, deepBlue.withOpacity(0.8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: deepBlue.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: primaryGold,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.analytics,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Priority Tasks',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${manualPriorityEntries.length + priorityDailyTasks.length + manualPriorityNcaEntries.length} priority tasks (${manualPriorityEntries.length} EBU · ${manualPriorityNcaEntries.length} Prospects/Leads · ${priorityDailyTasks.length} Daily)',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          const SizedBox(height: 24),

                          // Priority EBUs (accordion)
                          if (manualPriorityEntries.isNotEmpty)
                            _buildExpandableSection(
                              title:
                                  'Priority EBUs (${manualPriorityEntries.length})',
                              subtitle: 'Manually marked as priority',
                              icon: Icons.flag,
                              color: primaryGold,
                              entries: manualPriorityEntries,
                              ref: ref,
                              isManual: true,
                            ),
                          const SizedBox(height: 16),
                          // Priority NCAs (accordion)
                          if (manualPriorityNcaEntries.isNotEmpty)
                            _buildNcaAccordion(manualPriorityNcaEntries, ref),
                          const SizedBox(height: 16),
                          // Priority Daily Tasks (accordion)
                          if (priorityDailyTasks.isNotEmpty)
                            _buildDailyTasksAccordion(priorityDailyTasks, ref),
                        ],
                      ),
                    ),
                  );
                }
              },
              loading: () => const Center(
                child: CircularProgressIndicator(color: primaryGold),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: dangerRed.withOpacity(0.6),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Error loading Prospects/Leads entries',
                      style: TextStyle(color: subtleGrey, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: primaryGold),
          ),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: dangerRed.withOpacity(0.6),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Error loading EBU entries',
                  style: TextStyle(color: subtleGrey, fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Build all priority tasks directly (no dropdowns)
  Widget _buildAllPriorityTasks(
    List<EBU> manualEntries,
    List<EBU> autoEntries,
    WidgetRef ref,
  ) {
    // Only manual priority entries (no auto entries)
    final allPriorityEntries = manualEntries;
    allPriorityEntries.sort((a, b) {
      // Sort by date (most recent first)
      return b.date.compareTo(a.date);
    });

    return Column(
      children: [
        // All Priority Tasks - Show directly
        if (allPriorityEntries.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.priority_high,
                  color: Colors.green.shade600,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'All Priority Tasks (${allPriorityEntries.length})',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Display all priority tasks directly
          ...allPriorityEntries
              .map((entry) => _buildPriorityCard(entry, 0, ref))
              .toList(),

          const SizedBox(height: 24),
        ],

        // Completed EBUs Section (keep dropdown)
        _buildCompletedEBUsSection(ref),
      ],
    );
  }

  // Build all priority NCA tasks directly (no dropdowns)
  Widget _buildAllPriorityNcaTasks(
    List<NCA> manualEntries,
    List<NCA> autoEntries,
    WidgetRef ref,
  ) {
    // Combine all priority entries and sort by priority
    final allPriorityEntries = [...manualEntries, ...autoEntries];
    allPriorityEntries.sort((a, b) {
      // Manual priority entries first (though NCA doesn't have this field yet)
      // if (a.isPriority == true && b.isPriority != true) return -1;
      // if (a.isPriority != true && b.isPriority == true) return 1;

      // Sort by overdue status first, then by amount, then by date
      final now = DateTime.now();
      final aOverdue = a.dueDate != null && a.dueDate!.isBefore(now);
      final bOverdue = b.dueDate != null && b.dueDate!.isBefore(now);

      // Overdue items first
      if (aOverdue && !bOverdue) return -1;
      if (!aOverdue && bOverdue) return 1;

      // Then by amount (highest first)
      if (a.amount != b.amount) {
        return b.amount.compareTo(a.amount);
      }

      // Finally by date (most recent first)
      return b.date.compareTo(a.date);
    });

    return Column(
      children: [
        // All Priority NCA Tasks - Show directly
        if (allPriorityEntries.isNotEmpty) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.priority_high,
                  color: Colors.blue.shade600,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'All Priority Prospects/Leads Tasks (${allPriorityEntries.length})',
                    style: TextStyle(
                      color: Colors.blue.shade800,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Display all priority NCA tasks directly
          ...allPriorityEntries.map((entry) {
            // Calculate priority score based on amount and due date
            final now = DateTime.now();
            final isOverdue =
                entry.dueDate != null && entry.dueDate!.isBefore(now);
            final isHighValue = entry.amount >= 500000;
            final priorityScore =
                (isOverdue ? 100 : 0) +
                (isHighValue ? 50 : 0) +
                (entry.amount / 10000).round();
            return _buildPriorityNcaCard(entry, priorityScore, ref);
          }).toList(),

          const SizedBox(height: 24),
        ],
      ],
    );
  }

  // Build priority EBUs dropdown section (now only for completed EBUs)
  Widget _buildPriorityEBUsDropdown(
    List<EBU> manualEntries,
    List<EBU> autoEntries,
    WidgetRef ref,
  ) {
    return Column(
      children: [
        // Manual Priority EBUs Dropdown
        if (manualEntries.isNotEmpty)
          _buildExpandableSection(
            title: 'Priority EBUs (${manualEntries.length})',
            subtitle: 'Manually marked as priority',
            icon: Icons.flag,
            color: primaryGold,
            entries: manualEntries,
            ref: ref,
            isManual: true,
          ),

        if (manualEntries.isNotEmpty && autoEntries.isNotEmpty)
          const SizedBox(height: 16),

        // Auto Priority EBUs Dropdown
        if (autoEntries.isNotEmpty)
          _buildExpandableSection(
            title: 'Auto Priority EBUs (${autoEntries.length})',
            subtitle: 'Automatically prioritized (≥55 points)',
            icon: Icons.auto_awesome,
            color: deepBlue,
            entries: autoEntries,
            ref: ref,
            isManual: false,
          ),

        const SizedBox(height: 16),

        // Completed EBUs Section
        _buildCompletedEBUsSection(ref),
      ],
    );
  }

  // Build expandable section for EBU entries
  Widget _buildExpandableSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required List<EBU> entries,
    required WidgetRef ref,
    required bool isManual,
  }) {
    return _ExpandableSectionWidget(
      title: title,
      subtitle: subtitle,
      icon: icon,
      color: color,
      entries: entries,
      ref: ref,
      isManual: isManual,
      buildPriorityCard: _buildPriorityCard,
      buildCompletedEBUCard: _buildCompletedEBUCard,
    );
  }

  // NCA accordion wrapper using existing NCA priority card
  Widget _buildNcaAccordion(List<NCA> entries, WidgetRef ref) {
    return _SimpleAccordion<NCA>(
      title: 'Priority Prospects/Leads (${entries.length})',
      subtitle: 'Manually marked as priority',
      icon: Icons.assignment_turned_in,
      color: deepBlue,
      entries: entries,
      itemBuilder: (entry) => _buildPriorityNcaCard(entry, 0, ref),
    );
  }

  // Daily tasks accordion wrapper using existing daily task item builder
  Widget _buildDailyTasksAccordion(List<DailyTask> tasks, WidgetRef ref) {
    return _SimpleAccordion<DailyTask>(
      title: 'Priority Daily Tasks (${tasks.length})',
      subtitle: 'P0 tasks only',
      icon: Icons.task_alt,
      color: Colors.orange.shade700,
      entries: tasks,
      itemBuilder: (task) => _buildPriorityDailyTaskItem(task, ref),
    );
  }

  // Build completed EBUs section
  Widget _buildCompletedEBUsSection(WidgetRef ref) {
    return Consumer(
      builder: (context, ref, _) {
        final ebuAsync = ref.watch(ebuEntriesProvider);

        return ebuAsync.when(
          data: (ebuEntries) {
            // Filter completed EBUs (all completed statuses)
            final completedEntries =
                ebuEntries
                    .where(
                      (entry) =>
                          entry.status == EbuStatus.closedBySelf ||
                          entry.status == EbuStatus.closedByOther ||
                          entry.status == EbuStatus.cancelled,
                    )
                    .toList()
                  // Sort by date (most recent first)
                  ..sort((a, b) => b.date.compareTo(a.date));

            if (completedEntries.isEmpty) {
              return const SizedBox.shrink(); // Don't show section if no completed EBUs
            }

            return _buildExpandableSection(
              title: 'Completed EBUs (${completedEntries.length})',
              subtitle: 'Recently completed tasks',
              icon: Icons.check_circle,
              color: Colors.green,
              entries: completedEntries,
              ref: ref,
              isManual: false,
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        );
      },
    );
  }

  // Build completed EBU card with strikethrough
  Widget _buildCompletedEBUCard(EBU entry, WidgetRef ref) {
    final statusColor = _getStatusColor(entry.status!);
    final statusIcon = _getStatusIcon(entry.status!);
    final statusText = _getStatusText(entry.status!);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Icon(statusIcon, color: statusColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Consumer(
                    builder: (context, ref, _) {
                      final clientsAsync = ref.watch(clientsProvider);
                      return clientsAsync.when(
                        data: (clients) {
                          final client = clients.firstWhere(
                            (c) => c.id == entry.clientId,
                            orElse: () => Client(
                              id: 'unknown',
                              name: 'Unknown Client',
                              age: 0,
                              riskProfile: 'Unknown',
                              netWorthHistory: [],
                              events: [],
                              tasks: [],
                            ),
                          );
                          return Text(
                            client.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: deepBlue,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: statusColor,
                              decorationThickness: 2,
                            ),
                          );
                        },
                        loading: () => const Text(
                          'Loading...',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: deepBlue,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        error: (_, __) => const Text(
                          'Error loading client',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: deepBlue,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${NumberFormat('#,##,###').format(entry.amount)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: subtleGrey,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: statusColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Reopen button
            IconButton(
              onPressed: () => _reopenEBU(entry, ref),
              icon: Icon(Icons.refresh, color: Colors.blue.shade600, size: 18),
              tooltip: 'Reopen EBU',
            ),
          ],
        ),
      ),
    );
  }

  // Reopen EBU functionality
  Future<void> _reopenEBU(EBU entry, WidgetRef ref) async {
    try {
      print('DEBUG: Reopening EBU ${entry.id} from status: ${entry.status}');

      final reopenedEBU = entry.copyWith(status: EbuStatus.followup);

      print('DEBUG: New EBU status: ${reopenedEBU.status}');

      // Try to update in Supabase first
      if (AppConfig.supabaseUrl.isNotEmpty &&
          AppConfig.supabaseAnonKey.isNotEmpty) {
        try {
          await ref.read(updateEBUProvider(reopenedEBU).future);
          print('DEBUG: Successfully updated EBU in Supabase');
          // Also update local storage to keep them in sync
          await _updateEBUStatusInLocalStorage(entry.id, EbuStatus.followup);
        } catch (e) {
          print('DEBUG: Supabase update failed: $e');
          // If Supabase fails, fall back to local storage
          await _updateEBUStatusInLocalStorage(entry.id, EbuStatus.followup);
        }
      } else {
        // Use local storage fallback
        await _updateEBUStatusInLocalStorage(entry.id, EbuStatus.followup);
      }

      // Force refresh all EBU-related providers
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      
      // Force immediate refresh to update UI
      ref.refresh(ebuEntriesProvider);
      ref.refresh(ebuBySelectedDateProvider);

      print('DEBUG: Invalidated and refreshed EBU providers');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('EBU reopened successfully!'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error reopening EBU: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reopening EBU: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // New NCA completion toggle with optimistic updates
  Future<void> _toggleNcaCompletion(
    NCA nca,
    bool isCompleted,
    WidgetRef ref,
  ) async {
    try {
      // Optimistic update - update UI immediately
      ref
          .read(ncaCardStateProvider.notifier)
          .updateNcaCompletion(nca.id, isCompleted);

      // Clear any previous errors
      ref.read(ncaCardStateProvider.notifier).clearNcaError(nca.id);

      // Update in database
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.updateNcaCompletion(nca.id, isCompleted);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isCompleted ? 'Prospects/Leads marked as completed!' : 'Prospects/Leads reopened!',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      // Refresh NCA data to ensure consistency
      ref.invalidate(ncaBySelectedDateProvider);
    } catch (e) {
      print('DEBUG: Error toggling NCA completion: $e');

      // Revert optimistic update on error
      ref
          .read(ncaCardStateProvider.notifier)
          .updateNcaCompletion(nca.id, !isCompleted);
      ref.read(ncaCardStateProvider.notifier).setNcaError(nca.id, e.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating NCA: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // NCA completion and reopening methods
  Future<void> _markNCAAsCompleted(NCA nca, WidgetRef ref) async {
    try {
      print('DEBUG: Marking NCA as completed: ${nca.id}');

      // Update the NCA status to completed
      final updatedNCA = nca.copyWith(status: NcaStatus.closedBySelf);

      print('DEBUG: NCA updated');

      // Try to update in Supabase first
      if (AppConfig.supabaseUrl.isNotEmpty &&
          AppConfig.supabaseAnonKey.isNotEmpty) {
        try {
          await ref.read(updateNCAProvider(updatedNCA).future);
          print('DEBUG: Successfully updated NCA in Supabase');
          // Also update local storage to keep them in sync
          await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.closedBySelf);
        } catch (e) {
          print('DEBUG: Supabase update failed: $e');
          // If Supabase fails, fall back to local storage
          await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.closedBySelf);
        }
      } else {
        // Use local storage fallback
        await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.closedBySelf);
      }

      // Force refresh all NCA-related providers
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ncaBySelectedDateProvider);

      print('DEBUG: Invalidated NCA providers');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Prospects/Leads marked as completed!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error marking NCA as completed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking Prospects/Leads as completed: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _reopenNCA(NCA nca, WidgetRef ref) async {
    try {
      print('DEBUG: Reopening NCA ${nca.id}');

      // Update the NCA status to followup
      final updatedNCA = nca.copyWith(status: NcaStatus.followup);

      print('DEBUG: NCA updated');

      // Try to update in Supabase first
      if (AppConfig.supabaseUrl.isNotEmpty &&
          AppConfig.supabaseAnonKey.isNotEmpty) {
        try {
          await ref.read(updateNCAProvider(updatedNCA).future);
          print('DEBUG: Successfully updated NCA in Supabase');
          // Also update local storage to keep them in sync
          await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.followup);
        } catch (e) {
          print('DEBUG: Supabase update failed: $e');
          // If Supabase fails, fall back to local storage
          await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.followup);
        }
      } else {
        // Use local storage fallback
        await _updateNCAStatusInLocalStorage(nca.id, NcaStatus.followup);
      }

      // Force refresh all NCA-related providers
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ncaBySelectedDateProvider);

      print('DEBUG: Invalidated NCA providers');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Prospects/Leads reopened successfully!'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error reopening NCA: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reopening Prospects/Leads: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // Local storage methods for NCA status
  Future<void> _updateNCAStatusInLocalStorage(
    String ncaId,
    NcaStatus status,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('nca_status_$ncaId', status.name);
      print(
        'DEBUG: Updated NCA status in local storage: $ncaId -> ${status.name}',
      );
    } catch (e) {
      print('DEBUG: Failed to update NCA status in local storage: $e');
    }
  }

  // Mark EBU as completed
  Future<void> _markEBUAsCompleted(EBU entry, WidgetRef ref) async {
    try {
      print(
        'DEBUG: Marking EBU ${entry.id} as completed from status: ${entry.status}',
      );

      // Update the EBU status to completed
      final updatedEBU = entry.copyWith(status: EbuStatus.closedBySelf);

      print('DEBUG: New EBU status: ${updatedEBU.status}');

      // Try to update in Supabase first
      if (AppConfig.supabaseUrl.isNotEmpty &&
          AppConfig.supabaseAnonKey.isNotEmpty) {
        try {
          await ref.read(updateEBUProvider(updatedEBU).future);
          print('DEBUG: Successfully updated EBU in Supabase');
          // Also update local storage to keep them in sync
          await _updateEBUStatusInLocalStorage(
            entry.id,
            EbuStatus.closedBySelf,
          );
        } catch (e) {
          print('DEBUG: Supabase update failed: $e');
          // If Supabase fails, fall back to local storage
          await _updateEBUStatusInLocalStorage(
            entry.id,
            EbuStatus.closedBySelf,
          );
        }
      } else {
        // Use local storage fallback
        await _updateEBUStatusInLocalStorage(entry.id, EbuStatus.closedBySelf);
      }

      // Force refresh all EBU-related providers
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      
      // Force immediate refresh to update UI
      ref.refresh(ebuEntriesProvider);
      ref.refresh(ebuBySelectedDateProvider);

      print('DEBUG: Invalidated and refreshed EBU providers');

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('EBU marked as completed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error marking EBU as completed: $e');
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking EBU as completed: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // Helper method to update EBU status in local storage
  Future<void> _updateEBUStatusInLocalStorage(
    String ebuId,
    EbuStatus status,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'ebu_status_$ebuId';
    await prefs.setString(key, status.toString().split('.').last);
  }

  // Create sample EBU entries for testing
  Future<void> _createSampleEBUEntries(WidgetRef ref) async {
    try {
      // Check if widget is still mounted before using ref
      if (!mounted) return;

      final clients = await ref.read(clientsProvider.future);
      if (clients.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No clients available. Please add clients first.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      final sampleEBUs = [
        EBU(
          id: 'sample_ebu_1_${DateTime.now().millisecondsSinceEpoch}',
          clientId: clients.first.id,
          date: DateTime.now(),
          amount: 50000,
          month: DateFormat('MMM').format(DateTime.now()),
          process: 'Investment',
          taskMedium: 'Phone',
          taskSubType: 'Follow Up',
          taskType: 'SIP',
          taskDescription: 'Monthly SIP investment follow-up',
          remark: 'High priority client - urgent follow-up required',
          dueDate: DateTime.now().add(const Duration(days: 1)),
          status: EbuStatus.followup,
          isPriority: true,
          // No calculated priority - only manual priority
        ),
        EBU(
          id: 'sample_ebu_2_${DateTime.now().millisecondsSinceEpoch}',
          clientId: clients.length > 1 ? clients[1].id : clients.first.id,
          date: DateTime.now().subtract(const Duration(days: 1)),
          amount: 75000,
          month: DateFormat(
            'MMM',
          ).format(DateTime.now().subtract(const Duration(days: 1))),
          process: 'Insurance',
          taskMedium: 'Email',
          taskSubType: 'Documentation',
          taskType: 'Term Insurance',
          taskDescription: 'Term insurance documentation completion',
          remark: 'Client needs immediate attention',
          dueDate: DateTime.now().add(const Duration(days: 2)),
          status: EbuStatus.followup,
          isPriority: false,
          // No calculated priority - only manual priority
        ),
      ];

      for (final ebu in sampleEBUs) {
        try {
          // Check if widget is still mounted before using ref
          if (!mounted) return;

          await ref.read(addEBUProvider(ebu).future);
        } catch (e) {
          // If Supabase fails, store in local storage
          await _storeEBUInLocalStorage(ebu);
        }
      }

      // Refresh the EBU entries
      ref.invalidate(ebuEntriesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sample EBU entries created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating sample EBU entries: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Helper method to store EBU in local storage
  Future<void> _storeEBUInLocalStorage(EBU ebu) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'local_ebu_${ebu.id}';
    await prefs.setString(key, ebu.toJson().toString());
  }

  // Helper methods for EBU status
  Color _getStatusColor(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return Colors.orange;
      case EbuStatus.closedBySelf:
        return Colors.green;
      case EbuStatus.closedByOther:
        return Colors.blue;
      case EbuStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return Icons.schedule;
      case EbuStatus.closedBySelf:
        return Icons.check_circle;
      case EbuStatus.closedByOther:
        return Icons.check_circle_outline;
      case EbuStatus.cancelled:
        return Icons.cancel;
    }
  }

  String _getStatusText(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return 'Follow-up';
      case EbuStatus.closedBySelf:
        return 'Completed';
      case EbuStatus.closedByOther:
        return 'Closed by Other';
      case EbuStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _getEBUStatusText(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return 'Follow-up';
      case EbuStatus.closedBySelf:
        return 'Completed';
      case EbuStatus.closedByOther:
        return 'Closed by Other';
      case EbuStatus.cancelled:
        return 'Cancelled';
    }
  }

  Color _getEBUStatusColor(EbuStatus status) {
    switch (status) {
      case EbuStatus.followup:
        return Colors.orange;
      case EbuStatus.closedBySelf:
        return Colors.green;
      case EbuStatus.closedByOther:
        return Colors.blue;
      case EbuStatus.cancelled:
        return Colors.red;
    }
  }

  // Placeholder methods for other actions
  void _showEditEBUDialog(EBU entry, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        entry: entry,
        isNca: false,
        onSave: ({required bool isNca, required String entryId, required bool isNew}) {
          // Refresh EBU providers after edit
          ref.invalidate(ebuEntriesProvider);
          ref.invalidate(ebuBySelectedDateProvider);
          ref.refresh(ebuEntriesProvider);
          ref.refresh(ebuBySelectedDateProvider);
        },
      ),
    );
  }

  void _showEditNCADialog(NCA entry, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => NcaEbuDialog(
        entry: entry,
        isNca: true,
        onSave: ({required bool isNca, required String entryId, required bool isNew}) {
          // Refresh NCA providers after edit
          ref.invalidate(ncaBySelectedDateProvider);
          ref.invalidate(ncaEntriesProvider);
          ref.refresh(ncaBySelectedDateProvider);
          ref.refresh(ncaEntriesProvider);
        },
      ),
    );
  }

  void _showEditTouchpointDialog(Touchpoint touchpoint, WidgetRef ref) {
    final titleController = TextEditingController(text: touchpoint.title);
    final notesController = TextEditingController(text: touchpoint.notes ?? '');
    final tagsController = TextEditingController(text: (touchpoint.tags ?? []).join(', '));
    DateTime selectedDate = touchpoint.date;
    String selectedType = touchpoint.type;
    TouchpointStatus selectedStatus = touchpoint.status ?? TouchpointStatus.scheduled;
    // Time fields
    TimeOfDay? selectedTime;
    bool isAllDay = touchpoint.isAllDay;
    if (touchpoint.time != null && !isAllDay) {
      final timeParts = touchpoint.time!.split(':');
      if (timeParts.length == 2) {
        selectedTime = TimeOfDay(
          hour: int.tryParse(timeParts[0]) ?? 0,
          minute: int.tryParse(timeParts[1]) ?? 0,
        );
      }
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              const Expanded(
                child: Text('Edit Touchpoint'),
              ),
              VoiceRecordButton(
                onTaskAdded: (taskText) {
                  titleController.text = taskText;
                  setState(() {});
                },
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Channel (Type)
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Channel',
                        border: OutlineInputBorder(),
                      ),
                      items: ['call', 'meeting', 'email', 'whatsapp', 'other', 'birthday']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Tags
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: tagsController,
                      builder: (context, value, child) {
                        return TextFormField(
                          controller: tagsController,
                          decoration: InputDecoration(
                            labelText: 'Tags (comma-separated)',
                            hintText: 'Tags (comma-separated)',
                            border: const OutlineInputBorder(),
                            suffixText: '${value.text.length}/200',
                          ),
                          maxLength: 200,
                          inputFormatters: [
                            UppercaseTextFormatter(),
                          ],
                          onChanged: (value) {
                            setState(() {});
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: primaryGold,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: deepBlue,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setState(() {
                            selectedDate = date;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          DateFormat('MMM dd, yyyy').format(selectedDate),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Time picker
                    TimePickerClock(
                      label: 'Time',
                      initialTime: selectedTime,
                      isAllDay: isAllDay,
                      onTimeChanged: (time) {
                        setState(() => selectedTime = time);
                      },
                      onAllDayChanged: (value) {
                        setState(() {
                          isAllDay = value;
                          if (value) {
                            selectedTime = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Status
                    DropdownButtonFormField<TouchpointStatus>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: TouchpointStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStatus = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Notes',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: successGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (titleController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a title'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  // Parse tags
                  List<String>? tags;
                  if (tagsController.text.isNotEmpty) {
                    tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                  }

                  // Format time
                  String? formattedTime;
                  if (selectedTime != null && !isAllDay) {
                    final hour = selectedTime!.hour.toString().padLeft(2, '0');
                    final minute = selectedTime!.minute.toString().padLeft(2, '0');
                    formattedTime = '$hour:$minute';
                  }

                  final updatedTouchpoint = touchpoint.copyWith(
                    title: titleController.text,
                    date: selectedDate,
                    type: selectedType,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                    tags: tags,
                    // Time fields
                    time: formattedTime,
                    isAllDay: isAllDay,
                  );

                  await supabaseService.updateTouchpoint(updatedTouchpoint);

                  ref.invalidate(touchpointsProvider);
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(clientTouchpointsProvider(touchpoint.clientId));

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Touchpoint updated successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error updating touchpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCallClientDialogNCA(NCA entry, WidgetRef ref) {
    // TODO: Implement call client functionality for NCA
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Call Client - Coming soon')));
  }

  void _showEmailClientDialogNCA(NCA entry, WidgetRef ref) {
    // TODO: Implement email client functionality for NCA
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Email Client - Coming soon')));
  }

  void _showCallClientDialog(EBU entry, WidgetRef ref) {
    // TODO: Implement call client functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Call Client - Coming soon')));
  }

  void _showEmailClientDialog(EBU entry, WidgetRef ref) {
    // TODO: Implement email client functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Email Client - Coming soon')));
  }

  /* ----------------------- Today's Schedule Tab ---------------------- */

  Widget _buildTodayScheduleTab() {
    return Consumer(
      builder: (context, ref, _) {
        // Use the new date-scoped providers
        final selectedDate = ref.watch(selectedDateProvider);
        print('DEBUG: Today Schedule Tab - Selected date: $selectedDate');
        print('DEBUG: Today Schedule Tab - Current time: ${DateTime.now()}');
        final tasksAsync = ref.watch(tasksBySelectedDateProvider);
        final reminders = ref.watch(remindersBySelectedDateProvider);
        final touchpointsAsync = ref.watch(touchpointsBySelectedDateProvider);
        final ebuAsync = ref.watch(ebuEntriesProvider);
        final ncaAsync = ref.watch(ncaBySelectedDateProvider);
        final dailySchedule = ref.watch(dailyScheduleProvider);

        // DEBUG: Log daily schedule state
        print('=== DAILY SCHEDULE DEBUG ===');
        print('DEBUG: dailySchedule is null: ${dailySchedule == null}');
        if (dailySchedule != null) {
          print('DEBUG: dailySchedule has ${dailySchedule.tasks.length} tasks');
          print(
            'DEBUG: dailySchedule tasks: ${dailySchedule.tasks.map((t) => '${t.title}:${t.isCompleted}').toList()}',
          );
        } else {
          print('DEBUG: dailySchedule is null - no tasks to display');
        }
        print('=== END DAILY SCHEDULE DEBUG ===');

        // Get clients for birthday checking
        final clientsAsync = ref.watch(clientsProvider);

        return clientsAsync.when(
          data: (clients) {
            // Today's birthdays (filtered by selected date)
            final selectedDateBirthdays = clients.where((client) {
              final birthDate = client.dateOfBirth;
              if (birthDate == null) return false;
              return birthDate.month == selectedDate.month &&
                  birthDate.day == selectedDate.day;
            }).toList();

            // Get EBU entries filtered by selected date (using due date)
            final ebuEntries = ref
                .watch(ebuBySelectedDateProvider)
                .when(
                  data: (entries) {
                    print(
                      'DEBUG: Today Schedule - EBU entries received: ${entries.length}',
                    );
                    for (final ebu in entries) {
                      print(
                        'DEBUG: EBU entry - ID: ${ebu.id}, dueDate: ${ebu.dueDate}, date: ${ebu.date}',
                      );
                    }
                    return entries;
                  },
                  loading: () {
                    print('DEBUG: Today Schedule - EBU entries loading...');
                    return <EBU>[];
                  },
                  error: (error, stack) {
                    print('DEBUG: Today Schedule - EBU entries error: $error');
                    return <EBU>[];
                  },
                );

            // Get touchpoints for selected date
            final touchpoints = touchpointsAsync.when(
              data: (tps) => tps,
              loading: () => <Touchpoint>[],
              error: (_, __) => <Touchpoint>[],
            );

            // Get NCA entries filtered by selected date
            final ncaEntries = ncaAsync.when(
              data: (ncas) => ncas,
              loading: () => <NCA>[],
              error: (_, __) => <NCA>[],
            );

            print(
              'DEBUG: Today\'s Schedule - selectedDate: $selectedDate, ncaEntries count: ${ncaEntries.length}',
            );

            // Main content - Always show the base UI structure
            return Container(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 7-Day Date Picker
                    SevenDayDatePicker(
                      onDateSelected: (date) {
                        // Date selection is already handled in the widget
                        // This callback can be used for additional actions if needed
                      },
                    ),

                    const SizedBox(height: 16),

                    // Overview cards with refresh functionality - show ALL entries regardless of date
                    tasksAsync.when(
                      data: (tasks) => _buildTodayOverviewCardsWithRefresh(
                        tasks,
                        reminders,
                        touchpoints,
                        selectedDateBirthdays,
                        ref
                            .watch(ebuBySelectedDateProvider)
                            .when(
                              data: (allEbu) => allEbu,
                              loading: () => <EBU>[],
                              error: (_, __) => <EBU>[],
                            ),
                        ref
                            .watch(ncaBySelectedDateProvider)
                            .when(
                              data: (allNca) => allNca,
                              loading: () => <NCA>[],
                              error: (_, __) => <NCA>[],
                            ),
                        dailySchedule,
                        ref,
                      ),
                      loading: () => _buildOverviewCardsLoading(),
                      error: (error, stack) => _buildOverviewCardsError(error),
                    ),

                    const SizedBox(height: 12),
                    
                    // Client Segments - Prospecting by SIP/AUM (unplugged)
                    // const ClientSegmentsWidget(),

                    // const SizedBox(height: 12),

                    // Main sections - including daily schedule
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Daily Schedule Tasks
                        Builder(
                          builder: (context) {
                            print('DEBUG: Checking daily schedule...');
                            print(
                              'DEBUG: dailySchedule is null: ${dailySchedule == null}',
                            );
                            if (dailySchedule != null) {
                              print(
                                'DEBUG: dailySchedule has ${dailySchedule.tasks.length} tasks',
                              );
                              print(
                                'DEBUG: dailySchedule tasks: ${dailySchedule.tasks.map((t) => '${t.title}:${t.isCompleted}').toList()}',
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),

                        // 1. Business Opportunities (Accordion)
                        ExpandableActivitySection(
                          title: 'Business Opportunities',
                          icon: Icons.analytics,
                          color: primaryGold,
                          accentColor: primaryGold,
                          emptyMessage:
                              'No business opportunities scheduled for this date',
                          pendingCount: ebuEntries
                              .where(
                                (ebu) =>
                                    ebu.status != EbuStatus.closedBySelf &&
                                    ebu.status != EbuStatus.closedByOther,
                              )
                              .length,
                          completedCount: ebuEntries
                              .where(
                                (ebu) =>
                                    ebu.status == EbuStatus.closedBySelf ||
                                    ebu.status == EbuStatus.closedByOther,
                              )
                              .length,
                          pendingItemsBuilder: () => Column(
                            children: ebuEntries
                                .where(
                                  (ebu) =>
                                      ebu.status != EbuStatus.closedBySelf &&
                                      ebu.status != EbuStatus.closedByOther,
                                )
                                .map(
                                  (ebu) =>
                                      _buildEBUScheduleCard(ebu, ref, clients),
                                )
                                .toList(),
                          ),
                          completedItemsBuilder: () =>
                              CollapsibleCompletedSection(
                                completedCount: ebuEntries
                                    .where(
                                      (ebu) =>
                                          ebu.status ==
                                              EbuStatus.closedBySelf ||
                                          ebu.status == EbuStatus.closedByOther,
                                    )
                                    .length,
                                itemType: 'EBUs',
                                accentColor: primaryGold,
                                completedItems: ebuEntries
                                    .where(
                                      (ebu) =>
                                          ebu.status ==
                                              EbuStatus.closedBySelf ||
                                          ebu.status == EbuStatus.closedByOther,
                                    )
                                    .map(
                                      (ebu) => _buildEBUScheduleCard(
                                        ebu,
                                        ref,
                                        clients,
                                      ),
                                    )
                                    .toList(),
                              ),
                        ),

                        // 2. NCA Entries (Accordion)
                        ExpandableActivitySection(
                          title: 'Prospects/Leads Entries',
                          icon: Icons.person_add,
                          color: Colors.teal,
                          accentColor: Colors.teal,
                          emptyMessage:
                              'No Prospects/Leads entries scheduled for this date',
                          pendingCount: ncaEntries
                              .where((nca) => nca.closingDate == null)
                              .length,
                          completedCount: ncaEntries
                              .where((nca) => nca.closingDate != null)
                              .length,
                          pendingItemsBuilder: () => Column(
                            children: ncaEntries
                                .where((nca) => nca.closingDate == null)
                                .map(
                                  (nca) =>
                                      _buildNCAScheduleCard(nca, ref, clients),
                                )
                                .toList(),
                          ),
                          completedItemsBuilder: () =>
                              CollapsibleCompletedSection(
                                completedCount: ncaEntries
                                    .where((nca) => nca.closingDate != null)
                                    .length,
                                itemType: 'NCAs',
                                accentColor: Colors.teal,
                                completedItems: ncaEntries
                                    .where((nca) => nca.closingDate != null)
                                    .map(
                                      (nca) => _buildNCAScheduleCard(
                                        nca,
                                        ref,
                                        clients,
                                      ),
                                    )
                                    .toList(),
                              ),
                        ),

                        // 3. Tasks (Accordion) - Use dailyScheduleProvider (same as Tasks Today card and Daily Planner)
                        Builder(
                          builder: (context) {
                            final dailyScheduleTasks =
                                dailySchedule?.tasks ?? [];
                            final activeTasks = dailyScheduleTasks
                                .where((task) => !task.isCompleted)
                                .toList();
                            final completedTasks = dailyScheduleTasks
                                .where((task) => task.isCompleted)
                                .toList();

                            // Convert DailyTask to Task for _buildTaskScheduleCard
                            // Use same data source as Tasks Today card and Daily Planner
                            final activeTaskList = activeTasks.map((dailyTask) {
                              // Use the actual dueDate from DailyTask, or fallback to selectedDate
                              final taskDueDate = dailyTask.dueDate ?? selectedDate;
                              
                              return Task(
                                id: dailyTask.id,
                                title: dailyTask.title,
                                dueDate: DateFormat('yyyy-MM-dd').format(taskDueDate),
                                status: TaskStatus.pending,
                                clientName: null,
                                amount: null,
                                remark: dailyTask.notes,
                                closingDate: null,
                                businessOpportunity: null,
                                priority: dailyTask.priority,
                                taskSubcategory: null,
                                assignedMfdUserId: null,
                                isCompleted: dailyTask.isCompleted,
                                completedAt: null, // DailyTask doesn't have completedAt yet
                                dateHistory: dailyTask.dateHistory, // Pass date_history
                              );
                            }).toList();

                            final completedTaskList = completedTasks.map((
                              dailyTask,
                            ) {
                              // Use the actual dueDate from DailyTask, or fallback to selectedDate
                              final taskDueDate = dailyTask.dueDate ?? selectedDate;
                              
                              return Task(
                                id: dailyTask.id,
                                title: dailyTask.title,
                                dueDate: DateFormat('yyyy-MM-dd').format(taskDueDate),
                                status: TaskStatus.completed,
                                clientName: null,
                                amount: null,
                                remark: dailyTask.notes,
                                closingDate: null,
                                businessOpportunity: null,
                                priority: dailyTask.priority,
                                taskSubcategory: null,
                                assignedMfdUserId: null,
                                isCompleted: dailyTask.isCompleted,
                                completedAt: null, // DailyTask doesn't have completedAt yet
                                dateHistory: dailyTask.dateHistory, // Pass date_history
                              );
                            }).toList();

                            return ExpandableActivitySection(
                              title: 'Tasks',
                              icon: Icons.task_alt,
                              color: premiumPurple,
                              accentColor: premiumPurple,
                              emptyMessage: 'No tasks scheduled for this date',
                              pendingCount: activeTasks.length,
                              completedCount: completedTasks.length,
                              pendingItemsBuilder: () => Column(
                                children: activeTaskList
                                    .map(
                                      (task) => _buildTaskScheduleCard(
                                        task,
                                        ref,
                                        clients,
                                      ),
                                    )
                                    .toList(),
                              ),
                              // Use CollapsibleCompletedSection for completed tasks
                              completedItemsBuilder: () =>
                                  CollapsibleCompletedSection(
                                    completedCount: completedTasks.length,
                                    itemType: 'Tasks',
                                    accentColor: premiumPurple,
                                    completedItems: completedTaskList
                                        .map(
                                          (task) =>
                                              _buildTaskScheduleCard(
                                                task,
                                                ref,
                                                clients,
                                              ),
                                        )
                                        .toList(),
                                  ),
                            );
                          },
                        ),

                        // 4. Touchpoints (Accordion)
                        ExpandableActivitySection(
                          title: 'Touchpoints',
                          icon: Icons.handshake,
                          color: successGreen,
                          accentColor: successGreen,
                          emptyMessage:
                              'No touchpoints scheduled for this date',
                          pendingCount: touchpoints
                              .where(
                                (tp) => tp.status != TouchpointStatus.completed,
                              )
                              .length,
                          completedCount: touchpoints
                              .where(
                                (tp) => tp.status == TouchpointStatus.completed,
                              )
                              .length,
                          pendingItemsBuilder: () => Column(
                            children: touchpoints
                                .where(
                                  (tp) =>
                                      tp.status != TouchpointStatus.completed,
                                )
                                .map(
                                  (tp) =>
                                      _buildTouchpointCard(tp, clients, ref),
                                )
                                .toList(),
                          ),
                          completedItemsBuilder: () =>
                              CollapsibleCompletedSection(
                                completedCount: touchpoints
                                    .where(
                                      (tp) =>
                                          tp.status ==
                                          TouchpointStatus.completed,
                                    )
                                    .length,
                                itemType: 'Touchpoints',
                                accentColor: successGreen,
                                completedItems: touchpoints
                                    .where(
                                      (tp) =>
                                          tp.status ==
                                          TouchpointStatus.completed,
                                    )
                                    .map(
                                      (tp) => _buildTouchpointCard(
                                        tp,
                                        clients,
                                        ref,
                                      ),
                                    )
                                    .toList(),
                              ),
                        ),

                        // 5. Birthdays (Accordion - Last)
                        ExpandableActivitySection(
                          title: 'Birthdays',
                          icon: Icons.cake,
                          color: warningOrange,
                          accentColor: warningOrange,
                          emptyMessage: 'No birthdays on this date',
                          pendingCount: selectedDateBirthdays.length,
                          items: selectedDateBirthdays
                              .map((client) => _buildBirthdayCard(client, ref))
                              .toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () =>
              Center(child: CircularProgressIndicator(color: primaryGold)),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: dangerRed.withOpacity(0.6),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Error loading clients/tasks',
                  style: TextStyle(color: subtleGrey, fontSize: 16),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteEBUConfirmation(
    BuildContext context,
    EBU ebu,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete EBU Entry'),
        content: Text(
          'Are you sure you want to delete this EBU entry for ${ebu.taskDescription ?? "this task"}?\n\nThis will move it to the Recycle Bin where it can be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Get recycle bin service
                final recycleBinService = RecycleBinService();

                // Get client name for the recycle bin
                final clientsAsync = ref.read(clientsProvider);
                clientsAsync.when(
                  data: (clients) async {
                    final clientName = clients
                        .firstWhere(
                          (c) => c.id == ebu.clientId,
                          orElse: () => Client(
                            id: ebu.clientId,
                            name: 'Unknown Client',
                            age: 0,
                            riskProfile: 'Unknown',
                            netWorthHistory: [],
                            events: [],
                            tasks: [],
                          ),
                        )
                        .name;

                    // Add to recycle bin
                    await recycleBinService.addToRecycleBin(
                      itemId: ebu.id,
                      itemType: 'ebu',
                      itemName: ebu.taskDescription ?? 'EBU Task',
                      itemData: ebu.toJson(),
                      clientId: ebu.clientId,
                      isImportant: false,
                    );

                    // Now permanently delete from the table
                    await ref
                        .read(supabaseDataServiceProvider)
                        .deleteEBUEntry(ebu.id);

                    // Force immediate refresh
                    ref.invalidate(ebuEntriesProvider);
                    ref.invalidate(ebuBySelectedDateProvider);

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('EBU entry moved to Recycle Bin'),
                        ),
                      );
                    }
                  },
                  loading: () {},
                  error: (_, __) {},
                );
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting EBU: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteNCAConfirmation(
    BuildContext context,
    NCA nca,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Prospects/Leads Entry'),
        content: Text(
          'Are you sure you want to delete this Prospects/Leads entry for ${nca.prospectName ?? "this prospect"}?\n\nThis will move it to the Recycle Bin where it can be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // Get recycle bin service
                final recycleBinService = RecycleBinService();

                // Get prospect name for the recycle bin
                final prospectName = nca.prospectName ?? 'Unknown Prospect';

                // Add to recycle bin
                await recycleBinService.addToRecycleBin(
                  itemId: nca.id,
                  itemType: 'nca',
                  itemName: prospectName,
                  itemData: nca.toJson(),
                  clientId: nca.clientId,
                  isImportant: false,
                );

                // Now permanently delete from the table
                await ref
                    .read(supabaseDataServiceProvider)
                    .deleteNCAEntry(nca.id);

                // Force immediate refresh
                ref.invalidate(ncaEntriesProvider);
                ref.invalidate(ncaBySelectedDateProvider);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Prospects/Leads entry moved to Recycle Bin'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting Prospects/Leads: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /* --------------------------- Today's Notifications -------------------------- */

  Widget _buildTodayNotifications(List<Client> clients, WidgetRef ref) {
    final today = DateTime.now();
    final notifications = <Widget>[];

    // Check for birthdays
    final birthdayClients = clients.where((client) {
      if (client.dateOfBirth == null) return false;
      final birthDate = client.dateOfBirth;
      if (birthDate == null) return false;
      return birthDate.month == today.month && birthDate.day == today.day;
    }).toList();

    // Check for clients who haven't started investing
    final nonInvestingClients = clients.where((client) {
      return client.aum == null || client.aum == 0;
    }).toList();

    // Check for clients with upcoming goals
    final upcomingGoalClients = clients.where((client) {
      return client.goals?.any((goal) {
            final targetDate = goal.targetDate;
            final daysUntil = targetDate.difference(today).inDays;
            return daysUntil <= 30 && daysUntil >= 0; // Within next 30 days
          }) ??
          false;
    }).toList();

    // Check for clients with recent AUM growth
    final growthClients = clients.where((client) {
      if (client.netWorthHistory.isEmpty) return false;
      final recentHistory = client.netWorthHistory.take(3).toList();
      if (recentHistory.length < 2) return false;

      final currentAum = recentHistory.first.value;
      final previousAum = recentHistory.last.value;

      final growthPercentage = ((currentAum - previousAum) / previousAum) * 100;
      return growthPercentage >= 5; // 5% or more growth
    }).toList();

    // Birthday notifications
    for (final client in birthdayClients) {
      notifications.add(
        _buildNotificationCard(
          icon: Icons.cake,
          title: '🎉 Happy Birthday, ${client.name}!',
          subtitle:
              'Wish them a wonderful day and discuss their financial goals',
          color: warningOrange,
          actionText: 'Send Wishes',
          onAction: () => _sendBirthdayWishes(client),
        ),
      );
    }

    // Non-investing client reminders
    if (nonInvestingClients.isNotEmpty) {
      notifications.add(
        _buildNotificationCard(
          icon: Icons.trending_up,
          title: '💡 Investment Opportunity',
          subtitle:
              '${nonInvestingClients.length} client${nonInvestingClients.length > 1 ? 's' : ''} haven\'t started investing yet',
          color: primaryGold,
          actionText: 'Contact Now',
          onAction: () => _contactNonInvestingClients(nonInvestingClients),
        ),
      );
    }

    // Upcoming goal reminders
    for (final client in upcomingGoalClients) {
      final upcomingGoal = client.goals?.firstWhere((goal) {
        final targetDate = goal.targetDate;
        final daysUntil = targetDate.difference(today).inDays;
        return daysUntil <= 30 && daysUntil >= 0;
      });

      if (upcomingGoal != null) {
        final targetDate = upcomingGoal.targetDate;
        final daysUntil = targetDate.difference(today).inDays;

        notifications.add(
          _buildNotificationCard(
            icon: Icons.flag,
            title: '🎯 Goal Deadline Approaching',
            subtitle:
                '${client.name}\'s ${upcomingGoal.type.name} goal is due in $daysUntil days',
            color: successGreen,
            actionText: 'Review Goal',
            onAction: () => _reviewClientGoal(client, upcomingGoal),
          ),
        );
      }
    }

    // Growth congratulations
    for (final client in growthClients) {
      final recentHistory = client.netWorthHistory.take(3).toList();
      final currentAum = recentHistory.first.value;
      final previousAum = recentHistory.last.value;
      final growthPercentage = ((currentAum - previousAum) / previousAum) * 100;

      notifications.add(
        _buildNotificationCard(
          icon: Icons.celebration,
          title: '🚀 Congratulations!',
          subtitle:
              '${client.name}\'s portfolio grew by ${growthPercentage.toStringAsFixed(1)}%',
          color: successGreen,
          actionText: 'Celebrate',
          onAction: () => _celebrateClientGrowth(client, growthPercentage),
        ),
      );
    }

    // General encouragement if no specific notifications
    if (notifications.isEmpty) {
      notifications.add(
        _buildNotificationCard(
          icon: Icons.psychology,
          title: '🌟 Daily Motivation',
          subtitle:
              'Every client interaction is an opportunity to make a difference',
          color: premiumPurple,
          actionText: 'Stay Inspired',
          onAction: () => _showDailyMotivation(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Highlights & Reminders',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
        const SizedBox(height: 16),
        ...notifications,
      ],
    );
  }

  Widget _buildNotificationCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: subtleGrey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 0,
            ),
            child: Text(
              actionText,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  /* --------------------------- Daily Planner -------------------------- */

  Widget _buildDailyPlannerTab() {
    return Consumer(
      builder: (context, ref, _) {
        final selectedDate = ref.watch(selectedDateProvider);
        final tasksAsync = ref.watch(tasksBySelectedDateProvider);

        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [successGreen, successGreen.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: successGreen.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.schedule,
                        color: successGreen,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Planner',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Manage your daily tasks and schedule',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: tasksAsync.when(
                  data: (tasks) {
                    // Get daily schedule for the Daily Planner tab
                    final dailySchedule = ref.watch(dailyScheduleProvider);
                    print(
                      'DEBUG: Daily Planner Tab - dailySchedule is null: ${dailySchedule == null}',
                    );
                    if (dailySchedule != null) {
                      print(
                        'DEBUG: Daily Planner Tab - dailySchedule has ${dailySchedule.tasks.length} tasks',
                      );
                    }

                    if (tasks.isEmpty &&
                        (dailySchedule == null ||
                            dailySchedule.tasks.isEmpty)) {
                      return _buildEmptyPlannerState(ref);
                    } else {
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            // Only show daily schedule tasks (with working radio buttons)
                            if (dailySchedule != null &&
                                dailySchedule.tasks.isNotEmpty) ...[
                              _buildPlannerCard(dailySchedule, ref),
                            ],
                          ],
                        ),
                      );
                    }
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) =>
                      Center(child: Text('Error loading tasks: $error')),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyPlannerState(WidgetRef ref) {
    return Builder(
      builder: (context) {
        final selectedDate = ref.watch(selectedDateProvider);
        final isToday = _isSameDay(selectedDate, DateTime.now());

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: successGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(Icons.schedule, size: 64, color: successGreen),
              ),
              const SizedBox(height: 24),
              Text(
                isToday
                    ? 'No tasks planned for today'
                    : 'No tasks planned for ${DateFormat('EEEE, MMMM d').format(selectedDate)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Add first task by manually typing or record it',
                style: TextStyle(fontSize: 16, color: subtleGrey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Add Task button
              ElevatedButton.icon(
                onPressed: () => _showAddTaskDialog(context, null, ref),
                icon: const Icon(Icons.add),
                label: const Text('Add First Task'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: successGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /* ----------------------------- Quick Notes ---------------------------- */

  Widget _buildQuickNotesTab() {
    return Consumer(
      builder: (context, ref, _) {
        final notes = ref.watch(diaryNotesProvider); // List<DiaryNote>

        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [warningOrange, warningOrange.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: warningOrange.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.notes, color: warningOrange, size: 24),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Notes & Actions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Capture ideas and quick actions',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => _showAddNoteDialog(context, ref),
                        tooltip: 'Add Note',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: notes.isEmpty
                    ? _buildEmptyNotesState(ref)
                    : SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildNotesList(notes, ref),
                            const SizedBox(height: 20),
                            _buildQuickActionsCard(),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  /* ------------------------- Activity Calendar Tab ------------------------- */

  Widget _buildActivityCalendarTab() {
    return const ActivityCalendarPage();
  }

  void _showAddTouchpointDialog(BuildContext context, DateTime selectedDate, WidgetRef ref) {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    final tagsController = TextEditingController();
    final clientSearchController = TextEditingController();
    DateTime? touchpointDate = selectedDate;
    String selectedType = 'call';
    TouchpointStatus selectedStatus = TouchpointStatus.scheduled;
    Client? selectedClient;
    List<Client> clientSuggestions = [];
    bool isSearching = false;
    Timer? searchTimer;
    int entriesAdded = 0;
    // Time fields
    TimeOfDay? selectedTime;
    bool isAllDay = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(entriesAdded > 0 
                    ? 'Add Touchpoint ($entriesAdded added)' 
                    : 'Add Touchpoint'),
              ),
              VoiceRecordButton(
                onTaskAdded: (taskText) {
                  titleController.text = taskText;
                  setState(() {});
                },
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Client Search - moved to top
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Client *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: clientSearchController,
                          decoration: InputDecoration(
                            hintText: 'Search for client...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: selectedClient != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      setState(() {
                                        selectedClient = null;
                                        clientSearchController.clear();
                                        clientSuggestions = [];
                                      });
                                    },
                                  )
                                : null,
                            border: const OutlineInputBorder(),
                          ),
                          inputFormatters: [
                            UppercaseTextFormatter(),
                          ],
                          onChanged: (query) {
                            searchTimer?.cancel();
                            searchTimer = Timer(const Duration(milliseconds: 200), () {
                              if (query.isEmpty) {
                                setState(() {
                                  clientSuggestions = [];
                                  isSearching = false;
                                });
                                return;
                              }
                              setState(() {
                                isSearching = true;
                              });
                              final clientsAsync = ref.read(clientsProvider);
                              clientsAsync.whenData((clients) {
                                if (mounted) {
                                  setState(() {
                                    clientSuggestions = clients
                                        .where((client) =>
                                            client.name.toLowerCase().startsWith(query.toLowerCase()) ||
                                            (client.email?.toLowerCase().startsWith(query.toLowerCase()) ?? false))
                                        .take(5)
                                        .toList();
                                    isSearching = false;
                                  });
                                }
                              });
                            });
                          },
                        ),
                        if (isSearching)
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (clientSuggestions.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: clientSuggestions.length,
                              itemBuilder: (context, index) {
                                final client = clientSuggestions[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    child: Text(client.name.isNotEmpty ? client.name[0].toUpperCase() : '?'),
                                  ),
                                  title: Text(client.name),
                                  subtitle: Text(client.email ?? client.phone ?? 'No contact info'),
                                  onTap: () {
                                    setState(() {
                                      selectedClient = client;
                                      clientSearchController.text = client.name;
                                      clientSuggestions = [];
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        if (selectedClient != null)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              border: Border.all(color: Colors.green.shade200),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Selected: ${selectedClient!.name}',
                                    style: TextStyle(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Title
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Channel (Type)
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Channel',
                        border: OutlineInputBorder(),
                      ),
                      items: ['call', 'meeting', 'email', 'whatsapp', 'other', 'birthday']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Tags
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: tagsController,
                      builder: (context, value, child) {
                        return TextFormField(
                          controller: tagsController,
                          decoration: InputDecoration(
                            labelText: 'Tags (comma-separated)',
                            hintText: 'Tags (comma-separated)',
                            border: const OutlineInputBorder(),
                            suffixText: '${value.text.length}/200',
                          ),
                          maxLength: 200,
                          inputFormatters: [
                            UppercaseTextFormatter(),
                          ],
                          onChanged: (value) {
                            setState(() {});
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: touchpointDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: primaryGold,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: deepBlue,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setState(() {
                            touchpointDate = date;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          touchpointDate != null
                              ? DateFormat('MMM dd, yyyy').format(touchpointDate!)
                              : 'Select Date',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Time picker
                    TimePickerClock(
                      label: 'Time',
                      initialTime: selectedTime,
                      isAllDay: isAllDay,
                      onTimeChanged: (time) {
                        setState(() => selectedTime = time);
                      },
                      onAllDayChanged: (value) {
                        setState(() {
                          isAllDay = value;
                          if (value) {
                            selectedTime = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Status
                    DropdownButtonFormField<TouchpointStatus>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: TouchpointStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStatus = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Notes',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                searchTimer?.cancel();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                if (titleController.text.isEmpty || selectedClient == null || touchpointDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all required fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  searchTimer?.cancel();
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  // Parse tags
                  List<String>? tags;
                  if (tagsController.text.isNotEmpty) {
                    tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                  }

                  // Format time
                  String? formattedTime;
                  if (selectedTime != null && !isAllDay) {
                    final hour = selectedTime!.hour.toString().padLeft(2, '0');
                    final minute = selectedTime!.minute.toString().padLeft(2, '0');
                    formattedTime = '$hour:$minute';
                  }

                  final newTouchpoint = Touchpoint(
                    id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}',
                    clientId: selectedClient!.id,
                    title: titleController.text,
                    date: touchpointDate!,
                    type: selectedType,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                    tags: tags,
                    assignedMfdUserId: null,
                    dateHistory: null,
                    // Time fields
                    time: formattedTime,
                    isAllDay: isAllDay,
                  );

                  await supabaseService.addTouchpoint(newTouchpoint);

                  ref.invalidate(touchpointsProvider);
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(clientTouchpointsProvider(selectedClient!.id));
                  ref.invalidate(activitiesForDateProvider(selectedDate));

                  entriesAdded++;
                  
                  // Reset form for next entry
                  titleController.clear();
                  notesController.clear();
                  tagsController.clear();
                  touchpointDate = selectedDate;
                  selectedType = 'call';
                  selectedStatus = TouchpointStatus.scheduled;
                  selectedTime = null;
                  isAllDay = false;
                  // Keep selectedClient for convenience
                  
                  setState(() {}); // Refresh dialog

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Touchpoint added successfully ($entriesAdded entries added)'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error creating touchpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.playlist_add),
              label: const Text('Add & Continue'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: successGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (titleController.text.isEmpty || selectedClient == null || touchpointDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all required fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  searchTimer?.cancel();
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  // Parse tags
                  List<String>? tags;
                  if (tagsController.text.isNotEmpty) {
                    tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                  }

                  final newTouchpoint = Touchpoint(
                    id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}',
                    clientId: selectedClient!.id,
                    title: titleController.text,
                    date: touchpointDate!,
                    type: selectedType,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                    tags: tags,
                    assignedMfdUserId: null,
                    dateHistory: null,
                  );

                  await supabaseService.addTouchpoint(newTouchpoint);

                  ref.invalidate(touchpointsProvider);
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(clientTouchpointsProvider(selectedClient!.id));
                  ref.invalidate(activitiesForDateProvider(selectedDate));

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Touchpoint created successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error creating touchpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySummary() {
    return Consumer(
      builder: (context, ref, _) {
        final selectedDate = ref.watch(selectedDateProvider);
        final activitiesAsync = ref.watch(
          activitiesForDateProvider(selectedDate),
        );

        return activitiesAsync.when(
          data: (activities) {
            final totalActivities = activities.values.fold(
              0,
              (sum, count) => sum + count,
            );

            if (totalActivities == 0) {
              return const SizedBox.shrink();
            }

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: premiumPurple.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: premiumPurple.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Activities for ${DateFormat('MMM d, yyyy').format(selectedDate)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: deepBlue,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: premiumPurple,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$totalActivities',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      if (activities['tasks']! > 0)
                        _buildActivitySummaryItem(
                          'T',
                          'Tasks',
                          activities['tasks']!,
                          Colors.blue,
                        ),
                      if (activities['ebu']! > 0)
                        _buildActivitySummaryItem(
                          'E',
                          'EBU',
                          activities['ebu']!,
                          Colors.orange,
                        ),
                      if (activities['nca']! > 0)
                        _buildActivitySummaryItem(
                          'N',
                          'Prospects/Leads',
                          activities['nca']!,
                          Colors.green,
                        ),
                      if (activities['touchpoints']! > 0)
                        _buildActivitySummaryItem(
                          'P',
                          'Touchpoints',
                          activities['touchpoints']!,
                          Colors.purple,
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
          loading: () => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text(
                  'Loading activities...',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
          error: (error, stack) => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Text(
              'Error loading activities: $error',
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActivitySummaryItem(
    String symbol,
    String label,
    int count,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              symbol,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$label ($count)',
            style: const TextStyle(
              fontSize: 12,
              color: deepBlue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Old method removed - now using activitiesForDateProvider for real-time updates
  // This provider automatically updates when tasks, EBU, NCA, or touchpoints change

  void _showActivityCalendarLegend(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Activity Legend'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLegendItem(
              Icons.task_alt,
              'Tasks',
              Colors.blue,
              'Scheduled tasks and reminders',
            ),
            _buildLegendItem(
              Icons.event_available,
              'EBU',
              Colors.orange,
              'Existing Business Updates',
            ),
            _buildLegendItem(
              Icons.check_circle,
              'NCA',
              Colors.green,
              'New Client Acquisition',
            ),
            _buildLegendItem(
              Icons.handshake,
              'Touchpoints',
              Colors.purple,
              'Client interactions and meetings',
            ),
            _buildLegendItem(
              Icons.celebration,
              'Holidays',
              Colors.red,
              'Indian festivals and holidays',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDayDetailsModal(
    BuildContext context,
    DateTime date,
    WidgetRef ref,
  ) async {
    final isHoliday = _isIndianHoliday(date);
    final holidayName = isHoliday ? _getHolidayName(date) : '';

    // Get activities for this date using provider (real-time)
    final activitiesAsync = ref.read(activitiesForDateProvider(date));
    final activities = await activitiesAsync.when(
      data: (data) => data,
      loading: () => {'tasks': 0, 'ebu': 0, 'nca': 0, 'touchpoints': 0},
      error: (_, __) => {'tasks': 0, 'ebu': 0, 'nca': 0, 'touchpoints': 0},
    );

    // Show modal
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        title: Column(
          children: [
            Text(
              DateFormat('EEEE, MMMM d, yyyy').format(date),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (isHoliday) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red.shade600, Colors.red.shade400],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '🎉 HAPPY $holidayName! 🎉',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (activities['tasks']! > 0)
                _buildActivityCard(
                  Icons.task_alt,
                  'Tasks',
                  activities['tasks']!,
                  Colors.blue,
                ),
              if (activities['ebu']! > 0)
                _buildActivityCard(
                  Icons.event_available,
                  'EBU',
                  activities['ebu']!,
                  Colors.orange,
                ),
              if (activities['nca']! > 0)
                _buildActivityCard(
                  Icons.check_circle,
                  'NCA',
                  activities['nca']!,
                  Colors.green,
                ),
              if (activities['touchpoints']! > 0)
                _buildActivityCard(
                  Icons.handshake,
                  'Touchpoints',
                  activities['touchpoints']!,
                  Colors.purple,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(
    IconData icon,
    String label,
    int count,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1E),
                fontFamily: 'SF Pro Display',
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                fontFamily: 'SF Pro Display',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: warningOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.edit_note, color: warningOrange, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  "Today's Notes",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Write your notes for today...',
                hintStyle: TextStyle(
                  color: subtleGrey.withOpacity(0.6),
                  fontSize: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: subtleGrey.withOpacity(0.2)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: primaryGold, width: 2),
                ),
                filled: true,
                fillColor: softWhite,
                contentPadding: const EdgeInsets.all(20),
              ),
              onChanged: (value) {
                // persist if needed
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: premiumPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.flash_on, color: premiumPurple, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildQuickActionChip(
                  'Call Client',
                  Icons.phone,
                  () {},
                  successGreen,
                ),
                _buildQuickActionChip(
                  'Send Email',
                  Icons.email,
                  () {},
                  deepBlue,
                ),
                _buildQuickActionChip(
                  'Schedule Meeting',
                  Icons.event,
                  () {},
                  premiumPurple,
                ),
                _buildQuickActionChip(
                  'Review Portfolio',
                  Icons.analytics,
                  () {},
                  primaryGold,
                ),
                _buildQuickActionChip(
                  'Update Status',
                  Icons.update,
                  () {},
                  warningOrange,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    bool showExample = false,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, size: 64, color: color),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: deepBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Add tasks to keep track of your schedule',
            style: TextStyle(fontSize: 16, color: subtleGrey),
            textAlign: TextAlign.center,
          ),
          if (showExample) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: subtleGrey.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        color: warningOrange,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Example of what you'll see here:",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildExampleScheduleItem(
                    'Client Portfolio Review',
                    '10:00 AM',
                    'High Priority',
                  ),
                  const SizedBox(height: 8),
                  _buildExampleScheduleItem(
                    'Follow-up Call with John Doe',
                    '2:00 PM',
                    'Medium Priority',
                  ),
                  const SizedBox(height: 8),
                  _buildExampleScheduleItem(
                    'Market Analysis Report',
                    '4:00 PM',
                    'Low Priority',
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPriorityCard(EBU entry, int priority, WidgetRef ref) {
    // Use a fixed color for manual priority
    final priorityColor = Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border(left: BorderSide(color: priorityColor, width: 6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Completion Checkbox
              Checkbox(
                value:
                    entry.status == EbuStatus.closedBySelf ||
                    entry.status == EbuStatus.closedByOther,
                onChanged: (value) {
                  if (value == true) {
                    _markEBUAsCompleted(entry, ref);
                  } else {
                    _reopenEBU(entry, ref);
                  }
                },
                activeColor: Colors.green,
                checkColor: Colors.white,
              ),
              const SizedBox(width: 8),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: priorityColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$priority',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Consumer(
                      builder: (context, ref, _) {
                        final clientsAsync = ref.watch(clientsProvider);
                        return clientsAsync.when(
                          data: (clients) {
                            final client = clients.firstWhere(
                              (c) => c.id == entry.clientId,
                              orElse: () => Client(
                                id: 'unknown',
                                name: 'Unknown Client',
                                age: 0,
                                riskProfile: 'Unknown',
                                netWorthHistory: [],
                                events: [],
                                tasks: [],
                              ),
                            );
                            // This section renders an EBU-related card; use client.name only
                            return Text(
                              client.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: deepBlue,
                              ),
                            );
                          },
                          loading: () => const Text(
                            'Loading...',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: deepBlue,
                            ),
                          ),
                          error: (error, stack) => const Text(
                            'Error loading client',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: deepBlue,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Amount: ₹${NumberFormat('#,##,###').format(entry.amount)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: subtleGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Manual Priority',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: priorityColor,
                        ),
                      ),
                    ),
                    if (entry.remark != null &&
                        entry.remark!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Remark: ${entry.remark}',
                        style: TextStyle(
                          fontSize: 14,
                          color: subtleGrey.withOpacity(0.8),
                        ),
                      ),
                    ],
                    // Show status if not pending
                    if (entry.status != null &&
                        entry.status != EbuStatus.followup) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            entry.status!,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(entry.status!),
                              size: 14,
                              color: _getStatusColor(entry.status!),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _getStatusText(entry.status!),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _getStatusColor(entry.status!),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Show appropriate action button based on status
                  if (entry.status == EbuStatus.followup ||
                      entry.status == null) ...[
                    // Complete button for active EBUs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 24,
                        ),
                        onPressed: () => _markEBUAsCompleted(entry, ref),
                        tooltip: 'Mark as Completed',
                      ),
                    ),
                  ] else if (entry.status == EbuStatus.closedBySelf ||
                      entry.status == EbuStatus.closedByOther ||
                      entry.status == EbuStatus.cancelled) ...[
                    // Reopen button for completed EBUs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: Colors.blue,
                          size: 24,
                        ),
                        onPressed: () => _reopenEBU(entry, ref),
                        tooltip: 'Reopen EBU',
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  // Three-dot menu for other actions
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: subtleGrey),
                    onSelected: (value) async {
                      switch (value) {
                        case 'edit':
                          _showEditEBUDialog(entry, ref);
                          break;
                        case 'call':
                          _showCallClientDialog(entry, ref);
                          break;
                        case 'email':
                          _showEmailClientDialog(entry, ref);
                          break;
                        case 'complete':
                          if (entry.status == EbuStatus.followup ||
                              entry.status == null) {
                            await _markEBUAsCompleted(entry, ref);
                          }
                          break;
                        case 'reopen':
                          if (entry.status == EbuStatus.closedBySelf ||
                              entry.status == EbuStatus.closedByOther ||
                              entry.status == EbuStatus.cancelled) {
                            await _reopenEBU(entry, ref);
                          }
                          break;
                      }
                    },
                    itemBuilder: (context) {
                      final items = <PopupMenuEntry<String>>[
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'call', child: Text('Call')),
                        const PopupMenuItem(
                          value: 'email',
                          child: Text('Email'),
                        ),
                      ];

                      // Add status-specific actions
                      if (entry.status == EbuStatus.followup ||
                          entry.status == null) {
                        items.add(
                          const PopupMenuItem(
                            value: 'complete',
                            child: Text('Complete'),
                          ),
                        );
                      } else if (entry.status == EbuStatus.closedBySelf ||
                          entry.status == EbuStatus.closedByOther ||
                          entry.status == EbuStatus.cancelled) {
                        items.add(
                          const PopupMenuItem(
                            value: 'reopen',
                            child: Text('Reopen'),
                          ),
                        );
                      }

                      return items;
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityNcaCard(NCA entry, int priority, WidgetRef ref) {
    // Calculate priority based on amount and due date since NCA doesn't have priority fields
    final now = DateTime.now();
    final isOverdue = entry.dueDate != null && entry.dueDate!.isBefore(now);
    final isHighValue = entry.amount >= 500000;

    // Determine priority level and color
    String priorityLevel;
    Color priorityColor;

    if (isOverdue) {
      priorityLevel = 'Overdue';
      priorityColor = Colors.red;
    } else if (isHighValue) {
      priorityLevel = 'High Value';
      priorityColor = Colors.orange;
    } else {
      priorityLevel = 'Due Soon';
      priorityColor = Colors.blue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: Border(left: BorderSide(color: priorityColor, width: 6)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: priorityColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$priority',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Consumer(
                      builder: (context, ref, _) {
                        final clientsAsync = ref.watch(clientsProvider);
                        return clientsAsync.when(
                          data: (clients) {
                            final client = clients.firstWhere(
                              (c) => c.id == entry.clientId,
                              orElse: () => Client(
                                id: 'unknown',
                                name: 'Unknown Client',
                                age: 0,
                                riskProfile: 'Unknown',
                                netWorthHistory: [],
                                events: [],
                                tasks: [],
                              ),
                            );
                            final displayName =
                                entry.clientId.startsWith(
                                  'system_prospect_client',
                                )
                                ? '${entry.prospectName ?? 'Prospect'} (Prospect)'
                                : client.name;
                            return Text(
                              displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 18,
                                color: deepBlue,
                              ),
                            );
                          },
                          loading: () => const Text(
                            'Loading...',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: deepBlue,
                            ),
                          ),
                          error: (error, stack) => const Text(
                            'Error loading client',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: deepBlue,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Amount: ₹${NumberFormat('#,##,###').format(entry.amount)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: subtleGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: priorityColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Manual Priority',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: priorityColor,
                        ),
                      ),
                    ),
                    if (entry.remark != null &&
                        entry.remark!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Remark: ${entry.remark}',
                        style: TextStyle(
                          fontSize: 14,
                          color: subtleGrey.withOpacity(0.8),
                        ),
                      ),
                    ],
                    // Show status if not pending
                    if (entry.closingDate != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Completed',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Show appropriate action button based on status
                  if (entry.closingDate == null) ...[
                    // Complete button for active NCAs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 24,
                        ),
                        onPressed: () => _markNCACompleted(entry, ref),
                        tooltip: 'Mark as Completed',
                      ),
                    ),
                  ] else ...[
                    // Reopen button for completed NCAs
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.refresh,
                          color: Colors.blue,
                          size: 24,
                        ),
                        onPressed: () => _reopenNCA(entry, ref),
                        tooltip: 'Reopen Prospects/Leads',
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  // Three-dot menu for other actions
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: subtleGrey),
                    onSelected: (value) async {
                      switch (value) {
                        case 'edit':
                          _showEditNCADialog(entry, ref);
                          break;
                        case 'call':
                          _showCallClientDialogNCA(entry, ref);
                          break;
                        case 'email':
                          _showEmailClientDialogNCA(entry, ref);
                          break;
                        case 'complete':
                          if (entry.closingDate == null) {
                            _markNCACompleted(entry, ref);
                          }
                          break;
                        case 'reopen':
                          if (entry.closingDate != null) {
                            _reopenNCA(entry, ref);
                          }
                          break;
                      }
                    },
                    itemBuilder: (context) {
                      final items = <PopupMenuEntry<String>>[
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(value: 'call', child: Text('Call')),
                        const PopupMenuItem(
                          value: 'email',
                          child: Text('Email'),
                        ),
                      ];

                      // Add status-specific actions
                      if (entry.closingDate == null) {
                        items.add(
                          const PopupMenuItem(
                            value: 'complete',
                            child: Text('Complete'),
                          ),
                        );
                      } else {
                        items.add(
                          const PopupMenuItem(
                            value: 'reopen',
                            child: Text('Reopen'),
                          ),
                        );
                      }

                      return items;
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleCard(Task task, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getTaskPriorityColor(task.priority),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getTaskPriorityIcon(task.priority),
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Due: ${task.dueDate}',
                    style: const TextStyle(fontSize: 14, color: subtleGrey),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.check_circle_outline,
                  color: successGreen,
                  size: 28,
                ),
                iconSize: 28,
                padding: const EdgeInsets.all(12),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: () {
                  // Mark task as complete
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getClientName(String clientId, List<Client> clients) {
    try {
      final client = clients.firstWhere((c) => c.id == clientId);
      return client.name;
    } catch (e) {
      return 'Unknown Client';
    }
  }

  Widget _buildEBUScheduleCard(EBU ebu, WidgetRef ref, List<Client> clients) {
    final isCompleted =
        ebu.status == EbuStatus.closedBySelf ||
        ebu.status == EbuStatus.closedByOther;
    final isCancelled = ebu.status == EbuStatus.cancelled;
    final clientName = _getClientName(ebu.clientId, clients);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCompleted || isCancelled ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Radio button for marking complete - matches task card UI exactly
          GestureDetector(
            onTap: () async {
              try {
                // Allow unlimited toggling between completed and not completed
                if (isCompleted) {
                  await _reopenEBU(ebu, ref);
                } else {
                  await _markEBUCompleted(ebu, ref);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating EBU: $e')),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? successGreen.withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: isCompleted ? successGreen : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? successGreen : Colors.grey.shade400,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ebu.taskDescription ?? 'EBU Task',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted || isCancelled ? Colors.grey.shade600 : deepBlue,
                    decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _buildEBUDateAndTime(ebu, clientName, context),
                  style: TextStyle(
                    fontSize: 14,
                    color: isCompleted || isCancelled ? Colors.grey.shade500 : subtleGrey,
                    decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Revert Date Button - only for incomplete EBUs
              if (!isCompleted && !isCancelled)
                Builder(
                  builder: (context) {
                    return FutureBuilder<List<Map<String, dynamic>>?>(
                      future: DateHistoryCache.loadDateHistory(ebu.id),
                      builder: (context, snapshot) {
                        List<Map<String, dynamic>>? dateHistory = 
                            snapshot.data ?? ebu.dateHistory;
                        final currentDate = ebu.dueDate ?? ebu.date;
                        final canRevert = DateHistoryService.canRevert(dateHistory, currentDate);
                        
                        return RevertDateButton(
                          dateHistory: dateHistory,
                          currentDate: currentDate,
                          onPressed: () => _revertEBUDate(ebu, ref),
                          isEnabled: true,
                        );
                      },
                    );
                  },
                ),
              const SizedBox(width: 8),
              // Carry Forward button - only for incomplete EBUs
              if (!isCompleted && !isCancelled)
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: () => _carryForwardEBU(ebu, ref),
                  tooltip: 'Carry Forward to Tomorrow',
                  type: ActionButtonType.forward,
                ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.calendar_today,
                onPressed: () => _editEBUDate(ebu, ref),
                tooltip: 'Reschedule EBU',
                type: ActionButtonType.calendar,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.edit,
                onPressed: () => _showEditEBUDialog(ebu, ref),
                tooltip: 'Edit EBU',
                type: ActionButtonType.edit,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.delete_outline,
                onPressed: () => _showDeleteEBUConfirmation(context, ebu, ref),
                tooltip: 'Delete EBU',
                type: ActionButtonType.delete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEBUDetailsDialog(BuildContext context, EBU ebu, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryGold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.analytics,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EBU Details',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: deepBlue,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ebu.taskDescription ?? 'EBU Task',
                          style: const TextStyle(
                            fontSize: 16,
                            color: subtleGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: subtleGrey),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Client Information Section
              Consumer(
                builder: (context, ref, _) {
                  final clientsAsync = ref.watch(clientsProvider);
                  return clientsAsync.when(
                    data: (clients) {
                      final client = clients.firstWhere(
                        (c) => c.id == ebu.clientId,
                        orElse: () => Client(
                          id: ebu.clientId,
                          name: 'Unknown Client',
                          email: null,
                          phone: null,
                          dateOfBirth: null,
                          riskProfile: 'Unknown',
                          age: 0,
                          area: null,
                          source: null,
                          sourcedBy: null,
                          goals: null,
                          events: [],
                          netWorthHistory: [],
                          tasks: [],
                        ),
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Client Header
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: deepBlue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: deepBlue.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: deepBlue,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Center(
                                    child: Text(
                                      client.name.isNotEmpty
                                          ? client.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        client.name,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: deepBlue,
                                        ),
                                      ),
                                      if (client.email != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          client.email!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: subtleGrey,
                                          ),
                                        ),
                                      ],
                                      if (client.phone != null) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          client.phone!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            color: subtleGrey,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _getRiskProfileColor(
                                      client.riskProfile,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _getRiskProfileColor(
                                        client.riskProfile,
                                      ).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    client.riskProfile,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _getRiskProfileColor(
                                        client.riskProfile,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => const SizedBox.shrink(),
                  );
                },
              ),

              // EBU Details
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      'Amount',
                      '₹${ebu.amount.toStringAsFixed(2)}',
                      Icons.attach_money,
                    ),
                    _buildDetailRow(
                      'Due Date',
                      ebu.dueDate != null
                          ? DateFormat('MMM dd, yyyy').format(ebu.dueDate!)
                          : 'Not set',
                      Icons.calendar_today,
                    ),
                    _buildDetailRow(
                      'Created Date',
                      DateFormat('MMM dd, yyyy').format(ebu.date),
                      Icons.event,
                    ),
                    if (ebu.month != null)
                      _buildDetailRow(
                        'Month',
                        ebu.month!,
                        Icons.calendar_month,
                      ),
                    if (ebu.process != null)
                      _buildDetailRow('Process', ebu.process!, Icons.settings),
                    if (ebu.taskType != null)
                      _buildDetailRow('Task Type', ebu.taskType!, Icons.task),
                    if (ebu.taskSubType != null)
                      _buildDetailRow(
                        'Task Sub Type',
                        ebu.taskSubType!,
                        Icons.subdirectory_arrow_right,
                      ),
                    if (ebu.taskMedium != null)
                      _buildDetailRow(
                        'Task Medium',
                        ebu.taskMedium!,
                        Icons.phone,
                      ),
                    if (ebu.status != null)
                      _buildDetailRow(
                        'Status',
                        _getStatusText(ebu.status!),
                        Icons.info,
                      ),
                    if (ebu.businessOpportunityType != null)
                      _buildDetailRow(
                        'Business Opportunity',
                        _getBusinessOpportunityText(
                          ebu.businessOpportunityType!,
                        ),
                        Icons.business,
                      ),
                    if (ebu.closingDate != null)
                      _buildDetailRow(
                        'Closing Date',
                        DateFormat('MMM dd, yyyy').format(ebu.closingDate!),
                        Icons.check_circle,
                      ),
                    if (ebu.remark != null && ebu.remark!.isNotEmpty)
                      _buildDetailRow('Remarks', ebu.remark!, Icons.note),
                    if (ebu.priorityReason != null)
                      _buildDetailRow(
                        'Priority Reason',
                        ebu.priorityReason!,
                        Icons.priority_high,
                      ),
                    if (ebu.notes != null && ebu.notes!.isNotEmpty)
                      _buildDetailRow('Notes', ebu.notes!, Icons.sticky_note_2),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: Navigate to edit EBU
                      },
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: deepBlue,
                        side: BorderSide(color: deepBlue.withOpacity(0.3)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        // TODO: Mark as complete
                      },
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Mark Complete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: successGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryGold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: subtleGrey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getBusinessOpportunityText(BusinessOpportunity opportunity) {
    switch (opportunity) {
      case BusinessOpportunity.newDemat:
        return 'New Demat';
      case BusinessOpportunity.sip:
        return 'SIP';
      case BusinessOpportunity.lumpsum:
        return 'Lumpsum';
      case BusinessOpportunity.swp:
        return 'SWP';
      case BusinessOpportunity.term:
        return 'Term Insurance';
      case BusinessOpportunity.mediclaim:
        return 'Mediclaim';
      case BusinessOpportunity.referrals:
        return 'Referrals';
      case BusinessOpportunity.other:
        return 'Other';
      case BusinessOpportunity.none:
        return 'None';
    }
  }

  Color _getRiskProfileColor(String riskProfile) {
    switch (riskProfile.toLowerCase()) {
      case 'conservative':
        return successGreen;
      case 'moderately conservative':
        return const Color(0xFF8BC34A); // Light green
      case 'moderate':
        return warningOrange;
      case 'moderately aggressive':
        return const Color(0xFFFF9800); // Orange
      case 'aggressive':
        return dangerRed;
      default:
        return subtleGrey;
    }
  }

  Widget _buildQuickActionChip(
    String label,
    IconData icon,
    VoidCallback onTap,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlannerCardFromTasks(List<Task> tasks, WidgetRef ref) {
    final completedTasks = tasks
        .where((task) => task.status == TaskStatus.completed)
        .length;
    final totalTasks = tasks.length;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.task_alt, color: successGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  "Today's Tasks ($completedTasks/$totalTasks)",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.add, color: successGreen, size: 20),
                    onPressed: () => _showAddTaskDialog(context, null, ref),
                    tooltip: 'Add Task',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (tasks.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.task_alt, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      'No tasks for today',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create your first task to get started',
                      style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getTaskPriorityColor(
                          task.priority,
                        ).withOpacity(0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Main Task Row
                          Row(
                            children: [
                              // Checkbox
                              GestureDetector(
                                onTap: () => _toggleTaskCompletion(task, ref),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: task.status == TaskStatus.completed
                                          ? Colors.green
                                          : Colors.grey.shade400,
                                      width: 2,
                                    ),
                                    color: task.status == TaskStatus.completed
                                        ? Colors.green
                                        : Colors.transparent,
                                  ),
                                  child: task.status == TaskStatus.completed
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 16,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),

                              // Priority Indicator (Orange circle with exclamation)
                              if (task.priority == TaskPriority.p0)
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.priority_high,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),

                              const SizedBox(width: 8),

                              // Task Title and Time
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        decoration:
                                            task.status == TaskStatus.completed
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color:
                                            task.status == TaskStatus.completed
                                            ? Colors.grey.shade600
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          size: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatTaskTime(task.dueDate),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Priority Badge (Medium, High, etc.)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTaskPriorityColor(
                                    task.priority,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getTaskPriorityText(task.priority),
                                  style: TextStyle(
                                    color: _getTaskPriorityColor(task.priority),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 8),

                              // Action Buttons Row (Reschedule, Edit, Carry Forward, Delete)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Reschedule Button (Clock) - only for incomplete tasks
                                  if (task.status != TaskStatus.completed) ...[
                                    IconButton(
                                      onPressed: () =>
                                          _rescheduleTask(task, ref),
                                      icon: Icon(
                                        Icons.schedule,
                                        size: 20,
                                        color: Colors.orange,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      padding: EdgeInsets.zero,
                                      tooltip: 'Reschedule',
                                    ),
                                  ],

                                  // Edit Button (Pencil)
                                  IconButton(
                                    onPressed: () =>
                                        _showEditTaskDialog(context, task, ref),
                                    icon: Icon(
                                      Icons.edit,
                                      size: 20,
                                      color: Colors.amber,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                    tooltip: 'Edit',
                                  ),

                                  // Revert Date Button - only for incomplete tasks
                                  if (task.status != TaskStatus.completed) ...[
                                    RevertDateButton(
                                      dateHistory: task.dateHistory,
                                      currentDate: task.dueDate != null 
                                          ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
                                          : null,
                                      onPressed: () => _revertTaskDate(task, ref),
                                      isEnabled: true,
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  // Carry Forward Button (Blue Arrow) - only for incomplete tasks - next to edit
                                  if (task.status != TaskStatus.completed) ...[
                                    IconButton(
                                      onPressed: () =>
                                          _carryForwardTask(task, ref),
                                      icon: Icon(
                                        Icons.arrow_forward,
                                        size: 20,
                                        color: Colors.blue,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                      padding: EdgeInsets.zero,
                                      tooltip: 'Carry Forward',
                                    ),
                                  ],

                                  // Delete Button (Trash) - Single click with debounce
                                  IconButton(
                                    onPressed: () {
                                      print(
                                        'DEBUG: Delete button pressed for task: ${task.title}',
                                      );
                                      // Add debounce to prevent double-clicks
                                      _deleteTaskFromListWithDebounce(
                                        task,
                                        ref,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.delete,
                                      size: 20,
                                      color: Colors.red,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    padding: EdgeInsets.zero,
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlannerCard(DailySchedule schedule, WidgetRef ref) {
    final hasTasks = schedule.tasks.isNotEmpty;
    final dateFormatter = DateFormat('yyyy-MM-dd');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.task_alt, color: successGreen, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  "Today's Tasks (${schedule.completedTasks ?? 0}/${schedule.totalTasks ?? 0})",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const Spacer(),
                ExportDropdownButton(
                  enabled: hasTasks,
                  onDownloadPdf: () {
                    final rows = _buildTaskExportRows(schedule, dateFormatter);
                    ExportService.downloadPdf(
                      context,
                      'DailyPlanner_Tasks',
                      _taskHeaders,
                      rows,
                    );
                  },
                  onPrint: () {
                    final rows = _buildTaskExportRows(schedule, dateFormatter);
                    ExportService.printData(
                      context,
                      'DailyPlanner_Tasks',
                      _taskHeaders,
                      rows,
                    );
                  },
                  onExportExcel: () {
                    final rows = _buildTaskExportRows(schedule, dateFormatter);
                    ExportService.exportExcel(
                      context,
                      'DailyPlanner_Tasks',
                      _taskHeaders,
                      rows,
                    );
                  },
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.add, color: successGreen, size: 20),
                    onPressed: () => _showAddTaskDialog(context, null, ref),
                    tooltip: 'Add Task',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (schedule.tasks.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.task_alt,
                        size: 48,
                        color: subtleGrey.withOpacity(0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No tasks planned for ${DateFormat('EEEE, MMMM d').format(schedule.date)}',
                        style: const TextStyle(fontSize: 16, color: subtleGrey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first task to get started',
                        style: TextStyle(
                          fontSize: 14,
                          color: subtleGrey.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              // Pending tasks
              ...schedule.tasks
                  .where((task) => !task.isCompleted)
                  .map(
                    (task) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildTaskItem(task, ref),
                    ),
                  ),
              // Completed tasks (Collapsible)
              CollapsibleCompletedSection(
                completedCount: schedule.tasks
                    .where((task) => task.isCompleted)
                    .length,
                itemType: 'Tasks',
                accentColor: successGreen,
                completedItems: schedule.tasks
                    .where((task) => task.isCompleted)
                    .map(
                      (task) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTaskItem(task, ref),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static const List<String> _taskHeaders = [
    'Title',
    'Due Date',
    'Time',
    'Priority',
    'Status',
    'Notes',
  ];

  List<List<String>> _buildTaskExportRows(
    DailySchedule schedule,
    DateFormat formatter,
  ) {
    return schedule.tasks.map((task) {
      final dueDate = task.dueDate ?? schedule.date;
      final status = task.isCompleted ? 'Completed' : 'Pending';
      return [
        task.title,
        formatter.format(dueDate),
        task.time,
        task.priority.name.toUpperCase(),
        status,
        task.notes?.replaceAll('\n', ' ') ?? '-',
      ];
    }).toList();
  }

  Widget _buildTaskItem(DailyTask task, WidgetRef ref) {
    print('=== BUILDING TASK ITEM ===');
    print(
      'DEBUG: _buildTaskItem called for task: ${task.title}, isCompleted: ${task.isCompleted}',
    );
    print('DEBUG: Task ID: ${task.id}');
    print('DEBUG: This task will be rendered with radio button');
    print('DEBUG: Radio button should be tappable now');
    print('=== END BUILDING TASK ITEM ===');

    return BlinkHighlight(
      trigger: _recentlyAddedTaskId == task.id ? _taskBlinkCounter : 0,
      color: successGreen,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: task.isCompleted ? successGreen.withOpacity(0.1) : softWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: task.isCompleted
                ? successGreen.withOpacity(0.3)
                : subtleGrey.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            // SIMPLE TEST - JUST A TEXT BUTTON TO SEE IF ANYTHING WORKS
            GestureDetector(
              onTap: () {
                print('=== SIMPLE TAP DETECTED ===');
                print('DEBUG: Task: ${task.title}');
                print('DEBUG: Current state: ${task.isCompleted}');

                // Try to toggle the task
                try {
                  ref
                      .read(dailyScheduleProvider.notifier)
                      .toggleTaskCompletion(task.id);
                  print('DEBUG: Toggle method called successfully');
                } catch (e) {
                  print('ERROR: Toggle method failed: $e');
                }

                print('=== END SIMPLE TAP ===');
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: task.isCompleted ? Colors.green : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: task.isCompleted ? Colors.green : Colors.grey,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    task.isCompleted ? '✓' : '○',
                    style: TextStyle(
                      color: task.isCompleted ? Colors.white : Colors.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: task.isCompleted ? subtleGrey : deepBlue,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        task.time,
                        style: TextStyle(
                          fontSize: 14,
                          color: task.isCompleted
                              ? subtleGrey.withOpacity(0.7)
                              : subtleGrey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _getTaskPriorityColor(
                            task.priority,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getTaskPriorityText(task.priority),
                          style: TextStyle(
                            fontSize: 12,
                            color: _getTaskPriorityColor(task.priority),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (task.notes != null && task.notes!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.notes!,
                      style: TextStyle(
                        fontSize: 12,
                        color: subtleGrey.withOpacity(0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Action buttons - different for completed vs incomplete tasks
            if (!task.isCompleted) ...[
              // All action buttons for incomplete tasks
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Carry Forward to Next Day button
                  IconButton(
                    onPressed: () => _carryForwardDailyTask(task, ref),
                    icon: Icon(
                      Icons.arrow_forward,
                      color: primaryGold,
                      size: 20,
                    ),
                    tooltip: 'Carry Forward to Next Day',
                    style: IconButton.styleFrom(
                      backgroundColor: primaryGold.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Reschedule to New Date button
                  IconButton(
                    onPressed: () => _rescheduleDailyTask(task, ref),
                    icon: Icon(
                      Icons.calendar_today,
                      color: premiumPurple,
                      size: 20,
                    ),
                    tooltip: 'Reschedule to New Date',
                    style: IconButton.styleFrom(
                      backgroundColor: premiumPurple.withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Edit button
                  IconButton(
                    onPressed: () => _showAddTaskDialog(context, task, ref),
                    icon: const Icon(Icons.edit, color: subtleGrey, size: 20),
                    tooltip: 'Edit',
                  ),
                  // Delete button
                  IconButton(
                    onPressed: () => _showDeleteTaskDialog(context, task, ref),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ] else ...[
              // Only delete button for completed tasks
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Completed indicator
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: successGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: successGreen.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: successGreen),
                        const SizedBox(width: 8),
                        Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Delete button (dustbin) for completed tasks
                  IconButton(
                    onPressed: () => _showDeleteTaskDialog(context, task, ref),
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    tooltip: 'Delete',
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickTaskCard(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: premiumPurple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.flash_on, color: premiumPurple, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Quick Task Actions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Quick action chips
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildQuickActionChip(
                  'Quick Note',
                  Icons.note_add,
                  () => _showQuickNoteDialog(context, ref),
                  warningOrange,
                ),
                _buildQuickActionChip(
                  "Today's Summary",
                  Icons.summarize,
                  () => _showTodaySummary(context, ref),
                  successGreen,
                ),
                _buildQuickActionChip(
                  'Clear Completed',
                  Icons.clear_all,
                  () => _clearCompletedTasks(ref),
                  deepBlue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _addVoiceTask(String taskText, WidgetRef ref) async {
    try {
      final selectedDate = ref.read(selectedDateProvider);
      final uuid = const Uuid();
      final taskId = uuid.v4();
      
      // Create DailyTask
      final dailyTask = DailyTask(
        id: taskId,
        title: taskText,
        time: '00:00',
        isCompleted: false,
        notes: '',
        priority: TaskPriority.p1, // Default to medium priority
        dueDate: selectedDate,
      );
      
      // Add task to daily schedule
      await ref.read(dailyScheduleProvider.notifier).addTaskToDate(dailyTask, selectedDate);
      
      // Also save to backend if needed
      try {
        final supabaseService = SupabaseDataService();
        final task = Task(
          id: taskId,
          title: taskText,
          dueDate: DateFormat('yyyy-MM-dd').format(selectedDate),
          status: TaskStatus.pending,
          clientName: null,
          amount: null,
          remark: '',
          closingDate: null,
          businessOpportunity: null,
          priority: TaskPriority.p1,
          taskSubcategory: null,
          assignedMfdUserId: null,
          isCompleted: false,
          completedAt: null,
        );
        await supabaseService.addTask(task, '');
      } catch (e) {
        // Log error but don't block UI
        print('Error saving task to backend: $e');
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Task added: $taskText'),
            backgroundColor: successGreen,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding task: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  /* ------------------------------ Helpers ------------------------------ */

  int _getTotalTaskCount(
    AsyncValue<List<Task>> tasksAsync,
    DailySchedule? dailySchedule,
  ) {
    // Use only Daily Planner tasks to match Tasks Today card
    // This ensures consistency between green banner and Tasks Today card
    // Count only incomplete tasks (exclude completed tasks) to match main dashboard logic
    if (dailySchedule != null) {
      final incompleteTasks = dailySchedule.tasks
          .where((task) => !task.isCompleted)
          .toList();
      print(
        'DEBUG: Broker Diary - DailySchedule has ${dailySchedule.tasks.length} total tasks, ${incompleteTasks.length} incomplete tasks',
      );
      return incompleteTasks.length;
    }
    return 0;
  }

  String _getTaskCountTextWithOverdue(DailySchedule? dailySchedule) {
    if (dailySchedule == null) return '0';

    // Count only incomplete tasks (exclude completed tasks) to match main dashboard logic
    final incompleteTasks = dailySchedule.tasks
        .where((task) => !task.isCompleted)
        .toList();
    final today = DateTime.now();

    print(
      'DEBUG: Green Banner - DailySchedule has ${dailySchedule.tasks.length} total tasks, ${incompleteTasks.length} incomplete tasks',
    );

    // Check for overdue tasks among incomplete tasks
    final overdueTasks = incompleteTasks.where((task) {
      if (task.dueDate == null) return false;
      return task.dueDate!.isBefore(
        DateTime(today.year, today.month, today.day),
      );
    }).toList();

    if (overdueTasks.isNotEmpty) {
      return '${incompleteTasks.length} (${overdueTasks.length} overdue)';
    } else {
      return '${incompleteTasks.length}';
    }
  }

  int _getTaskCount(DailySchedule? dailySchedule) {
    if (dailySchedule == null) return 0;
    return dailySchedule.tasks.where((task) => !task.isCompleted).length;
  }

  List<EBU> _getPrioritizedEbuEntries(List<EBU> entries, WidgetRef ref) {
    final clientsAsync = ref.read(clientsProvider);
    final currentDate = DateTime.now();

    if (clientsAsync is AsyncData<List<Client>>) {
      final clients = clientsAsync.value;

      final entriesWithPriority =
          entries.map((entry) {
            final client = clients.firstWhere(
              (c) => c.id == entry.clientId,
              orElse: () => Client(
                id: 'unknown',
                name: 'Unknown Client',
                age: 0,
                riskProfile: 'Unknown',
                netWorthHistory: [],
                events: [],
                tasks: [],
              ),
            );

            final priority = EbuPriorityService.calculatePriority(
              ebu: entry,
              client: client,
              currentDate: currentDate,
            );

            return entry.copyWith(
              calculatedPriority: priority,
              priorityReason:
                  'Priority calculated based on amount, date, client value, and business opportunity',
            );
          }).toList()..sort(
            (a, b) => (b.calculatedPriority ?? 0).compareTo(
              a.calculatedPriority ?? 0,
            ),
          );

      return entriesWithPriority;
    }

    return entries;
  }

  String _getTaskPriorityText(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.p0:
        return 'High';
      case TaskPriority.p1:
        return 'Medium';
      case TaskPriority.p2:
        return 'Low';
    }
  }

  String _formatTaskTime(String dueDate) {
    try {
      final date = DateTime.parse(dueDate);
      return DateFormat('h:mm a').format(date);
    } catch (e) {
      return 'Invalid date';
    }
  }

  String _formatSyncTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    
    if (diff.inMinutes < 1) {
      return 'just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('MMM d, h:mm a').format(dt);
    }
  }

  Color _getTaskPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.p0:
        return dangerRed;
      case TaskPriority.p1:
        return warningOrange;
      case TaskPriority.p2:
        return deepBlue;
    }
  }

  IconData _getTaskPriorityIcon(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.p0:
        return Icons.priority_high;
      case TaskPriority.p1:
        return Icons.priority_high;
      case TaskPriority.p2:
        return Icons.low_priority;
    }
  }

  // Helper method to get date display text
  String _getDateDisplayText(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(date.year, date.month, date.day);

    if (selected.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (selected.isAtSameMomentAs(today.add(const Duration(days: 1)))) {
      return 'Tomorrow';
    } else if (selected.isAtSameMomentAs(
      today.subtract(const Duration(days: 1)),
    )) {
      return 'Yesterday';
    } else {
      return 'Schedule';
    }
  }

  Future<void> _selectDate() async {
    final selectedDate = ref.read(selectedDateProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted) {
      throw StateError('BrokerDiaryDashboard no longer mounted');
    }
    if (picked != null) {
      // Update the selected date provider
      final normalizedDate = DateTime(picked.year, picked.month, picked.day);
      ref.read(selectedDateProvider.notifier).state = normalizedDate;

      // Load the schedule for the selected date from the database
      await ref
          .read(dailyScheduleProvider.notifier)
          .loadScheduleForDate(normalizedDate);
      print(
        'DEBUG: Loaded schedule for date: ${normalizedDate.toIso8601String().split('T')[0]}',
      );
    }
  }

  void _showQuickAddDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryGold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  const Text(
                    'Quick Add',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildQuickAddOption(
                        context,
                        'New Client',
                        Icons.person_add,
                        successGreen,
                        () {
                          Navigator.pop(context);
                          final selectedDate = ref.read(selectedDateProvider);
                          final currentUser = ref
                              .read(authServiceProvider)
                              .currentUser;
                          final brokerId = currentUser?.id;
                          context.go(
                            '/clients/new?brokerId=$brokerId&date=${selectedDate.toIso8601String().split('T')[0]}&returnRoute=/broker-diary',
                          );
                        },
                      ),
                      _buildQuickAddOption(
                        context,
                        'Add Business Opportunity',
                        Icons.business,
                        deepBlue,
                        () {
                          Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder: (context) => NcaEbuDialog(
                              isNca: false,
                              onSave:
                                  ({
                                    required bool isNca,
                                    required String entryId,
                                    required bool isNew,
                                  }) {
                                    if (isNew) {
                                      _triggerEbuBlink(entryId);
                                    }
                                  },
                            ),
                          );
                        },
                      ),
                      _buildQuickAddOption(
                        context,
                        'New Task',
                        Icons.task,
                        warningOrange,
                        () {
                          Navigator.pop(context);
                          _showAddTaskDialog(context, null, ref);
                        },
                      ),
                      _buildQuickAddOption(
                        context,
                        'New Touchpoint',
                        Icons.handshake,
                        successGreen,
                        () {
                          Navigator.pop(context);
                          _showTouchpointDialog(context, ref);
                        },
                      ),
                      _buildQuickAddOption(
                        context,
                        'Add Prospect Entry',
                        Icons.assignment_add,
                        premiumPurple,
                        () {
                          Navigator.pop(context);
                          showDialog(
                            context: context,
                            builder: (context) => NcaEbuDialog(
                              isNca: true,
                              onSave:
                                  ({
                                    required bool isNca,
                                    required String entryId,
                                    required bool isNew,
                                  }) {
                                    if (isNew) {
                                      _triggerNcaBlink(entryId);
                                    }
                                  },
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: subtleGrey,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAddOption(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 110, // Reduced width for square
          height: 110, // Reduced height for square
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2), width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40, // Reduced square icon container
                height: 40, // Reduced square icon container
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(
                    12,
                  ), // Slightly more rounded for square
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
  /* ------------------------------- Dialogs ------------------------------ */

  void _showAddTaskDialog(
    BuildContext context,
    DailyTask? existingTask,
    WidgetRef ref,
  ) {
    final titleController = TextEditingController(
      text: existingTask?.title ?? '',
    );
    final notesController = TextEditingController(
      text: existingTask?.notes ?? '',
    );
    TaskPriority selectedPriority = existingTask?.priority ?? TaskPriority.p2;
    bool isAllDay = _isAllDayLabel(existingTask?.time);
    TimeOfDay? selectedTime = _parseDailyPlannerTime(existingTask?.time);
    TimeOfDay? lastManualTime =
        selectedTime ?? const TimeOfDay(hour: 9, minute: 0);

    if (!isAllDay && selectedTime == null) {
      selectedTime = const TimeOfDay(hour: 9, minute: 0);
    }
    if (isAllDay) {
      selectedTime = null;
    }

    // Initialize with selected date from dashboard, but allow user to change it
    DateTime selectedDate = ref.read(selectedDateProvider);
    int tasksAdded = 0; // Track number of tasks added in this session

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(existingTask == null ? 'Add New Task' : 'Edit Task'),
              ),
              VoiceRecordButton(
                onTaskAdded: (taskText) async {
                  titleController.text = taskText;
                  setState(() {});
                },
              ),
              if (existingTask == null && tasksAdded > 0) ...[
                const SizedBox(width: 12),
                BlinkHighlight(
                  trigger: tasksAdded,
                  color: successGreen,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: successGreen.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: successGreen.withOpacity(0.25)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 14,
                          color: successGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$tasksAdded added',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),

                // Date Selection
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 30),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );

                    if (picked != null && picked != selectedDate) {
                      setState(() {
                        selectedDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.grey.shade600,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Task Date',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          Icons.arrow_drop_down,
                          color: Colors.grey.shade600,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Time Selection
                TimePickerClock(
                  label: 'Time',
                  initialTime: selectedTime,
                  isAllDay: isAllDay,
                  onTimeChanged: (time) {
                    setState(() {
                      selectedTime = time;
                      if (time != null) {
                        lastManualTime = time;
                      }
                    });
                  },
                  onAllDayChanged: (value) {
                    setState(() {
                      isAllDay = value;
                      if (value) {
                        selectedTime = null;
                      } else {
                        selectedTime =
                            lastManualTime ??
                            const TimeOfDay(hour: 9, minute: 0);
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Priority Checkbox
                Row(
                  children: [
                    Checkbox(
                      value: selectedPriority == TaskPriority.p0,
                      onChanged: (value) {
                        setState(() {
                          selectedPriority = value == true
                              ? TaskPriority.p0
                              : TaskPriority.p2;
                        });
                      },
                      activeColor: warningOrange,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Is this a priority?',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  inputFormatters: [UppercaseTextFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                if (tasksAdded > 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ $tasksAdded task${tasksAdded > 1 ? 's' : ''} added successfully!',
                      ),
                      backgroundColor: successGreen,
                    ),
                  );
                }
                Navigator.pop(context);
              },
              child: Text(tasksAdded > 0 ? 'Done' : 'Cancel'),
            ),
            if (existingTask == null) ...[
              ElevatedButton.icon(
                onPressed: () async {
                  final formattedTime = _formatDailyPlannerTime(
                    context,
                    selectedTime,
                    isAllDay,
                  );

                  await _addTaskAndContinue(
                    context,
                    titleController,
                    notesController,
                    formattedTime,
                    selectedPriority,
                    selectedDate,
                    ref,
                    setState,
                    (DailyTask addedTask) {
                      setState(() {
                        tasksAdded++;
                        // Reset form for next task entry
                        titleController.clear();
                        notesController.clear();
                        selectedPriority = TaskPriority.p2;
                        isAllDay = false;
                        selectedTime = const TimeOfDay(hour: 9, minute: 0);
                        lastManualTime = selectedTime;
                      });
                      _triggerTaskBlink(addedTask.id);
                    },
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add & Continue'),
                style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
              ),
            ],
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty) return;

                final isEditMode = existingTask != null;
                final formattedTime = _formatDailyPlannerTime(
                  context,
                  selectedTime,
                  isAllDay,
                );
                final addedTask = await _saveTask(
                  context,
                  titleController.text,
                  notesController.text,
                  formattedTime,
                  selectedPriority,
                  selectedDate,
                  ref,
                  existingTask,
                );

                if (isEditMode) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('✅ Task updated successfully!'),
                      backgroundColor: successGreen,
                    ),
                  );
                } else {
                  // For add mode, show success and close
                  setState(() {
                    tasksAdded++;
                  });
                  _triggerTaskBlink(addedTask.id);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '✅ Task "${addedTask.title}" added successfully!',
                      ),
                      backgroundColor: successGreen,
                    ),
                  );
                }
              },
              child: Text(existingTask == null ? 'Add' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to add task and continue (for bulk add)
  Future<void> _addTaskAndContinue(
    BuildContext context,
    TextEditingController titleController,
    TextEditingController notesController,
    String timeLabel,
    TaskPriority selectedPriority,
    DateTime selectedDate,
    WidgetRef ref,
    StateSetter setState,
    void Function(DailyTask task) onSuccess,
  ) async {
    final trimmedTitle = titleController.text.trim();

    if (trimmedTitle.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Please enter a task title'),
          backgroundColor: warningOrange,
        ),
      );
      return;
    }

    try {
      final addedTask = await _saveTask(
        context,
        trimmedTitle,
        notesController.text,
        timeLabel,
        selectedPriority,
        selectedDate,
        ref,
        null, // Not editing existing task
      );

      onSuccess(addedTask);

      // Show quick feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text('Task "${addedTask.title}" added!'),
            ],
          ),
          backgroundColor: successGreen,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error adding task: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  // Extracted task saving logic for reusability
  Future<DailyTask> _saveTask(
    BuildContext context,
    String title,
    String notes,
    String timeLabel,
    TaskPriority priority,
    DateTime date,
    WidgetRef ref,
    DailyTask? existingTask,
  ) async {
    final taskDueDate = date.toIso8601String().split('T')[0];
    final task = Task(
      id: existingTask?.id ?? 'task_${const Uuid().v4()}',
      title: title,
      dueDate: taskDueDate,
      status: TaskStatus.pending,
      remark: notes.isEmpty ? null : notes,
      priority: priority,
    );

    if (!mounted) {
      throw StateError('BrokerDiaryDashboard no longer mounted');
    }

    await ref.read(addTaskProvider((task: task, clientId: '')).future);

    if (task.priority == TaskPriority.p0 || task.priority == TaskPriority.p1) {
      final priorityTask = PriorityTask(
        id: 'priority_${task.id}',
        title: task.title,
        description: task.remark,
        dueDate: DateTime.tryParse(task.dueDate),
        status: PriorityTaskStatus.pending,
        priority: task.priority,
        taskType: PriorityTaskType.daily,
        sourceId: task.id,
        clientId: null,
        clientName: null,
        amount: null,
        remark: task.remark,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      try {
        final supabaseService = SupabaseDataService();
        await supabaseService.addPriorityTask(priorityTask);
      } catch (_) {}
    }

    final dailyTask = DailyTask(
      id: task.id,
      title: task.title,
      time: timeLabel,
      isCompleted: false,
      notes: task.remark,
      priority: task.priority,
      dueDate: date,
    );

    if (!mounted) {
      throw StateError('BrokerDiaryDashboard no longer mounted');
    }

    if (existingTask == null) {
      await ref
          .read(dailyScheduleProvider.notifier)
          .addTaskToDate(dailyTask, date);
    } else {
      ref.read(dailyScheduleProvider.notifier).updateTask(dailyTask);
    }

    return dailyTask;
  }

  void _showDeleteTaskDialog(
    BuildContext context,
    DailyTask task,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                if (!mounted) return;

                await _deleteTask(task, ref);
                Navigator.pop(context);

                if (mounted) {
                  _refreshOverviewData(ref);
                }
              } catch (e) {
                print('Error deleting task: $e');
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // Missing method implementations - stubs for compilation
  void _markNCACompleted(NCA nca, WidgetRef ref) {
    // TODO: Implement NCA completion
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Prospects/Leads completion - Coming soon')),
    );
  }

  Future<void> _markEBUCompleted(EBU ebu, WidgetRef ref) async {
    // Use the existing working implementation
    await _markEBUAsCompleted(ebu, ref);
  }

  void _editEBUDate(EBU ebu, WidgetRef ref) async {
    final currentDueDate = ebu.dueDate ?? ebu.date ?? DateTime.now();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    try {
      print('DEBUG: Rescheduling EBU: ${ebu.id} to ${selectedDate.toIso8601String().split('T')[0]}');
      
      final supabaseService = ref.read(supabaseDataServiceProvider);
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(ebu.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (ebu.dateHistory != null && ebu.dateHistory!.isNotEmpty) {
        baseHistory = List.from(ebu.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDueDate);
      }
      
      // Add reschedule entry to date history
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        selectedDate,
        'reschedule',
        currentDueDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(ebu.id, updatedHistory);
      
      final updatedEBU = ebu.copyWith(
        dueDate: selectedDate,
        dateHistory: updatedHistory,
      );
      
      await supabaseService.updateEBUEntry(updatedEBU);

      // Refresh providers
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.refresh(ebuEntriesProvider);
      ref.refresh(ebuBySelectedDateProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ EBU entry rescheduled to ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
            ),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      print('ERROR: Failed to reschedule EBU: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error rescheduling EBU: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _toggleTaskCompletion(dynamic task, WidgetRef ref) {
    // TODO: Implement task completion toggle
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task completion toggle - Coming soon')),
    );
  }

  void _showEditTaskDialog(BuildContext context, dynamic task, WidgetRef ref) {
    final titleController = TextEditingController(text: task.title);
    // Handle notes - DailyTask has 'notes', Task has 'remark'
    final notesText = task is DailyTask 
        ? (task.notes ?? '')
        : (task.remark ?? '');
    final notesController = TextEditingController(text: notesText);
    TaskPriority selectedPriority = task.priority ?? TaskPriority.p2;
    // Handle dueDate - Task has String, DailyTask has DateTime?
    DateTime selectedDate;
    if (task is DailyTask) {
      selectedDate = task.dueDate ?? DateTime.now();
    } else {
      // Task model has dueDate as String
      selectedDate = task.dueDate != null 
          ? (task.dueDate is DateTime ? task.dueDate! : DateTime.parse(task.dueDate!))
          : DateTime.now();
    }
    
    // Parse time from task - check if it's DailyTask or Task
    // DailyTask has 'time', Task doesn't have 'time' property
    String? taskTimeString;
    if (task is DailyTask) {
      taskTimeString = task.time;
    } else {
      // Task model doesn't have time property, default to all day
      taskTimeString = null;
    }
    
    // Determine if all day and parse time
    bool isAllDay = taskTimeString == 'All Day' || taskTimeString == null || taskTimeString.isEmpty;
    TimeOfDay? selectedTime;
    
    if (!isAllDay && taskTimeString != null && taskTimeString.isNotEmpty) {
      try {
        // Try parsing as TimeOfDay format (e.g., "9:00 AM" or "09:00")
        final localizations = MaterialLocalizations.of(context);
        selectedTime = _parseTimeString(taskTimeString, localizations);
      } catch (e) {
        // If parsing fails, default to 9:00 AM
        selectedTime = const TimeOfDay(hour: 9, minute: 0);
      }
    }
    
    TimeOfDay? lastManualTime = selectedTime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          // Local state variables for the dialog
          bool localIsAllDay = isAllDay;
          TimeOfDay? localSelectedTime = selectedTime;
          TimeOfDay? localLastManualTime = lastManualTime;
          
          return AlertDialog(
            title: Row(
              children: [
                const Expanded(
                  child: Text('Edit Task'),
                ),
                VoiceRecordButton(
                  onTaskAdded: (taskText) {
                    titleController.text = taskText;
                    setState(() {});
                  },
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    inputFormatters: [UppercaseTextFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Date Selection - matching daily planner style
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().subtract(
                          const Duration(days: 30),
                        ),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );

                      if (picked != null && picked != selectedDate) {
                        setState(() {
                          selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: Colors.grey.shade600,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Task Date',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_drop_down,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Time Selection - matching daily planner style
                  TimePickerClock(
                    label: 'Time',
                    initialTime: localSelectedTime,
                    isAllDay: localIsAllDay,
                    onTimeChanged: (time) {
                      setState(() {
                        localSelectedTime = time;
                        if (time != null) {
                          localLastManualTime = time;
                        }
                      });
                    },
                    onAllDayChanged: (value) {
                      setState(() {
                        localIsAllDay = value;
                        if (value) {
                          localSelectedTime = null;
                        } else {
                          localSelectedTime =
                              localLastManualTime ??
                              const TimeOfDay(hour: 9, minute: 0);
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Priority Checkbox - matching daily planner style
                  Row(
                    children: [
                      Checkbox(
                        value: selectedPriority == TaskPriority.p0,
                        onChanged: (value) {
                          setState(() {
                            selectedPriority = value == true
                                ? TaskPriority.p0
                                : TaskPriority.p2;
                          });
                        },
                        activeColor: warningOrange,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Is this a priority?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    inputFormatters: [UppercaseTextFormatter()],
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: successGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (titleController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a title'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  try {
                    final supabaseService = ref.read(supabaseDataServiceProvider);
                    
                    // Get current selected date to preserve it
                    final currentSelectedDate = ref.read(selectedDateProvider) ?? DateTime.now();
                    
                    // Format time matching daily planner
                    final formattedTime = _formatDailyPlannerTime(
                      context,
                      localSelectedTime,
                      localIsAllDay,
                    );
                    
                    // Handle task update - Task uses String for dueDate, DailyTask uses DateTime
                    final updatedTask = task is DailyTask
                        ? task.copyWith(
                            title: titleController.text,
                            dueDate: selectedDate,
                            time: formattedTime,
                            notes: notesController.text.isEmpty ? null : notesController.text,
                            priority: selectedPriority,
                          )
                        : task.copyWith(
                            title: titleController.text,
                            dueDate: selectedDate.toIso8601String().split('T')[0],
                            remark: notesController.text.isEmpty ? null : notesController.text,
                            priority: selectedPriority,
                          );

                    // CRITICAL: Tasks in accordion come from dailyScheduleProvider
                    // We need to update the daily_tasks table, not the tasks table
                    // Check if this task exists in dailyScheduleProvider
                    final schedule = ref.read(dailyScheduleProvider);
                    DailyTask? dailyTaskToUpdate;
                    
                    if (schedule != null) {
                      final taskIndex = schedule.tasks.indexWhere((t) => t.id == task.id);
                      if (taskIndex != -1) {
                        dailyTaskToUpdate = schedule.tasks[taskIndex];
                      }
                    }
                    
                    // If we found it in dailyScheduleProvider, update as DailyTask
                    if (dailyTaskToUpdate != null) {
                      final originalDueDate = dailyTaskToUpdate.dueDate ?? currentSelectedDate;
                      
                      // Check if date changed
                      final dateChanged = !(selectedDate.year == originalDueDate.year &&
                          selectedDate.month == originalDueDate.month &&
                          selectedDate.day == originalDueDate.day);
                      
                      if (!dateChanged) {
                        // Date unchanged - update task in place for immediate UI update
                        final updatedDailyTask = dailyTaskToUpdate.copyWith(
                          title: titleController.text.trim(),
                          dueDate: selectedDate, // Keep the same date
                          time: formattedTime, // Update time
                          notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                          priority: selectedPriority,
                        );
                        
                        // Update provider state - this will:
                        // 1. Update the state immediately (triggers UI refresh)
                        // 2. Call _saveTasks() which saves all tasks to database
                        ref.read(dailyScheduleProvider.notifier).updateTask(updatedDailyTask);
                        
                        print('DEBUG: Updated DailyTask "${updatedDailyTask.title}" - state updated and saved to database');
                        
                        // Invalidate tasksBySelectedDateProvider for accordion sync
                        // The updateTask method already invalidates this, but we do it here too for safety
                        ref.invalidate(tasksBySelectedDateProvider);
                        
                        // Force refresh to ensure UI updates immediately (matching touchpoint behavior)
                        ref.refresh(tasksBySelectedDateProvider);
                        
                        // Small delay to ensure state update propagates before closing dialog
                        await Future.delayed(const Duration(milliseconds: 50));
                      } else {
                        // Date changed - remove from current schedule
                        ref.read(dailyScheduleProvider.notifier).deleteTask(task.id);
                        // Reload schedule to refresh the list (task moved to different date)
                        await ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(currentSelectedDate);
                      }
                    } else if (task is DailyTask) {
                      // Task is DailyTask but not found in schedule - update directly
                      final updatedDailyTask = task.copyWith(
                        title: titleController.text.trim(),
                        dueDate: selectedDate,
                        time: formattedTime,
                        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                        priority: selectedPriority,
                      );
                      
                      // Update via supabaseService
                      await supabaseService.updateDailyTask(updatedDailyTask);
                      
                      // Refresh providers
                      ref.invalidate(dailyScheduleProvider);
                      ref.invalidate(tasksBySelectedDateProvider);
                      ref.refresh(dailyScheduleProvider);
                      ref.refresh(tasksBySelectedDateProvider);
                    } else {
                      // Task is from tasks table (not daily_tasks) - update via supabaseService
                      await supabaseService.updateTask(updatedTask);
                      ref.invalidate(tasksBySelectedDateProvider);
                      ref.refresh(tasksBySelectedDateProvider);
                    }

                    if (mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('✅ Task updated successfully!'),
                          backgroundColor: successGreen,
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error updating task: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Update'),
              ),
            ],
          );
        },
      ),
    );
  }
  
  // Helper to parse time string to TimeOfDay
  TimeOfDay? _parseTimeString(String timeString, MaterialLocalizations localizations) {
    if (timeString.isEmpty || timeString == 'All Day') {
      return null;
    }
    
    try {
      // Try parsing as "HH:mm" format
      final parts = timeString.split(':');
      if (parts.length == 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1].split(' ')[0]); // Handle "09:00 AM" format
        return TimeOfDay(hour: hour, minute: minute);
      }
      
      // Try parsing using MaterialLocalizations
      // This is a simplified parser - you may need to enhance it
      final lowerTime = timeString.toLowerCase();
      if (lowerTime.contains('am') || lowerTime.contains('pm')) {
        final hourMinute = timeString.split(' ')[0];
        final parts = hourMinute.split(':');
        if (parts.length == 2) {
          var hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);
          final isPM = lowerTime.contains('pm');
          if (isPM && hour != 12) hour += 12;
          if (!isPM && hour == 12) hour = 0;
          return TimeOfDay(hour: hour, minute: minute);
        }
      }
    } catch (e) {
      print('Error parsing time string: $timeString - $e');
    }
    
    return null;
  }

  void _deleteTaskFromListWithDebounce(dynamic task, WidgetRef ref) {
    // TODO: Implement debounced task deletion
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task deletion - Coming soon')),
    );
  }

  void _editNCADate(NCA nca, WidgetRef ref) async {
    final currentDueDate = nca.dueDate ?? nca.date ?? DateTime.now();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    try {
      print('DEBUG: Rescheduling NCA: ${nca.id} to ${selectedDate.toIso8601String().split('T')[0]}');
      
      final supabaseService = ref.read(supabaseDataServiceProvider);
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(nca.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (nca.dateHistory != null && nca.dateHistory!.isNotEmpty) {
        baseHistory = List.from(nca.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDueDate);
      }
      
      // Add reschedule entry to date history
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        selectedDate,
        'reschedule',
        currentDueDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(nca.id, updatedHistory);
      
      final updatedNCA = nca.copyWith(
        dueDate: selectedDate,
        dateHistory: updatedHistory,
      );
      
      await supabaseService.updateNCAEntry(updatedNCA);

      // Refresh providers
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.refresh(ncaEntriesProvider);
      ref.refresh(ncaBySelectedDateProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Prospects/Leads entry rescheduled to ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
            ),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      print('ERROR: Failed to reschedule NCA: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error rescheduling Prospects/Leads: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  Future<void> _markTouchpointCompleted(Touchpoint touchpoint, WidgetRef ref) async {
    try {
      await _updateTouchpointStatusInDatabase(
        touchpoint,
        TouchpointStatus.completed,
        ref,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error completing touchpoint: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  Future<void> _reopenTouchpoint(Touchpoint touchpoint, WidgetRef ref) async {
    try {
      await _updateTouchpointStatusInDatabase(
        touchpoint,
        TouchpointStatus.scheduled,
        ref,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reopening touchpoint: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _editTouchpointDate(Touchpoint touchpoint, WidgetRef ref) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: touchpoint.date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    try {
      print('DEBUG: Rescheduling Touchpoint: ${touchpoint.id} to ${selectedDate.toIso8601String().split('T')[0]}');
      
      final supabaseService = ref.read(supabaseDataServiceProvider);
      final currentDate = touchpoint.date;
      final newDate = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        touchpoint.date.hour,
        touchpoint.date.minute,
      );
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(touchpoint.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (touchpoint.dateHistory != null && touchpoint.dateHistory!.isNotEmpty) {
        baseHistory = List.from(touchpoint.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDate);
      }
      
      // Add reschedule entry to date history
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        newDate,
        'reschedule',
        currentDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(touchpoint.id, updatedHistory);

      final updatedTouchpoint = touchpoint.copyWith(
        date: newDate,
        dateHistory: updatedHistory,
      );

      await supabaseService.updateTouchpoint(updatedTouchpoint);

      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(touchpointsProvider);
      ref.refresh(touchpointsBySelectedDateProvider);
      ref.refresh(touchpointsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Touchpoint rescheduled to ${DateFormat('MMM dd, yyyy').format(newDate)}',
            ),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error rescheduling touchpoint: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _showAddNoteDialog(
    BuildContext context,
    WidgetRef ref, {
    String? title,
    String? category,
    String? content,
  }) {
    final titleController = TextEditingController(text: title ?? '');
    final contentController = TextEditingController(text: content ?? '');
    String selectedCategory = category ?? 'General';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Add New Note'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Note Title *',
                      border: OutlineInputBorder(),
                      hintText: 'Enter a title for your note...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items:
                        [
                              'General',
                              'Client',
                              'Business',
                              'Personal',
                              'Ideas',
                              'Reminders',
                            ]
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                    onChanged: (value) => selectedCategory = value!,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: contentController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Note Content *',
                      border: OutlineInputBorder(),
                      hintText: 'Enter your note content here...',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  print('DEBUG: Add button pressed');
                  if (titleController.text.trim().isEmpty ||
                      contentController.text.trim().isEmpty) {
                    print('DEBUG: Form validation failed - empty fields');
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Please fill in both title and content (marked with *)',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  print(
                    'DEBUG: Creating note with title: ${titleController.text}',
                  );
                  final note = DiaryNote(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleController.text.trim(),
                    content: contentController.text.trim(),
                    category: selectedCategory,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  print('DEBUG: About to add note to provider');
                  await ref.read(diaryNotesProvider.notifier).addNote(note);
                  print('DEBUG: Note added to provider');
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Note added successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('Add'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showQuickNoteDialog(BuildContext context, WidgetRef ref) {
    final contentController = TextEditingController();
    String selectedCategory = 'Quick';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quick Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                'Quick',
                'Reminder',
                'Idea',
                'Client',
                'Business',
              ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (value) => selectedCategory = value!,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Note Content',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (contentController.text.isEmpty) return;
              final now = DateTime.now();
              final note = DiaryNote(
                id: now.millisecondsSinceEpoch.toString(),
                title:
                    'Quick Note - ${now.hour}:${now.minute.toString().padLeft(2, '0')}',
                content: contentController.text,
                category: selectedCategory,
                createdAt: now,
              );
              await ref.read(diaryNotesProvider.notifier).addNote(note);
              Navigator.pop(context); // only pop once (fixed double-pop)
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTodaySummary(BuildContext context, WidgetRef ref) {
    final schedule = ref.read(dailyScheduleProvider);
    if (schedule == null) return;

    // Get database tasks for today
    final tasksAsync = ref.read(tasksBySelectedDateProvider);
    final todayTasks = tasksAsync.when(
      data: (tasks) => tasks,
      loading: () => <Task>[],
      error: (_, __) => <Task>[],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Today's Summary"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Date: ${DateFormat('EEEE, MMMM d, y').format(schedule.date)}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Daily Planner Tasks:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('  Total: ${schedule.totalTasks ?? 0}'),
            Text('  Completed: ${schedule.completedTasks ?? 0}'),
            Text(
              '  Pending: ${(schedule.totalTasks ?? 0) - (schedule.completedTasks ?? 0)}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Database Tasks:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('  Total: ${todayTasks.length}'),
            Text(
              '  Completed: ${todayTasks.where((t) => t.status == TaskStatus.completed).length}',
            ),
            Text(
              '  Pending: ${todayTasks.where((t) => t.status == TaskStatus.pending).length}',
            ),
            const SizedBox(height: 8),
            const Text(
              'Overall Summary:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('  Total Tasks: ${todayTasks.length}'),
            Text(
              '  Total Completed: ${todayTasks.where((t) => t.status == TaskStatus.completed).length}',
            ),
            Text(
              '  Total Pending: ${todayTasks.where((t) => t.status == TaskStatus.pending).length}',
            ),
            if (schedule.dailyNotes?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              const Text(
                'Daily Notes:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(schedule.dailyNotes!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _clearCompletedTasks(WidgetRef ref) async {
    final schedule = ref.read(dailyScheduleProvider);
    if (schedule == null) return;

    // Get completed tasks that will be cleared
    final completedTasks = schedule.tasks.where((t) => t.isCompleted).toList();
    final pendingTasks = schedule.tasks.where((t) => !t.isCompleted).toList();

    // Add completed tasks to recycle bin before clearing
    if (completedTasks.isNotEmpty) {
      final recycleBinService = RecycleBinService();
      final today = DateTime.now();

      for (final task in completedTasks) {
        try {
          // Check if task is due today (important)
          final taskDueDate = task.dueDate;
          final isImportant =
              taskDueDate != null &&
              DateTime(taskDueDate.year, taskDueDate.month, taskDueDate.day) ==
                  DateTime(today.year, today.month, today.day);

          // Add to recycle bin
          await recycleBinService.addToRecycleBin(
            itemId: task.id,
            itemType: 'task',
            itemName: task.title,
            itemData: {
              'title': task.title,
              'notes': task.notes,
              'dueDate': task.dueDate?.toIso8601String(),
              'priority': task.priority.name,
              'isCompleted': task.isCompleted,
              'time': task.time,
              'category': task.category,
              'carriedForward': task.carriedForward,
              // Preserve the Daily Planner date explicitly for restore
              'taskDate': schedule.date.toIso8601String().split('T')[0],
            },
            clientId:
                null, // Tasks don't have clientId in the current structure
            isImportant: isImportant,
          );

          print('DEBUG: Added completed task "${task.title}" to recycle bin');
        } catch (e) {
          print('ERROR: Failed to add task "${task.title}" to recycle bin: $e');
        }
      }
    }

    // Update the schedule to remove completed tasks
    final updated = schedule.copyWith(
      tasks: pendingTasks,
      totalTasks: pendingTasks.length,
      completedTasks: 0,
    );
    ref.read(dailyScheduleProvider.notifier).setSchedule(updated);

    // Force save the updated schedule
    final dailyTaskService = DailyTaskService();
    dailyTaskService.saveDailyTasks(pendingTasks, schedule.date);

    // Check if widget is still mounted before refreshing
    if (mounted) {
      // Trigger refresh of overview data
      _refreshOverviewData(ref);
    }

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cleared ${completedTasks.length} completed tasks and added to recycle bin',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  /* --------------------------- Notes utilities -------------------------- */

  Widget _buildEmptyNotesState(WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.notes, size: 64, color: warningOrange),
          ),
          const SizedBox(height: 24),
          const Text(
            'No notes yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: deepBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const Text(
            'Start capturing your thoughts and ideas',
            style: TextStyle(fontSize: 16, color: subtleGrey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddNoteDialog(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Add First Note'),
            style: ElevatedButton.styleFrom(
              backgroundColor: warningOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList(List<DiaryNote> notes, WidgetRef ref) {
    return Column(children: notes.map((n) => _buildNoteCard(n, ref)).toList());
  }

  Widget _buildNoteCard(DiaryNote note, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _getNoteCategoryColor(
                      note.category,
                    ).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getNoteCategoryIcon(note.category),
                    color: _getNoteCategoryColor(note.category),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                      Text(
                        note.category,
                        style: const TextStyle(
                          fontSize: 12,
                          color: subtleGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (note.isImportant == true)
                      const Icon(Icons.star, color: warningOrange, size: 20),
                    const SizedBox(width: 8),
                    // Edit icon
                    IconButton(
                      onPressed: () => _showEditNoteDialog(context, note, ref),
                      icon: const Icon(
                        Icons.edit,
                        color: primaryGold,
                        size: 20,
                      ),
                      tooltip: 'Edit Note',
                      style: IconButton.styleFrom(
                        backgroundColor: primaryGold.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Delete icon
                    IconButton(
                      onPressed: () async {
                        // Show confirmation dialog
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Note'),
                            content: Text(
                              'Are you sure you want to delete "${note.title}"?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true && mounted) {
                          try {
                            await ref
                                .read(diaryNotesProvider.notifier)
                                .deleteNote(note.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Note "${note.title}" moved to recycle bin',
                                  ),
                                  backgroundColor: Colors.green,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error deleting note: $e'),
                                  backgroundColor: Colors.red,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            }
                          }
                        }
                      },
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                        size: 20,
                      ),
                      tooltip: 'Delete Note',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              note.content,
              style: const TextStyle(fontSize: 16, color: subtleGrey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: subtleGrey.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMM d, y • h:mm a').format(note.createdAt),
                  style: TextStyle(
                    fontSize: 12,
                    color: subtleGrey.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNoteDialog(
    BuildContext context,
    DiaryNote note,
    WidgetRef ref,
  ) {
    final titleController = TextEditingController(text: note.title);
    final contentController = TextEditingController(text: note.content);
    String selectedCategory = note.category;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Note'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Note Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items:
                    [
                          'General',
                          'Client',
                          'Business',
                          'Personal',
                          'Ideas',
                          'Reminders',
                        ]
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                onChanged: (value) => selectedCategory = value!,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Note Content',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isEmpty ||
                  contentController.text.isEmpty)
                return;
              final updated = note.copyWith(
                title: titleController.text,
                content: contentController.text,
                category: selectedCategory,
                updatedAt: DateTime.now(),
              );
              ref.read(diaryNotesProvider.notifier).updateNote(updated);
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Color _getNoteCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'client':
        return successGreen;
      case 'business':
        return deepBlue;
      case 'personal':
        return premiumPurple;
      case 'ideas':
        return warningOrange;
      case 'reminders':
        return dangerRed;
      case 'quick':
        return primaryGold;
      default:
        return subtleGrey;
    }
  }

  IconData _getNoteCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'client':
        return Icons.person;
      case 'business':
        return Icons.business;
      case 'personal':
        return Icons.person_pin;
      case 'ideas':
        return Icons.lightbulb;
      case 'reminders':
        return Icons.alarm;
      case 'quick':
        return Icons.flash_on;
      default:
        return Icons.note;
    }
  }

  Widget _buildExampleScheduleItem(String title, String time, String priority) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: softWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: subtleGrey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: warningOrange,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: deepBlue,
              ),
            ),
          ),
          Text(
            time,
            style: const TextStyle(
              fontSize: 12,
              color: subtleGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              priority,
              style: const TextStyle(
                fontSize: 10,
                color: warningOrange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /* --------------------------- Notification Actions -------------------------- */

  void _sendBirthdayWishes(Client client) {
    // Navigate to the birthday messaging screen
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            BirthdayMessagingScreen(client: client, isToday: true),
      ),
    );
  }

  void _contactNonInvestingClients(List<Client> clients) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('💡 Investment Opportunities'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${clients.length} client${clients.length > 1 ? 's' : ''} haven\'t started investing yet:',
            ),
            const SizedBox(height: 8),
            ...clients.take(5).map((client) => Text('• ${client.name}')),
            if (clients.length > 5) Text('... and ${clients.length - 5} more'),
            const SizedBox(height: 16),
            const Text('Action Plan:'),
            const SizedBox(height: 4),
            const Text('• Schedule introductory calls'),
            const Text('• Explain investment benefits'),
            const Text('• Create personalized plans'),
            const Text('• Follow up regularly'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddNoteDialog(
                context,
                ref,
                title: 'Investment Outreach Plan',
                category: 'Business',
                content:
                    'Planned outreach to ${clients.length} non-investing clients. Focus on education and personalized planning.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _reviewClientGoal(Client client, Goal goal) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('🎯 Goal Review: ${goal.type.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client: ${client.name}'),
            const SizedBox(height: 8),
            Text('Goal: ${goal.name}'),
            Text(
              'Target Amount: ₹${goal.targetAmount?.toStringAsFixed(0) ?? 'N/A'}',
            ),
            Text('Target Date: ${goal.targetDate}'),
            const SizedBox(height: 16),
            const Text('Review Points:'),
            const SizedBox(height: 4),
            const Text('• Current progress'),
            const Text('• Timeline adjustments'),
            const Text('• Strategy optimization'),
            const Text('• Client motivation'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddNoteDialog(
                context,
                ref,
                title: 'Goal Review - ${client.name}',
                category: 'Client',
                content:
                    'Reviewed ${goal.type.name} goal. Discussed progress and next steps.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: successGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _celebrateClientGrowth(Client client, double growthPercentage) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '🚀 Portfolio Growth: ${growthPercentage.toStringAsFixed(1)}%',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Client: ${client.name}'),
            const SizedBox(height: 8),
            Text('Growth: +${growthPercentage.toStringAsFixed(1)}%'),
            const SizedBox(height: 16),
            const Text('Celebration Ideas:'),
            const SizedBox(height: 4),
            const Text('• Send congratulations message'),
            const Text('• Review strategy success'),
            const Text('• Plan next milestones'),
            const Text('• Share success story'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddNoteDialog(
                context,
                ref,
                title: 'Growth Celebration - ${client.name}',
                category: 'Client',
                content:
                    'Celebrated ${growthPercentage.toStringAsFixed(1)}% portfolio growth. Discussed strategy success and next steps.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: successGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _showDailyMotivation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('🌟 Daily Motivation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Remember why you do what you do:'),
            const SizedBox(height: 16),
            const Text('• Every client interaction matters'),
            const Text('• You\'re helping people secure their future'),
            const Text('• Small steps lead to big changes'),
            const Text('• Stay positive and persistent'),
            const SizedBox(height: 16),
            const Text('Today\'s Focus:'),
            const Text('• Connect with at least one client'),
            const Text('• Learn something new'),
            const Text('• Take care of yourself'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showAddNoteDialog(
                context,
                ref,
                title: 'Daily Motivation',
                category: 'Personal',
                content:
                    'Reflected on daily motivation. Focused on positive impact and personal growth.',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: premiumPurple,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  /* --------------------------- Profile Picture Methods -------------------------- */

  Widget _buildProfilePicture() {
    return Consumer(
      builder: (context, ref, child) {
        final profileImage = ref.watch(profileImageProvider);
        if (profileImage != null) {
          return ClipOval(
            child: Image.network(
              profileImage,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.person,
                  size: 32,
                  color: Color(0xFFD4AF37),
                );
              },
            ),
          );
        }
        return const Icon(Icons.person, size: 32, color: Color(0xFFD4AF37));
      },
    );
  }

  void _showProfilePictureDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Profile Picture'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () async {
                Navigator.of(context).pop();
                final image = await PhotoPickerService.pickImageFromCamera();
                if (image != null) {
                  await _updateProfilePicture(XFile(image.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.of(context).pop();
                final image = await PhotoPickerService.pickImageFromGallery();
                if (image != null) {
                  await _updateProfilePicture(XFile(image.path));
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text('Choose from Files'),
              onTap: () async {
                Navigator.of(context).pop();
                final bytes = await PhotoPickerService.pickImageFromFile();
                if (bytes != null) {
                  // Convert bytes to XFile for consistency
                  final tempFile = File(
                    '${Directory.systemTemp.path}/temp_profile.jpg',
                  );
                  await tempFile.writeAsBytes(bytes);
                  final xFile = XFile(tempFile.path);
                  await _updateProfilePicture(xFile);
                }
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings, color: primaryGold),
              title: const Text('MFD Profile Setup'),
              subtitle: const Text('Complete your MFD profile'),
              onTap: () {
                Navigator.of(context).pop();
                context.go('/mfd-profile-setup');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  /* --------------------------- Touchpoints Integration -------------------------- */

  Widget _buildTouchpointsSection(WidgetRef ref) {
    // Use the new date-scoped provider instead of manual filtering
    final touchpointsAsync = ref.watch(touchpointsBySelectedDateProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    return touchpointsAsync.when(
      data: (touchpoints) {
        if (touchpoints.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Text(
              '${_getDateDisplayText(selectedDate)} Touchpoints',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
            const SizedBox(height: 16),
            ...touchpoints.map((touchpoint) {
              // Get client from the clients provider
              final clientsAsync = ref.watch(clientsProvider);
              final client = clientsAsync.maybeWhen(
                data: (clients) => clients.firstWhere(
                  (c) => c.id == touchpoint.clientId,
                  orElse: () => Client(
                    id: 'unknown',
                    name: 'Unknown Client',
                    age: 0,
                    riskProfile: 'Unknown',
                    netWorthHistory: [],
                    events: [],
                    tasks: [],
                  ),
                ),
                orElse: () => Client(
                  id: 'unknown',
                  name: 'Unknown Client',
                  age: 0,
                  riskProfile: 'Unknown',
                  netWorthHistory: [],
                  events: [],
                  tasks: [],
                ),
              );

              return GestureDetector(
                onTap: () => _showAllTouchpointsDialog(context, ref),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getTouchpointColor(
                        touchpoint.type,
                      ).withOpacity(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _getTouchpointColor(
                          touchpoint.type,
                        ).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getTouchpointColor(
                            touchpoint.type,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _getTouchpointIcon(touchpoint.type),
                          color: _getTouchpointColor(touchpoint.type),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              touchpoint.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: deepBlue,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _buildTouchpointDateAndTime(touchpoint, client.name, context),
                              style: TextStyle(fontSize: 14, color: subtleGrey),
                            ),
                            if (touchpoint.notes != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                touchpoint.notes!,
                                style: TextStyle(fontSize: 12, color: subtleGrey),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getTouchpointStatusColor(
                            touchpoint.status,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _getTouchpointStatusName(touchpoint.status),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _getTouchpointStatusColor(touchpoint.status),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Color _getTouchpointColor(String channel) {
    switch (channel.toLowerCase()) {
      case 'meeting':
        return successGreen;
      case 'call':
        return primaryGold;
      case 'email':
        return deepBlue;
      case 'whatsapp':
      case 'other':
        return premiumPurple;
      case 'birthday':
        return subtleGrey;
      default:
        return subtleGrey;
    }
  }

  IconData _getTouchpointIcon(String channel) {
    switch (channel.toLowerCase()) {
      case 'meeting':
        return Icons.people;
      case 'call':
        return Icons.phone;
      case 'email':
        return Icons.email;
      case 'whatsapp':
      case 'other':
        return Icons.chat;
      case 'birthday':
        return Icons.cake;
      default:
        return Icons.more_horiz;
    }
  }

  // Removed _getTouchpointTypeName method - now using channel directly

  Color _getTouchpointStatusColor(TouchpointStatus? status) {
    switch (status) {
      case TouchpointStatus.scheduled:
        return warningOrange;
      case TouchpointStatus.completed:
        return successGreen;
      case TouchpointStatus.cancelled:
        return dangerRed;
      default:
        return subtleGrey;
    }
  }

  bool _isCompletedTask(TaskStatus status) {
    return status == TaskStatus.completed;
  }

  Widget _buildTaskScheduleCard(
    Task task,
    WidgetRef ref,
    List<Client> clients,
  ) {
    // Use isCompleted field directly (consistent with Daily Planner)
    final isCompleted = task.isCompleted ?? _isCompletedTask(task.status);
    final clientName = task.clientName ?? 'No Client';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? Colors.grey.shade300
              : premiumPurple.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: isCompleted
                ? Colors.grey.shade200.withOpacity(0.5)
                : premiumPurple.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Radio button for marking complete - uses shared completion logic
          GestureDetector(
            onTap: () async {
              try {
                // Toggle completion - never deletes, only updates state
                final newIsCompleted = !isCompleted;
                final now = newIsCompleted ? DateTime.now() : null;

                // CRITICAL: These tasks come from dailyScheduleProvider (daily_tasks table)
                // Update via dailyScheduleProvider.notifier, not supabaseDataService.updateTask
                final currentSchedule = ref.read(dailyScheduleProvider);
                if (currentSchedule != null) {
                  final taskIndex = currentSchedule.tasks.indexWhere(
                    (t) => t.id == task.id,
                  );
                  if (taskIndex != -1) {
                    final dailyTask = currentSchedule.tasks[taskIndex];
                    final updatedDailyTask = dailyTask.copyWith(
                      isCompleted: newIsCompleted,
                    );

                    // Update the daily schedule provider (this handles database update to daily_tasks)
                    ref
                        .read(dailyScheduleProvider.notifier)
                        .updateTask(updatedDailyTask);
                  } else {
                    // Fallback: Task not in daily schedule, might be from old tasks table
                    // But since we're using dailyScheduleProvider now, this shouldn't happen
                    throw Exception('Task not found in daily schedule');
                  }
                } else {
                  throw Exception('Daily schedule not loaded');
                }

                // Do not invalidate schedule provider here; we just updated it for instant UI
                // Keeping providers intact avoids flicker/null state

                // Also sync with daily planner
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isCompleted
                            ? 'Task marked as pending'
                            : 'Task completed!',
                      ),
                      backgroundColor: successGreen,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating task: $e')),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? successGreen.withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: isCompleted ? successGreen : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? successGreen : Colors.grey.shade400,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: GestureDetector(
              onTap: () {
                // Tap on task card content to edit - matching touchpoint behavior
                // Find the actual DailyTask to pass to edit dialog
                final schedule = ref.read(dailyScheduleProvider);
                if (schedule != null) {
                  final taskIndex = schedule.tasks.indexWhere(
                    (t) => t.id == task.id,
                  );
                  if (taskIndex != -1) {
                    final dailyTask = schedule.tasks[taskIndex];
                    _showEditTaskDialog(context, dailyTask, ref);
                  } else {
                    // Fallback to Task if not found in daily schedule
                    _showEditTaskDialog(context, task, ref);
                  }
                } else {
                  // Fallback to Task if schedule not loaded
                  _showEditTaskDialog(context, task, ref);
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isCompleted ? Colors.grey.shade600 : deepBlue,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${clientName} • Due: ${task.dueDate}',
                    style: TextStyle(
                      fontSize: 14,
                      color: isCompleted ? Colors.grey.shade500 : subtleGrey,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Revert Date Button - only for incomplete tasks
              if (!isCompleted)
                Builder(
                  builder: (context) {
                    // Get the actual DailyTask to check date_history
                    final schedule = ref.read(dailyScheduleProvider);
                    DailyTask? dailyTaskMatch;
                    if (schedule != null) {
                      final idx = schedule.tasks.indexWhere(
                        (t) => t.id == task.id,
                      );
                      if (idx != -1) dailyTaskMatch = schedule.tasks[idx];
                    }
                    
                    // Get date_history from cache, DailyTask, or Task
                    DateTime? currentDate = task.dueDate != null 
                        ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
                        : dailyTaskMatch?.dueDate;
                    
                    // Load date_history from cache (async, but we'll show button based on cached data)
                    return FutureBuilder<List<Map<String, dynamic>>?>(
                      future: DateHistoryCache.loadDateHistory(task.id),
                      builder: (context, snapshot) {
                        List<Map<String, dynamic>>? dateHistory = 
                            snapshot.data ?? 
                            dailyTaskMatch?.dateHistory ?? 
                            task.dateHistory;
                        
                        print('DEBUG: Task ${task.id} - dateHistory: $dateHistory, currentDate: $currentDate');
                        final canRevert = DateHistoryService.canRevert(dateHistory, currentDate);
                        print('DEBUG: Task ${task.id} - canRevert: $canRevert');
                        
                        return RevertDateButton(
                          dateHistory: dateHistory,
                          currentDate: currentDate,
                          onPressed: () {
                            // Find matching DailyTask from schedule for revert
                            if (dailyTaskMatch != null) {
                              _revertDailyTaskDate(dailyTaskMatch, ref);
                            } else {
                              // Fallback to Task revert
                              _revertTaskDate(task, ref);
                            }
                          },
                          isEnabled: true,
                        );
                      },
                    );
                  },
                ),
              const SizedBox(width: 8),
              // Carry Forward button - only for incomplete tasks
              if (!isCompleted)
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: () {
                    // Find matching DailyTask from schedule for instant UI update
                    final schedule = ref.read(dailyScheduleProvider);
                    DailyTask? match;
                    if (schedule != null) {
                      final idx = schedule.tasks.indexWhere(
                        (t) => t.id == task.id,
                      );
                      if (idx != -1) match = schedule.tasks[idx];
                    }
                    if (match != null) {
                      _carryForwardDailyTask(match, ref);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Task not found in daily schedule'),
                        ),
                      );
                    }
                  },
                  tooltip: 'Carry Forward to Tomorrow',
                  type: ActionButtonType.forward,
                ),
              ConsistentActionButton(
                icon: Icons.calendar_today,
                onPressed: () => _rescheduleTask(task, ref),
                tooltip: 'Reschedule Task',
                type: ActionButtonType.calendar,
              ),
              ConsistentActionButton(
                icon: Icons.edit,
                onPressed: () => _showEditTaskDialog(context, task, ref),
                tooltip: 'Edit Task',
                type: ActionButtonType.edit,
              ),
              ConsistentActionButton(
                icon: Icons.delete_outline,
                onPressed: () {
                  // Prefer deleting as DailyTask so UI updates instantly in accordion
                  final schedule = ref.read(dailyScheduleProvider);
                  DailyTask? match;
                  if (schedule != null) {
                    final idx = schedule.tasks.indexWhere(
                      (t) => t.id == task.id,
                    );
                    if (idx != -1) match = schedule.tasks[idx];
                  }
                  if (match != null) {
                    _deleteTask(match, ref);
                  } else {
                    // Fallback to tasks table deletion
                    _showDeleteTaskConfirmation(context, task, ref);
                  }
                },
                tooltip: 'Delete Task',
                type: ActionButtonType.delete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _editTaskDate(Task task, WidgetRef ref) {
    // TODO: Implement edit task dialog
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Edit task - Coming soon')));
  }

  void _rescheduleTaskDate(Task task, WidgetRef ref) {
    // TODO: Implement reschedule task dialog
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reschedule task - Coming soon')),
    );
  }

  void _showDeleteTaskConfirmation(
    BuildContext context,
    Task task,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete this task: "${task.title}"?\n\nThis will move it to the Recycle Bin where it can be restored.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final recycleBinService = RecycleBinService();

                await recycleBinService.addToRecycleBin(
                  itemId: task.id,
                  itemType: 'task',
                  itemName: task.title,
                  itemData: task.toJson(),
                  clientId: null,
                  isImportant: false,
                );

                await ref.read(supabaseDataServiceProvider).deleteTask(task.id);
                ref.invalidate(tasksBySelectedDateProvider);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Task moved to Recycle Bin')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting task: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _getTouchpointStatusName(TouchpointStatus? status) {
    switch (status) {
      case TouchpointStatus.scheduled:
        return 'Scheduled';
      case TouchpointStatus.completed:
        return 'Completed';
      case TouchpointStatus.cancelled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  void _showAllTouchpointsDialog(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final touchpointsAsync = ref.watch(touchpointsBySelectedDateProvider);
    final clientsAsync = ref.watch(clientsProvider);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isToday(selectedDate) 
                        ? 'Today Touchpoints'
                        : 'Touchpoints - ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: deepBlue,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: touchpointsAsync.when(
                  data: (touchpoints) {
                    final clients = clientsAsync.maybeWhen(
                      data: (clientsList) => clientsList,
                      orElse: () => <Client>[],
                    );

                    // Split touchpoints into TODO and DONE
                    final todoTouchpoints = touchpoints
                        .where((tp) => tp.status != TouchpointStatus.completed)
                        .toList();
                    final doneTouchpoints = touchpoints
                        .where((tp) => tp.status == TouchpointStatus.completed)
                        .toList();

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // TODO Section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: warningOrange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: warningOrange.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.radio_button_unchecked,
                                      color: warningOrange,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'TODO (${todoTouchpoints.length})',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: warningOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: todoTouchpoints.isEmpty
                                    ? Center(
                                        child: Text(
                                          'No pending touchpoints',
                                          style: TextStyle(
                                            color: subtleGrey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        child: Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children: todoTouchpoints.map((touchpoint) {
                                            final client = clients.firstWhere(
                                              (c) => c.id == touchpoint.clientId,
                                              orElse: () => Client(
                                                id: 'unknown',
                                                name: 'Unknown',
                                                age: 0,
                                                riskProfile: 'Unknown',
                                                netWorthHistory: [],
                                                events: [],
                                                tasks: [],
                                              ),
                                            );
                                            return _buildTouchpointSquareBox(
                                              context,
                                              touchpoint,
                                              client,
                                              ref,
                                            );
                                          }).toList(),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 24),
                        // DONE Section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: successGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: successGreen.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: successGreen,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'DONE (${doneTouchpoints.length})',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: successGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: doneTouchpoints.isEmpty
                                    ? Center(
                                        child: Text(
                                          'No completed touchpoints',
                                          style: TextStyle(
                                            color: subtleGrey,
                                            fontSize: 14,
                                          ),
                                        ),
                                      )
                                    : SingleChildScrollView(
                                        child: Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          children: doneTouchpoints.map((touchpoint) {
                                            final client = clients.firstWhere(
                                              (c) => c.id == touchpoint.clientId,
                                              orElse: () => Client(
                                                id: 'unknown',
                                                name: 'Unknown',
                                                age: 0,
                                                riskProfile: 'Unknown',
                                                netWorthHistory: [],
                                                events: [],
                                                tasks: [],
                                              ),
                                            );
                                            return _buildTouchpointSquareBox(
                                              context,
                                              touchpoint,
                                              client,
                                              ref,
                                            );
                                          }).toList(),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Text(
                      'Error loading touchpoints: $error',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTouchpointSquareBox(
    BuildContext context,
    Touchpoint touchpoint,
    Client client,
    WidgetRef ref,
  ) {
    final isCompleted = touchpoint.status == TouchpointStatus.completed;
    final color = _getTouchpointColor(touchpoint.type);
    final icon = _getTouchpointIcon(touchpoint.type);

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _showEditTouchpointDialog(touchpoint, ref);
      },
      child: Container(
        width: 120,
        height: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCompleted
              ? Colors.grey.shade50
              : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted
                ? Colors.grey.shade300
                : color.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Touchpoint Title First (Prominent) - Centered at Top
            Text(
              touchpoint.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isCompleted ? Colors.grey.shade600 : deepBlue,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Time info (Middle) - Since no amount
            Text(
              touchpoint.isAllDay 
                  ? 'All Day'
                  : (touchpoint.time != null && touchpoint.time!.isNotEmpty
                      ? _formatTimeFromString(touchpoint.time!, context)
                      : DateFormat('HH:mm').format(touchpoint.date)),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isCompleted ? Colors.grey.shade500 : primaryGold,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            // Client Name at Bottom
            Text(
              client.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isCompleted ? Colors.grey.shade500 : subtleGrey,
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.p0:
        return dangerRed;
      case TaskPriority.p1:
        return warningOrange;
      case TaskPriority.p2:
        return successGreen;
    }
  }

  /* --------------------------- Priority Daily Tasks Methods -------------------------- */

  Widget _buildPriorityDailyTasks(List<DailyTask> tasks, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.task_alt, color: Colors.orange.shade600, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Priority Daily Tasks',
                        style: TextStyle(
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tasks.length} high priority tasks from Today\'s Schedule',
                        style: TextStyle(
                          color: Colors.orange.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...tasks.map((task) => _buildPriorityDailyTaskItem(task, ref)),
        ],
      ),
    );
  }

  /* --------------------------- Persistent Priority Tasks Methods -------------------------- */

  Widget _buildPersistentPriorityTasks(
    List<PriorityTask> tasks,
    WidgetRef ref,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade200, width: 1),
            ),
            child: Row(
              children: [
                Icon(Icons.star, color: Colors.purple.shade600, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Persistent Priority Tasks',
                        style: TextStyle(
                          color: Colors.purple.shade800,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tasks.length} high priority tasks stored permanently',
                        style: TextStyle(
                          color: Colors.purple.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...tasks.map((task) => _buildPersistentPriorityTaskItem(task, ref)),
        ],
      ),
    );
  }

  Widget _buildPersistentPriorityTaskItem(PriorityTask task, WidgetRef ref) {
    final isCompleted = task.status == PriorityTaskStatus.completed;
    final isOverdue = task.status == PriorityTaskStatus.overdue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCompleted
              ? Colors.grey.shade300
              : isOverdue
              ? Colors.red.shade200
              : task.priority == TaskPriority.p0
              ? Colors.red.shade200
              : task.priority == TaskPriority.p1
              ? Colors.orange.shade200
              : Colors.blue.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Priority indicator
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: task.priority == TaskPriority.p0
                  ? Colors.red
                  : task.priority == TaskPriority.p1
                  ? Colors.orange
                  : Colors.blue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),

          // Task content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isCompleted
                              ? Colors.grey.shade600
                              : Colors.grey.shade800,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: task.priority == TaskPriority.p0
                            ? Colors.red.shade100
                            : task.priority == TaskPriority.p1
                            ? Colors.orange.shade100
                            : Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task.priority.name.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: task.priority == TaskPriority.p0
                              ? Colors.red.shade700
                              : task.priority == TaskPriority.p1
                              ? Colors.orange.shade700
                              : Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),

                if (task.description != null &&
                    task.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    task.description!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                if (task.dueDate != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: isOverdue
                            ? Colors.red.shade600
                            : Colors.grey.shade500,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Due: ${DateFormat('MMM d, y').format(task.dueDate!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isOverdue
                              ? Colors.red.shade600
                              : Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],

                if (task.clientName != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.person, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 8),
                      Text(
                        'Client: ${task.clientName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Action buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Toggle completion
              IconButton(
                onPressed: () => _togglePriorityTaskCompletion(task, ref),
                icon: Icon(
                  isCompleted
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isCompleted
                      ? Colors.green.shade600
                      : Colors.grey.shade400,
                ),
                tooltip: isCompleted ? 'Mark as pending' : 'Mark as completed',
              ),

              // Delete button
              IconButton(
                onPressed: () => _deletePriorityTask(task, ref),
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400),
                tooltip: 'Delete priority task',
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _togglePriorityTaskCompletion(PriorityTask task, WidgetRef ref) async {
    try {
      final newStatus = task.status == PriorityTaskStatus.completed
          ? PriorityTaskStatus.pending
          : PriorityTaskStatus.completed;

      final updatedTask = task.copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      final supabaseService = SupabaseDataService();
      await supabaseService.updatePriorityTask(updatedTask);

      // Refresh all data with comprehensive refresh (same as broker diary entry)
      ref.invalidate(priorityTasksProvider);
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(clientsProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(remindersProvider);
      ref.invalidate(remindersBySelectedDateProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Task ${newStatus == PriorityTaskStatus.completed ? 'completed' : 'marked as pending'}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('ERROR: Failed to toggle priority task completion: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _deletePriorityTask(PriorityTask task, WidgetRef ref) async {
    try {
      final supabaseService = SupabaseDataService();
      await supabaseService.deletePriorityTask(task.id);

      // Refresh all data with comprehensive refresh (same as broker diary entry)
      ref.invalidate(priorityTasksProvider);
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(clientsProvider);
      ref.invalidate(dailyScheduleProvider);
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(remindersProvider);
      ref.invalidate(remindersBySelectedDateProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Priority task deleted'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('ERROR: Failed to delete priority task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  /* --------------------------- Task Management Methods -------------------------- */

  void _carryForwardDailyTask(DailyTask task, WidgetRef ref) async {
    try {
      print('DEBUG: Carrying forward task: ${task.title} (ID: ${task.id})');
      print('DEBUG: CRITICAL - Only carrying forward task with ID: ${task.id}');

      // Get the task's current due date (or use selected date from schedule context)
      final currentTaskDate = task.dueDate ?? ref.read(selectedDateProvider) ?? DateTime.now();
      final newDueDate = currentTaskDate.add(const Duration(days: 1));

      print('DEBUG: Current date: ${currentTaskDate.toIso8601String().split('T')[0]}, New date: ${newDueDate.toIso8601String().split('T')[0]}');

      // Load date history from cache first, then from task
      final cachedHistory = await DateHistoryCache.loadDateHistory(task.id);
      List<Map<String, dynamic>> updatedHistory;
      
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        updatedHistory = List.from(cachedHistory);
        print('DEBUG: Loaded date_history from cache for task ${task.id}');
      } else if (task.dateHistory != null && task.dateHistory!.isNotEmpty) {
        updatedHistory = List.from(task.dateHistory!);
        print('DEBUG: Using date_history from task ${task.id}');
      } else {
        // Initialize with current date as created
        updatedHistory = DateHistoryService.initializeHistory(currentTaskDate);
        print('DEBUG: Initialized new date_history for task ${task.id}');
      }
      
      // Add carry forward entry
      updatedHistory = DateHistoryService.addDateChange(
        updatedHistory,
        newDueDate,
        'carry_forward',
        currentTaskDate,
      );
      print('DEBUG: Updated date_history with carry_forward entry (length: ${updatedHistory.length})');
      
      // Save to cache BEFORE moving task
      await DateHistoryCache.saveDateHistory(task.id, updatedHistory);
      print('DEBUG: Saved date_history to cache for task ${task.id}');

      // CRITICAL: Move ONLY this specific task by ID
      await ref
          .read(dailyScheduleProvider.notifier)
          .moveTaskToDate(
            task.id, // CRITICAL: Only this task ID
            newDueDate,
            carriedForward: true,
            resetCompletion: true,
            dateHistory: updatedHistory, // Store in memory (won't save to DB until column exists)
          );

      print('DEBUG: Task "${task.title}" (ID: ${task.id}) carried forward to ${newDueDate.toIso8601String().split('T')[0]}');

      // CRITICAL: Only reload schedule for CURRENT date (to remove the task from view)
      // DO NOT reload the new date - user is still viewing current date
      final currentDate = ref.read(selectedDateProvider);
      if (currentDate != null) {
        // Check if current state date matches selected date
        final schedule = ref.read(dailyScheduleProvider);
        bool shouldReload = false;
        
        if (schedule == null) {
          // No schedule loaded, reload current date
          shouldReload = true;
        } else {
          // Check if schedule date matches current selected date
          final scheduleDate = schedule.date;
          final selectedDate = currentDate;
          
          // Compare dates (year, month, day only)
          if (scheduleDate.year == selectedDate.year &&
              scheduleDate.month == selectedDate.month &&
              scheduleDate.day == selectedDate.day) {
            shouldReload = true;
          }
        }
        
        if (shouldReload) {
          // Reload only the current date to remove the carried forward task
          await ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(currentDate);
        } else {
          // If state is for a different date, just invalidate
          ref.invalidate(dailyScheduleProvider);
        }
      }
      
      // Invalidate tasksBySelectedDateProvider to refresh filtered view
      ref.invalidate(tasksBySelectedDateProvider);
      
      // DO NOT reload the new date - it will load when user navigates to it
      print('DEBUG: Task removed from current date view. It will appear when you navigate to ${newDueDate.toIso8601String().split('T')[0]}');

      // Show success message with formatted date
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ Task "${task.title}" carried forward to ${DateFormat('MMM dd, yyyy').format(newDueDate)}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('ERROR: Failed to carry forward task: $e');
      print('ERROR: Stack trace: ${StackTrace.current}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to carry forward task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _carryForwardTask(Task task, WidgetRef ref) async {
    try {
      // Direct carry forward without confirmation dialog
      // Get the task's current due date and add 1 day to it
      final currentDueDate = task.dueDate != null 
          ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
          : DateTime.now();
      final newDueDate = currentDueDate.add(const Duration(days: 1));

      // Update date history for the new task
      final updatedHistory = DateHistoryService.addDateChange(
        task.dateHistory,
        newDueDate,
        'carry_forward',
        currentDueDate,
      );

      // Create a new task for the new date with the same details
      final carriedForwardTask = Task(
        id: 'task_${const Uuid().v4()}',
        title: task.title,
        dueDate: DateFormat('yyyy-MM-dd').format(newDueDate),
        status: TaskStatus.pending,
        clientName: task.clientName,
        amount: task.amount,
        remark: task.remark,
        closingDate: task.closingDate,
        businessOpportunity: task.businessOpportunity,
        priority: task.priority,
        taskSubcategory: task.taskSubcategory,
        assignedMfdUserId: task.assignedMfdUserId,
        dateHistory: updatedHistory,
      );

      // Check if widget is still mounted before using ref
      if (!mounted) return;

      // Add the new task
      await ref.read(
        addTaskProvider((task: carriedForwardTask, clientId: '')).future,
      );

      // DELETE the original task (this is a general Task, not DailyTask)
      await ref.read(deleteTaskProvider(task.id).future);

      // Immediately refresh all related providers to update UI
      ref.invalidate(tasksBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(tasksBySelectedDateProvider);
      ref.refresh(dailyScheduleProvider);

      // Show success message with formatted date
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task carried forward to ${DateFormat('MMM dd, yyyy').format(newDueDate)}!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('ERROR: Failed to carry forward task: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to carry forward task: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _rescheduleDailyTask(DailyTask task, WidgetRef ref) async {
    // Show date picker dialog - allow past dates too
    final currentTaskDate = task.dueDate ?? ref.read(selectedDateProvider) ?? DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentTaskDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Allow past dates
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      try {
        print(
          'DEBUG: Rescheduling task: ${task.title} (ID: ${task.id}) from ${currentTaskDate.toIso8601String().split('T')[0]} to ${selectedDate.toIso8601String().split('T')[0]}',
        );

        // Load date history from cache
        final cachedHistory = await DateHistoryCache.loadDateHistory(task.id);
        List<Map<String, dynamic>> baseHistory;
        if (cachedHistory != null && cachedHistory.isNotEmpty) {
          baseHistory = List.from(cachedHistory);
        } else if (task.dateHistory != null && task.dateHistory!.isNotEmpty) {
          baseHistory = List.from(task.dateHistory!);
        } else {
          baseHistory = DateHistoryService.initializeHistory(currentTaskDate);
        }
        
        // Add reschedule entry to date history
        final updatedHistory = DateHistoryService.addDateChange(
          baseHistory,
          selectedDate,
          'reschedule',
          currentTaskDate,
        );
        
        // Save to cache
        await DateHistoryCache.saveDateHistory(task.id, updatedHistory);
        print('DEBUG: Updated date_history with reschedule entry');

        // Move the task to the selected date (updates task_date in database + local state)
        await ref
            .read(dailyScheduleProvider.notifier)
            .moveTaskToDate(
              task.id,
              selectedDate,
              carriedForward: false, // Not a carry forward, it's a reschedule
              resetCompletion: true, // Reset completion status
              dateHistory: updatedHistory, // Pass date_history for revert functionality
            );

        print(
          'DEBUG: Task "${task.title}" rescheduled to ${selectedDate.toIso8601String().split('T')[0]}',
        );

        // CRITICAL: Only reload schedule for CURRENT date (to remove the task from view)
        final currentDate = ref.read(selectedDateProvider);
        if (currentDate != null) {
          // Check if current state date matches selected date
          final schedule = ref.read(dailyScheduleProvider);
          bool shouldReload = false;
          
          if (schedule == null) {
            shouldReload = true;
          } else {
            final scheduleDate = schedule.date;
            final selectedDateForView = currentDate;
            
            if (scheduleDate.year == selectedDateForView.year &&
                scheduleDate.month == selectedDateForView.month &&
                scheduleDate.day == selectedDateForView.day) {
              shouldReload = true;
            }
          }
          
          if (shouldReload) {
            await ref.read(dailyScheduleProvider.notifier).loadScheduleForDate(currentDate);
          } else {
            ref.invalidate(dailyScheduleProvider);
          }
        }
        
        // Invalidate tasksBySelectedDateProvider to refresh filtered view
        ref.invalidate(tasksBySelectedDateProvider);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Task "${task.title}" rescheduled to ${DateFormat('MMM d, y').format(selectedDate)}',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }

        // Task is now removed from current date and saved to selected date in database
        // When user switches to that date, it will load from database
      } catch (e) {
        print('ERROR: Failed to reschedule task: $e');
        print('ERROR: Stack trace: ${StackTrace.current}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to reschedule task: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _rescheduleTask(Task task, WidgetRef ref) async {
    // Find matching DailyTask from schedule first
    final schedule = ref.read(dailyScheduleProvider);
    DailyTask? dailyTaskMatch;
    if (schedule != null) {
      final idx = schedule.tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) {
        dailyTaskMatch = schedule.tasks[idx];
      }
    }

    // If we found a DailyTask, use the correct reschedule method
    if (dailyTaskMatch != null) {
      await _rescheduleDailyTask(dailyTaskMatch, ref);
      return;
    }

    // Fallback: Show date picker dialog - allow past dates too
    final currentDueDate = task.dueDate != null 
        ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
        : DateTime.now();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)), // Allow past dates
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: deepBlue,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      try {
        print('DEBUG: Rescheduling Task (fallback): ${task.title} (ID: ${task.id}) to ${selectedDate.toIso8601String().split('T')[0]}');
        
        // Load date history from cache
        final cachedHistory = await DateHistoryCache.loadDateHistory(task.id);
        List<Map<String, dynamic>> baseHistory;
        if (cachedHistory != null && cachedHistory.isNotEmpty) {
          baseHistory = List.from(cachedHistory);
        } else if (task.dateHistory != null && task.dateHistory!.isNotEmpty) {
          baseHistory = List.from(task.dateHistory!);
        } else {
          baseHistory = DateHistoryService.initializeHistory(currentDueDate);
        }
        
        // Add reschedule entry to date history
        final updatedHistory = DateHistoryService.addDateChange(
          baseHistory,
          selectedDate,
          'reschedule',
          currentDueDate,
        );
        
        // Save to cache
        await DateHistoryCache.saveDateHistory(task.id, updatedHistory);
        
        // Try to find DailyTask again after date picker
        final updatedSchedule = ref.read(dailyScheduleProvider);
        DailyTask? updatedDailyTaskMatch;
        if (updatedSchedule != null) {
          final idx = updatedSchedule.tasks.indexWhere((t) => t.id == task.id);
          if (idx != -1) {
            updatedDailyTaskMatch = updatedSchedule.tasks[idx];
          }
        }

        // If we found a DailyTask, use moveTaskToDate
        if (updatedDailyTaskMatch != null) {
          await ref
              .read(dailyScheduleProvider.notifier)
              .moveTaskToDate(
                task.id,
                selectedDate,
                carriedForward: false,
                resetCompletion: true,
                dateHistory: updatedHistory,
              );
        } else {
          // Last resort: Show error message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Task not found in daily schedule. Please refresh and try again.'),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        // Refresh data
        ref.invalidate(tasksBySelectedDateProvider);
        ref.invalidate(dailyScheduleProvider);
        ref.refresh(tasksBySelectedDateProvider);

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Task "${task.title}" rescheduled to ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        print('ERROR: Failed to reschedule task: $e');
        print('ERROR: Stack trace: ${StackTrace.current}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to reschedule task: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Widget _buildPriorityDailyTaskItem(DailyTask task, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: task.priority == TaskPriority.p0
              ? Colors.red.shade200
              : Colors.orange.shade200,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color:
                (task.priority == TaskPriority.p0 ? Colors.red : Colors.orange)
                    .withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Fixed Radio Button Implementation
          Radio<bool>(
            value: true,
            groupValue: task.isCompleted,
            onChanged: (bool? value) {
              if (value != null) {
                print('=== RADIO BUTTON TAP DETECTED ===');
                print('DEBUG: Task: ${task.title}');
                print('DEBUG: Current state: ${task.isCompleted}');

                try {
                  ref
                      .read(dailyScheduleProvider.notifier)
                      .toggleTaskCompletion(task.id);
                  print('DEBUG: Toggle method called successfully');
                } catch (e) {
                  print('ERROR: Toggle method failed: $e');
                }

                print('=== END RADIO BUTTON TAP ===');
              }
            },
            activeColor: Colors.green,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: task.priority == TaskPriority.p0
                  ? Colors.red.shade100
                  : Colors.orange.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              task.priority == TaskPriority.p0
                  ? Icons.priority_high
                  : Icons.warning,
              color: task.priority == TaskPriority.p0
                  ? Colors.red.shade600
                  : Colors.orange.shade600,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: task.priority == TaskPriority.p0
                            ? Colors.red.shade100
                            : Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task.priority == TaskPriority.p0 ? 'P0' : 'P1',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: task.priority == TaskPriority.p0
                              ? Colors.red.shade700
                              : Colors.orange.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: subtleGrey),
                    const SizedBox(width: 8),
                    Text(
                      task.time,
                      style: TextStyle(fontSize: 14, color: subtleGrey),
                    ),
                    if (task.notes?.isNotEmpty == true) ...[
                      const SizedBox(width: 16),
                      Icon(Icons.note, size: 16, color: subtleGrey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          task.notes!,
                          style: TextStyle(fontSize: 14, color: subtleGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Action buttons - different for completed vs incomplete tasks
          if (!task.isCompleted) ...[
            // All action buttons for incomplete tasks - equisized and equidistant
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: () => _carryForwardDailyTask(task, ref),
                  tooltip: 'Carry Forward to Tomorrow',
                  type: ActionButtonType.forward,
                ),
                const SizedBox(width: 8),
                ConsistentActionButton(
                  icon: Icons.calendar_today,
                  onPressed: () => _rescheduleDailyTask(task, ref),
                  tooltip: 'Reschedule Task',
                  type: ActionButtonType.calendar,
                ),
                const SizedBox(width: 8),
                ConsistentActionButton(
                  icon: Icons.edit,
                  onPressed: () => _showAddTaskDialog(context, task, ref),
                  tooltip: 'Edit Task',
                  type: ActionButtonType.edit,
                ),
                const SizedBox(width: 8),
                ConsistentActionButton(
                  icon: Icons.delete_outline,
                  onPressed: () => _deleteTask(task, ref),
                  tooltip: 'Delete Task',
                  type: ActionButtonType.delete,
                ),
              ],
            ),
          ] else ...[
            // Only delete button for completed tasks
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Completed indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: successGreen.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, size: 16, color: successGreen),
                      const SizedBox(width: 8),
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: successGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Delete button (dustbin) for completed tasks
                IconButton(
                  onPressed: () => _deleteTask(task, ref),
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                  tooltip: 'Delete Task',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _deleteTask(DailyTask task, WidgetRef ref) async {
    // Check if widget is still mounted before using ref
    if (!mounted) return;

    try {
      print(
        'DEBUG: Soft deleting Daily Task - ID: ${task.id}, Title: "${task.title}"',
      );

      // Soft delete in database (sets is_deleted = true, deleted_at = now)
      if (AppConfig.supabaseUrl.isNotEmpty &&
          AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = SupabaseDataService();
        await supabaseService.softDeleteDailyTask(task.id);
        print('DEBUG: Task "${task.title}" soft deleted in database');

        // Add to recycle bin using RecycleBinService
        final recycleBinService = RecycleBinService();
        await recycleBinService.addToRecycleBin(
          itemId: task.id,
          itemType: 'task', // Use 'task' type so it can be restored properly
          itemName: task.title,
          itemData: {
            'id': task.id,
            'title': task.title,
            'time': task.time,
            'isCompleted': task.isCompleted,
            'notes': task.notes,
            'priority': task.priority.index,
            'carriedForward': task.carriedForward ?? false,
            'taskDate': ref
                .read(selectedDateProvider)
                .toIso8601String()
                .split('T')[0], // Add task date for restoration
          },
          clientId: null, // Daily tasks don't have clientId
          isImportant:
              task.priority ==
              TaskPriority.p0, // Mark as important if high priority
        );
        print('DEBUG: Task "${task.title}" added to recycle bin');
      }

      // Delete task from local state - this ONLY removes the specific task, not all tasks
      ref.read(dailyScheduleProvider.notifier).deleteTask(task.id);

      print(
        'DEBUG: Task "${task.title}" removed from local state - remaining tasks should still be visible',
      );

      // Trigger recycle bin refresh so the deleted task appears there
      if (mounted) {
        final container = ProviderScope.containerOf(context, listen: false);
        container.read(recycleBinRefreshProvider.notifier).state++;
      }

      // Show confirmation snackbar
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Task "${task.title}" moved to recycle bin'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Undo',
              textColor: Colors.white,
              onPressed: () async {
                // Restore task from recycle bin
                try {
                  final supabaseService = SupabaseDataService();
                  await supabaseService.restoreDailyTask(task.id);

                  // Reload schedule to show restored task
                  final selectedDate = ref.read(selectedDateProvider);
                  await ref
                      .read(dailyScheduleProvider.notifier)
                      .loadScheduleForDate(selectedDate);

                  if (mounted) {
                    // Trigger recycle bin refresh
                    final providerContainer = ProviderScope.containerOf(
                      context,
                      listen: false,
                    );
                    providerContainer
                        .read(recycleBinRefreshProvider.notifier)
                        .state++;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Task "${task.title}" restored'),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                } catch (e) {
                  print('ERROR: Failed to undo delete: $e');
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to restore task: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      print('ERROR: Failed to delete task "${task.title}": $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /* --------------------------- Enhanced Today's Schedule Methods -------------------------- */

  Widget _buildOverviewCardsLoading() {
    return Row(
      children: [
        Expanded(child: _buildLoadingCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildLoadingCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildLoadingCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildLoadingCard()),
        const SizedBox(width: 12),
        Expanded(child: _buildLoadingCard()),
      ],
    );
  }

  Widget _buildOverviewCardsError(dynamic error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Text(
        'Error loading tasks: $error',
        style: TextStyle(color: Colors.red.shade700),
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(16),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildTodayOverviewCards(
    List<Task> tasks,
    List<Reminder> reminders,
    List<Touchpoint> touchpoints,
    List<Client> birthdays,
    List<EBU> ebuEntries,
    List<NCA> ncaEntries,
    DailySchedule? dailySchedule,
  ) {
    // Count ALL tasks from daily schedule for "Tasks Today" card (complete + incomplete)
    final dailyTasks = dailySchedule?.tasks ?? [];
    final activeTasks = dailyTasks.map((dailyTask) {
      // For overdue testing, let's set yesterday's date for task "ggg"
      String dueDate;
      if (dailyTask.title.toLowerCase() == 'ggg') {
        // Set ggg to yesterday's date for testing
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        dueDate = DateFormat('yyyy-MM-dd').format(yesterday);
      } else if (dailyTask.dueDate != null) {
        dueDate = DateFormat('yyyy-MM-dd').format(dailyTask.dueDate!);
      } else {
        dueDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
      }

      return Task(
        id: dailyTask.id,
        title: dailyTask.title,
        dueDate: dueDate,
        status: dailyTask.isCompleted
            ? TaskStatus.completed
            : TaskStatus.pending,
        clientName: null,
        amount: null,
        remark: dailyTask.notes,
        closingDate: null,
        businessOpportunity: null,
        priority: dailyTask.priority,
        taskSubcategory: null,
        assignedMfdUserId: null,
      );
    }).toList();

    // Check for overdue tasks
    final today = DateTime.now();
    final overdueTasks = activeTasks.where((task) {
      if (task.status == TaskStatus.completed) return false;
      final taskDate = DateTime.tryParse(task.dueDate);
      if (taskDate == null) return false;
      return taskDate.isBefore(DateTime(today.year, today.month, today.day));
    }).toList();

    // Determine display text based on overdue status
    String taskCountText;
    if (overdueTasks.isNotEmpty) {
      taskCountText = '${activeTasks.length} (${overdueTasks.length} overdue)';
    } else {
      taskCountText = '${activeTasks.length}';
    }

    return Row(
      children: [
        Expanded(
          child: _buildOverviewCard(
            'Business Opportunities',
            ebuEntries.length.toString(),
            Icons.analytics,
            primaryGold,
            () => _showAllEBUDialog(context, ebuEntries, ref),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildOverviewCard(
            'Touchpoints',
            touchpoints.length.toString(),
            Icons.handshake,
            successGreen,
            () => _showTouchpointsList(context, touchpoints, ref),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildOverviewCard(
            'Today\'s Birthdays',
            birthdays.length.toString(),
            Icons.cake,
            warningOrange,
            () => _showBirthdayActions(context, birthdays, ref),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildOverviewCard(
            'Tasks Today',
            taskCountText,
            Icons.task_alt,
            premiumPurple,
            () => _showTasksToday(context, activeTasks, ref),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildOverviewCard(
            'Prospects/Leads Entries',
            ncaEntries.length.toString(),
            Icons.person_add,
            Colors.teal,
            () => _showTodaySummaryDialog(context, ref, isNca: true),
          ),
        ),
      ],
    );
  }

  Widget _buildTodayOverviewCardsWithRefresh(
    List<Task> tasks,
    List<Reminder> reminders,
    List<Touchpoint> touchpoints,
    List<Client> birthdays,
    List<EBU> ebuEntries,
    List<NCA> ncaEntries,
    DailySchedule? dailySchedule,
    WidgetRef ref,
  ) {
    return Column(
      children: [
        // Header with refresh button and calendar
        Row(
          children: [
            Text(
              'Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const Spacer(),
            // Auto Carry-Forward Info Icon
            _buildAutoCarryForwardIndicator(),
            const SizedBox(width: 8),
            // Refresh button
            IconButton(
              onPressed: () => _refreshOverviewData(ref),
              icon: Icon(Icons.refresh, color: Colors.grey[600], size: 20),
              tooltip: 'Refresh Data',
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Overview cards
        _buildTodayOverviewCards(
          tasks,
          reminders,
          touchpoints,
          birthdays,
          ebuEntries,
          ncaEntries,
          dailySchedule,
        ),
      ],
    );
  }

  void _refreshOverviewData(WidgetRef ref) {
    // Check if widget is still mounted before using ref
    if (!mounted) return;

    // Invalidate all relevant providers to force refresh (real-time updates)
    ref.invalidate(clientsProvider);
    ref.invalidate(remindersProvider);
    ref.invalidate(ebuEntriesProvider);
    ref.invalidate(tasksBySelectedDateProvider);
    ref.invalidate(remindersBySelectedDateProvider);
    ref.invalidate(touchpointsBySelectedDateProvider);
    ref.invalidate(ncaBySelectedDateProvider);

    // Refresh daily schedule
    _refreshDailySchedule();

    // Check if widget is still mounted before showing snackbar
    if (mounted) {
      // Show a brief feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data refreshed'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  /// Send daily summary email
  Future<void> _sendDailySummaryEmail(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Sending daily summary...'),
            ],
          ),
        ),
      );

      // Send email
      final result = await DailyEmailScheduler.sendEmailNow();

      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();

        // Show result with detailed information
        final success = result['success'] as bool? ?? false;
        final sent = result['sent'] as int? ?? 0;
        final failed = result['failed'] as int? ?? 0;
        final total = result['total'] as int? ?? 0;

        String message;
        if (success) {
          if (sent == total) {
            message =
                'Daily summary emails sent successfully to all $total MFDs!';
          } else {
            message =
                'Daily summary emails sent to $sent out of $total MFDs. $failed failed.';
          }
        } else {
          message =
              'Failed to send daily summary emails. Please check your email configuration.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: success ? Colors.green : Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      if (context.mounted) {
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending email: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _showTouchpointsList(
    BuildContext context,
    List<Touchpoint> touchpoints,
    WidgetRef ref,
  ) {
    final selectedDate = ref.watch(selectedDateProvider);

    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final clientsAsync = ref.watch(clientsProvider);
          return clientsAsync.when(
            data: (clients) => Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.8,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isToday(selectedDate) 
                              ? 'Today Touchpoints'
                              : '${_getDateDisplayText(selectedDate)} Touchpoints',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: deepBlue,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: touchpoints.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.handshake_outlined,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No touchpoints scheduled for this date',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // TODO Section
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: warningOrange.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: warningOrange.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.radio_button_unchecked,
                                              color: warningOrange,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'TODO (${touchpoints.where((tp) => tp.status != TouchpointStatus.completed).length})',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: warningOrange,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Expanded(
                                        child: touchpoints.where((tp) => tp.status != TouchpointStatus.completed).isEmpty
                                            ? Center(
                                                child: Text(
                                                  'No pending touchpoints',
                                                  style: TextStyle(
                                                    color: subtleGrey,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              )
                                            : SingleChildScrollView(
                                                child: Wrap(
                                                  spacing: 12,
                                                  runSpacing: 12,
                                                  children: touchpoints
                                                      .where((tp) => tp.status != TouchpointStatus.completed)
                                                      .map((touchpoint) {
                                                        final client = clients.firstWhere(
                                                          (c) => c.id == touchpoint.clientId,
                                                          orElse: () => Client(
                                                            id: 'unknown',
                                                            name: 'Unknown',
                                                            age: 0,
                                                            riskProfile: 'Unknown',
                                                            netWorthHistory: [],
                                                            events: [],
                                                            tasks: [],
                                                          ),
                                                        );
                                                        return _buildTouchpointSquareBox(
                                                          context,
                                                          touchpoint,
                                                          client,
                                                          ref,
                                                        );
                                                      }).toList(),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 24),
                                // DONE Section
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: successGreen.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: successGreen.withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle,
                                              color: successGreen,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'DONE (${touchpoints.where((tp) => tp.status == TouchpointStatus.completed).length})',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: successGreen,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Expanded(
                                        child: touchpoints.where((tp) => tp.status == TouchpointStatus.completed).isEmpty
                                            ? Center(
                                                child: Text(
                                                  'No completed touchpoints',
                                                  style: TextStyle(
                                                    color: subtleGrey,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              )
                                            : SingleChildScrollView(
                                                child: Wrap(
                                                  spacing: 12,
                                                  runSpacing: 12,
                                                  children: touchpoints
                                                      .where((tp) => tp.status == TouchpointStatus.completed)
                                                      .map((touchpoint) {
                                                        final client = clients.firstWhere(
                                                          (c) => c.id == touchpoint.clientId,
                                                          orElse: () => Client(
                                                            id: 'unknown',
                                                            name: 'Unknown',
                                                            age: 0,
                                                            riskProfile: 'Unknown',
                                                            netWorthHistory: [],
                                                            events: [],
                                                            tasks: [],
                                                          ),
                                                        );
                                                        return _buildTouchpointSquareBox(
                                                          context,
                                                          touchpoint,
                                                          client,
                                                          ref,
                                                        );
                                                      }).toList(),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
            loading: () => Dialog(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (error, stack) => Dialog(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Error loading clients: $error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAllEBUDialog(BuildContext context, List<EBU> ebuEntries, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);

    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final ebuAsync = ref.watch(ebuBySelectedDateProvider);
          final clientsAsync = ref.watch(clientsProvider);
          
          return ebuAsync.when(
            data: (ebuEntries) {
              return clientsAsync.when(
                data: (clients) => Dialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    height: MediaQuery.of(context).size.height * 0.8,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _isToday(selectedDate) 
                                  ? 'Today Business Opportunities'
                                  : 'Business Opportunities - ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: deepBlue,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          child: ebuEntries.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.analytics_outlined,
                                      size: 48,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No EBU entries scheduled for this date',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // TODO Section
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: warningOrange.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: warningOrange.withOpacity(0.3),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.radio_button_unchecked,
                                                color: warningOrange,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'TODO (${ebuEntries.where((ebu) => ebu.status != EbuStatus.closedBySelf && ebu.status != EbuStatus.closedByOther).length})',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: warningOrange,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Expanded(
                                          child: ebuEntries.where((ebu) => ebu.status != EbuStatus.closedBySelf && ebu.status != EbuStatus.closedByOther).isEmpty
                                              ? Center(
                                                  child: Text(
                                                    'No pending EBU entries',
                                                    style: TextStyle(
                                                      color: subtleGrey,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                )
                                              : SingleChildScrollView(
                                                  child: Wrap(
                                                    spacing: 12,
                                                    runSpacing: 12,
                                                    children: ebuEntries
                                                        .where((ebu) => ebu.status != EbuStatus.closedBySelf && ebu.status != EbuStatus.closedByOther)
                                                        .map((ebu) {
                                                          final client = clients.firstWhere(
                                                            (c) => c.id == ebu.clientId,
                                                            orElse: () => Client(
                                                              id: 'unknown',
                                                              name: 'Unknown',
                                                              age: 0,
                                                              riskProfile: 'Unknown',
                                                              netWorthHistory: [],
                                                              events: [],
                                                              tasks: [],
                                                            ),
                                                          );
                                                          return _buildEBUSquareBox(
                                                            context,
                                                            ebu,
                                                            client,
                                                            ref,
                                                          );
                                                        }).toList(),
                                                  ),
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  // DONE Section
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: successGreen.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                              color: successGreen.withOpacity(0.3),
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.check_circle,
                                                color: successGreen,
                                                size: 18,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                'DONE (${ebuEntries.where((ebu) => ebu.status == EbuStatus.closedBySelf || ebu.status == EbuStatus.closedByOther).length})',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: successGreen,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Expanded(
                                          child: ebuEntries.where((ebu) => ebu.status == EbuStatus.closedBySelf || ebu.status == EbuStatus.closedByOther).isEmpty
                                              ? Center(
                                                  child: Text(
                                                    'No completed EBU entries',
                                                    style: TextStyle(
                                                      color: subtleGrey,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                )
                                              : SingleChildScrollView(
                                                  child: Wrap(
                                                    spacing: 12,
                                                    runSpacing: 12,
                                                    children: ebuEntries
                                                        .where((ebu) => ebu.status == EbuStatus.closedBySelf || ebu.status == EbuStatus.closedByOther)
                                                        .map((ebu) {
                                                          final client = clients.firstWhere(
                                                            (c) => c.id == ebu.clientId,
                                                            orElse: () => Client(
                                                              id: 'unknown',
                                                              name: 'Unknown',
                                                              age: 0,
                                                              riskProfile: 'Unknown',
                                                              netWorthHistory: [],
                                                              events: [],
                                                              tasks: [],
                                                            ),
                                                          );
                                                          return _buildEBUSquareBox(
                                                            context,
                                                            ebu,
                                                            client,
                                                            ref,
                                                          );
                                                        }).toList(),
                                                  ),
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                loading: () => Dialog(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
                error: (error, stack) => Dialog(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Error loading clients: $error',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ),
              );
            },
            loading: () => Dialog(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (error, stack) => Dialog(
              child: Container(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Error loading EBU entries: $error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEBUSquareBox(
    BuildContext context,
    EBU ebu,
    Client client,
    WidgetRef ref,
  ) {
    final isCompleted = ebu.status == EbuStatus.closedBySelf || ebu.status == EbuStatus.closedByOther;
    final isCancelled = ebu.status == EbuStatus.cancelled;

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _showEBUDetailsDialog(context, ebu, ref);
      },
      child: Container(
        width: 120,
        height: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCompleted || isCancelled
              ? Colors.grey.shade50
              : primaryGold.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted || isCancelled
                ? Colors.grey.shade300
                : primaryGold.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Title/Description First (Prominent) - Centered at Top
            Text(
              ebu.taskDescription ?? ebu.product ?? 'Business Opportunity',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isCompleted || isCancelled ? Colors.grey.shade600 : deepBlue,
                decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            // Amount in Dead Center
            Text(
              '₹${ebu.amount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isCompleted || isCancelled ? Colors.grey.shade500 : primaryGold,
                decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            // Client Name at Bottom
            Text(
              client.name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isCompleted || isCancelled ? Colors.grey.shade500 : subtleGrey,
                decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showTouchpointDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    final tagsController = TextEditingController();
    final clientSearchController = TextEditingController();
    DateTime? selectedDate = DateTime.now();
    String selectedType = 'call';
    TouchpointStatus selectedStatus = TouchpointStatus.scheduled;
    Client? selectedClient;
    List<Client> clientSuggestions = [];
    bool isSearching = false;
    Timer? searchTimer;
    int entriesAdded = 0;
    // Time fields
    TimeOfDay? selectedTime;
    bool isAllDay = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: Text(entriesAdded > 0 
                    ? 'Add Touchpoint ($entriesAdded added)' 
                    : 'Add Touchpoint'),
              ),
              VoiceRecordButton(
                onTaskAdded: (taskText) {
                  titleController.text = taskText;
                  setState(() {});
                },
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Form(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Client Search - moved to top
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Client *',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: clientSearchController,
                          decoration: InputDecoration(
                            hintText: 'Search for client...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: selectedClient != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      setState(() {
                                        selectedClient = null;
                                        clientSearchController.clear();
                                        clientSuggestions = [];
                                      });
                                    },
                                  )
                                : null,
                            border: const OutlineInputBorder(),
                          ),
                          inputFormatters: [
                            UppercaseTextFormatter(),
                          ],
                          onChanged: (query) {
                            searchTimer?.cancel();
                            searchTimer = Timer(const Duration(milliseconds: 200), () {
                              if (query.isEmpty) {
                                setState(() {
                                  clientSuggestions = [];
                                  isSearching = false;
                                });
                                return;
                              }
                              setState(() {
                                isSearching = true;
                              });
                              final clientsAsync = ref.read(clientsProvider);
                              clientsAsync.whenData((clients) {
                                if (mounted) {
                                  setState(() {
                                    clientSuggestions = clients
                                        .where((client) =>
                                            client.name.toLowerCase().startsWith(query.toLowerCase()) ||
                                            (client.email?.toLowerCase().startsWith(query.toLowerCase()) ?? false))
                                        .take(5)
                                        .toList();
                                    isSearching = false;
                                  });
                                }
                              });
                            });
                          },
                        ),
                        if (isSearching)
                          const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        if (clientSuggestions.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.white,
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: clientSuggestions.length,
                              itemBuilder: (context, index) {
                                final client = clientSuggestions[index];
                                return ListTile(
                                  leading: CircleAvatar(
                                    child: Text(client.name.isNotEmpty ? client.name[0].toUpperCase() : '?'),
                                  ),
                                  title: Text(client.name),
                                  subtitle: Text(client.email ?? client.phone ?? 'No contact info'),
                                  onTap: () {
                                    setState(() {
                                      selectedClient = client;
                                      clientSearchController.text = client.name;
                                      clientSuggestions = [];
                                    });
                                  },
                                );
                              },
                            ),
                          ),
                        if (selectedClient != null)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              border: Border.all(color: Colors.green.shade200),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Selected: ${selectedClient!.name}',
                                    style: TextStyle(
                                      color: Colors.green.shade800,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Title
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Title',
                        border: OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Channel (Type)
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Channel',
                        border: OutlineInputBorder(),
                      ),
                      items: ['call', 'meeting', 'email', 'whatsapp', 'other', 'birthday']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Tags
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: tagsController,
                      builder: (context, value, child) {
                        return TextFormField(
                          controller: tagsController,
                          decoration: InputDecoration(
                            labelText: 'Tags (comma-separated)',
                            hintText: 'Tags (comma-separated)',
                            border: const OutlineInputBorder(),
                            suffixText: '${value.text.length}/200',
                          ),
                          maxLength: 200,
                          inputFormatters: [
                            UppercaseTextFormatter(),
                          ],
                          onChanged: (value) {
                            setState(() {});
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Date
                    InkWell(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: primaryGold,
                                  onPrimary: Colors.white,
                                  surface: Colors.white,
                                  onSurface: deepBlue,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) {
                          setState(() {
                            selectedDate = date;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          selectedDate != null
                              ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                              : 'Select Date',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Time picker
                    TimePickerClock(
                      label: 'Time',
                      initialTime: selectedTime,
                      isAllDay: isAllDay,
                      onTimeChanged: (time) {
                        setState(() => selectedTime = time);
                      },
                      onAllDayChanged: (value) {
                        setState(() {
                          isAllDay = value;
                          if (value) {
                            selectedTime = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Status
                    DropdownButtonFormField<TouchpointStatus>(
                      value: selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: TouchpointStatus.values.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(status.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStatus = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes
                    TextFormField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Notes',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      inputFormatters: [
                        UppercaseTextFormatter(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                searchTimer?.cancel();
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                if (titleController.text.isEmpty || selectedClient == null || selectedDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all required fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  searchTimer?.cancel();
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  // Parse tags
                  List<String>? tags;
                  if (tagsController.text.isNotEmpty) {
                    tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                  }

                  // Format time
                  String? formattedTime;
                  if (selectedTime != null && !isAllDay) {
                    final hour = selectedTime!.hour.toString().padLeft(2, '0');
                    final minute = selectedTime!.minute.toString().padLeft(2, '0');
                    formattedTime = '$hour:$minute';
                  }

                  final newTouchpoint = Touchpoint(
                    id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}',
                    clientId: selectedClient!.id,
                    title: titleController.text,
                    date: selectedDate!,
                    type: selectedType,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                    tags: tags,
                    assignedMfdUserId: null,
                    dateHistory: null,
                    // Time fields
                    time: formattedTime,
                    isAllDay: isAllDay,
                  );

                  await supabaseService.addTouchpoint(newTouchpoint);

                  ref.invalidate(touchpointsProvider);
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(clientTouchpointsProvider(selectedClient!.id));

                  entriesAdded++;
                  
                  // Reset form for next entry
                  titleController.clear();
                  notesController.clear();
                  tagsController.clear();
                  selectedDate = DateTime.now();
                  selectedType = 'call';
                  selectedStatus = TouchpointStatus.scheduled;
                  selectedTime = null;
                  isAllDay = false;
                  // Keep selectedClient for convenience
                  
                  setState(() {}); // Refresh dialog

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Touchpoint added successfully ($entriesAdded entries added)'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error creating touchpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.playlist_add),
              label: const Text('Add & Continue'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: successGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (titleController.text.isEmpty || selectedClient == null || selectedDate == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please fill in all required fields'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                try {
                  searchTimer?.cancel();
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  
                  // Parse tags
                  List<String>? tags;
                  if (tagsController.text.isNotEmpty) {
                    tags = tagsController.text
                        .split(',')
                        .map((tag) => tag.trim())
                        .where((tag) => tag.isNotEmpty)
                        .toList();
                  }

                  final newTouchpoint = Touchpoint(
                    id: 'touchpoint_${DateTime.now().millisecondsSinceEpoch}',
                    clientId: selectedClient!.id,
                    title: titleController.text,
                    date: selectedDate!,
                    type: selectedType,
                    notes: notesController.text.isEmpty ? null : notesController.text,
                    status: selectedStatus,
                    tags: tags,
                    assignedMfdUserId: null,
                    dateHistory: null,
                  );

                  await supabaseService.addTouchpoint(newTouchpoint);

                  ref.invalidate(touchpointsProvider);
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(clientTouchpointsProvider(selectedClient!.id));

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Touchpoint created successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error creating touchpoint: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    String title,
    String count,
    IconData icon,
    Color color,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 25,
              spreadRadius: -5,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1C1C1E).withOpacity(0.8),
                fontFamily: 'SF Pro Display',
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: -0.5,
                    fontFamily: 'SF Pro Display',
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEBUActions(
    BuildContext context,
    List<EBU> ebuEntries,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final clientsAsync = ref.watch(clientsProvider);
          return clientsAsync.when(
            data: (clients) => AlertDialog(
              title: const Text('EBU Actions'),
              content: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.6,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${ebuEntries.length} EBU entries due today'),
                      const SizedBox(height: 16),
                      ...ebuEntries.map((ebu) {
                        final clientName = _getClientName(
                          ebu.clientId,
                          clients,
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryGold.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.analytics,
                                color: primaryGold,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              ebu.taskDescription ?? 'EBU Task',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.person,
                                      size: 14,
                                      color: primaryGold,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Client: $clientName',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color: primaryGold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ebu.dueDate != null
                                      ? 'Due: ${DateFormat('MMM dd, yyyy').format(ebu.dueDate!)}'
                                      : 'Created: ${DateFormat('MMM dd, yyyy').format(ebu.date)}',
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.check_circle_outline,
                                color: successGreen,
                              ),
                              onPressed: () async {
                                // Mark EBU as complete
                                await _markEBUCompleted(ebu, ref);
                                // Close the dialog after completion
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
            loading: () => AlertDialog(
              title: const Text('EBU Actions'),
              content: const Center(child: CircularProgressIndicator()),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
            error: (error, stack) => AlertDialog(
              title: const Text('EBU Actions'),
              content: Text('Error loading clients: $error'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: deepBlue,
          ),
        ),
      ],
    );
  }

  Widget _buildNoActivitiesMessage(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: subtleGrey, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: subtleGrey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNCAScheduleCard(NCA nca, WidgetRef ref, List<Client> clients) {
    final client = clients.firstWhere(
      (c) => c.id == nca.clientId,
      orElse: () => Client(
        id: 'unknown',
        name: 'Unknown Client',
        age: 0,
        riskProfile: 'Unknown',
        netWorthHistory: [],
        events: [],
        tasks: [],
      ),
    );

    final ncaCardState = ref.watch(ncaCardProvider(nca.id));
    final isCompleted =
        ncaCardState.isCompleted ||
        nca.status == NcaStatus.closedBySelf ||
        nca.status == NcaStatus.closedByOther;
    final isOverdue =
        nca.dueDate != null &&
        nca.dueDate!.isBefore(DateTime.now()) &&
        !isCompleted;

    final displayName = nca.clientId.startsWith('system_prospect_client')
        ? '${nca.prospectName ?? 'Prospect'} (Prospect)'
        : client.name;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isCompleted ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 25,
            spreadRadius: -5,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Radio button for marking complete - matches task card UI exactly
          GestureDetector(
            onTap: () async {
              try {
                await _toggleNcaCompletion(nca, !isCompleted, ref);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating NCA: $e')),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? successGreen.withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: isCompleted ? successGreen : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? successGreen : Colors.grey.shade400,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted ? Colors.grey.shade600 : deepBlue,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _buildNCADateAndTime(nca, displayName, context),
                  style: TextStyle(
                    fontSize: 14,
                    color: isCompleted ? Colors.grey.shade500 : subtleGrey,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Revert Date Button - only for incomplete NCAs
              if (!isCompleted)
                Builder(
                  builder: (context) {
                    return FutureBuilder<List<Map<String, dynamic>>?>(
                      future: DateHistoryCache.loadDateHistory(nca.id),
                      builder: (context, snapshot) {
                        List<Map<String, dynamic>>? dateHistory = 
                            snapshot.data ?? nca.dateHistory;
                        final currentDate = nca.dueDate ?? nca.date;
                        final canRevert = DateHistoryService.canRevert(dateHistory, currentDate);
                        
                        return RevertDateButton(
                          dateHistory: dateHistory,
                          currentDate: currentDate,
                          onPressed: () => _revertNCADate(nca, ref),
                          isEnabled: true,
                        );
                      },
                    );
                  },
                ),
              const SizedBox(width: 8),
              // Carry Forward button - only for incomplete NCAs
              if (!isCompleted)
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: () => _carryForwardNCA(nca, ref),
                  tooltip: 'Carry Forward to Tomorrow',
                  type: ActionButtonType.forward,
                ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.calendar_today,
                onPressed: () => _editNCADate(nca, ref),
                tooltip: 'Reschedule NCA',
                type: ActionButtonType.calendar,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.edit,
                onPressed: () => _showEditNCADialog(nca, ref),
                tooltip: 'Edit NCA',
                type: ActionButtonType.edit,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.delete_outline,
                onPressed: () => _showDeleteNCAConfirmation(context, nca, ref),
                tooltip: 'Delete NCA',
                type: ActionButtonType.delete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBirthdayCard(Client client, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: warningOrange.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: warningOrange.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.cake, color: warningOrange, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🎉 Happy Birthday, ${client.name}!',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Today is their special day. Send wishes!',
                  style: TextStyle(fontSize: 14, color: subtleGrey),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: () => _sendBirthdayWishes(client),
            style: ElevatedButton.styleFrom(
              backgroundColor: warningOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Send Wishes'),
          ),
        ],
      ),
    );
  }

  String _buildNCADateAndTime(NCA nca, String clientName, BuildContext context) {
    final dateStr = DateFormat('yyyy-MM-dd').format(nca.dueDate ?? nca.date);
    String timeStr = '';
    
    if (nca.isAllDay) {
      timeStr = 'All Day';
    } else if (nca.time != null && nca.time!.isNotEmpty) {
      // Parse time string (HH:mm format) and format it
      final timeParts = nca.time!.split(':');
      if (timeParts.length == 2) {
        final hour = int.tryParse(timeParts[0]);
        final minute = int.tryParse(timeParts[1]);
        if (hour != null && minute != null) {
          final timeOfDay = TimeOfDay(hour: hour, minute: minute);
          final localizations = MaterialLocalizations.of(context);
          timeStr = localizations.formatTimeOfDay(timeOfDay, alwaysUse24HourFormat: false);
        }
      }
    }
    
    // Always show time if available, otherwise just show date
    if (timeStr.isNotEmpty) {
      return '$clientName • Due: $dateStr • $timeStr';
    } else {
      return '$clientName • Due: $dateStr';
    }
  }

  String _buildEBUDateAndTime(EBU ebu, String clientName, BuildContext context) {
    final dateStr = DateFormat('yyyy-MM-dd').format(ebu.dueDate ?? ebu.date);
    String timeStr = '';
    
    if (ebu.isAllDay) {
      timeStr = 'All Day';
    } else if (ebu.time != null && ebu.time!.isNotEmpty) {
      // Parse time string (HH:mm format) and format it
      final timeParts = ebu.time!.split(':');
      if (timeParts.length == 2) {
        final hour = int.tryParse(timeParts[0]);
        final minute = int.tryParse(timeParts[1]);
        if (hour != null && minute != null) {
          final timeOfDay = TimeOfDay(hour: hour, minute: minute);
          final localizations = MaterialLocalizations.of(context);
          timeStr = localizations.formatTimeOfDay(timeOfDay, alwaysUse24HourFormat: false);
        }
      }
    }
    
    // Always show time if available, otherwise just show date
    if (timeStr.isNotEmpty) {
      return '$clientName • Due: $dateStr • $timeStr';
    } else {
      return '$clientName • Due: $dateStr';
    }
  }

  String _buildTouchpointDateAndTime(Touchpoint touchpoint, String clientName, BuildContext context) {
    final dateStr = DateFormat('yyyy-MM-dd').format(touchpoint.date);
    String timeStr = '';
    
    if (touchpoint.isAllDay) {
      timeStr = 'All Day';
    } else if (touchpoint.time != null && touchpoint.time!.isNotEmpty) {
      // Parse time string (HH:mm format) and format it
      final timeParts = touchpoint.time!.split(':');
      if (timeParts.length == 2) {
        final hour = int.tryParse(timeParts[0]);
        final minute = int.tryParse(timeParts[1]);
        if (hour != null && minute != null) {
          final timeOfDay = TimeOfDay(hour: hour, minute: minute);
          final localizations = MaterialLocalizations.of(context);
          timeStr = localizations.formatTimeOfDay(timeOfDay, alwaysUse24HourFormat: false);
        }
      }
    }
    
    // Always show time if available, otherwise just show date
    if (timeStr.isNotEmpty) {
      return '$clientName • Due: $dateStr • $timeStr';
    } else {
      return '$clientName • Due: $dateStr';
    }
  }

  Widget _buildTouchpointCard(
    Touchpoint touchpoint,
    List<Client> clients,
    WidgetRef ref,
  ) {
    final client = clients.firstWhere(
      (c) => c.id == touchpoint.clientId,
      orElse: () => Client(
        id: 'unknown',
        name: 'Unknown Client',
        age: 0,
        riskProfile: 'Unknown',
        netWorthHistory: [],
        events: [],
        tasks: [],
      ),
    );

    final isCompleted = touchpoint.status == TouchpointStatus.completed;
    final isCancelled = touchpoint.status == TouchpointStatus.cancelled;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCompleted || isCancelled ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted || isCancelled
              ? Colors.grey.shade300
              : _getTouchpointColor(touchpoint.type).withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: isCompleted || isCancelled
                ? Colors.grey.shade200.withOpacity(0.5)
                : _getTouchpointColor(touchpoint.type).withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Radio button for marking complete - matches task card UI exactly
          GestureDetector(
            onTap: () async {
              try {
                if (!isCompleted && !isCancelled) {
                  await _markTouchpointCompleted(touchpoint, ref);
                } else {
                  await _reopenTouchpoint(touchpoint, ref);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating touchpoint: $e')),
                  );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isCompleted
                    ? successGreen.withOpacity(0.1)
                    : Colors.white,
                border: Border.all(
                  color: isCompleted ? successGreen : Colors.grey.shade300,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isCompleted ? successGreen : Colors.grey.shade400,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  touchpoint.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isCompleted || isCancelled ? Colors.grey.shade600 : deepBlue,
                    decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _buildTouchpointDateAndTime(touchpoint, client.name, context),
                  style: TextStyle(
                    fontSize: 14,
                    color: isCompleted || isCancelled ? Colors.grey.shade500 : subtleGrey,
                    decoration: isCompleted || isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Revert Date Button - only for incomplete touchpoints
              if (!isCompleted && !isCancelled)
                Builder(
                  builder: (context) {
                    return FutureBuilder<List<Map<String, dynamic>>?>(
                      future: DateHistoryCache.loadDateHistory(touchpoint.id),
                      builder: (context, snapshot) {
                        List<Map<String, dynamic>>? dateHistory = 
                            snapshot.data ?? touchpoint.dateHistory;
                        final currentDate = touchpoint.date;
                        final canRevert = DateHistoryService.canRevert(dateHistory, currentDate);
                        
                        return RevertDateButton(
                          dateHistory: dateHistory,
                          currentDate: currentDate,
                          onPressed: () => _revertTouchpointDate(touchpoint, ref),
                          isEnabled: true,
                        );
                      },
                    );
                  },
                ),
              const SizedBox(width: 8),
              // Carry Forward button - only for incomplete touchpoints
              if (!isCompleted && !isCancelled)
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: () => _carryForwardTouchpoint(touchpoint, ref),
                  tooltip: 'Carry Forward to Tomorrow',
                  type: ActionButtonType.forward,
                ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.calendar_today,
                onPressed: () => _editTouchpointDate(touchpoint, ref),
                tooltip: 'Reschedule Touchpoint',
                type: ActionButtonType.calendar,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.edit,
                onPressed: () => _showEditTouchpointDialog(touchpoint, ref),
                tooltip: 'Edit Touchpoint',
                type: ActionButtonType.edit,
              ),
              const SizedBox(width: 8),
              ConsistentActionButton(
                icon: Icons.delete_outline,
                onPressed: () => _deleteTouchpoint(touchpoint, ref),
                tooltip: 'Delete Touchpoint',
                type: ActionButtonType.delete,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showBirthdayActions(
    BuildContext context,
    List<Client> birthdays,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '🎉 ${birthdays.length} Birthday${birthdays.length > 1 ? 's' : ''} Today!',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...birthdays.map(
              (client) => ListTile(
                leading: const Icon(Icons.cake, color: warningOrange),
                title: Text(client.name),
                subtitle: Text('Send birthday wishes'),
                trailing: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _sendBirthdayWishes(client);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warningOrange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Send Wishes'),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showNCAActions(
    BuildContext context,
    List<NCA> ncaEntries,
    WidgetRef ref,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '👥 ${ncaEntries.length} New Client Acquisition${ncaEntries.length > 1 ? 's' : ''}',
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ncaEntries.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add, size: 64, color: Colors.teal),
                      SizedBox(height: 16),
                      Text(
                        'No new client acquisitions today',
                        style: TextStyle(color: subtleGrey, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: ncaEntries.length,
                  itemBuilder: (context, index) {
                    final nca = ncaEntries[index];
                    return Consumer(
                      builder: (context, ref, _) {
                        final clientsAsync = ref.watch(clientsProvider);
                        if (nca.clientId == 'system_prospect_client') {
                          final client = Client(
                            id: 'prospect_only',
                            name: nca.prospectName ?? 'Prospect',
                            age: 0,
                            riskProfile: 'Unknown',
                            netWorthHistory: [],
                            events: [],
                            tasks: [],
                          );
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.teal.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.person_add,
                                  color: Colors.teal,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                client.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Amount: ₹${NumberFormat('#,##,###').format(nca.amount)}',
                                  ),
                                  if (nca.productType != null)
                                    Text('Product: ${nca.productType}'),
                                  if (nca.taskDescription != null)
                                    Text('Description: ${nca.taskDescription}'),
                                ],
                              ),
                              trailing: PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: subtleGrey,
                                ),
                                onSelected: (value) {
                                  switch (value) {
                                    case 'view_details':
                                      _showNCADetails(context, nca, client);
                                      break;
                                    case 'edit':
                                      // TODO: Implement edit NCA
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Edit NCA - Coming soon',
                                          ),
                                        ),
                                      );
                                      break;
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'view_details',
                                    child: Text('View Details'),
                                  ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return clientsAsync.when(
                          data: (clients) {
                            final client = clients.firstWhere(
                              (c) => c.id == nca.clientId,
                              orElse: () => Client(
                                id: 'unknown',
                                name: 'Unknown Client',
                                age: 0,
                                riskProfile: 'Unknown',
                                netWorthHistory: [],
                                events: [],
                                tasks: [],
                              ),
                            );
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.teal.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.person_add,
                                    color: Colors.teal,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  client.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Amount: ₹${NumberFormat('#,##,###').format(nca.amount)}',
                                    ),
                                    if (nca.productType != null)
                                      Text('Product: ${nca.productType}'),
                                    if (nca.taskDescription != null)
                                      Text(
                                        'Description: ${nca.taskDescription}',
                                      ),
                                  ],
                                ),
                                trailing: PopupMenuButton<String>(
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: subtleGrey,
                                  ),
                                  onSelected: (value) {
                                    switch (value) {
                                      case 'view_details':
                                        _showNCADetails(context, nca, client);
                                        break;
                                      case 'edit':
                                        // TODO: Implement edit NCA
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Edit NCA - Coming soon',
                                            ),
                                          ),
                                        );
                                        break;
                                    }
                                  },
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'view_details',
                                      child: Text('View Details'),
                                    ),
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          loading: () => const Card(
                            child: ListTile(
                              leading: CircularProgressIndicator(),
                              title: Text('Loading...'),
                            ),
                          ),
                          error: (_, __) => const Card(
                            child: ListTile(
                              leading: Icon(Icons.error, color: Colors.red),
                              title: Text('Error loading client'),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to NCA screen or create new NCA
              context.go('/nca');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('View All NCAs'),
          ),
        ],
      ),
    );
  }

  void _showNCADetails(BuildContext context, NCA nca, Client client) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.teal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.person_add, color: Colors.teal, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'New Client Acquisition',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    client.name,
                    style: const TextStyle(fontSize: 14, color: subtleGrey),
                  ),
                ],
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client Name', client.name, Icons.person),
              _buildDetailRow(
                'Amount',
                '₹${NumberFormat('#,##,###').format(nca.amount)}',
                Icons.account_balance_wallet,
              ),
              _buildDetailRow(
                'Date',
                DateFormat('MMM dd, yyyy').format(nca.date),
                Icons.calendar_today,
              ),
              if (nca.productType != null)
                _buildDetailRow(
                  'Product Type',
                  nca.productType!,
                  Icons.category,
                ),
              if (nca.taskType != null)
                _buildDetailRow('Task Type', nca.taskType!, Icons.task_alt),
              if (nca.taskDescription != null)
                _buildDetailRow(
                  'Description',
                  nca.taskDescription!,
                  Icons.description,
                ),
              if (nca.process != null)
                _buildDetailRow('Process', nca.process!, Icons.settings),
              if (nca.taskMedium != null)
                _buildDetailRow('Medium', nca.taskMedium!, Icons.phone),
              if (nca.closingDate != null)
                _buildDetailRow(
                  'Closing Date',
                  DateFormat('MMM dd, yyyy').format(nca.closingDate!),
                  Icons.event,
                ),
              if (nca.dueDate != null)
                _buildDetailRow(
                  'Due Date',
                  DateFormat('MMM dd, yyyy').format(nca.dueDate!),
                  Icons.schedule,
                ),
              if (nca.turnaroundTime != null)
                _buildDetailRow(
                  'Turnaround Time',
                  '${nca.turnaroundTime} days',
                  Icons.timer,
                ),
              if (nca.remark != null && nca.remark!.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Remark',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    nca.remark!,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              ],
              if (nca.notes != null && nca.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'Notes',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    nca.notes!,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to edit NCA
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit NCA - Coming soon')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _showTasksToday(BuildContext context, List<Task> tasks, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    // Force refresh the data before showing the modal
    ref.invalidate(tasksBySelectedDateProvider);

    showDialog(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, child) {
          // Read from daily schedule to match daily planner
          final dailySchedule = ref.watch(dailyScheduleProvider);
          final currentTasks =
              dailySchedule?.tasks.map((dailyTask) {
                String dueDate;
                if (dailyTask.title.toLowerCase() == 'ggg') {
                  final yesterday = DateTime.now().subtract(
                    const Duration(days: 1),
                  );
                  dueDate = DateFormat('yyyy-MM-dd').format(yesterday);
                } else if (dailyTask.dueDate != null) {
                  dueDate = DateFormat('yyyy-MM-dd').format(dailyTask.dueDate!);
                } else {
                  dueDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
                }

                return Task(
                  id: dailyTask.id,
                  title: dailyTask.title,
                  dueDate: dueDate,
                  status: dailyTask.isCompleted
                      ? TaskStatus.completed
                      : TaskStatus.pending,
                  clientName: null,
                  amount: null,
                  remark: dailyTask.notes,
                  closingDate: null,
                  businessOpportunity: null,
                  priority: dailyTask.priority,
                  taskSubcategory: null,
                  assignedMfdUserId: null,
                );
              }).toList() ??
              tasks;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isToday(selectedDate) 
                            ? 'Today Tasks'
                            : 'Tasks - ${DateFormat('MMM dd, yyyy').format(selectedDate)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: deepBlue,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: currentTasks.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.task_alt_outlined,
                                  size: 48,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No tasks for this date',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // TODO Section
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: warningOrange.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: warningOrange.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.radio_button_unchecked,
                                            color: warningOrange,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'TODO (${currentTasks.where((task) => task.status != TaskStatus.completed).length})',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: warningOrange,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Expanded(
                                      child: currentTasks.where((task) => task.status != TaskStatus.completed).isEmpty
                                          ? Center(
                                              child: Text(
                                                'No pending tasks',
                                                style: TextStyle(
                                                  color: subtleGrey,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          : SingleChildScrollView(
                                              child: Wrap(
                                                spacing: 12,
                                                runSpacing: 12,
                                                children: currentTasks
                                                    .where((task) => task.status != TaskStatus.completed)
                                                    .map((task) => _buildTaskSquareBox(
                                                      context,
                                                      task,
                                                      ref,
                                                    )).toList(),
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              // DONE Section
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: successGreen.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: successGreen.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: successGreen,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'DONE (${currentTasks.where((task) => task.status == TaskStatus.completed).length})',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: successGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Expanded(
                                      child: currentTasks.where((task) => task.status == TaskStatus.completed).isEmpty
                                          ? Center(
                                              child: Text(
                                                'No completed tasks',
                                                style: TextStyle(
                                                  color: subtleGrey,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          : SingleChildScrollView(
                                              child: Wrap(
                                                spacing: 12,
                                                runSpacing: 12,
                                                children: currentTasks
                                                    .where((task) => task.status == TaskStatus.completed)
                                                    .map((task) => _buildTaskSquareBox(
                                                      context,
                                                      task,
                                                      ref,
                                                    )).toList(),
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTaskSquareBox(
    BuildContext context,
    Task task,
    WidgetRef ref,
  ) {
    final isCompleted = task.status == TaskStatus.completed;
    final priorityColor = _getTaskPriorityColor(task.priority);
    final priorityIcon = _getTaskPriorityIcon(task.priority);
    
    // Check if task is overdue
    final today = DateTime.now();
    final taskDate = DateTime.tryParse(task.dueDate);
    final isOverdue =
        taskDate != null &&
        taskDate.isBefore(DateTime(today.year, today.month, today.day)) &&
        !isCompleted;

    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _showEditTaskDialog(context, task, ref);
      },
      child: Container(
        width: 120,
        height: 120,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isCompleted
              ? Colors.grey.shade50
              : (isOverdue 
                  ? Colors.red.shade50 
                  : priorityColor.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCompleted
                ? Colors.grey.shade300
                : (isOverdue 
                    ? Colors.red.shade300 
                    : priorityColor.withOpacity(0.3)),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Task Title First (Prominent) - Centered at Top
            Text(
              task.title.isEmpty ? '[No Title]' : task.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isCompleted 
                    ? Colors.grey.shade600 
                    : (isOverdue ? Colors.red : deepBlue),
                decoration: isCompleted ? TextDecoration.lineThrough : null,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Time (Since no amount for tasks) in Middle
            if (task.dueDate.isNotEmpty)
              Text(
                DateFormat('MMM d, yyyy').format(DateTime.parse(task.dueDate)),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isCompleted 
                      ? Colors.grey.shade500 
                      : (isOverdue ? Colors.red.shade700 : primaryGold),
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                textAlign: TextAlign.center,
              ),
            const Spacer(),
            // Client Name at Bottom (if available)
            if (task.clientName != null && task.clientName!.isNotEmpty)
              Text(
                task.clientName!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isCompleted 
                      ? Colors.grey.shade500 
                      : subtleGrey,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    // Check if task is overdue
    final today = DateTime.now();
    final taskDate = DateTime.tryParse(task.dueDate);
    final isOverdue =
        taskDate != null &&
        taskDate.isBefore(DateTime(today.year, today.month, today.day)) &&
        task.status != TaskStatus.completed;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isOverdue ? Colors.red.shade50 : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isOverdue
              ? Colors.red.withOpacity(0.1)
              : _getTaskPriorityColor(task.priority).withOpacity(0.1),
          child: Icon(
            isOverdue ? Icons.warning : _getTaskPriorityIcon(task.priority),
            color: isOverdue
                ? Colors.red
                : _getTaskPriorityColor(task.priority),
            size: 20,
          ),
        ),
        title: Text(
          task.title.isEmpty ? '[No Title - Database Issue]' : task.title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            decoration: task.status == TaskStatus.completed
                ? TextDecoration.lineThrough
                : null,
            color: task.title.isEmpty
                ? Colors.red
                : (isOverdue ? Colors.red : null),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.dueDate.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                isOverdue
                    ? 'OVERDUE: ${DateFormat('MMM d, y').format(DateTime.parse(task.dueDate))}'
                    : 'Due: ${DateFormat('MMM d, y').format(DateTime.parse(task.dueDate))}',
                style: TextStyle(
                  fontSize: 12,
                  color: isOverdue ? Colors.red : Colors.grey[600],
                  fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
            if (task.remark?.isNotEmpty == true) ...[
              const SizedBox(height: 2),
              Text(
                task.remark!,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _reviewClientPortfolio(Client client, WidgetRef ref) {
    // Navigate to client detail screen
    context.go('/clients/${client.id}');
  }

  void _updateTouchpointStatus(Touchpoint touchpoint, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Touchpoint Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.schedule, color: warningOrange),
              title: const Text('Scheduled'),
              onTap: () async {
                Navigator.pop(context);
                await _updateTouchpointStatusInDatabase(
                  touchpoint,
                  TouchpointStatus.scheduled,
                  ref,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: successGreen),
              title: const Text('Completed'),
              onTap: () async {
                Navigator.pop(context);
                await _updateTouchpointStatusInDatabase(
                  touchpoint,
                  TouchpointStatus.completed,
                  ref,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: dangerRed),
              title: const Text('Cancelled'),
              onTap: () async {
                Navigator.pop(context);
                await _updateTouchpointStatusInDatabase(
                  touchpoint,
                  TouchpointStatus.cancelled,
                  ref,
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTouchpointStatusInDatabase(
    Touchpoint touchpoint,
    TouchpointStatus newStatus,
    WidgetRef ref,
  ) async {
    try {
      // Create updated touchpoint with new status
      final updatedTouchpoint = touchpoint.copyWith(status: newStatus);

      // Update in database using Supabase service
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.updateTouchpoint(updatedTouchpoint);

      // Refresh the touchpoints data (real-time calendar updates)
      ref.invalidate(touchpointsProvider);
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(clientTouchpointsProvider(touchpoint.clientId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Touchpoint status updated to ${_getTouchpointStatusName(newStatus)}',
            ),
            backgroundColor: _getTouchpointStatusColor(newStatus),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating touchpoint status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _carryForwardIncompleteTouchpoints(
    List<Touchpoint> touchpoints,
    WidgetRef ref,
  ) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final incompleteTouchpoints = touchpoints
          .where(
            (tp) =>
                tp.status != TouchpointStatus.completed &&
                tp.status != TouchpointStatus.cancelled,
          )
          .toList();

      int carriedForward = 0;
      for (final touchpoint in incompleteTouchpoints) {
        // Load date history from cache
        final cachedHistory = await DateHistoryCache.loadDateHistory(touchpoint.id);
        List<Map<String, dynamic>> baseHistory;
        if (cachedHistory != null && cachedHistory.isNotEmpty) {
          baseHistory = List.from(cachedHistory);
        } else if (touchpoint.dateHistory != null && touchpoint.dateHistory!.isNotEmpty) {
          baseHistory = List.from(touchpoint.dateHistory!);
        } else {
          baseHistory = DateHistoryService.initializeHistory(touchpoint.date);
        }
        
        final updatedHistory = DateHistoryService.addDateChange(
          baseHistory,
          tomorrow,
          'carry_forward',
          touchpoint.date,
        );
        
        await DateHistoryCache.saveDateHistory(touchpoint.id, updatedHistory);
        
        final updatedTouchpoint = touchpoint.copyWith(
          date: tomorrow,
          dateHistory: updatedHistory,
        );
        await supabaseService.updateTouchpoint(updatedTouchpoint);
        carriedForward++;
      }

      // Immediately refresh all related providers to update UI
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(touchpointsProvider);
      ref.invalidate(dailyScheduleProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(touchpointsBySelectedDateProvider);
      ref.refresh(touchpointsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ $carriedForward incomplete touchpoints carried forward to ${DateFormat('MMM dd, yyyy').format(tomorrow)}',
          ),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error carrying forward touchpoints: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  void _carryForwardEBU(EBU ebu, WidgetRef ref) async {
    try {
      print('DEBUG: Carrying forward EBU: ${ebu.id}');
      final supabaseService = ref.read(supabaseDataServiceProvider);
      // Get the EBU's current due date and add 1 day to it
      final currentDueDate = ebu.dueDate ?? ebu.date ?? DateTime.now();
      final newDueDate = currentDueDate.add(const Duration(days: 1));
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(ebu.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (ebu.dateHistory != null && ebu.dateHistory!.isNotEmpty) {
        baseHistory = List.from(ebu.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDueDate);
      }
      
      // Update date history
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        newDueDate,
        'carry_forward',
        currentDueDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(ebu.id, updatedHistory);
      
      final updatedEBU = ebu.copyWith(
        dueDate: newDueDate,
        dateHistory: updatedHistory,
      );
      await supabaseService.updateEBUEntry(updatedEBU);

      // Immediately refresh all related providers to update UI
      ref.invalidate(ebuEntriesProvider);
      ref.invalidate(ebuBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(ebuEntriesProvider);
      ref.refresh(ebuBySelectedDateProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ EBU entry carried forward to ${DateFormat('MMM dd, yyyy').format(newDueDate)}',
          ),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error carrying forward EBU: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  void _carryForwardNCA(NCA nca, WidgetRef ref) async {
    try {
      print('DEBUG: Carrying forward NCA: ${nca.id}');
      final supabaseService = ref.read(supabaseDataServiceProvider);
      // Get the NCA's current due date and add 1 day to it
      final currentDueDate = nca.dueDate ?? nca.date ?? DateTime.now();
      final newDueDate = currentDueDate.add(const Duration(days: 1));
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(nca.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (nca.dateHistory != null && nca.dateHistory!.isNotEmpty) {
        baseHistory = List.from(nca.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDueDate);
      }
      
      // Update date history
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        newDueDate,
        'carry_forward',
        currentDueDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(nca.id, updatedHistory);
      
      final updatedNCA = nca.copyWith(
        dueDate: newDueDate,
        dateHistory: updatedHistory,
      );
      await supabaseService.updateNCAEntry(updatedNCA);

      // Immediately refresh all related providers to update UI
      ref.invalidate(ncaEntriesProvider);
      ref.invalidate(ncaBySelectedDateProvider);
      ref.invalidate(dailyScheduleProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(ncaEntriesProvider);
      ref.refresh(ncaBySelectedDateProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Prospects/Leads entry carried forward to ${DateFormat('MMM dd, yyyy').format(newDueDate)}',
          ),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error carrying forward NCA: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  Future<void> _revertDailyTaskDate(DailyTask dailyTask, WidgetRef ref) async {
    try {
      final currentDate = dailyTask.dueDate ?? ref.read(selectedDateProvider) ?? DateTime.now();

      if (currentDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot revert: No valid date found'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Check if revert is possible
      if (!DateHistoryService.canRevert(dailyTask.dateHistory, currentDate)) {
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
        dailyTask.dateHistory,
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
            dateHistory: dailyTask.dateHistory ?? [],
            currentDate: currentDate,
            onDateSelected: (date) => Navigator.pop(context, date),
          ),
        );
      }

      if (targetDate == null) return;

      // Load date_history from cache first
      final cachedHistory = await DateHistoryCache.loadDateHistory(dailyTask.id);
      final taskHistory = cachedHistory ?? dailyTask.dateHistory ?? [];
      
      print('DEBUG: Using history (cached: ${cachedHistory != null}, task: ${dailyTask.dateHistory != null})');

      // Revert date history
      final revertedHistory = DateHistoryService.revertToDate(
        taskHistory,
        targetDate,
      );

      print('DEBUG: Reverted history: $revertedHistory (length: ${revertedHistory.length})');
      
      // Save reverted history to cache
      await DateHistoryCache.saveDateHistory(dailyTask.id, revertedHistory);
      print('DEBUG: Saved reverted history to cache');

      // Update DailyTask via moveTaskToDate with reverted history
      // This already updates the state internally, so we don't need to invalidate dailyScheduleProvider
      await ref
          .read(dailyScheduleProvider.notifier)
          .moveTaskToDate(
            dailyTask.id,
            targetDate,
            carriedForward: false,
            resetCompletion: false,
            dateHistory: revertedHistory,
          );

      // Only refresh tasksBySelectedDateProvider for accordion consistency
      // Don't invalidate dailyScheduleProvider since moveTaskToDate already updated it
      // This prevents flickering and maintains UI consistency for other tasks
      ref.invalidate(tasksBySelectedDateProvider);

      // Show success message
      if (mounted) {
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _revertTaskDate(Task task, WidgetRef ref) async {
    // Try to find matching DailyTask from schedule first
    final schedule = ref.read(dailyScheduleProvider);
    DailyTask? dailyTaskMatch;
    if (schedule != null) {
      final idx = schedule.tasks.indexWhere((t) => t.id == task.id);
      if (idx != -1) {
        dailyTaskMatch = schedule.tasks[idx];
      }
    }

    // If we found a DailyTask, use the optimized revert method
    if (dailyTaskMatch != null) {
      await _revertDailyTaskDate(dailyTaskMatch, ref);
      return;
    }

    // Fallback: Use the old method for tasks not in daily schedule
    await RevertDateFunctions.revertTaskDate(context, task, ref);
  }

  void _revertNCADate(NCA nca, WidgetRef ref) async {
    await RevertDateFunctions.revertNCADate(context, nca, ref);
  }

  void _revertEBUDate(EBU ebu, WidgetRef ref) async {
    await RevertDateFunctions.revertEBUDate(context, ebu, ref);
  }

  void _revertTouchpointDate(Touchpoint touchpoint, WidgetRef ref) async {
    await RevertDateFunctions.revertTouchpointDate(context, touchpoint, ref);
  }

  void _carryForwardTouchpoint(Touchpoint touchpoint, WidgetRef ref) async {
    try {
      print('DEBUG: Carrying forward Touchpoint: ${touchpoint.id}');
      final supabaseService = ref.read(supabaseDataServiceProvider);
      // Get the touchpoint's current date and add 1 day to it
      final currentDate = touchpoint.date;
      final newDate = currentDate.add(const Duration(days: 1));
      
      // Load date history from cache
      final cachedHistory = await DateHistoryCache.loadDateHistory(touchpoint.id);
      List<Map<String, dynamic>> baseHistory;
      if (cachedHistory != null && cachedHistory.isNotEmpty) {
        baseHistory = List.from(cachedHistory);
      } else if (touchpoint.dateHistory != null && touchpoint.dateHistory!.isNotEmpty) {
        baseHistory = List.from(touchpoint.dateHistory!);
      } else {
        baseHistory = DateHistoryService.initializeHistory(currentDate);
      }
      
      // Add carry forward entry
      final updatedHistory = DateHistoryService.addDateChange(
        baseHistory,
        newDate,
        'carry_forward',
        currentDate,
      );
      
      // Save to cache
      await DateHistoryCache.saveDateHistory(touchpoint.id, updatedHistory);
      
      final updatedTouchpoint = touchpoint.copyWith(
        date: newDate,
        dateHistory: updatedHistory,
      );
      await supabaseService.updateTouchpoint(updatedTouchpoint);

      // Immediately refresh all related providers to update UI
      ref.invalidate(touchpointsBySelectedDateProvider);
      ref.invalidate(touchpointsProvider);
      ref.invalidate(dailyScheduleProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(touchpointsBySelectedDateProvider);
      ref.refresh(touchpointsProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ Touchpoint carried forward to ${DateFormat('MMM dd, yyyy').format(newDate)}',
          ),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error carrying forward touchpoint: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  void _carryForwardIncompleteTasks(
    List<DailyTask> tasks,
    WidgetRef ref,
  ) async {
    try {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      int carriedForward = 0;

      for (final task in tasks) {
        if (!task.isCompleted) {
          final updatedTask = task.copyWith(dueDate: tomorrow);
          ref.read(dailyScheduleProvider.notifier).updateTask(updatedTask);
          carriedForward++;
        }
      }

      // Immediately refresh all related providers to update UI
      ref.invalidate(dailyScheduleProvider);
      ref.invalidate(tasksBySelectedDateProvider);

      // Force refresh by reading the providers (triggers immediate reload)
      ref.refresh(dailyScheduleProvider);
      ref.refresh(tasksBySelectedDateProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ $carriedForward incomplete tasks carried forward to ${DateFormat('MMM dd, yyyy').format(tomorrow)}',
          ),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error carrying forward tasks: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  void _addTouchpointNote(Touchpoint touchpoint, WidgetRef ref) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note to Touchpoint'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Note',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (noteController.text.isNotEmpty) {
                try {
                  // Update the touchpoint with the new note
                  final updatedTouchpoint = touchpoint.copyWith(
                    notes: noteController.text.trim(),
                  );

                  // Save to database via SupabaseDataService
                  final supabaseService = ref.read(supabaseDataServiceProvider);
                  await supabaseService.updateTouchpoint(updatedTouchpoint);

                  // Refresh the touchpoints list
                  ref.invalidate(touchpointsBySelectedDateProvider);
                  ref.invalidate(
                    clientTouchpointsProvider(touchpoint.clientId),
                  );

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Note added to touchpoint'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error adding note: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  void _deleteTouchpoint(Touchpoint touchpoint, WidgetRef ref) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Touchpoint'),
        content: Text(
          'Are you sure you want to delete "${touchpoint.title}"? This will move it to the recycle bin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        // Use the proper recycle bin system instead of direct backend deletion
        await ref.read(
          deleteTouchpointProvider((
            clientId: touchpoint.clientId,
            touchpointId: touchpoint.id,
          )).future,
        );

        // Refresh the touchpoints (real-time calendar updates)
        ref.invalidate(touchpointsProvider);
        ref.invalidate(touchpointsBySelectedDateProvider);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Touchpoint moved to recycle bin'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting touchpoint: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _addEBUNote(EBU ebu, WidgetRef ref) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Note to EBU'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(
            labelText: 'Note',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (noteController.text.isNotEmpty) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Note added to EBU')),
                );
              }
            },
            child: const Text('Add Note'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateProfilePicture(XFile image) async {
    try {
      final supabaseService = SupabaseDataService();
      final profileImageUrl = await supabaseService.uploadProfileImage(image);

      // Store the profile image URL persistently
      await ref
          .read(profileImageProvider.notifier)
          .setProfileImage(profileImageUrl);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile picture: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// Separate StatefulWidget for expandable sections
class _ExpandableSectionWidget extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<EBU> entries;
  final WidgetRef ref;
  final bool isManual;
  final Widget Function(EBU entry, int priority, WidgetRef ref)
  buildPriorityCard;
  final Widget Function(EBU entry, WidgetRef ref) buildCompletedEBUCard;

  const _ExpandableSectionWidget({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.entries,
    required this.ref,
    required this.isManual,
    required this.buildPriorityCard,
    required this.buildCompletedEBUCard,
  });

  @override
  State<_ExpandableSectionWidget> createState() =>
      _ExpandableSectionWidgetState();
}

class _ExpandableSectionWidgetState extends State<_ExpandableSectionWidget> {
  bool isExpanded = false; // Default to collapsed

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            onTap: () => setState(() => isExpanded = !isExpanded),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: widget.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: widget.color,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.color.withOpacity(0.7),
                          ),
                        ),
                      ],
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
                children: widget.entries
                    .map(
                      (entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: widget.color == Colors.green
                            ? widget.buildCompletedEBUCard(entry, widget.ref)
                            : widget.buildPriorityCard(
                                entry,
                                entry.calculatedPriority ?? 0,
                                widget.ref,
                              ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}

class _SimpleAccordion<T> extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<T> entries;
  final Widget Function(T entry) itemBuilder;

  const _SimpleAccordion({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.entries,
    required this.itemBuilder,
  });

  @override
  State<_SimpleAccordion<T>> createState() => _SimpleAccordionState<T>();
}

class _SimpleAccordionState<T> extends State<_SimpleAccordion<T>> {
  bool isExpanded = false;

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
                children: [
                  Icon(widget.icon, color: widget.color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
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
                    padding: const EdgeInsets.only(top: 8),
                    child: widget.itemBuilder(entry),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}


