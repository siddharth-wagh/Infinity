import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/universal_original_wrapper.dart';
import '../../services/supabase_data_service.dart';
import '../../services/date_history_service.dart';
import '../../widgets/revert_date_button.dart';
import '../../widgets/consistent_action_button.dart';
import '../../features/dashboard/revert_date_functions.dart';

enum WorkdeskCategory { tasks, nca, ebu, touchpoints }

class WorkdeskScreen extends HookConsumerWidget {
  const WorkdeskScreen({super.key});

  // Shared color palette for consistent UI feedback
  static const Color successGreen = Color(0xFF10B981);
  static const Color dangerRed = Color(0xFFEF4444);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = useState<WorkdeskCategory>(WorkdeskCategory.tasks);
    final viewMode = useState<String>('list');
    final searchQuery = useState<String>('');
    final scrollController = useScrollController();

    // Watch data providers based on selected category
    final tasksAsync = ref.watch(tasksBySelectedDateProvider);
    final ncaAsync = ref.watch(ncaEntriesProvider);
    final ebuAsync = ref.watch(ebuEntriesProvider);
    final touchpointsAsync = ref.watch(touchpointsProvider);

    // Combine all items into a unified list based on selected category
    final itemsList = useMemoized(() {
      switch (selectedCategory.value) {
        case WorkdeskCategory.tasks:
          return tasksAsync.maybeWhen(
            data: (tasks) => tasks.map((t) => _WorkdeskItem.fromTask(t)).toList(),
            orElse: () => <_WorkdeskItem>[],
          );
        case WorkdeskCategory.nca:
          return ncaAsync.maybeWhen(
            data: (ncas) => ncas.map((n) => _WorkdeskItem.fromNCA(n)).toList(),
            orElse: () => <_WorkdeskItem>[],
          );
        case WorkdeskCategory.ebu:
          return ebuAsync.maybeWhen(
            data: (ebus) => ebus.map((e) => _WorkdeskItem.fromEBU(e)).toList(),
            orElse: () => <_WorkdeskItem>[],
          );
        case WorkdeskCategory.touchpoints:
          return touchpointsAsync.maybeWhen(
            data: (tps) => tps.map((t) => _WorkdeskItem.fromTouchpoint(t)).toList(),
            orElse: () => <_WorkdeskItem>[],
          );
      }
    }, [selectedCategory.value, tasksAsync, ncaAsync, ebuAsync, touchpointsAsync]);

    // Filter items based on search query
    final filteredItems = useMemoized(() {
      if (searchQuery.value.isEmpty) return itemsList;
      final query = searchQuery.value.toLowerCase();
      return itemsList.where((item) => 
        item.title.toLowerCase().contains(query) ||
        item.meta.toLowerCase().contains(query)
      ).toList();
    }, [itemsList, searchQuery.value]);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Shardul AI — Workdesk'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearchDialog(context, searchQuery),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(context),
          ),
        ],
      ),
      body: UniversalOriginalWrapper.dashboard(
        scrollController: scrollController,
        child: Column(
          children: [
            // Category segmented control
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SegmentedButton<WorkdeskCategory>(
                segments: const [
                  ButtonSegment(value: WorkdeskCategory.tasks, label: Text('Tasks')),
                  ButtonSegment(value: WorkdeskCategory.nca, label: Text('NCA')),
                  ButtonSegment(value: WorkdeskCategory.ebu, label: Text('EBU')),
                  ButtonSegment(value: WorkdeskCategory.touchpoints, label: Text('Touchpoints')),
                ],
                selected: {selectedCategory.value},
                onSelectionChanged: (Set<WorkdeskCategory> newSelection) {
                  selectedCategory.value = newSelection.first;
                },
              ),
            ),

            // Summary row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing: ${_getCategoryName(selectedCategory.value)} — ${filteredItems.length} items',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Row(
                      children: [
                        TextButton(
                          onPressed: () => _refreshCategory(ref, selectedCategory.value, context),
                          child: const Text('Refresh'),
                        ),
                        DropdownButton<String>(
                          value: viewMode.value,
                          items: const [
                            DropdownMenuItem(value: 'list', child: Text('List')),
                            DropdownMenuItem(value: 'compact', child: Text('Compact')),
                          ],
                          onChanged: (value) => viewMode.value = value!,
                        ),
                      ],
                  ),
                ],
              ),
            ),

            // List container
            Expanded(
              child: filteredItems.isEmpty
                  ? Center(
                      child: Text(
                        'No ${_getCategoryName(selectedCategory.value)} found',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey,
                            ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = filteredItems[index];
                        return _buildSwipeableItem(
                          context,
                          item,
                          selectedCategory.value,
                          ref,
                          onCarryForward: () => _onCarryForward(item, selectedCategory.value, ref, context),
                          onReschedule: () => _showRescheduleDialogImpl(context, item, ref),
                          onDelete: () => _showDeleteDialogImpl(context, item, ref),
                        );
                      },
                    ),
            ),

            // Bottom AI hint
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Tip: Use Shardul AI by typing: 'Add task: meet client on 2025-11-02 10:00 — category: EBU'",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.blue.shade900,
                    ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialogImpl(context, selectedCategory.value);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSwipeableItem(
    BuildContext context,
    _WorkdeskItem item,
    WorkdeskCategory category,
    WidgetRef ref, {
    required VoidCallback onCarryForward,
    required VoidCallback onReschedule,
    required VoidCallback onDelete,
    VoidCallback? onRevert,
  }) {
    return Dismissible(
      key: Key(item.id),
      background: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFEDE7F6), // Purple background for right swipe
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.schedule, color: Colors.purple),
              onPressed: onReschedule,
            ),
            IconButton(
              icon: const Icon(Icons.forward, color: Colors.purple),
              onPressed: onCarryForward,
            ),
          ],
        ),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE), // Red background for left swipe
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          // Swipe left = delete
          onDelete();
          return false; // Let dialog handle deletion
        }
        return false; // Don't auto-dismiss
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.category} • ${item.meta}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Revert Date Button
                if (onRevert != null)
                  Builder(
                    builder: (context) {
                      // Get date history from the item
                      List<Map<String, dynamic>>? dateHistory;
                      DateTime? currentDate;
                      
                      switch (category) {
                        case WorkdeskCategory.tasks:
                          final task = item.originalData as Task;
                          dateHistory = task.dateHistory;
                          currentDate = task.dueDate != null
                              ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
                              : null;
                          break;
                        case WorkdeskCategory.nca:
                          final nca = item.originalData as NCA;
                          dateHistory = nca.dateHistory;
                          currentDate = nca.dueDate ?? nca.date;
                          break;
                        case WorkdeskCategory.ebu:
                          final ebu = item.originalData as EBU;
                          dateHistory = ebu.dateHistory;
                          currentDate = ebu.dueDate ?? ebu.date;
                          break;
                        case WorkdeskCategory.touchpoints:
                          final touchpoint = item.originalData as Touchpoint;
                          dateHistory = touchpoint.dateHistory;
                          currentDate = touchpoint.date;
                          break;
                      }
                      
                      return RevertDateButton(
                        dateHistory: dateHistory,
                        currentDate: currentDate,
                        onPressed: onRevert,
                        isEnabled: DateHistoryService.canRevert(dateHistory, currentDate),
                      );
                    },
                  ),
                if (onRevert != null) const SizedBox(width: 4),
                ConsistentActionButton(
                  icon: Icons.arrow_forward,
                  onPressed: onCarryForward,
                  tooltip: 'Carry forward',
                  type: ActionButtonType.forward,
                ),
                ConsistentActionButton(
                  icon: Icons.calendar_today,
                  onPressed: onReschedule,
                  tooltip: 'Reschedule',
                  type: ActionButtonType.calendar,
                ),
                ConsistentActionButton(
                  icon: Icons.edit,
                  onPressed: () => _openItemMenu(context, item, category, ref, onCarryForward, onReschedule, onDelete),
                  tooltip: 'More options',
                  type: ActionButtonType.edit,
                ),
                ConsistentActionButton(
                  icon: Icons.delete_outline,
                  onPressed: onDelete,
                  tooltip: 'Delete',
                  type: ActionButtonType.delete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getCategoryName(WorkdeskCategory category) {
    switch (category) {
      case WorkdeskCategory.tasks:
        return 'Tasks';
      case WorkdeskCategory.nca:
        return 'NCA';
      case WorkdeskCategory.ebu:
        return 'EBU';
      case WorkdeskCategory.touchpoints:
        return 'Touchpoints';
    }
  }

  void _showSearchDialog(BuildContext context, ValueNotifier<String> searchQuery) {
    final controller = TextEditingController(text: searchQuery.value);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Search items...'),
          onChanged: (value) => searchQuery.value = value,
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

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filters'),
        content: const Text('Filter options coming soon...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _refreshCategory(WidgetRef ref, WorkdeskCategory category, BuildContext context) {
    switch (category) {
      case WorkdeskCategory.tasks:
        ref.invalidate(tasksBySelectedDateProvider);
        break;
      case WorkdeskCategory.nca:
        ref.invalidate(ncaEntriesProvider);
        break;
      case WorkdeskCategory.ebu:
        ref.invalidate(ebuEntriesProvider);
        break;
      case WorkdeskCategory.touchpoints:
        ref.invalidate(touchpointsProvider);
        break;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Refreshed')),
    );
  }

  void _onRevertDate(_WorkdeskItem item, WorkdeskCategory category, WidgetRef ref, BuildContext context) async {
    try {
      switch (category) {
        case WorkdeskCategory.tasks:
          final task = item.originalData as Task;
          await RevertDateFunctions.revertTaskDate(context, task, ref);
          break;
        case WorkdeskCategory.nca:
          final nca = item.originalData as NCA;
          await RevertDateFunctions.revertNCADate(context, nca, ref);
          break;
        case WorkdeskCategory.ebu:
          final ebu = item.originalData as EBU;
          await RevertDateFunctions.revertEBUDate(context, ebu, ref);
          break;
        case WorkdeskCategory.touchpoints:
          final touchpoint = item.originalData as Touchpoint;
          await RevertDateFunctions.revertTouchpointDate(context, touchpoint, ref);
          break;
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error reverting date: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _onCarryForward(_WorkdeskItem item, WorkdeskCategory category, WidgetRef ref, BuildContext context) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      DateTime? newDate;

      switch (category) {
        case WorkdeskCategory.tasks:
          final task = item.originalData as Task;
          // Get the task's current due date and add 1 day to it
          final currentDueDate = task.dueDate != null 
              ? DateFormat('yyyy-MM-dd').parse(task.dueDate!)
              : DateTime.now();
          newDate = currentDueDate.add(const Duration(days: 1));
          
          // Tasks are handled via dailyScheduleProvider
          final scheduleNotifier = ref.read(dailyScheduleProvider.notifier);
          await scheduleNotifier.moveTaskToDate(
            task.id,
            newDate,
            carriedForward: true,
            resetCompletion: true,
          );
          ref.invalidate(tasksBySelectedDateProvider);
          ref.invalidate(dailyScheduleProvider);
          break;

        case WorkdeskCategory.nca:
          final nca = item.originalData as NCA;
          // Get the NCA's current due date and add 1 day to it
          final currentDueDate = nca.dueDate ?? nca.date ?? DateTime.now();
          newDate = currentDueDate.add(const Duration(days: 1));
          
          // Update date history
          final updatedHistory = DateHistoryService.addDateChange(
            nca.dateHistory,
            newDate,
            'carry_forward',
            currentDueDate,
          );
          
          final updatedNCA = nca.copyWith(
            dueDate: newDate,
            dateHistory: updatedHistory,
          );
          await supabaseService.updateNCAEntry(updatedNCA);
          ref.invalidate(ncaEntriesProvider);
          ref.invalidate(ncaBySelectedDateProvider);
          ref.refresh(ncaEntriesProvider);
          break;

        case WorkdeskCategory.ebu:
          final ebu = item.originalData as EBU;
          // Get the EBU's current due date and add 1 day to it
          final currentDueDate = ebu.dueDate ?? ebu.date ?? DateTime.now();
          newDate = currentDueDate.add(const Duration(days: 1));
          
          // Update date history
          final updatedHistory = DateHistoryService.addDateChange(
            ebu.dateHistory,
            newDate,
            'carry_forward',
            currentDueDate,
          );
          
          final updatedEBU = ebu.copyWith(
            dueDate: newDate,
            dateHistory: updatedHistory,
          );
          await supabaseService.updateEBUEntry(updatedEBU);
          ref.invalidate(ebuEntriesProvider);
          ref.invalidate(ebuBySelectedDateProvider);
          ref.refresh(ebuEntriesProvider);
          break;

        case WorkdeskCategory.touchpoints:
          final touchpoint = item.originalData as Touchpoint;
          // Get the touchpoint's current date and add 1 day to it
          final currentDate = touchpoint.date ?? DateTime.now();
          newDate = currentDate.add(const Duration(days: 1));
          
          // Update date history
          final updatedHistory = DateHistoryService.addDateChange(
            touchpoint.dateHistory,
            newDate,
            'carry_forward',
            currentDate,
          );
          
          final updatedTouchpoint = touchpoint.copyWith(
            date: newDate,
            dateHistory: updatedHistory,
          );
          await supabaseService.updateTouchpoint(updatedTouchpoint);
          ref.invalidate(touchpointsProvider);
          ref.refresh(touchpointsProvider);
          break;
      }

      if (context.mounted && newDate != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ ${item.title} carried forward to ${DateFormat('MMM dd, yyyy').format(newDate)}'),
            backgroundColor: successGreen,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error carrying forward: $e'),
            backgroundColor: dangerRed,
          ),
        );
      }
    }
  }

  void _openItemMenu(
    BuildContext context,
    _WorkdeskItem item,
    WorkdeskCategory category,
    WidgetRef ref,
    VoidCallback onCarryForward,
    VoidCallback onReschedule,
    VoidCallback onDelete,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.forward),
            title: const Text('Carry Forward'),
            onTap: () {
              Navigator.pop(context);
              onCarryForward();
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Reschedule'),
            onTap: () {
              Navigator.pop(context);
              onReschedule();
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Delete', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              onDelete();
            },
          ),
        ],
      ),
    );
  }

  void _showAddDialogImpl(
    BuildContext parentContext,
    WorkdeskCategory category,
  ) {
    final titleController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        DateTime selectedDate = DateTime.now();
        WorkdeskCategory selectedCategoryForAdd = category;

        return StatefulBuilder(
          builder: (dialogContentContext, setState) => AlertDialog(
            title: Text('Add new ${_getCategoryName(selectedCategoryForAdd)} item'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Enter title',
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<WorkdeskCategory>(
                      value: selectedCategoryForAdd,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(value: WorkdeskCategory.tasks, child: Text('Tasks')),
                        DropdownMenuItem(value: WorkdeskCategory.nca, child: Text('NCA')),
                        DropdownMenuItem(value: WorkdeskCategory.ebu, child: Text('EBU')),
                        DropdownMenuItem(value: WorkdeskCategory.touchpoints, child: Text('Touchpoints')),
                      ],
                      onChanged: (value) => setState(() => selectedCategoryForAdd = value!),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null && dialogContext.mounted) {
                          setState(() => selectedDate = picked);
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Due date'),
                        child: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        hintText: 'Enter notes (optional)',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  // TODO: Implement actual add functionality
                  Navigator.pop(dialogContext);
                  if (!parentContext.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(content: Text('Add ${_getCategoryName(selectedCategoryForAdd)} - Coming soon')),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRescheduleDialogImpl(
    BuildContext parentContext,
    _WorkdeskItem item,
    WidgetRef ref,
  ) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        DateTime selectedDate = item.dueDate ?? DateTime.now();
        String shiftMode = 'none';

        return StatefulBuilder(
          builder: (dialogContentContext, setState) => AlertDialog(
            title: const Text('Reschedule item'),
            content: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(dialogContentContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate: selectedDate,
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null && dialogContext.mounted) {
                        setState(() => selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'New due date'),
                      child: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: shiftMode,
                    decoration: const InputDecoration(labelText: 'Quick shift'),
                    items: const [
                      DropdownMenuItem(value: 'none', child: Text('No carry forward')),
                      DropdownMenuItem(value: 'day', child: Text('Carry +1 day')),
                      DropdownMenuItem(value: 'week', child: Text('Carry +1 week')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        shiftMode = value!;
                        if (value == 'day') {
                          selectedDate = DateTime.now().add(const Duration(days: 1));
                        } else if (value == 'week') {
                          selectedDate = DateTime.now().add(const Duration(days: 7));
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  _applyReschedule(
                    dialogContext: dialogContext,
                    parentContext: parentContext,
                    item: item,
                    newDate: selectedDate,
                    ref: ref,
                  );
                },
                child: const Text('Apply'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteDialogImpl(
    BuildContext parentContext,
    _WorkdeskItem item,
    WidgetRef ref,
  ) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete item?'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This will remove "${item.title}" permanently.',
                style: Theme.of(dialogContext).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'This action cannot be undone.',
                style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _confirmDeleteItem(
              dialogContext: dialogContext,
              parentContext: parentContext,
              item: item,
              ref: ref,
            ),
            style: ElevatedButton.styleFrom(backgroundColor: dangerRed),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _applyReschedule({
    required BuildContext dialogContext,
    required BuildContext parentContext,
    required _WorkdeskItem item,
    required DateTime newDate,
    required WidgetRef ref,
  }) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      
      switch (item.category) {
        case 'Tasks':
          final task = item.originalData as Task;
          // Tasks handled via dailyScheduleProvider
          final scheduleNotifier = ref.read(dailyScheduleProvider.notifier);
          await scheduleNotifier.moveTaskToDate(task.id, newDate);
          ref.invalidate(tasksBySelectedDateProvider);
          ref.invalidate(dailyScheduleProvider);
          break;

        case 'NCA':
          final nca = item.originalData as NCA;
          final updatedNCA = nca.copyWith(dueDate: newDate);
          await supabaseService.updateNCAEntry(updatedNCA);
          ref.invalidate(ncaEntriesProvider);
          ref.refresh(ncaEntriesProvider);
          break;

        case 'EBU':
          final ebu = item.originalData as EBU;
          final updatedEBU = ebu.copyWith(dueDate: newDate);
          await supabaseService.updateEBUEntry(updatedEBU);
          ref.invalidate(ebuEntriesProvider);
          ref.refresh(ebuEntriesProvider);
          break;

        case 'Touchpoints':
          final touchpoint = item.originalData as Touchpoint;
          final updatedTouchpoint = touchpoint.copyWith(date: newDate);
          await supabaseService.updateTouchpoint(updatedTouchpoint);
          ref.invalidate(touchpointsProvider);
          ref.refresh(touchpointsProvider);
          break;
      }

      if (!dialogContext.mounted || !parentContext.mounted) {
        return;
      }
      Navigator.pop(dialogContext);
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text('✅ ${item.title} rescheduled to ${DateFormat('MMM dd, yyyy').format(newDate)}'),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      if (dialogContext.mounted) {
        Navigator.pop(dialogContext);
      }
      if (!parentContext.mounted) {
        return;
      }
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text('Error rescheduling: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

  Future<void> _confirmDeleteItem({
    required BuildContext dialogContext,
    required BuildContext parentContext,
    required _WorkdeskItem item,
    required WidgetRef ref,
  }) async {
    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);

      switch (item.category) {
        case 'Tasks':
          final task = item.originalData as Task;
          await supabaseService.deleteTask(task.id);
          ref.invalidate(tasksBySelectedDateProvider);
          ref.invalidate(dailyScheduleProvider);
          break;

        case 'NCA':
          final nca = item.originalData as NCA;
          await supabaseService.deleteNCAEntry(nca.id);
          ref.invalidate(ncaEntriesProvider);
          ref.refresh(ncaEntriesProvider);
          break;

        case 'EBU':
          final ebu = item.originalData as EBU;
          await supabaseService.deleteEBUEntry(ebu.id);
          ref.invalidate(ebuEntriesProvider);
          ref.refresh(ebuEntriesProvider);
          break;

        case 'Touchpoints':
          final touchpoint = item.originalData as Touchpoint;
          await supabaseService.deleteClientTouchpoint(touchpoint.clientId, touchpoint.id);
          ref.invalidate(touchpointsProvider);
          ref.refresh(touchpointsProvider);
          break;
      }

      if (!dialogContext.mounted || !parentContext.mounted) {
        return;
      }
      Navigator.pop(dialogContext);
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text('✅ ${item.title} deleted'),
          backgroundColor: successGreen,
        ),
      );
    } catch (e) {
      if (dialogContext.mounted) {
        Navigator.pop(dialogContext);
      }
      if (!parentContext.mounted) {
        return;
      }
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text('Error deleting: $e'),
          backgroundColor: dangerRed,
        ),
      );
    }
  }

}

// Unified item model for all categories
class _WorkdeskItem {
  final String id;
  final String title;
  final String meta;
  final String category;
  final DateTime? dueDate;
  final dynamic originalData; // Original Task, NCA, EBU, or Touchpoint

  _WorkdeskItem({
    required this.id,
    required this.title,
    required this.meta,
    required this.category,
    this.dueDate,
    this.originalData,
  });

  factory _WorkdeskItem.fromTask(Task task) {
    return _WorkdeskItem(
      id: task.id,
      title: task.title,
      meta: '${task.clientName ?? 'No Client'} • Due: ${task.dueDate}',
      category: 'Tasks',
      dueDate: DateTime.tryParse(task.dueDate),
      originalData: task,
    );
  }

  factory _WorkdeskItem.fromNCA(NCA nca) {
    final dueDate = nca.dueDate ?? nca.date;
    return _WorkdeskItem(
      id: nca.id,
      title: nca.prospectName ?? nca.title ?? 'NCA Entry',
      meta: 'Amount: ${nca.amount} • ${DateFormat('MMM dd, yyyy').format(dueDate)}',
      category: 'NCA',
      dueDate: dueDate,
      originalData: nca,
    );
  }

  factory _WorkdeskItem.fromEBU(EBU ebu) {
    return _WorkdeskItem(
      id: ebu.id,
      title: ebu.title ?? ebu.taskDescription ?? 'EBU Entry',
      meta: 'Client ID: ${ebu.clientId} • Amount: ${ebu.amount} • ${DateFormat('MMM dd, yyyy').format(ebu.date)}',
      category: 'EBU',
      dueDate: ebu.date,
      originalData: ebu,
    );
  }

  factory _WorkdeskItem.fromTouchpoint(Touchpoint touchpoint) {
    return _WorkdeskItem(
      id: touchpoint.id,
      title: touchpoint.title,
      meta: 'Client: ${touchpoint.clientId} • ${DateFormat('MMM dd, yyyy').format(touchpoint.date)}',
      category: 'Touchpoints',
      dueDate: touchpoint.date,
      originalData: touchpoint,
    );
  }
}
