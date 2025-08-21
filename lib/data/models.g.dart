// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ClientImpl _$$ClientImplFromJson(Map<String, dynamic> json) => _$ClientImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  age: (json['age'] as num).toInt(),
  riskProfile: json['riskProfile'] as String,
  area: json['area'] as String?,
  source: json['source'] as String?,
  sourcedBy: json['sourcedBy'] as String?,
  hlv: (json['hlv'] as num?)?.toDouble(),
  mediclaimNeed: (json['mediclaimNeed'] as num?)?.toDouble(),
  aadhaarNumber: json['aadhaarNumber'] as String?,
  panNumber: json['panNumber'] as String?,
  dematAccountNumber: json['dematAccountNumber'] as String?,
  sipAmount: (json['sipAmount'] as num?)?.toDouble(),
  aum: (json['aum'] as num?)?.toDouble(),
  insurances: (json['insurances'] as List<dynamic>?)
      ?.map((e) => Insurance.fromJson(e as Map<String, dynamic>))
      .toList(),
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  address: json['address'] as String?,
  dateOfBirth: json['dateOfBirth'] == null
      ? null
      : DateTime.parse(json['dateOfBirth'] as String),
  goals: (json['goals'] as List<dynamic>?)
      ?.map((e) => Goal.fromJson(e as Map<String, dynamic>))
      .toList(),
  touchpoints: (json['touchpoints'] as List<dynamic>?)
      ?.map((e) => Touchpoint.fromJson(e as Map<String, dynamic>))
      .toList(),
  usedTools: (json['usedTools'] as List<dynamic>?)
      ?.map((e) => UsedTool.fromJson(e as Map<String, dynamic>))
      .toList(),
  newsletterOptIn: json['newsletterOptIn'] as bool?,
  netWorthHistory: (json['netWorthHistory'] as List<dynamic>)
      .map((e) => NetWorthPoint.fromJson(e as Map<String, dynamic>))
      .toList(),
  events: (json['events'] as List<dynamic>)
      .map((e) => Event.fromJson(e as Map<String, dynamic>))
      .toList(),
  tasks: (json['tasks'] as List<dynamic>)
      .map((e) => Task.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$ClientImplToJson(_$ClientImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'age': instance.age,
      'riskProfile': instance.riskProfile,
      'area': instance.area,
      'source': instance.source,
      'sourcedBy': instance.sourcedBy,
      'hlv': instance.hlv,
      'mediclaimNeed': instance.mediclaimNeed,
      'aadhaarNumber': instance.aadhaarNumber,
      'panNumber': instance.panNumber,
      'dematAccountNumber': instance.dematAccountNumber,
      'sipAmount': instance.sipAmount,
      'aum': instance.aum,
      'insurances': instance.insurances,
      'email': instance.email,
      'phone': instance.phone,
      'address': instance.address,
      'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
      'goals': instance.goals,
      'touchpoints': instance.touchpoints,
      'usedTools': instance.usedTools,
      'newsletterOptIn': instance.newsletterOptIn,
      'netWorthHistory': instance.netWorthHistory,
      'events': instance.events,
      'tasks': instance.tasks,
    };

_$NetWorthPointImpl _$$NetWorthPointImplFromJson(Map<String, dynamic> json) =>
    _$NetWorthPointImpl(
      date: json['date'] as String,
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$$NetWorthPointImplToJson(_$NetWorthPointImpl instance) =>
    <String, dynamic>{'date': instance.date, 'value': instance.value};

_$EventImpl _$$EventImplFromJson(Map<String, dynamic> json) => _$EventImpl(
  id: json['id'] as String,
  date: json['date'] as String,
  type: $enumDecode(_$EventTypeEnumMap, json['type']),
  description: json['description'] as String,
);

Map<String, dynamic> _$$EventImplToJson(_$EventImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'type': _$EventTypeEnumMap[instance.type]!,
      'description': instance.description,
    };

const _$EventTypeEnumMap = {
  EventType.birthday: 'birthday',
  EventType.turned50: 'turned50',
  EventType.newChild: 'newChild',
  EventType.premiumDue: 'premiumDue',
  EventType.jobChange: 'jobChange',
  EventType.marriage: 'marriage',
  EventType.retirement: 'retirement',
  EventType.education: 'education',
  EventType.property: 'property',
  EventType.travel: 'travel',
  EventType.medical: 'medical',
  EventType.investment: 'investment',
  EventType.insurance: 'insurance',
  EventType.birth: 'birth',
  EventType.graduation: 'graduation',
  EventType.firstJob: 'firstJob',
  EventType.childBirth: 'childBirth',
  EventType.homePurchase: 'homePurchase',
  EventType.insurancePurchase: 'insurancePurchase',
  EventType.majorIllness: 'majorIllness',
  EventType.other: 'other',
};

_$TaskImpl _$$TaskImplFromJson(Map<String, dynamic> json) => _$TaskImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  dueDate: json['dueDate'] as String,
  status: $enumDecode(_$TaskStatusEnumMap, json['status']),
  clientName: json['clientName'] as String?,
  amount: (json['amount'] as num?)?.toDouble(),
  remark: json['remark'] as String?,
  closingDate: json['closingDate'] as String?,
  businessOpportunity: json['businessOpportunity'] as String?,
  priority:
      $enumDecodeNullable(_$TaskPriorityEnumMap, json['priority']) ??
      TaskPriority.p1,
);

Map<String, dynamic> _$$TaskImplToJson(_$TaskImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'dueDate': instance.dueDate,
      'status': _$TaskStatusEnumMap[instance.status]!,
      'clientName': instance.clientName,
      'amount': instance.amount,
      'remark': instance.remark,
      'closingDate': instance.closingDate,
      'businessOpportunity': instance.businessOpportunity,
      'priority': _$TaskPriorityEnumMap[instance.priority]!,
    };

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.completed: 'completed',
  TaskStatus.overdue: 'overdue',
};

const _$TaskPriorityEnumMap = {
  TaskPriority.p0: 'P0',
  TaskPriority.p1: 'P1',
  TaskPriority.p2: 'P2',
};

_$InsuranceImpl _$$InsuranceImplFromJson(Map<String, dynamic> json) =>
    _$InsuranceImpl(
      id: json['id'] as String,
      type: json['type'] as String,
      policyNumber: json['policyNumber'] as String,
      premium: (json['premium'] as num).toDouble(),
      premiumFrequency: json['premiumFrequency'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      sumAssured: (json['sumAssured'] as num).toDouble(),
      company: json['company'] as String?,
      nominee: json['nominee'] as String?,
    );

Map<String, dynamic> _$$InsuranceImplToJson(_$InsuranceImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': instance.type,
      'policyNumber': instance.policyNumber,
      'premium': instance.premium,
      'premiumFrequency': instance.premiumFrequency,
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'sumAssured': instance.sumAssured,
      'company': instance.company,
      'nominee': instance.nominee,
    };

_$GoalImpl _$$GoalImplFromJson(Map<String, dynamic> json) => _$GoalImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  type: $enumDecode(_$GoalTypeEnumMap, json['type']),
  targetDate: DateTime.parse(json['targetDate'] as String),
  targetAmount: (json['targetAmount'] as num).toDouble(),
  currentAmount: (json['currentAmount'] as num?)?.toDouble(),
  notes: json['notes'] as String?,
  milestones: (json['milestones'] as List<dynamic>?)
      ?.map((e) => GoalMilestone.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$GoalImplToJson(_$GoalImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$GoalTypeEnumMap[instance.type]!,
      'targetDate': instance.targetDate.toIso8601String(),
      'targetAmount': instance.targetAmount,
      'currentAmount': instance.currentAmount,
      'notes': instance.notes,
      'milestones': instance.milestones,
    };

const _$GoalTypeEnumMap = {
  GoalType.retirement: 'retirement',
  GoalType.education: 'education',
  GoalType.house: 'house',
  GoalType.car: 'car',
  GoalType.vacation: 'vacation',
  GoalType.marriage: 'marriage',
  GoalType.other: 'other',
};

_$GoalMilestoneImpl _$$GoalMilestoneImplFromJson(Map<String, dynamic> json) =>
    _$GoalMilestoneImpl(
      label: json['label'] as String,
      date: DateTime.parse(json['date'] as String),
      amountNeeded: (json['amountNeeded'] as num).toDouble(),
    );

Map<String, dynamic> _$$GoalMilestoneImplToJson(_$GoalMilestoneImpl instance) =>
    <String, dynamic>{
      'label': instance.label,
      'date': instance.date.toIso8601String(),
      'amountNeeded': instance.amountNeeded,
    };

_$TouchpointImpl _$$TouchpointImplFromJson(Map<String, dynamic> json) =>
    _$TouchpointImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      type: $enumDecode(_$TouchpointTypeEnumMap, json['type']),
      notes: json['notes'] as String?,
      status: $enumDecodeNullable(_$TouchpointStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$$TouchpointImplToJson(_$TouchpointImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'date': instance.date.toIso8601String(),
      'type': _$TouchpointTypeEnumMap[instance.type]!,
      'notes': instance.notes,
      'status': _$TouchpointStatusEnumMap[instance.status],
    };

const _$TouchpointTypeEnumMap = {
  TouchpointType.meeting: 'meeting',
  TouchpointType.call: 'call',
  TouchpointType.email: 'email',
  TouchpointType.review: 'review',
  TouchpointType.birthday: 'birthday',
  TouchpointType.anniversary: 'anniversary',
  TouchpointType.other: 'other',
};

const _$TouchpointStatusEnumMap = {
  TouchpointStatus.scheduled: 'scheduled',
  TouchpointStatus.completed: 'completed',
  TouchpointStatus.cancelled: 'cancelled',
};

_$UsedToolImpl _$$UsedToolImplFromJson(Map<String, dynamic> json) =>
    _$UsedToolImpl(
      id: json['id'] as String,
      type: $enumDecode(_$ToolTypeEnumMap, json['type']),
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
      results: json['results'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$$UsedToolImplToJson(_$UsedToolImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$ToolTypeEnumMap[instance.type]!,
      'date': instance.date.toIso8601String(),
      'notes': instance.notes,
      'results': instance.results,
    };

const _$ToolTypeEnumMap = {
  ToolType.risk: 'risk',
  ToolType.hlv: 'hlv',
  ToolType.surplus: 'surplus',
  ToolType.other: 'other',
};

_$NCAImpl _$$NCAImplFromJson(Map<String, dynamic> json) => _$NCAImpl(
  id: json['id'] as String,
  clientId: json['clientId'] as String,
  date: DateTime.parse(json['date'] as String),
  amount: (json['amount'] as num).toDouble(),
  month: json['month'] as String?,
  process: json['process'] as String?,
  productType: json['productType'] as String?,
  taskType: json['taskType'] as String?,
  taskDescription: json['taskDescription'] as String?,
  taskMedium: json['taskMedium'] as String?,
  remark: json['remark'] as String?,
  closingDate: json['closingDate'] == null
      ? null
      : DateTime.parse(json['closingDate'] as String),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  turnaroundTime: (json['turnaroundTime'] as num?)?.toInt(),
  product: json['product'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$$NCAImplToJson(_$NCAImpl instance) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'date': instance.date.toIso8601String(),
  'amount': instance.amount,
  'month': instance.month,
  'process': instance.process,
  'productType': instance.productType,
  'taskType': instance.taskType,
  'taskDescription': instance.taskDescription,
  'taskMedium': instance.taskMedium,
  'remark': instance.remark,
  'closingDate': instance.closingDate?.toIso8601String(),
  'dueDate': instance.dueDate?.toIso8601String(),
  'turnaroundTime': instance.turnaroundTime,
  'product': instance.product,
  'notes': instance.notes,
};

_$EBUImpl _$$EBUImplFromJson(Map<String, dynamic> json) => _$EBUImpl(
  id: json['id'] as String,
  clientId: json['clientId'] as String,
  date: DateTime.parse(json['date'] as String),
  amount: (json['amount'] as num).toDouble(),
  month: json['month'] as String?,
  process: json['process'] as String?,
  taskMedium: json['taskMedium'] as String?,
  taskSubType: json['taskSubType'] as String?,
  taskType: json['taskType'] as String?,
  taskDescription: json['taskDescription'] as String?,
  remark: json['remark'] as String?,
  closingDate: json['closingDate'] == null
      ? null
      : DateTime.parse(json['closingDate'] as String),
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  businessOpportunityOpened: json['businessOpportunityOpened'] as bool?,
  businessOpportunityType: $enumDecodeNullable(
    _$BusinessOpportunityEnumMap,
    json['businessOpportunityType'],
  ),
  status: $enumDecodeNullable(_$EbuStatusEnumMap, json['status']),
  product: json['product'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$$EBUImplToJson(_$EBUImpl instance) => <String, dynamic>{
  'id': instance.id,
  'clientId': instance.clientId,
  'date': instance.date.toIso8601String(),
  'amount': instance.amount,
  'month': instance.month,
  'process': instance.process,
  'taskMedium': instance.taskMedium,
  'taskSubType': instance.taskSubType,
  'taskType': instance.taskType,
  'taskDescription': instance.taskDescription,
  'remark': instance.remark,
  'closingDate': instance.closingDate?.toIso8601String(),
  'dueDate': instance.dueDate?.toIso8601String(),
  'businessOpportunityOpened': instance.businessOpportunityOpened,
  'businessOpportunityType':
      _$BusinessOpportunityEnumMap[instance.businessOpportunityType],
  'status': _$EbuStatusEnumMap[instance.status],
  'product': instance.product,
  'notes': instance.notes,
};

const _$BusinessOpportunityEnumMap = {
  BusinessOpportunity.newDemat: 'newDemat',
  BusinessOpportunity.sip: 'sip',
  BusinessOpportunity.lumpsum: 'lumpsum',
  BusinessOpportunity.swp: 'swp',
  BusinessOpportunity.term: 'term',
  BusinessOpportunity.mediclaim: 'mediclaim',
  BusinessOpportunity.referrals: 'referrals',
  BusinessOpportunity.other: 'other',
  BusinessOpportunity.none: 'none',
};

const _$EbuStatusEnumMap = {
  EbuStatus.followup: 'followup',
  EbuStatus.closedBySelf: 'closedBySelf',
  EbuStatus.closedByOther: 'closedByOther',
  EbuStatus.cancelled: 'cancelled',
};

_$NewsletterImpl _$$NewsletterImplFromJson(Map<String, dynamic> json) =>
    _$NewsletterImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      date: DateTime.parse(json['date'] as String),
      content: json['content'] as String,
      sent: json['sent'] as bool,
      sentToClientIds: (json['sentToClientIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$$NewsletterImplToJson(_$NewsletterImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'date': instance.date.toIso8601String(),
      'content': instance.content,
      'sent': instance.sent,
      'sentToClientIds': instance.sentToClientIds,
    };
