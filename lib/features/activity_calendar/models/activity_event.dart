import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity_event.freezed.dart';
part 'activity_event.g.dart';

enum Big4Type {
  @JsonValue('tasks')
  tasks,
  @JsonValue('nca')
  nca,
  @JsonValue('ebu')
  ebu,
  @JsonValue('touchpoints')
  touchpoints,
}

enum ActivityStatus {
  @JsonValue('open')
  open,
  @JsonValue('done')
  done,
  @JsonValue('canceled')
  canceled,
}

@freezed
class ActivityEvent with _$ActivityEvent {
  const factory ActivityEvent({
    required String id,
    required String title,
    @JsonKey(name: 'big4_type') required Big4Type big4Type,
    @JsonKey(name: 'start_time') required DateTime startTime,
    @JsonKey(name: 'end_time') required DateTime endTime,
    @JsonKey(name: 'all_day') required bool allDay,
    required ActivityStatus status,
    String? notes,
    @JsonKey(name: 'created_by') required String createdBy,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') required DateTime updatedAt,
  }) = _ActivityEvent;

  factory ActivityEvent.fromJson(Map<String, dynamic> json) =>
      _$ActivityEventFromJson(json);
}
