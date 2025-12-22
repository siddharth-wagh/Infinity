// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'date_history_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

DateHistoryEntry _$DateHistoryEntryFromJson(Map<String, dynamic> json) {
  return _DateHistoryEntry.fromJson(json);
}

/// @nodoc
mixin _$DateHistoryEntry {
  DateTime get date => throw _privateConstructorUsedError;
  String get action =>
      throw _privateConstructorUsedError; // 'created', 'carry_forward', 'reschedule'
  DateTime? get timestamp => throw _privateConstructorUsedError;

  /// Serializes this DateHistoryEntry to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DateHistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DateHistoryEntryCopyWith<DateHistoryEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DateHistoryEntryCopyWith<$Res> {
  factory $DateHistoryEntryCopyWith(
    DateHistoryEntry value,
    $Res Function(DateHistoryEntry) then,
  ) = _$DateHistoryEntryCopyWithImpl<$Res, DateHistoryEntry>;
  @useResult
  $Res call({DateTime date, String action, DateTime? timestamp});
}

/// @nodoc
class _$DateHistoryEntryCopyWithImpl<$Res, $Val extends DateHistoryEntry>
    implements $DateHistoryEntryCopyWith<$Res> {
  _$DateHistoryEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DateHistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? action = null,
    Object? timestamp = freezed,
  }) {
    return _then(
      _value.copyWith(
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            action: null == action
                ? _value.action
                : action // ignore: cast_nullable_to_non_nullable
                      as String,
            timestamp: freezed == timestamp
                ? _value.timestamp
                : timestamp // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DateHistoryEntryImplCopyWith<$Res>
    implements $DateHistoryEntryCopyWith<$Res> {
  factory _$$DateHistoryEntryImplCopyWith(
    _$DateHistoryEntryImpl value,
    $Res Function(_$DateHistoryEntryImpl) then,
  ) = __$$DateHistoryEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({DateTime date, String action, DateTime? timestamp});
}

/// @nodoc
class __$$DateHistoryEntryImplCopyWithImpl<$Res>
    extends _$DateHistoryEntryCopyWithImpl<$Res, _$DateHistoryEntryImpl>
    implements _$$DateHistoryEntryImplCopyWith<$Res> {
  __$$DateHistoryEntryImplCopyWithImpl(
    _$DateHistoryEntryImpl _value,
    $Res Function(_$DateHistoryEntryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DateHistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? action = null,
    Object? timestamp = freezed,
  }) {
    return _then(
      _$DateHistoryEntryImpl(
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        action: null == action
            ? _value.action
            : action // ignore: cast_nullable_to_non_nullable
                  as String,
        timestamp: freezed == timestamp
            ? _value.timestamp
            : timestamp // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DateHistoryEntryImpl implements _DateHistoryEntry {
  const _$DateHistoryEntryImpl({
    required this.date,
    required this.action,
    this.timestamp,
  });

  factory _$DateHistoryEntryImpl.fromJson(Map<String, dynamic> json) =>
      _$$DateHistoryEntryImplFromJson(json);

  @override
  final DateTime date;
  @override
  final String action;
  // 'created', 'carry_forward', 'reschedule'
  @override
  final DateTime? timestamp;

  @override
  String toString() {
    return 'DateHistoryEntry(date: $date, action: $action, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DateHistoryEntryImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.action, action) || other.action == action) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, date, action, timestamp);

  /// Create a copy of DateHistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DateHistoryEntryImplCopyWith<_$DateHistoryEntryImpl> get copyWith =>
      __$$DateHistoryEntryImplCopyWithImpl<_$DateHistoryEntryImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$DateHistoryEntryImplToJson(this);
  }
}

abstract class _DateHistoryEntry implements DateHistoryEntry {
  const factory _DateHistoryEntry({
    required final DateTime date,
    required final String action,
    final DateTime? timestamp,
  }) = _$DateHistoryEntryImpl;

  factory _DateHistoryEntry.fromJson(Map<String, dynamic> json) =
      _$DateHistoryEntryImpl.fromJson;

  @override
  DateTime get date;
  @override
  String get action; // 'created', 'carry_forward', 'reschedule'
  @override
  DateTime? get timestamp;

  /// Create a copy of DateHistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DateHistoryEntryImplCopyWith<_$DateHistoryEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
