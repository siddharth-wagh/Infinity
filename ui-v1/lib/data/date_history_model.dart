import 'package:freezed_annotation/freezed_annotation.dart';

part 'date_history_model.freezed.dart';
part 'date_history_model.g.dart';

/// Model for tracking date changes in tasks, NCA, EBU, and Touchpoints
@freezed
class DateHistoryEntry with _$DateHistoryEntry {
  const factory DateHistoryEntry({
    required DateTime date,
    required String action, // 'created', 'carry_forward', 'reschedule'
    DateTime? timestamp,
  }) = _DateHistoryEntry;

  factory DateHistoryEntry.fromJson(Map<String, dynamic> json) => _$DateHistoryEntryFromJson(json);
}






















