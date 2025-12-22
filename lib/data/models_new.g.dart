// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models_new.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskNewImpl _$$TaskNewImplFromJson(Map<String, dynamic> json) =>
    _$TaskNewImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      dueDate: DateTime.parse(json['dueDate'] as String),
      time: json['time'] as String?,
      status:
          $enumDecodeNullable(_$TaskStatusNewEnumMap, json['status']) ??
          TaskStatusNew.pending,
      priority:
          $enumDecodeNullable(_$TaskPriorityNewEnumMap, json['priority']) ??
          TaskPriorityNew.normal,
      isAllDay: json['is_all_day'] as bool? ?? false,
      isCarriedForward: json['isCarriedForward'] as bool? ?? false,
      carriedForwardFromDate: json['carriedForwardFromDate'] == null
          ? null
          : DateTime.parse(json['carriedForwardFromDate'] as String),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      assignedMfdUserId: json['assignedMfdUserId'] as String?,
      isCompleted: json['is_completed'] as bool? ?? false,
      completedAt: json['completed_at'] == null
          ? null
          : DateTime.parse(json['completed_at'] as String),
    );

Map<String, dynamic> _$$TaskNewImplToJson(
  _$TaskNewImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'dueDate': instance.dueDate.toIso8601String(),
  'time': instance.time,
  'status': _$TaskStatusNewEnumMap[instance.status]!,
  'priority': _$TaskPriorityNewEnumMap[instance.priority]!,
  'is_all_day': instance.isAllDay,
  'isCarriedForward': instance.isCarriedForward,
  'carriedForwardFromDate': instance.carriedForwardFromDate?.toIso8601String(),
  'createdAt': instance.createdAt?.toIso8601String(),
  'updatedAt': instance.updatedAt?.toIso8601String(),
  'assignedMfdUserId': instance.assignedMfdUserId,
  'is_completed': instance.isCompleted,
  'completed_at': instance.completedAt?.toIso8601String(),
};

const _$TaskStatusNewEnumMap = {
  TaskStatusNew.pending: 'pending',
  TaskStatusNew.completed: 'completed',
  TaskStatusNew.carriedForward: 'carried_forward',
};

const _$TaskPriorityNewEnumMap = {
  TaskPriorityNew.normal: 'normal',
  TaskPriorityNew.priority: 'priority',
};

_$TaskCountsImpl _$$TaskCountsImplFromJson(Map<String, dynamic> json) =>
    _$TaskCountsImpl(
      totalTasksToday: (json['totalTasksToday'] as num?)?.toInt() ?? 0,
      completedTasksToday: (json['completedTasksToday'] as num?)?.toInt() ?? 0,
      pendingTasksToday: (json['pendingTasksToday'] as num?)?.toInt() ?? 0,
      priorityTasksToday: (json['priorityTasksToday'] as num?)?.toInt() ?? 0,
      normalTasksToday: (json['normalTasksToday'] as num?)?.toInt() ?? 0,
      carriedForwardTasks: (json['carriedForwardTasks'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$TaskCountsImplToJson(_$TaskCountsImpl instance) =>
    <String, dynamic>{
      'totalTasksToday': instance.totalTasksToday,
      'completedTasksToday': instance.completedTasksToday,
      'pendingTasksToday': instance.pendingTasksToday,
      'priorityTasksToday': instance.priorityTasksToday,
      'normalTasksToday': instance.normalTasksToday,
      'carriedForwardTasks': instance.carriedForwardTasks,
    };

_$TaskCreationRequestImpl _$$TaskCreationRequestImplFromJson(
  Map<String, dynamic> json,
) => _$TaskCreationRequestImpl(
  title: json['title'] as String,
  description: json['description'] as String?,
  dueDate: DateTime.parse(json['dueDate'] as String),
  time: json['time'] as String?,
  isAllDay: json['is_all_day'] as bool? ?? false,
  priority:
      $enumDecodeNullable(_$TaskPriorityNewEnumMap, json['priority']) ??
      TaskPriorityNew.normal,
);

Map<String, dynamic> _$$TaskCreationRequestImplToJson(
  _$TaskCreationRequestImpl instance,
) => <String, dynamic>{
  'title': instance.title,
  'description': instance.description,
  'dueDate': instance.dueDate.toIso8601String(),
  'time': instance.time,
  'is_all_day': instance.isAllDay,
  'priority': _$TaskPriorityNewEnumMap[instance.priority]!,
};

_$TaskUpdateRequestImpl _$$TaskUpdateRequestImplFromJson(
  Map<String, dynamic> json,
) => _$TaskUpdateRequestImpl(
  title: json['title'] as String?,
  description: json['description'] as String?,
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  time: json['time'] as String?,
  status: $enumDecodeNullable(_$TaskStatusNewEnumMap, json['status']),
  priority: $enumDecodeNullable(_$TaskPriorityNewEnumMap, json['priority']),
  isAllDay: json['is_all_day'] as bool?,
  isCarriedForward: json['isCarriedForward'] as bool?,
);

Map<String, dynamic> _$$TaskUpdateRequestImplToJson(
  _$TaskUpdateRequestImpl instance,
) => <String, dynamic>{
  'title': instance.title,
  'description': instance.description,
  'dueDate': instance.dueDate?.toIso8601String(),
  'time': instance.time,
  'status': _$TaskStatusNewEnumMap[instance.status],
  'priority': _$TaskPriorityNewEnumMap[instance.priority],
  'is_all_day': instance.isAllDay,
  'isCarriedForward': instance.isCarriedForward,
};

_$TaskFilterImpl _$$TaskFilterImplFromJson(Map<String, dynamic> json) =>
    _$TaskFilterImpl(
      date: json['date'] == null
          ? null
          : DateTime.parse(json['date'] as String),
      status: $enumDecodeNullable(_$TaskStatusNewEnumMap, json['status']),
      priority: $enumDecodeNullable(_$TaskPriorityNewEnumMap, json['priority']),
      isCarriedForward: json['isCarriedForward'] as bool?,
    );

Map<String, dynamic> _$$TaskFilterImplToJson(_$TaskFilterImpl instance) =>
    <String, dynamic>{
      'date': instance.date?.toIso8601String(),
      'status': _$TaskStatusNewEnumMap[instance.status],
      'priority': _$TaskPriorityNewEnumMap[instance.priority],
      'isCarriedForward': instance.isCarriedForward,
    };

_$TaskSortImpl _$$TaskSortImplFromJson(Map<String, dynamic> json) =>
    _$TaskSortImpl(
      sortBy:
          $enumDecodeNullable(_$TaskSortByEnumMap, json['sortBy']) ??
          TaskSortBy.createdAt,
      sortOrder:
          $enumDecodeNullable(_$TaskSortOrderEnumMap, json['sortOrder']) ??
          TaskSortOrder.ascending,
    );

Map<String, dynamic> _$$TaskSortImplToJson(_$TaskSortImpl instance) =>
    <String, dynamic>{
      'sortBy': _$TaskSortByEnumMap[instance.sortBy]!,
      'sortOrder': _$TaskSortOrderEnumMap[instance.sortOrder]!,
    };

const _$TaskSortByEnumMap = {
  TaskSortBy.createdAt: 'created_at',
  TaskSortBy.dueDate: 'due_date',
  TaskSortBy.priority: 'priority',
  TaskSortBy.title: 'title',
};

const _$TaskSortOrderEnumMap = {
  TaskSortOrder.ascending: 'asc',
  TaskSortOrder.descending: 'desc',
};
