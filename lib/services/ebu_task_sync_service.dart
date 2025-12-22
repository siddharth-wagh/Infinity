import 'package:uuid/uuid.dart';
import '../data/models.dart';
import 'supabase_data_service.dart';

class EbuTaskSyncService {
  static final _uuid = Uuid();
  
  /// Creates a Task from an EBU entry to ensure synchronization
  static Task createTaskFromEbu(EBU ebuEntry, String clientName) {
    return Task(
      id: _uuid.v4(),
      title: ebuEntry.taskDescription ?? 'EBU Task: ${ebuEntry.process ?? 'Follow-up'}',
      dueDate: ebuEntry.dueDate?.toIso8601String() ?? ebuEntry.date.toIso8601String(),
      status: TaskStatus.pending,
      clientName: clientName,
      amount: ebuEntry.amount,
      remark: ebuEntry.remark ?? ebuEntry.notes,
      closingDate: ebuEntry.closingDate?.toIso8601String(),
      businessOpportunity: ebuEntry.businessOpportunityType?.toString().split('.').last,
      priority: _mapEbuStatusToTaskPriority(ebuEntry.status),
      taskSubcategory: TaskSubcategory.ebu,
    );
  }
  
  /// Creates an EBU entry from a Task to ensure synchronization
  static EBU createEbuFromTask(Task task, String clientId) {
    return EBU(
      id: _uuid.v4(),
      clientId: clientId,
      date: DateTime.tryParse(task.dueDate) ?? DateTime.now(),
      amount: task.amount ?? 0.0,
      month: DateTime.tryParse(task.dueDate)?.month.toString(),
      process: task.businessOpportunity ?? 'Follow-up',
      taskMedium: 'Meeting', // Default for tasks
      taskSubType: task.taskSubcategory?.toString().split('.').last,
      taskType: 'Follow-up',
      taskDescription: task.title,
      remark: task.remark,
      closingDate: task.closingDate != null ? DateTime.tryParse(task.closingDate!) : null,
      dueDate: DateTime.tryParse(task.dueDate),
      businessOpportunityOpened: task.businessOpportunity != null,
      businessOpportunityType: _mapTaskBusinessOpportunity(task.businessOpportunity),
      status: _mapTaskStatusToEbuStatus(task.status),
      calculatedPriority: _mapTaskPriorityToEbuPriority(task.priority),
      priorityReason: 'Auto-synced from Task',
    );
  }
  
  /// Maps EBU status to Task priority
  static TaskPriority _mapEbuStatusToTaskPriority(EbuStatus? status) {
    switch (status) {
      case EbuStatus.followup:
        return TaskPriority.p0; // High priority for follow-ups
      case EbuStatus.closedBySelf:
      case EbuStatus.closedByOther:
        return TaskPriority.p2; // Low priority for closed items
      case EbuStatus.cancelled:
        return TaskPriority.p2; // Low priority for cancelled items
      default:
        return TaskPriority.p1; // Medium priority by default
    }
  }
  
  /// Maps Task priority to EBU priority
  static int _mapTaskPriorityToEbuPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.p0:
        return 100; // High priority
      case TaskPriority.p1:
        return 50; // Medium priority
      case TaskPriority.p2:
        return 10; // Low priority
    }
  }
  
  /// Maps Task business opportunity to EBU business opportunity type
  static BusinessOpportunity? _mapTaskBusinessOpportunity(String? businessOpportunity) {
    if (businessOpportunity == null) return null;
    
    switch (businessOpportunity.toLowerCase()) {
      case 'sip':
        return BusinessOpportunity.sip;
      case 'lumpsum':
        return BusinessOpportunity.lumpsum;
      case 'swp':
        return BusinessOpportunity.swp;
      case 'term':
        return BusinessOpportunity.term;
      case 'mediclaim':
        return BusinessOpportunity.mediclaim;
      case 'referrals':
        return BusinessOpportunity.referrals;
      case 'newdemat':
        return BusinessOpportunity.newDemat;
      default:
        return BusinessOpportunity.other;
    }
  }
  
  /// Maps Task status to EBU status
  static EbuStatus _mapTaskStatusToEbuStatus(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return EbuStatus.followup;
      case TaskStatus.completed:
        return EbuStatus.closedBySelf;
      case TaskStatus.overdue:
        return EbuStatus.followup;
    }
  }
  
  /// Checks if a Task and EBU entry are duplicates
  static bool areDuplicates(Task task, EBU ebuEntry) {
    // Check if they have the same client, date, and similar description
    final taskDate = DateTime.tryParse(task.dueDate);
    if (taskDate == null) return false;
    
    final isSameDate = taskDate.year == ebuEntry.date.year &&
                       taskDate.month == ebuEntry.date.month &&
                       taskDate.day == ebuEntry.date.day;
    
    final isSimilarDescription = task.title.toLowerCase().contains(ebuEntry.taskDescription?.toLowerCase() ?? '') ||
                                (ebuEntry.taskDescription?.toLowerCase().contains(task.title.toLowerCase()) ?? false);
    
    return isSameDate && isSimilarDescription;
  }
  
  /// Syncs EBU entry to Task (creates task if doesn't exist)
  static Future<void> syncEbuToTask(EBU ebuEntry, String clientName, SupabaseDataService supabaseService) async {
    try {
      // Create task from EBU entry
      final task = createTaskFromEbu(ebuEntry, clientName);
      
      // Add task to the client
      await supabaseService.addTask(task, ebuEntry.clientId);
      
      print('EBU Task Sync: Created task "${task.title}" for client $clientName');
    } catch (e) {
      print('EBU Task Sync Error: Failed to create task from EBU entry: $e');
    }
  }
  
  /// Syncs Task to EBU entry (creates EBU if doesn't exist)
  static Future<void> syncTaskToEbu(Task task, String clientId, SupabaseDataService supabaseService) async {
    try {
      // Create EBU entry from task
      final ebuEntry = createEbuFromTask(task, clientId);
      
      // Add EBU entry
      await supabaseService.addEBUEntry(ebuEntry);
      
      print('Task EBU Sync: Created EBU entry "${ebuEntry.taskDescription}" for client $clientId');
    } catch (e) {
      print('Task EBU Sync Error: Failed to create EBU entry from task: $e');
    }
  }
}
