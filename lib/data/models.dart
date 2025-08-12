import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

@freezed
  class Client with _$Client {
  const factory Client({
    required String id,
    required String name,
    required int age,
    required String riskProfile,
    // Personal details
    String? area,
    String? source, // natural market, business club, social club, referral
    String? sourcedBy,
    double? hlv,
    double? mediclaimNeed,
    String? aadhaarNumber,
    String? panNumber,
    String? dematAccountNumber,
    double? sipAmount,
    double? aum,
    List<Insurance>? insurances,
    String? email,
    String? phone,
    String? address,
    DateTime? dateOfBirth,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<UsedTool>? usedTools,
    bool? newsletterOptIn,
    required List<NetWorthPoint> netWorthHistory,
    required List<Event> events,
    required List<Task> tasks,
  }) = _Client;

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
}

@freezed
class NetWorthPoint with _$NetWorthPoint {
  const factory NetWorthPoint({
    required String date,
    required double value,
  }) = _NetWorthPoint;

  factory NetWorthPoint.fromJson(Map<String, dynamic> json) => _$NetWorthPointFromJson(json);
}

@freezed
class Event with _$Event {
  const factory Event({
    required String id,
    required String date,
    required EventType type,
    required String description,
  }) = _Event;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);
}

enum EventType {
  @JsonValue('birthday')
  birthday,
  @JsonValue('turned50')
  turned50,
  @JsonValue('newChild')
  newChild,
  @JsonValue('premiumDue')
  premiumDue,
  @JsonValue('jobChange')
  jobChange,
  @JsonValue('marriage')
  marriage,
  @JsonValue('retirement')
  retirement,
}

@freezed
class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String dueDate,
    required TaskStatus status,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}

enum TaskStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
  @JsonValue('overdue')
  overdue,
}

@freezed
class Insurance with _$Insurance {
  const factory Insurance({
    required String id,
    required String type,
    required String policyNumber,
    required double premium,
    required String premiumFrequency,
    required DateTime startDate,
    required DateTime endDate,
    required double sumAssured,
    String? company,
    String? nominee,
  }) = _Insurance;

  factory Insurance.fromJson(Map<String, dynamic> json) => _$InsuranceFromJson(json);
}

@freezed
class Goal with _$Goal {
  const factory Goal({
    required String id,
    required String name,
    required GoalType type,
    required DateTime targetDate,
    required double targetAmount,
    double? currentAmount,
    String? notes,
    // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
    List<GoalMilestone>? milestones,
  }) = _Goal;

  factory Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);
}

enum GoalType {
  @JsonValue('retirement')
  retirement,
  @JsonValue('education')
  education,
  @JsonValue('house')
  house,
  @JsonValue('car')
  car,
  @JsonValue('vacation')
  vacation,
  @JsonValue('marriage')
  marriage,
  @JsonValue('other')
  other,
}

@freezed
class GoalMilestone with _$GoalMilestone {
  const factory GoalMilestone({
    required String label,
    required DateTime date,
    required double amountNeeded,
  }) = _GoalMilestone;

  factory GoalMilestone.fromJson(Map<String, dynamic> json) => _$GoalMilestoneFromJson(json);
}

@freezed
class Touchpoint with _$Touchpoint {
  const factory Touchpoint({
    required String id,
    required String title,
    required DateTime date,
    required TouchpointType type,
    String? notes,
    TouchpointStatus? status,
  }) = _Touchpoint;

  factory Touchpoint.fromJson(Map<String, dynamic> json) => _$TouchpointFromJson(json);
}

enum TouchpointType {
  @JsonValue('meeting')
  meeting,
  @JsonValue('call')
  call,
  @JsonValue('email')
  email,
  @JsonValue('review')
  review,
  @JsonValue('birthday')
  birthday,
  @JsonValue('anniversary')
  anniversary,
  @JsonValue('other')
  other,
}

enum TouchpointStatus {
  @JsonValue('scheduled')
  scheduled,
  @JsonValue('completed')
  completed,
  @JsonValue('cancelled')
  cancelled,
}

@freezed
class UsedTool with _$UsedTool {
  const factory UsedTool({
    required String id,
    required ToolType type,
    required DateTime date,
    String? notes,
    Map<String, dynamic>? results,
  }) = _UsedTool;

  factory UsedTool.fromJson(Map<String, dynamic> json) => _$UsedToolFromJson(json);
}

enum ToolType {
  @JsonValue('risk')
  risk,
  @JsonValue('hlv')
  hlv,
  @JsonValue('surplus')
  surplus,
  @JsonValue('other')
  other,
}

@freezed
class NCA with _$NCA {
  const factory NCA({
    required String id,
    required String clientId,
    required DateTime date,
    required double amount,
    String? product,
    String? notes,
  }) = _NCA;

  factory NCA.fromJson(Map<String, dynamic> json) => _$NCAFromJson(json);
}

@freezed
class EBU with _$EBU {
  const factory EBU({
    required String id,
    required String clientId,
    required DateTime date,
    required double amount,
    String? product,
    String? notes,
  }) = _EBU;

  factory EBU.fromJson(Map<String, dynamic> json) => _$EBUFromJson(json);
}

@freezed
class Newsletter with _$Newsletter {
  const factory Newsletter({
    required String id,
    required String title,
    required DateTime date,
    required String content,
    required bool sent,
    List<String>? sentToClientIds,
  }) = _Newsletter;

  factory Newsletter.fromJson(Map<String, dynamic> json) => _$NewsletterFromJson(json);
}