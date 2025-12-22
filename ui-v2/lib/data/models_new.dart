import 'package:freezed_annotation/freezed_annotation.dart';

part 'models_new.freezed.dart';
part 'models_new.g.dart';

// ============================================================================
// NEW SIMPLIFIED TASK SYSTEM MODELS
// ============================================================================

@freezed
class TaskNew with _$TaskNew {
  const factory TaskNew({
    required String id,
    required String title,
    String? description,
    required DateTime dueDate,
    String? time, // Time in HH:mm format (e.g., "09:00")
    @Default(TaskStatusNew.pending) TaskStatusNew status,
    @Default(TaskPriorityNew.normal) TaskPriorityNew priority,
    @JsonKey(name: 'is_all_day') @Default(false) bool isAllDay,
    @Default(false) bool isCarriedForward,
    DateTime? carriedForwardFromDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
    // Completion fields (matching DailyTask pattern)
    @JsonKey(name: 'is_completed') @Default(false) bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  }) = _TaskNew;

  factory TaskNew.fromJson(Map<String, dynamic> json) => _$TaskNewFromJson(json);
}

enum TaskStatusNew {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
  @JsonValue('carried_forward')
  carriedForward,
}

enum TaskPriorityNew {
  @JsonValue('normal')
  normal,
  @JsonValue('priority')
  priority,
}

// ============================================================================
// TASK COUNTS FOR DASHBOARD
// ============================================================================

@freezed
class TaskCounts with _$TaskCounts {
  const factory TaskCounts({
    @Default(0) int totalTasksToday,
    @Default(0) int completedTasksToday,
    @Default(0) int pendingTasksToday,
    @Default(0) int priorityTasksToday,
    @Default(0) int normalTasksToday,
    @Default(0) int carriedForwardTasks,
  }) = _TaskCounts;

  factory TaskCounts.fromJson(Map<String, dynamic> json) => _$TaskCountsFromJson(json);
}

// ============================================================================
// TASK CREATION REQUEST
// ============================================================================

@freezed
class TaskCreationRequest with _$TaskCreationRequest {
  const factory TaskCreationRequest({
    required String title,
    String? description,
    required DateTime dueDate,
    String? time, // Time in HH:mm format (e.g., "09:00")
    @JsonKey(name: 'is_all_day') @Default(false) bool isAllDay,
    @Default(TaskPriorityNew.normal) TaskPriorityNew priority,
  }) = _TaskCreationRequest;

  factory TaskCreationRequest.fromJson(Map<String, dynamic> json) => _$TaskCreationRequestFromJson(json);
}

// ============================================================================
// TASK UPDATE REQUEST
// ============================================================================

@freezed
class TaskUpdateRequest with _$TaskUpdateRequest {
  const factory TaskUpdateRequest({
    String? title,
    String? description,
    DateTime? dueDate,
    String? time, // Time in HH:mm format (e.g., "09:00")
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    @JsonKey(name: 'is_all_day') bool? isAllDay,
    bool? isCarriedForward,
  }) = _TaskUpdateRequest;

  factory TaskUpdateRequest.fromJson(Map<String, dynamic> json) => _$TaskUpdateRequestFromJson(json);
}

// ============================================================================
// TASK FILTER OPTIONS
// ============================================================================

@freezed
class TaskFilter with _$TaskFilter {
  const factory TaskFilter({
    DateTime? date,
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    bool? isCarriedForward,
  }) = _TaskFilter;

  factory TaskFilter.fromJson(Map<String, dynamic> json) => _$TaskFilterFromJson(json);
}

// ============================================================================
// TASK SORT OPTIONS
// ============================================================================

enum TaskSortBy {
  @JsonValue('created_at')
  createdAt,
  @JsonValue('due_date')
  dueDate,
  @JsonValue('priority')
  priority,
  @JsonValue('title')
  title,
}

enum TaskSortOrder {
  @JsonValue('asc')
  ascending,
  @JsonValue('desc')
  descending,
}

@freezed
class TaskSort with _$TaskSort {
  const factory TaskSort({
    @Default(TaskSortBy.createdAt) TaskSortBy sortBy,
    @Default(TaskSortOrder.ascending) TaskSortOrder sortOrder,
  }) = _TaskSort;

  factory TaskSort.fromJson(Map<String, dynamic> json) => _$TaskSortFromJson(json);
}

