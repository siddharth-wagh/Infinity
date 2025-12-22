// GENERATED CODE - DO NOT MODIFY BY HAND
// This is a temporary stub file. Run `flutter pub run build_runner build --delete-conflicting-outputs` to regenerate properly.

part of 'models.dart';

// TEMPORARY STUBS - These allow compilation but will fail at runtime if used for JSON serialization.
// Run build_runner to generate proper implementations.

// Meeting stubs (properly implemented)
_$MeetingImpl _$$MeetingImplFromJson(Map<String, dynamic> json) {
  // Safely handle source_type - it might be null for existing records
  final sourceTypeValue = json['source_type'];
  final sourceType = (sourceTypeValue != null && sourceTypeValue is String) 
      ? sourceTypeValue as String 
      : 'text';
  
  return _$MeetingImpl(
    id: json['id'] as String,
    clientId: json['client_id'] as String,
    summary: json['summary'] as String,
    date: DateTime.parse(json['date'] as String),
    createdAt: json['created_at'] == null
        ? DateTime.now()
        : DateTime.parse(json['created_at'] as String),
    notes: json['notes'] as String?,
    assignedMfdUserId: json['assigned_mfd_user_id'] as String?,
    sourceType: sourceType,
    title: json['title'] as String?,
    rawTranscript: json['raw_transcript'] as String?,
    recordingDuration: json['recording_duration'] as int?,
    audioFilePath: json['audio_file_path'] as String?,
    updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at'] as String) : null,
  );
}

Map<String, dynamic> _$$MeetingImplToJson(_$MeetingImpl instance) => <String, dynamic>{
      'id': instance.id,
      'client_id': instance.clientId,
      'summary': instance.summary,
      'date': instance.date.toIso8601String(),
      'created_at': instance.createdAt.toIso8601String(),
      'notes': instance.notes,
      'assigned_mfd_user_id': instance.assignedMfdUserId,
      'source_type': instance.sourceType,
      'title': instance.title,
      'raw_transcript': instance.rawTranscript,
      'recording_duration': instance.recordingDuration,
      'audio_file_path': instance.audioFilePath,
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

// All other model stubs - throw errors if used (temporary until build_runner generates proper code)
_$ClientImpl _$$ClientImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$ClientImplToJson(_$ClientImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$MfdImpl _$$MfdImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$MfdImplToJson(_$MfdImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$NetWorthPointImpl _$$NetWorthPointImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$NetWorthPointImplToJson(_$NetWorthPointImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$EventImpl _$$EventImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$EventImplToJson(_$EventImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$TaskImpl _$$TaskImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$TaskImplToJson(_$TaskImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$ReminderImpl _$$ReminderImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$ReminderImplToJson(_$ReminderImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$DiaryNoteImpl _$$DiaryNoteImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$DiaryNoteImplToJson(_$DiaryNoteImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$DailyTaskImpl _$$DailyTaskImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$DailyTaskImplToJson(_$DailyTaskImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$DailyScheduleImpl _$$DailyScheduleImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$DailyScheduleImplToJson(_$DailyScheduleImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$PriorityTaskImpl _$$PriorityTaskImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$PriorityTaskImplToJson(_$PriorityTaskImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$InsuranceImpl _$$InsuranceImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$InsuranceImplToJson(_$InsuranceImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$GoalImpl _$$GoalImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$GoalImplToJson(_$GoalImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$GoalMilestoneImpl _$$GoalMilestoneImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$GoalMilestoneImplToJson(_$GoalMilestoneImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$MfdGoalImpl _$$MfdGoalImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$MfdGoalImplToJson(_$MfdGoalImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$TouchpointImpl _$$TouchpointImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$TouchpointImplToJson(_$TouchpointImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$UsedToolImpl _$$UsedToolImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$UsedToolImplToJson(_$UsedToolImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$NCAImpl _$$NCAImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$NCAImplToJson(_$NCAImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$EBUImpl _$$EBUImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$EBUImplToJson(_$EBUImpl instance) => throw UnimplementedError('Run build_runner to generate');

_$NewsletterImpl _$$NewsletterImplFromJson(Map<String, dynamic> json) => throw UnimplementedError('Run build_runner to generate');
Map<String, dynamic> _$$NewsletterImplToJson(_$NewsletterImpl instance) => throw UnimplementedError('Run build_runner to generate');
