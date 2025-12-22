// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ActivityEventImpl _$$ActivityEventImplFromJson(Map<String, dynamic> json) =>
    _$ActivityEventImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      big4Type: $enumDecode(_$Big4TypeEnumMap, json['big4_type']),
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      allDay: json['all_day'] as bool,
      status: $enumDecode(_$ActivityStatusEnumMap, json['status']),
      notes: json['notes'] as String?,
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$ActivityEventImplToJson(_$ActivityEventImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'big4_type': _$Big4TypeEnumMap[instance.big4Type]!,
      'start_time': instance.startTime.toIso8601String(),
      'end_time': instance.endTime.toIso8601String(),
      'all_day': instance.allDay,
      'status': _$ActivityStatusEnumMap[instance.status]!,
      'notes': instance.notes,
      'created_by': instance.createdBy,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$Big4TypeEnumMap = {
  Big4Type.tasks: 'tasks',
  Big4Type.nca: 'nca',
  Big4Type.ebu: 'ebu',
  Big4Type.touchpoints: 'touchpoints',
};

const _$ActivityStatusEnumMap = {
  ActivityStatus.open: 'open',
  ActivityStatus.done: 'done',
  ActivityStatus.canceled: 'canceled',
};
