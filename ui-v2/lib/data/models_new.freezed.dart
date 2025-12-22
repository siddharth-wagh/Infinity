// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models_new.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

TaskNew _$TaskNewFromJson(Map<String, dynamic> json) {
  return _TaskNew.fromJson(json);
}

/// @nodoc
mixin _$TaskNew {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  String? get time =>
      throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  TaskStatusNew get status => throw _privateConstructorUsedError;
  TaskPriorityNew get priority => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_all_day')
  bool get isAllDay => throw _privateConstructorUsedError;
  bool get isCarriedForward => throw _privateConstructorUsedError;
  DateTime? get carriedForwardFromDate => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // Completion fields (matching DailyTask pattern)
  @JsonKey(name: 'is_completed')
  bool get isCompleted => throw _privateConstructorUsedError;
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt => throw _privateConstructorUsedError;

  /// Serializes this TaskNew to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskNew
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskNewCopyWith<TaskNew> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskNewCopyWith<$Res> {
  factory $TaskNewCopyWith(TaskNew value, $Res Function(TaskNew) then) =
      _$TaskNewCopyWithImpl<$Res, TaskNew>;
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    DateTime dueDate,
    String? time,
    TaskStatusNew status,
    TaskPriorityNew priority,
    @JsonKey(name: 'is_all_day') bool isAllDay,
    bool isCarriedForward,
    DateTime? carriedForwardFromDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  });
}

/// @nodoc
class _$TaskNewCopyWithImpl<$Res, $Val extends TaskNew>
    implements $TaskNewCopyWith<$Res> {
  _$TaskNewCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskNew
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = null,
    Object? time = freezed,
    Object? status = null,
    Object? priority = null,
    Object? isAllDay = null,
    Object? isCarriedForward = null,
    Object? carriedForwardFromDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? assignedMfdUserId = freezed,
    Object? isCompleted = null,
    Object? completedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            dueDate: null == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TaskStatusNew,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriorityNew,
            isAllDay: null == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool,
            isCarriedForward: null == isCarriedForward
                ? _value.isCarriedForward
                : isCarriedForward // ignore: cast_nullable_to_non_nullable
                      as bool,
            carriedForwardFromDate: freezed == carriedForwardFromDate
                ? _value.carriedForwardFromDate
                : carriedForwardFromDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            isCompleted: null == isCompleted
                ? _value.isCompleted
                : isCompleted // ignore: cast_nullable_to_non_nullable
                      as bool,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskNewImplCopyWith<$Res> implements $TaskNewCopyWith<$Res> {
  factory _$$TaskNewImplCopyWith(
    _$TaskNewImpl value,
    $Res Function(_$TaskNewImpl) then,
  ) = __$$TaskNewImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    DateTime dueDate,
    String? time,
    TaskStatusNew status,
    TaskPriorityNew priority,
    @JsonKey(name: 'is_all_day') bool isAllDay,
    bool isCarriedForward,
    DateTime? carriedForwardFromDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  });
}

/// @nodoc
class __$$TaskNewImplCopyWithImpl<$Res>
    extends _$TaskNewCopyWithImpl<$Res, _$TaskNewImpl>
    implements _$$TaskNewImplCopyWith<$Res> {
  __$$TaskNewImplCopyWithImpl(
    _$TaskNewImpl _value,
    $Res Function(_$TaskNewImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskNew
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = null,
    Object? time = freezed,
    Object? status = null,
    Object? priority = null,
    Object? isAllDay = null,
    Object? isCarriedForward = null,
    Object? carriedForwardFromDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? assignedMfdUserId = freezed,
    Object? isCompleted = null,
    Object? completedAt = freezed,
  }) {
    return _then(
      _$TaskNewImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        dueDate: null == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TaskStatusNew,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriorityNew,
        isAllDay: null == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool,
        isCarriedForward: null == isCarriedForward
            ? _value.isCarriedForward
            : isCarriedForward // ignore: cast_nullable_to_non_nullable
                  as bool,
        carriedForwardFromDate: freezed == carriedForwardFromDate
            ? _value.carriedForwardFromDate
            : carriedForwardFromDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        isCompleted: null == isCompleted
            ? _value.isCompleted
            : isCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskNewImpl implements _TaskNew {
  const _$TaskNewImpl({
    required this.id,
    required this.title,
    this.description,
    required this.dueDate,
    this.time,
    this.status = TaskStatusNew.pending,
    this.priority = TaskPriorityNew.normal,
    @JsonKey(name: 'is_all_day') this.isAllDay = false,
    this.isCarriedForward = false,
    this.carriedForwardFromDate,
    this.createdAt,
    this.updatedAt,
    this.assignedMfdUserId,
    @JsonKey(name: 'is_completed') this.isCompleted = false,
    @JsonKey(name: 'completed_at') this.completedAt,
  });

  factory _$TaskNewImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskNewImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime dueDate;
  @override
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey()
  final TaskStatusNew status;
  @override
  @JsonKey()
  final TaskPriorityNew priority;
  @override
  @JsonKey(name: 'is_all_day')
  final bool isAllDay;
  @override
  @JsonKey()
  final bool isCarriedForward;
  @override
  final DateTime? carriedForwardFromDate;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  @override
  final String? assignedMfdUserId;
  // Completion fields (matching DailyTask pattern)
  @override
  @JsonKey(name: 'is_completed')
  final bool isCompleted;
  @override
  @JsonKey(name: 'completed_at')
  final DateTime? completedAt;

  @override
  String toString() {
    return 'TaskNew(id: $id, title: $title, description: $description, dueDate: $dueDate, time: $time, status: $status, priority: $priority, isAllDay: $isAllDay, isCarriedForward: $isCarriedForward, carriedForwardFromDate: $carriedForwardFromDate, createdAt: $createdAt, updatedAt: $updatedAt, assignedMfdUserId: $assignedMfdUserId, isCompleted: $isCompleted, completedAt: $completedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskNewImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay) &&
            (identical(other.isCarriedForward, isCarriedForward) ||
                other.isCarriedForward == isCarriedForward) &&
            (identical(other.carriedForwardFromDate, carriedForwardFromDate) ||
                other.carriedForwardFromDate == carriedForwardFromDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    description,
    dueDate,
    time,
    status,
    priority,
    isAllDay,
    isCarriedForward,
    carriedForwardFromDate,
    createdAt,
    updatedAt,
    assignedMfdUserId,
    isCompleted,
    completedAt,
  );

  /// Create a copy of TaskNew
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskNewImplCopyWith<_$TaskNewImpl> get copyWith =>
      __$$TaskNewImplCopyWithImpl<_$TaskNewImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskNewImplToJson(this);
  }
}

abstract class _TaskNew implements TaskNew {
  const factory _TaskNew({
    required final String id,
    required final String title,
    final String? description,
    required final DateTime dueDate,
    final String? time,
    final TaskStatusNew status,
    final TaskPriorityNew priority,
    @JsonKey(name: 'is_all_day') final bool isAllDay,
    final bool isCarriedForward,
    final DateTime? carriedForwardFromDate,
    final DateTime? createdAt,
    final DateTime? updatedAt,
    final String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') final bool isCompleted,
    @JsonKey(name: 'completed_at') final DateTime? completedAt,
  }) = _$TaskNewImpl;

  factory _TaskNew.fromJson(Map<String, dynamic> json) = _$TaskNewImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get description;
  @override
  DateTime get dueDate;
  @override
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  TaskStatusNew get status;
  @override
  TaskPriorityNew get priority;
  @override
  @JsonKey(name: 'is_all_day')
  bool get isAllDay;
  @override
  bool get isCarriedForward;
  @override
  DateTime? get carriedForwardFromDate;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  String? get assignedMfdUserId; // Completion fields (matching DailyTask pattern)
  @override
  @JsonKey(name: 'is_completed')
  bool get isCompleted;
  @override
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt;

  /// Create a copy of TaskNew
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskNewImplCopyWith<_$TaskNewImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskCounts _$TaskCountsFromJson(Map<String, dynamic> json) {
  return _TaskCounts.fromJson(json);
}

/// @nodoc
mixin _$TaskCounts {
  int get totalTasksToday => throw _privateConstructorUsedError;
  int get completedTasksToday => throw _privateConstructorUsedError;
  int get pendingTasksToday => throw _privateConstructorUsedError;
  int get priorityTasksToday => throw _privateConstructorUsedError;
  int get normalTasksToday => throw _privateConstructorUsedError;
  int get carriedForwardTasks => throw _privateConstructorUsedError;

  /// Serializes this TaskCounts to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskCounts
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskCountsCopyWith<TaskCounts> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskCountsCopyWith<$Res> {
  factory $TaskCountsCopyWith(
    TaskCounts value,
    $Res Function(TaskCounts) then,
  ) = _$TaskCountsCopyWithImpl<$Res, TaskCounts>;
  @useResult
  $Res call({
    int totalTasksToday,
    int completedTasksToday,
    int pendingTasksToday,
    int priorityTasksToday,
    int normalTasksToday,
    int carriedForwardTasks,
  });
}

/// @nodoc
class _$TaskCountsCopyWithImpl<$Res, $Val extends TaskCounts>
    implements $TaskCountsCopyWith<$Res> {
  _$TaskCountsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskCounts
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalTasksToday = null,
    Object? completedTasksToday = null,
    Object? pendingTasksToday = null,
    Object? priorityTasksToday = null,
    Object? normalTasksToday = null,
    Object? carriedForwardTasks = null,
  }) {
    return _then(
      _value.copyWith(
            totalTasksToday: null == totalTasksToday
                ? _value.totalTasksToday
                : totalTasksToday // ignore: cast_nullable_to_non_nullable
                      as int,
            completedTasksToday: null == completedTasksToday
                ? _value.completedTasksToday
                : completedTasksToday // ignore: cast_nullable_to_non_nullable
                      as int,
            pendingTasksToday: null == pendingTasksToday
                ? _value.pendingTasksToday
                : pendingTasksToday // ignore: cast_nullable_to_non_nullable
                      as int,
            priorityTasksToday: null == priorityTasksToday
                ? _value.priorityTasksToday
                : priorityTasksToday // ignore: cast_nullable_to_non_nullable
                      as int,
            normalTasksToday: null == normalTasksToday
                ? _value.normalTasksToday
                : normalTasksToday // ignore: cast_nullable_to_non_nullable
                      as int,
            carriedForwardTasks: null == carriedForwardTasks
                ? _value.carriedForwardTasks
                : carriedForwardTasks // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskCountsImplCopyWith<$Res>
    implements $TaskCountsCopyWith<$Res> {
  factory _$$TaskCountsImplCopyWith(
    _$TaskCountsImpl value,
    $Res Function(_$TaskCountsImpl) then,
  ) = __$$TaskCountsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int totalTasksToday,
    int completedTasksToday,
    int pendingTasksToday,
    int priorityTasksToday,
    int normalTasksToday,
    int carriedForwardTasks,
  });
}

/// @nodoc
class __$$TaskCountsImplCopyWithImpl<$Res>
    extends _$TaskCountsCopyWithImpl<$Res, _$TaskCountsImpl>
    implements _$$TaskCountsImplCopyWith<$Res> {
  __$$TaskCountsImplCopyWithImpl(
    _$TaskCountsImpl _value,
    $Res Function(_$TaskCountsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskCounts
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalTasksToday = null,
    Object? completedTasksToday = null,
    Object? pendingTasksToday = null,
    Object? priorityTasksToday = null,
    Object? normalTasksToday = null,
    Object? carriedForwardTasks = null,
  }) {
    return _then(
      _$TaskCountsImpl(
        totalTasksToday: null == totalTasksToday
            ? _value.totalTasksToday
            : totalTasksToday // ignore: cast_nullable_to_non_nullable
                  as int,
        completedTasksToday: null == completedTasksToday
            ? _value.completedTasksToday
            : completedTasksToday // ignore: cast_nullable_to_non_nullable
                  as int,
        pendingTasksToday: null == pendingTasksToday
            ? _value.pendingTasksToday
            : pendingTasksToday // ignore: cast_nullable_to_non_nullable
                  as int,
        priorityTasksToday: null == priorityTasksToday
            ? _value.priorityTasksToday
            : priorityTasksToday // ignore: cast_nullable_to_non_nullable
                  as int,
        normalTasksToday: null == normalTasksToday
            ? _value.normalTasksToday
            : normalTasksToday // ignore: cast_nullable_to_non_nullable
                  as int,
        carriedForwardTasks: null == carriedForwardTasks
            ? _value.carriedForwardTasks
            : carriedForwardTasks // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskCountsImpl implements _TaskCounts {
  const _$TaskCountsImpl({
    this.totalTasksToday = 0,
    this.completedTasksToday = 0,
    this.pendingTasksToday = 0,
    this.priorityTasksToday = 0,
    this.normalTasksToday = 0,
    this.carriedForwardTasks = 0,
  });

  factory _$TaskCountsImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskCountsImplFromJson(json);

  @override
  @JsonKey()
  final int totalTasksToday;
  @override
  @JsonKey()
  final int completedTasksToday;
  @override
  @JsonKey()
  final int pendingTasksToday;
  @override
  @JsonKey()
  final int priorityTasksToday;
  @override
  @JsonKey()
  final int normalTasksToday;
  @override
  @JsonKey()
  final int carriedForwardTasks;

  @override
  String toString() {
    return 'TaskCounts(totalTasksToday: $totalTasksToday, completedTasksToday: $completedTasksToday, pendingTasksToday: $pendingTasksToday, priorityTasksToday: $priorityTasksToday, normalTasksToday: $normalTasksToday, carriedForwardTasks: $carriedForwardTasks)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskCountsImpl &&
            (identical(other.totalTasksToday, totalTasksToday) ||
                other.totalTasksToday == totalTasksToday) &&
            (identical(other.completedTasksToday, completedTasksToday) ||
                other.completedTasksToday == completedTasksToday) &&
            (identical(other.pendingTasksToday, pendingTasksToday) ||
                other.pendingTasksToday == pendingTasksToday) &&
            (identical(other.priorityTasksToday, priorityTasksToday) ||
                other.priorityTasksToday == priorityTasksToday) &&
            (identical(other.normalTasksToday, normalTasksToday) ||
                other.normalTasksToday == normalTasksToday) &&
            (identical(other.carriedForwardTasks, carriedForwardTasks) ||
                other.carriedForwardTasks == carriedForwardTasks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalTasksToday,
    completedTasksToday,
    pendingTasksToday,
    priorityTasksToday,
    normalTasksToday,
    carriedForwardTasks,
  );

  /// Create a copy of TaskCounts
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskCountsImplCopyWith<_$TaskCountsImpl> get copyWith =>
      __$$TaskCountsImplCopyWithImpl<_$TaskCountsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskCountsImplToJson(this);
  }
}

abstract class _TaskCounts implements TaskCounts {
  const factory _TaskCounts({
    final int totalTasksToday,
    final int completedTasksToday,
    final int pendingTasksToday,
    final int priorityTasksToday,
    final int normalTasksToday,
    final int carriedForwardTasks,
  }) = _$TaskCountsImpl;

  factory _TaskCounts.fromJson(Map<String, dynamic> json) =
      _$TaskCountsImpl.fromJson;

  @override
  int get totalTasksToday;
  @override
  int get completedTasksToday;
  @override
  int get pendingTasksToday;
  @override
  int get priorityTasksToday;
  @override
  int get normalTasksToday;
  @override
  int get carriedForwardTasks;

  /// Create a copy of TaskCounts
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskCountsImplCopyWith<_$TaskCountsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskCreationRequest _$TaskCreationRequestFromJson(Map<String, dynamic> json) {
  return _TaskCreationRequest.fromJson(json);
}

/// @nodoc
mixin _$TaskCreationRequest {
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime get dueDate => throw _privateConstructorUsedError;
  String? get time =>
      throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  @JsonKey(name: 'is_all_day')
  bool get isAllDay => throw _privateConstructorUsedError;
  TaskPriorityNew get priority => throw _privateConstructorUsedError;

  /// Serializes this TaskCreationRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskCreationRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskCreationRequestCopyWith<TaskCreationRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskCreationRequestCopyWith<$Res> {
  factory $TaskCreationRequestCopyWith(
    TaskCreationRequest value,
    $Res Function(TaskCreationRequest) then,
  ) = _$TaskCreationRequestCopyWithImpl<$Res, TaskCreationRequest>;
  @useResult
  $Res call({
    String title,
    String? description,
    DateTime dueDate,
    String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
    TaskPriorityNew priority,
  });
}

/// @nodoc
class _$TaskCreationRequestCopyWithImpl<$Res, $Val extends TaskCreationRequest>
    implements $TaskCreationRequestCopyWith<$Res> {
  _$TaskCreationRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskCreationRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = null,
    Object? time = freezed,
    Object? isAllDay = null,
    Object? priority = null,
  }) {
    return _then(
      _value.copyWith(
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            dueDate: null == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            isAllDay: null == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriorityNew,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskCreationRequestImplCopyWith<$Res>
    implements $TaskCreationRequestCopyWith<$Res> {
  factory _$$TaskCreationRequestImplCopyWith(
    _$TaskCreationRequestImpl value,
    $Res Function(_$TaskCreationRequestImpl) then,
  ) = __$$TaskCreationRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String title,
    String? description,
    DateTime dueDate,
    String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
    TaskPriorityNew priority,
  });
}

/// @nodoc
class __$$TaskCreationRequestImplCopyWithImpl<$Res>
    extends _$TaskCreationRequestCopyWithImpl<$Res, _$TaskCreationRequestImpl>
    implements _$$TaskCreationRequestImplCopyWith<$Res> {
  __$$TaskCreationRequestImplCopyWithImpl(
    _$TaskCreationRequestImpl _value,
    $Res Function(_$TaskCreationRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskCreationRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = null,
    Object? time = freezed,
    Object? isAllDay = null,
    Object? priority = null,
  }) {
    return _then(
      _$TaskCreationRequestImpl(
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        dueDate: null == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        isAllDay: null == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriorityNew,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskCreationRequestImpl implements _TaskCreationRequest {
  const _$TaskCreationRequestImpl({
    required this.title,
    this.description,
    required this.dueDate,
    this.time,
    @JsonKey(name: 'is_all_day') this.isAllDay = false,
    this.priority = TaskPriorityNew.normal,
  });

  factory _$TaskCreationRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskCreationRequestImplFromJson(json);

  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime dueDate;
  @override
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  final bool isAllDay;
  @override
  @JsonKey()
  final TaskPriorityNew priority;

  @override
  String toString() {
    return 'TaskCreationRequest(title: $title, description: $description, dueDate: $dueDate, time: $time, isAllDay: $isAllDay, priority: $priority)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskCreationRequestImpl &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay) &&
            (identical(other.priority, priority) ||
                other.priority == priority));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    title,
    description,
    dueDate,
    time,
    isAllDay,
    priority,
  );

  /// Create a copy of TaskCreationRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskCreationRequestImplCopyWith<_$TaskCreationRequestImpl> get copyWith =>
      __$$TaskCreationRequestImplCopyWithImpl<_$TaskCreationRequestImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskCreationRequestImplToJson(this);
  }
}

abstract class _TaskCreationRequest implements TaskCreationRequest {
  const factory _TaskCreationRequest({
    required final String title,
    final String? description,
    required final DateTime dueDate,
    final String? time,
    @JsonKey(name: 'is_all_day') final bool isAllDay,
    final TaskPriorityNew priority,
  }) = _$TaskCreationRequestImpl;

  factory _TaskCreationRequest.fromJson(Map<String, dynamic> json) =
      _$TaskCreationRequestImpl.fromJson;

  @override
  String get title;
  @override
  String? get description;
  @override
  DateTime get dueDate;
  @override
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  bool get isAllDay;
  @override
  TaskPriorityNew get priority;

  /// Create a copy of TaskCreationRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskCreationRequestImplCopyWith<_$TaskCreationRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskUpdateRequest _$TaskUpdateRequestFromJson(Map<String, dynamic> json) {
  return _TaskUpdateRequest.fromJson(json);
}

/// @nodoc
mixin _$TaskUpdateRequest {
  String? get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  String? get time =>
      throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  TaskStatusNew? get status => throw _privateConstructorUsedError;
  TaskPriorityNew? get priority => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_all_day')
  bool? get isAllDay => throw _privateConstructorUsedError;
  bool? get isCarriedForward => throw _privateConstructorUsedError;

  /// Serializes this TaskUpdateRequest to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskUpdateRequestCopyWith<TaskUpdateRequest> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskUpdateRequestCopyWith<$Res> {
  factory $TaskUpdateRequestCopyWith(
    TaskUpdateRequest value,
    $Res Function(TaskUpdateRequest) then,
  ) = _$TaskUpdateRequestCopyWithImpl<$Res, TaskUpdateRequest>;
  @useResult
  $Res call({
    String? title,
    String? description,
    DateTime? dueDate,
    String? time,
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    @JsonKey(name: 'is_all_day') bool? isAllDay,
    bool? isCarriedForward,
  });
}

/// @nodoc
class _$TaskUpdateRequestCopyWithImpl<$Res, $Val extends TaskUpdateRequest>
    implements $TaskUpdateRequestCopyWith<$Res> {
  _$TaskUpdateRequestCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = freezed,
    Object? description = freezed,
    Object? dueDate = freezed,
    Object? time = freezed,
    Object? status = freezed,
    Object? priority = freezed,
    Object? isAllDay = freezed,
    Object? isCarriedForward = freezed,
  }) {
    return _then(
      _value.copyWith(
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TaskStatusNew?,
            priority: freezed == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriorityNew?,
            isAllDay: freezed == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool?,
            isCarriedForward: freezed == isCarriedForward
                ? _value.isCarriedForward
                : isCarriedForward // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskUpdateRequestImplCopyWith<$Res>
    implements $TaskUpdateRequestCopyWith<$Res> {
  factory _$$TaskUpdateRequestImplCopyWith(
    _$TaskUpdateRequestImpl value,
    $Res Function(_$TaskUpdateRequestImpl) then,
  ) = __$$TaskUpdateRequestImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String? title,
    String? description,
    DateTime? dueDate,
    String? time,
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    @JsonKey(name: 'is_all_day') bool? isAllDay,
    bool? isCarriedForward,
  });
}

/// @nodoc
class __$$TaskUpdateRequestImplCopyWithImpl<$Res>
    extends _$TaskUpdateRequestCopyWithImpl<$Res, _$TaskUpdateRequestImpl>
    implements _$$TaskUpdateRequestImplCopyWith<$Res> {
  __$$TaskUpdateRequestImplCopyWithImpl(
    _$TaskUpdateRequestImpl _value,
    $Res Function(_$TaskUpdateRequestImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? title = freezed,
    Object? description = freezed,
    Object? dueDate = freezed,
    Object? time = freezed,
    Object? status = freezed,
    Object? priority = freezed,
    Object? isAllDay = freezed,
    Object? isCarriedForward = freezed,
  }) {
    return _then(
      _$TaskUpdateRequestImpl(
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TaskStatusNew?,
        priority: freezed == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriorityNew?,
        isAllDay: freezed == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool?,
        isCarriedForward: freezed == isCarriedForward
            ? _value.isCarriedForward
            : isCarriedForward // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskUpdateRequestImpl implements _TaskUpdateRequest {
  const _$TaskUpdateRequestImpl({
    this.title,
    this.description,
    this.dueDate,
    this.time,
    this.status,
    this.priority,
    @JsonKey(name: 'is_all_day') this.isAllDay,
    this.isCarriedForward,
  });

  factory _$TaskUpdateRequestImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskUpdateRequestImplFromJson(json);

  @override
  final String? title;
  @override
  final String? description;
  @override
  final DateTime? dueDate;
  @override
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  final TaskStatusNew? status;
  @override
  final TaskPriorityNew? priority;
  @override
  @JsonKey(name: 'is_all_day')
  final bool? isAllDay;
  @override
  final bool? isCarriedForward;

  @override
  String toString() {
    return 'TaskUpdateRequest(title: $title, description: $description, dueDate: $dueDate, time: $time, status: $status, priority: $priority, isAllDay: $isAllDay, isCarriedForward: $isCarriedForward)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskUpdateRequestImpl &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay) &&
            (identical(other.isCarriedForward, isCarriedForward) ||
                other.isCarriedForward == isCarriedForward));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    title,
    description,
    dueDate,
    time,
    status,
    priority,
    isAllDay,
    isCarriedForward,
  );

  /// Create a copy of TaskUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskUpdateRequestImplCopyWith<_$TaskUpdateRequestImpl> get copyWith =>
      __$$TaskUpdateRequestImplCopyWithImpl<_$TaskUpdateRequestImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskUpdateRequestImplToJson(this);
  }
}

abstract class _TaskUpdateRequest implements TaskUpdateRequest {
  const factory _TaskUpdateRequest({
    final String? title,
    final String? description,
    final DateTime? dueDate,
    final String? time,
    final TaskStatusNew? status,
    final TaskPriorityNew? priority,
    @JsonKey(name: 'is_all_day') final bool? isAllDay,
    final bool? isCarriedForward,
  }) = _$TaskUpdateRequestImpl;

  factory _TaskUpdateRequest.fromJson(Map<String, dynamic> json) =
      _$TaskUpdateRequestImpl.fromJson;

  @override
  String? get title;
  @override
  String? get description;
  @override
  DateTime? get dueDate;
  @override
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  TaskStatusNew? get status;
  @override
  TaskPriorityNew? get priority;
  @override
  @JsonKey(name: 'is_all_day')
  bool? get isAllDay;
  @override
  bool? get isCarriedForward;

  /// Create a copy of TaskUpdateRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskUpdateRequestImplCopyWith<_$TaskUpdateRequestImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskFilter _$TaskFilterFromJson(Map<String, dynamic> json) {
  return _TaskFilter.fromJson(json);
}

/// @nodoc
mixin _$TaskFilter {
  DateTime? get date => throw _privateConstructorUsedError;
  TaskStatusNew? get status => throw _privateConstructorUsedError;
  TaskPriorityNew? get priority => throw _privateConstructorUsedError;
  bool? get isCarriedForward => throw _privateConstructorUsedError;

  /// Serializes this TaskFilter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskFilter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskFilterCopyWith<TaskFilter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskFilterCopyWith<$Res> {
  factory $TaskFilterCopyWith(
    TaskFilter value,
    $Res Function(TaskFilter) then,
  ) = _$TaskFilterCopyWithImpl<$Res, TaskFilter>;
  @useResult
  $Res call({
    DateTime? date,
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    bool? isCarriedForward,
  });
}

/// @nodoc
class _$TaskFilterCopyWithImpl<$Res, $Val extends TaskFilter>
    implements $TaskFilterCopyWith<$Res> {
  _$TaskFilterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskFilter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = freezed,
    Object? status = freezed,
    Object? priority = freezed,
    Object? isCarriedForward = freezed,
  }) {
    return _then(
      _value.copyWith(
            date: freezed == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TaskStatusNew?,
            priority: freezed == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriorityNew?,
            isCarriedForward: freezed == isCarriedForward
                ? _value.isCarriedForward
                : isCarriedForward // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskFilterImplCopyWith<$Res>
    implements $TaskFilterCopyWith<$Res> {
  factory _$$TaskFilterImplCopyWith(
    _$TaskFilterImpl value,
    $Res Function(_$TaskFilterImpl) then,
  ) = __$$TaskFilterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    DateTime? date,
    TaskStatusNew? status,
    TaskPriorityNew? priority,
    bool? isCarriedForward,
  });
}

/// @nodoc
class __$$TaskFilterImplCopyWithImpl<$Res>
    extends _$TaskFilterCopyWithImpl<$Res, _$TaskFilterImpl>
    implements _$$TaskFilterImplCopyWith<$Res> {
  __$$TaskFilterImplCopyWithImpl(
    _$TaskFilterImpl _value,
    $Res Function(_$TaskFilterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskFilter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = freezed,
    Object? status = freezed,
    Object? priority = freezed,
    Object? isCarriedForward = freezed,
  }) {
    return _then(
      _$TaskFilterImpl(
        date: freezed == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TaskStatusNew?,
        priority: freezed == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriorityNew?,
        isCarriedForward: freezed == isCarriedForward
            ? _value.isCarriedForward
            : isCarriedForward // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskFilterImpl implements _TaskFilter {
  const _$TaskFilterImpl({
    this.date,
    this.status,
    this.priority,
    this.isCarriedForward,
  });

  factory _$TaskFilterImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskFilterImplFromJson(json);

  @override
  final DateTime? date;
  @override
  final TaskStatusNew? status;
  @override
  final TaskPriorityNew? priority;
  @override
  final bool? isCarriedForward;

  @override
  String toString() {
    return 'TaskFilter(date: $date, status: $status, priority: $priority, isCarriedForward: $isCarriedForward)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskFilterImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.isCarriedForward, isCarriedForward) ||
                other.isCarriedForward == isCarriedForward));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, date, status, priority, isCarriedForward);

  /// Create a copy of TaskFilter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskFilterImplCopyWith<_$TaskFilterImpl> get copyWith =>
      __$$TaskFilterImplCopyWithImpl<_$TaskFilterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskFilterImplToJson(this);
  }
}

abstract class _TaskFilter implements TaskFilter {
  const factory _TaskFilter({
    final DateTime? date,
    final TaskStatusNew? status,
    final TaskPriorityNew? priority,
    final bool? isCarriedForward,
  }) = _$TaskFilterImpl;

  factory _TaskFilter.fromJson(Map<String, dynamic> json) =
      _$TaskFilterImpl.fromJson;

  @override
  DateTime? get date;
  @override
  TaskStatusNew? get status;
  @override
  TaskPriorityNew? get priority;
  @override
  bool? get isCarriedForward;

  /// Create a copy of TaskFilter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskFilterImplCopyWith<_$TaskFilterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

TaskSort _$TaskSortFromJson(Map<String, dynamic> json) {
  return _TaskSort.fromJson(json);
}

/// @nodoc
mixin _$TaskSort {
  TaskSortBy get sortBy => throw _privateConstructorUsedError;
  TaskSortOrder get sortOrder => throw _privateConstructorUsedError;

  /// Serializes this TaskSort to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TaskSort
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskSortCopyWith<TaskSort> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskSortCopyWith<$Res> {
  factory $TaskSortCopyWith(TaskSort value, $Res Function(TaskSort) then) =
      _$TaskSortCopyWithImpl<$Res, TaskSort>;
  @useResult
  $Res call({TaskSortBy sortBy, TaskSortOrder sortOrder});
}

/// @nodoc
class _$TaskSortCopyWithImpl<$Res, $Val extends TaskSort>
    implements $TaskSortCopyWith<$Res> {
  _$TaskSortCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TaskSort
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? sortBy = null, Object? sortOrder = null}) {
    return _then(
      _value.copyWith(
            sortBy: null == sortBy
                ? _value.sortBy
                : sortBy // ignore: cast_nullable_to_non_nullable
                      as TaskSortBy,
            sortOrder: null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                      as TaskSortOrder,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskSortImplCopyWith<$Res>
    implements $TaskSortCopyWith<$Res> {
  factory _$$TaskSortImplCopyWith(
    _$TaskSortImpl value,
    $Res Function(_$TaskSortImpl) then,
  ) = __$$TaskSortImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({TaskSortBy sortBy, TaskSortOrder sortOrder});
}

/// @nodoc
class __$$TaskSortImplCopyWithImpl<$Res>
    extends _$TaskSortCopyWithImpl<$Res, _$TaskSortImpl>
    implements _$$TaskSortImplCopyWith<$Res> {
  __$$TaskSortImplCopyWithImpl(
    _$TaskSortImpl _value,
    $Res Function(_$TaskSortImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TaskSort
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? sortBy = null, Object? sortOrder = null}) {
    return _then(
      _$TaskSortImpl(
        sortBy: null == sortBy
            ? _value.sortBy
            : sortBy // ignore: cast_nullable_to_non_nullable
                  as TaskSortBy,
        sortOrder: null == sortOrder
            ? _value.sortOrder
            : sortOrder // ignore: cast_nullable_to_non_nullable
                  as TaskSortOrder,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskSortImpl implements _TaskSort {
  const _$TaskSortImpl({
    this.sortBy = TaskSortBy.createdAt,
    this.sortOrder = TaskSortOrder.ascending,
  });

  factory _$TaskSortImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskSortImplFromJson(json);

  @override
  @JsonKey()
  final TaskSortBy sortBy;
  @override
  @JsonKey()
  final TaskSortOrder sortOrder;

  @override
  String toString() {
    return 'TaskSort(sortBy: $sortBy, sortOrder: $sortOrder)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskSortImpl &&
            (identical(other.sortBy, sortBy) || other.sortBy == sortBy) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sortBy, sortOrder);

  /// Create a copy of TaskSort
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskSortImplCopyWith<_$TaskSortImpl> get copyWith =>
      __$$TaskSortImplCopyWithImpl<_$TaskSortImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskSortImplToJson(this);
  }
}

abstract class _TaskSort implements TaskSort {
  const factory _TaskSort({
    final TaskSortBy sortBy,
    final TaskSortOrder sortOrder,
  }) = _$TaskSortImpl;

  factory _TaskSort.fromJson(Map<String, dynamic> json) =
      _$TaskSortImpl.fromJson;

  @override
  TaskSortBy get sortBy;
  @override
  TaskSortOrder get sortOrder;

  /// Create a copy of TaskSort
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskSortImplCopyWith<_$TaskSortImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
