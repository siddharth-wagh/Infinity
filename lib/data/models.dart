import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// Simple AdminInfo model for displaying assigned admin information
class AdminInfo {
  final String id;
  final String name;
  
  AdminInfo({required this.id, required this.name});

  factory AdminInfo.fromMap(Map<String, dynamic> m) => AdminInfo(
    id: (m['id'] ?? m['admin_id'] ?? '') as String,
    name: (m['admin_name'] ?? m['name'] ?? 'Admin') as String,
  );
}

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
    String? profilePicturePath, // Path to profile picture
    DateTime? dateOfBirth,
    @JsonKey(name: 'retirement_age') int? retirementAge,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<Meeting>? meetings,
    List<UsedTool>? goalIdentificationTools,
    bool? newsletterOptIn,
    required List<NetWorthPoint> netWorthHistory,
    required List<Event> events,
    required List<Task> tasks,
    // Additional fields for comprehensive client information
    String? notes,
    String? gender,
    String? maritalStatus,
    String? occupation,
    String? incomeGroup,
    int? dependants,
    int? investmentAge,
    // MFD assignment field
    String? assignedMfdUserId,
    // Client flags for quick identification
    bool? zeroSip,
    bool? zeroAum,
    bool? noGoals,
    // Best time to call field
    @JsonKey(name: 'best_call_time') String? bestCallTime, // Format: "morning", "afternoon", "evening", or "HH:mm" for custom time
    // Source Profile fields
    @JsonKey(name: 'client_creation_year') int? clientCreationYear,
    @JsonKey(name: 'source_description') String? sourceDescription,
    // Product Profile fields
    double? term,
    double? health,
    double? pa,
    @JsonKey(name: 'swp_corpus') double? swpCorpus,
    @JsonKey(name: 'pms_aif') double? pmsAif,
    double? las,
    @JsonKey(name: 'li_premium') double? liPremium, // Life Insurance Premium (Savings Plan)
    double? ulips,
  }) = _Client;

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
}

@freezed
class Mfd with _$Mfd {
  const factory Mfd({
    required String id,
    required String userId,
    required String name,
    required String email,
    String? phone,
    String? address,
    bool? isActive,
    int? clientCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Mfd;

  factory Mfd.fromJson(Map<String, dynamic> json) => _$MfdFromJson(json);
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
  @JsonValue('education')
  education,
  @JsonValue('property')
  property,
  @JsonValue('travel')
  travel,
  @JsonValue('medical')
  medical,
  @JsonValue('investment')
  investment,
  @JsonValue('insurance')
  insurance,
  @JsonValue('birth')
  birth,
  @JsonValue('graduation')
  graduation,
  @JsonValue('firstJob')
  firstJob,
  @JsonValue('childBirth')
  childBirth,
  @JsonValue('homePurchase')
  homePurchase,
  @JsonValue('insurancePurchase')
  insurancePurchase,
  @JsonValue('majorIllness')
  majorIllness,
  @JsonValue('other')
  other,
}

@freezed
class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String dueDate,
    required TaskStatus status,
    String? clientName,
    double? amount,
    String? remark,
    String? closingDate,
    String? businessOpportunity,
    @Default(TaskPriority.p1) TaskPriority priority,
    TaskSubcategory? taskSubcategory,
    // MFD assignment field
    String? assignedMfdUserId,
    // Completion fields (similar to DailyTask)
    @JsonKey(name: 'is_completed') @Default(false) bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
    // Date history for revert functionality
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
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

enum TaskPriority {
  @JsonValue('P0')
  p0,
  @JsonValue('P1')
  p1,
  @JsonValue('P2')
  p2,
}

enum TaskSubcategory {
  @JsonValue('onlineMeeting')
  onlineMeeting,
  @JsonValue('physicalMeeting')
  physicalMeeting,
  @JsonValue('informalMeeting')
  informalMeeting,
  @JsonValue('birthdayWishOnCall')
  birthdayWishOnCall,
  @JsonValue('prospecting')
  prospecting,
  @JsonValue('clientAudit')
  clientAudit,
  @JsonValue('review')
  review,
  @JsonValue('portfolioRebalance')
  portfolioRebalance,
  @JsonValue('dailyTask')
  dailyTask,
  @JsonValue('ebu')
  ebu,
}

@freezed
class Reminder with _$Reminder {
  const factory Reminder({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required TaskPriority priority,
    required bool isCompleted,
    String? notes,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _Reminder;

  factory Reminder.fromJson(Map<String, dynamic> json) => _$ReminderFromJson(json);
}

@freezed
class DiaryNote with _$DiaryNote {
  const factory DiaryNote({
    required String id,
    required String title,
    required String content,
    required String category,
    required DateTime createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isImportant,
  }) = _DiaryNote;

  factory DiaryNote.fromJson(Map<String, dynamic> json) => _$DiaryNoteFromJson(json);
}

@freezed
class DailyTask with _$DailyTask {
  const factory DailyTask({
    required String id,
    required String title,
    required String time,
    required bool isCompleted,
    String? notes,
    required TaskPriority priority,
    DateTime? dueDate,
    String? category,
    @Default(false) bool carriedForward,
    // Date history for revert functionality
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
  }) = _DailyTask;

  factory DailyTask.fromJson(Map<String, dynamic> json) => _$DailyTaskFromJson(json);
}

@freezed
class DailySchedule with _$DailySchedule {
  const factory DailySchedule({
    required String id,
    required DateTime date,
    required List<DailyTask> tasks,
    String? dailyNotes,
    int? completedTasks,
    int? totalTasks,
  }) = _DailySchedule;

  factory DailySchedule.fromJson(Map<String, dynamic> json) => _$DailyScheduleFromJson(json);
}

@freezed
class PriorityTask with _$PriorityTask {
  const factory PriorityTask({
    required String id,
    required String title,
    String? description,
    DateTime? dueDate,
    @Default(PriorityTaskStatus.pending) PriorityTaskStatus status,
    @Default(TaskPriority.p1) TaskPriority priority,
    @Default(PriorityTaskType.daily) PriorityTaskType taskType,
    String? sourceId, // ID of the original task/entry
    String? clientId,
    String? clientName,
    double? amount,
    String? remark,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
  }) = _PriorityTask;

  factory PriorityTask.fromJson(Map<String, dynamic> json) => _$PriorityTaskFromJson(json);
}

enum PriorityTaskStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
  @JsonValue('overdue')
  overdue,
}

enum PriorityTaskType {
  @JsonValue('daily')
  daily,
  @JsonValue('client')
  client,
  @JsonValue('ebu')
  ebu,
  @JsonValue('nca')
  nca,
}

@freezed
class Insurance with _$Insurance {
  const factory Insurance({
    required String id,
    required String clientId,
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
    required String clientId,
    required String name,
    required GoalType type,
    required DateTime targetDate,
    required double targetAmount,
    double? currentAmount,
    String? notes,
    // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
    List<GoalMilestone>? milestones,
    // Child Education Plan grouping fields
    String? stage,
    String? timelineGroup,
    int? targetYear,
    String? parentGoal,
    String? icon,
    double? monthlySip,
    String? targetAgeRange,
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
class MfdGoal with _$MfdGoal {
  const factory MfdGoal({
    required String id,
    required String name,
    required String description, // What it is
    required String category, // What it pertains to (AUM, SIP, Number of clients)
    required DateTime timeToExecute, // Deadline
    double? targetValue, // Numeric target value (for AUM/SIP in currency, for clients as number)
    @Default(MfdGoalStatus.pending) MfdGoalStatus status,
    String? assignedMfdUserId,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
  }) = _MfdGoal;

  factory MfdGoal.fromJson(Map<String, dynamic> json) => _$MfdGoalFromJson(json);
}

enum MfdGoalStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('completed')
  completed,
}

@freezed
class Touchpoint with _$Touchpoint {
  const factory Touchpoint({
    required String id,
    required String clientId,
    required String title,
    required DateTime date,
    @JsonKey(name: 'type') required String type, // Maps to 'type' column in database
    String? notes,
    TouchpointStatus? status,
    List<String>? tags, // Added tags field
    // MFD assignment field
    String? assignedMfdUserId,
    // Creation timestamp
    DateTime? createdAt,
    // Date history for revert functionality
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    // Time fields
    @JsonKey(name: 'time') String? time, // Time in HH:mm format (e.g., "09:00")
    @JsonKey(name: 'is_all_day') @Default(false) bool isAllDay,
  }) = _Touchpoint;

  factory Touchpoint.fromJson(Map<String, dynamic> json) => _$TouchpointFromJson(json);
}

enum TouchpointChannel {
  @JsonValue('Call')
  call,
  @JsonValue('WhatsApp')
  whatsapp,
  @JsonValue('Email')
  email,
  @JsonValue('Meeting')
  meeting,
  @JsonValue('Other')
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
class Meeting with _$Meeting {
  const factory Meeting({
    required String id,
    required String clientId,
    required String summary, // Well-structured meeting summary
    required DateTime date,
    required DateTime createdAt, // When the meeting record was created
    String? notes, // Additional notes
    // MFD assignment field
    String? assignedMfdUserId,
    // Source type: 'text' for text input, 'voice' for voice recording
    @Default('text') String sourceType,
    // New fields for enhanced MOM functionality
    String? title, // Meeting title
    String? rawTranscript, // Full raw transcript from voice recording
    int? recordingDuration, // Duration in seconds
    String? audioFilePath, // Path to audio file
    DateTime? updatedAt, // Last update timestamp
  }) = _Meeting;

  factory Meeting.fromJson(Map<String, dynamic> json) => _$MeetingFromJson(json);
}

@freezed
class UsedTool with _$UsedTool {
  const factory UsedTool({
    required String id,
    required String clientId,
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
  @JsonValue('cash_surplus')
  cashSurplus,
  @JsonValue('child_education')
  childEducation,
  @JsonValue('insurance')
  insurance,
  @JsonValue('retirement')
  retirement,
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
    String? month,
    String? process,
    String? productType,
    String? taskType,
    String? taskDescription,
    String? taskMedium,
    String? remark,
    DateTime? closingDate,
    DateTime? dueDate,
    int? turnaroundTime, // TAT in days
    String? product, // For backward compatibility
    String? notes, // For backward compatibility
    // Tools used (multiple selection)
    List<String>? toolsUsed,
    // Status system (like EBU)
    NcaStatus? status,
    // Priority system
    int? calculatedPriority,
    String? priorityReason,
    // Additional fields for UI
    String? title,
    String? description,
    bool? isPriority,
    // MFD assignment field
    String? assignedMfdUserId,
    // New NCA fields
    String? prospectName,
    String? ageGroup,
    String? gender,
    String? maritalStatus,
    String? occupation,
    String? incomeGroup,
    String? contact,
    String? area,
    String? source,
    String? sourceDescription,
    int? dependants,
    String? sourcedBy,
    DateTime? conversionDate,
    // Date history for revert functionality
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    // Time fields
    @JsonKey(name: 'time') String? time, // Time in HH:mm format (e.g., "09:00")
    @JsonKey(name: 'is_all_day') @Default(false) bool isAllDay,
  }) = _NCA;

  factory NCA.fromJson(Map<String, dynamic> json) => _$NCAFromJson(json);
}

enum EbuStatus {
  @JsonValue('followup')
  followup, // Yellow
  @JsonValue('closedBySelf')
  closedBySelf, // Green
  @JsonValue('closedByOther')
  closedByOther, // Blue
  @JsonValue('cancelled')
  cancelled, // Red
}

enum NcaStatus {
  @JsonValue('followup')
  followup, // Yellow
  @JsonValue('closedBySelf')
  closedBySelf, // Green
  @JsonValue('closedByOther')
  closedByOther, // Blue
  @JsonValue('cancelled')
  cancelled, // Red
}

enum BusinessOpportunity {
  @JsonValue('newDemat')
  newDemat,
  @JsonValue('sip')
  sip,
  @JsonValue('lumpsum')
  lumpsum,
  @JsonValue('swp')
  swp,
  @JsonValue('term')
  term,
  @JsonValue('mediclaim')
  mediclaim,
  @JsonValue('referrals')
  referrals,
  @JsonValue('other')
  other,
  @JsonValue('none')
  none,
}

@freezed
class EBU with _$EBU {
  const factory EBU({
    required String id,
    required String clientId,
    required DateTime date,
    required double amount,
    String? month,
    String? process,
    String? taskMedium,
    String? taskSubType,
    String? taskType,
    String? taskDescription,
    String? remark,
    DateTime? closingDate,
    DateTime? dueDate,
    bool? businessOpportunityOpened,
    BusinessOpportunity? businessOpportunityType,
    EbuStatus? status,
    String? product, // For backward compatibility
    String? notes, // For backward compatibility
    // Tools used (multiple selection)
    List<String>? toolsUsed,
    // Priority system
    int? calculatedPriority,
    String? priorityReason,
    // Additional fields for UI
    String? title,
    String? description,
    bool? isPriority,
    // MFD assignment field
    String? assignedMfdUserId,
    // Date history for revert functionality
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    // Time fields
    @JsonKey(name: 'time') String? time, // Time in HH:mm format (e.g., "09:00")
    @JsonKey(name: 'is_all_day') @Default(false) bool isAllDay,
  }) = _EBU;

  factory EBU.fromJson(Map<String, dynamic> json) => _$EBUFromJson(json);
}

class GoalReminder {
  final int id;
  final String goalId;
  final String? clientName;
  final DateTime remindAt;
  final bool sent;
  final String reminderType; // 'auto' or 'manual'
  final String reminderCategory; // 'milestone', 'deadline', 'review', 'followup'
  final DateTime createdAt;
  final DateTime updatedAt;
  final Goal? goal;

  GoalReminder({
    required this.id,
    required this.goalId,
    this.clientName,
    required this.remindAt,
    this.sent = false,
    this.reminderType = 'auto',
    this.reminderCategory = 'milestone',
    required this.createdAt,
    required this.updatedAt,
    this.goal,
  });

  factory GoalReminder.fromJson(Map<String, dynamic> json) {
    return GoalReminder(
      id: json['id'] as int,
      goalId: json['goal_id'] as String,
      clientName: json['client_name'] as String?,
      remindAt: DateTime.parse(json['remind_at'] as String),
      sent: json['sent'] as bool? ?? false,
      reminderType: json['reminder_type'] as String? ?? 'auto',
      reminderCategory: json['reminder_category'] as String? ?? 'milestone',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      goal: json['goals'] != null 
          ? Goal.fromJson(json['goals'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'goal_id': goalId,
      'client_name': clientName,
      'remind_at': remindAt.toIso8601String().split('T')[0],
      'sent': sent,
      'reminder_type': reminderType,
      'reminder_category': reminderCategory,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  GoalReminder copyWith({
    int? id,
    String? goalId,
    String? clientName,
    DateTime? remindAt,
    bool? sent,
    String? reminderType,
    String? reminderCategory,
    DateTime? createdAt,
    DateTime? updatedAt,
    Goal? goal,
  }) {
    return GoalReminder(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      clientName: clientName ?? this.clientName,
      remindAt: remindAt ?? this.remindAt,
      sent: sent ?? this.sent,
      reminderType: reminderType ?? this.reminderType,
      reminderCategory: reminderCategory ?? this.reminderCategory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      goal: goal ?? this.goal,
    );
  }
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