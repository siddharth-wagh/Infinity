// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

Client _$ClientFromJson(Map<String, dynamic> json) {
  return _Client.fromJson(json);
}

/// @nodoc
mixin _$Client {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get age => throw _privateConstructorUsedError;
  String get riskProfile =>
      throw _privateConstructorUsedError; // Personal details
  String? get area => throw _privateConstructorUsedError;
  String? get source =>
      throw _privateConstructorUsedError; // natural market, business club, social club, referral
  String? get sourcedBy => throw _privateConstructorUsedError;
  double? get hlv => throw _privateConstructorUsedError;
  double? get mediclaimNeed => throw _privateConstructorUsedError;
  String? get aadhaarNumber => throw _privateConstructorUsedError;
  String? get panNumber => throw _privateConstructorUsedError;
  String? get dematAccountNumber => throw _privateConstructorUsedError;
  double? get sipAmount => throw _privateConstructorUsedError;
  double? get aum => throw _privateConstructorUsedError;
  List<Insurance>? get insurances => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  String? get profilePicturePath =>
      throw _privateConstructorUsedError; // Path to profile picture
  DateTime? get dateOfBirth => throw _privateConstructorUsedError;
  @JsonKey(name: 'retirement_age')
  int? get retirementAge => throw _privateConstructorUsedError;
  List<Goal>? get goals => throw _privateConstructorUsedError;
  List<Touchpoint>? get touchpoints => throw _privateConstructorUsedError;
  List<Meeting>? get meetings => throw _privateConstructorUsedError;
  List<UsedTool>? get goalIdentificationTools =>
      throw _privateConstructorUsedError;
  bool? get newsletterOptIn => throw _privateConstructorUsedError;
  List<NetWorthPoint> get netWorthHistory => throw _privateConstructorUsedError;
  List<Event> get events => throw _privateConstructorUsedError;
  List<Task> get tasks =>
      throw _privateConstructorUsedError; // Additional fields for comprehensive client information
  String? get notes => throw _privateConstructorUsedError;
  String? get gender => throw _privateConstructorUsedError;
  String? get maritalStatus => throw _privateConstructorUsedError;
  String? get occupation => throw _privateConstructorUsedError;
  String? get incomeGroup => throw _privateConstructorUsedError;
  int? get dependants => throw _privateConstructorUsedError;
  int? get investmentAge =>
      throw _privateConstructorUsedError; // MFD assignment field
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // Client flags for quick identification
  bool? get zeroSip => throw _privateConstructorUsedError;
  bool? get zeroAum => throw _privateConstructorUsedError;
  bool? get noGoals =>
      throw _privateConstructorUsedError; // Best time to call field
  @JsonKey(name: 'best_call_time')
  String? get bestCallTime => throw _privateConstructorUsedError; // Format: "morning", "afternoon", "evening", or "HH:mm" for custom time
  // Source Profile fields
  @JsonKey(name: 'client_creation_year')
  int? get clientCreationYear => throw _privateConstructorUsedError;
  @JsonKey(name: 'source_description')
  String? get sourceDescription => throw _privateConstructorUsedError; // Product Profile fields
  double? get term => throw _privateConstructorUsedError;
  double? get health => throw _privateConstructorUsedError;
  double? get pa => throw _privateConstructorUsedError;
  @JsonKey(name: 'swp_corpus')
  double? get swpCorpus => throw _privateConstructorUsedError;
  @JsonKey(name: 'pms_aif')
  double? get pmsAif => throw _privateConstructorUsedError;
  double? get las => throw _privateConstructorUsedError;
  @JsonKey(name: 'li_premium')
  double? get liPremium => throw _privateConstructorUsedError; // Life Insurance Premium (Savings Plan)
  double? get ulips => throw _privateConstructorUsedError;

  /// Serializes this Client to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClientCopyWith<Client> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClientCopyWith<$Res> {
  factory $ClientCopyWith(Client value, $Res Function(Client) then) =
      _$ClientCopyWithImpl<$Res, Client>;
  @useResult
  $Res call({
    String id,
    String name,
    int age,
    String riskProfile,
    String? area,
    String? source,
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
    String? profilePicturePath,
    DateTime? dateOfBirth,
    @JsonKey(name: 'retirement_age') int? retirementAge,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<Meeting>? meetings,
    List<UsedTool>? goalIdentificationTools,
    bool? newsletterOptIn,
    List<NetWorthPoint> netWorthHistory,
    List<Event> events,
    List<Task> tasks,
    String? notes,
    String? gender,
    String? maritalStatus,
    String? occupation,
    String? incomeGroup,
    int? dependants,
    int? investmentAge,
    String? assignedMfdUserId,
    bool? zeroSip,
    bool? zeroAum,
    bool? noGoals,
    @JsonKey(name: 'best_call_time') String? bestCallTime,
    @JsonKey(name: 'client_creation_year') int? clientCreationYear,
    @JsonKey(name: 'source_description') String? sourceDescription,
    double? term,
    double? health,
    double? pa,
    @JsonKey(name: 'swp_corpus') double? swpCorpus,
    @JsonKey(name: 'pms_aif') double? pmsAif,
    double? las,
    @JsonKey(name: 'li_premium') double? liPremium,
    double? ulips,
  });
}

/// @nodoc
class _$ClientCopyWithImpl<$Res, $Val extends Client>
    implements $ClientCopyWith<$Res> {
  _$ClientCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? age = null,
    Object? riskProfile = null,
    Object? area = freezed,
    Object? source = freezed,
    Object? sourcedBy = freezed,
    Object? hlv = freezed,
    Object? mediclaimNeed = freezed,
    Object? aadhaarNumber = freezed,
    Object? panNumber = freezed,
    Object? dematAccountNumber = freezed,
    Object? sipAmount = freezed,
    Object? aum = freezed,
    Object? insurances = freezed,
    Object? email = freezed,
    Object? phone = freezed,
    Object? address = freezed,
    Object? profilePicturePath = freezed,
    Object? dateOfBirth = freezed,
    Object? retirementAge = freezed,
    Object? goals = freezed,
    Object? touchpoints = freezed,
    Object? meetings = freezed,
    Object? goalIdentificationTools = freezed,
    Object? newsletterOptIn = freezed,
    Object? netWorthHistory = null,
    Object? events = null,
    Object? tasks = null,
    Object? notes = freezed,
    Object? gender = freezed,
    Object? maritalStatus = freezed,
    Object? occupation = freezed,
    Object? incomeGroup = freezed,
    Object? dependants = freezed,
    Object? investmentAge = freezed,
    Object? assignedMfdUserId = freezed,
    Object? zeroSip = freezed,
    Object? zeroAum = freezed,
    Object? noGoals = freezed,
    Object? bestCallTime = freezed,
    Object? clientCreationYear = freezed,
    Object? sourceDescription = freezed,
    Object? term = freezed,
    Object? health = freezed,
    Object? pa = freezed,
    Object? swpCorpus = freezed,
    Object? pmsAif = freezed,
    Object? las = freezed,
    Object? liPremium = freezed,
    Object? ulips = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            age: null == age
                ? _value.age
                : age // ignore: cast_nullable_to_non_nullable
                      as int,
            riskProfile: null == riskProfile
                ? _value.riskProfile
                : riskProfile // ignore: cast_nullable_to_non_nullable
                      as String,
            area: freezed == area
                ? _value.area
                : area // ignore: cast_nullable_to_non_nullable
                      as String?,
            source: freezed == source
                ? _value.source
                : source // ignore: cast_nullable_to_non_nullable
                      as String?,
            sourcedBy: freezed == sourcedBy
                ? _value.sourcedBy
                : sourcedBy // ignore: cast_nullable_to_non_nullable
                      as String?,
            hlv: freezed == hlv
                ? _value.hlv
                : hlv // ignore: cast_nullable_to_non_nullable
                      as double?,
            mediclaimNeed: freezed == mediclaimNeed
                ? _value.mediclaimNeed
                : mediclaimNeed // ignore: cast_nullable_to_non_nullable
                      as double?,
            aadhaarNumber: freezed == aadhaarNumber
                ? _value.aadhaarNumber
                : aadhaarNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            panNumber: freezed == panNumber
                ? _value.panNumber
                : panNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            dematAccountNumber: freezed == dematAccountNumber
                ? _value.dematAccountNumber
                : dematAccountNumber // ignore: cast_nullable_to_non_nullable
                      as String?,
            sipAmount: freezed == sipAmount
                ? _value.sipAmount
                : sipAmount // ignore: cast_nullable_to_non_nullable
                      as double?,
            aum: freezed == aum
                ? _value.aum
                : aum // ignore: cast_nullable_to_non_nullable
                      as double?,
            insurances: freezed == insurances
                ? _value.insurances
                : insurances // ignore: cast_nullable_to_non_nullable
                      as List<Insurance>?,
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            phone: freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            profilePicturePath: freezed == profilePicturePath
                ? _value.profilePicturePath
                : profilePicturePath // ignore: cast_nullable_to_non_nullable
                      as String?,
            dateOfBirth: freezed == dateOfBirth
                ? _value.dateOfBirth
                : dateOfBirth // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            retirementAge: freezed == retirementAge
                ? _value.retirementAge
                : retirementAge // ignore: cast_nullable_to_non_nullable
                      as int?,
            goals: freezed == goals
                ? _value.goals
                : goals // ignore: cast_nullable_to_non_nullable
                      as List<Goal>?,
            touchpoints: freezed == touchpoints
                ? _value.touchpoints
                : touchpoints // ignore: cast_nullable_to_non_nullable
                      as List<Touchpoint>?,
            meetings: freezed == meetings
                ? _value.meetings
                : meetings // ignore: cast_nullable_to_non_nullable
                      as List<Meeting>?,
            goalIdentificationTools: freezed == goalIdentificationTools
                ? _value.goalIdentificationTools
                : goalIdentificationTools // ignore: cast_nullable_to_non_nullable
                      as List<UsedTool>?,
            newsletterOptIn: freezed == newsletterOptIn
                ? _value.newsletterOptIn
                : newsletterOptIn // ignore: cast_nullable_to_non_nullable
                      as bool?,
            netWorthHistory: null == netWorthHistory
                ? _value.netWorthHistory
                : netWorthHistory // ignore: cast_nullable_to_non_nullable
                      as List<NetWorthPoint>,
            events: null == events
                ? _value.events
                : events // ignore: cast_nullable_to_non_nullable
                      as List<Event>,
            tasks: null == tasks
                ? _value.tasks
                : tasks // ignore: cast_nullable_to_non_nullable
                      as List<Task>,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            gender: freezed == gender
                ? _value.gender
                : gender // ignore: cast_nullable_to_non_nullable
                      as String?,
            maritalStatus: freezed == maritalStatus
                ? _value.maritalStatus
                : maritalStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            occupation: freezed == occupation
                ? _value.occupation
                : occupation // ignore: cast_nullable_to_non_nullable
                      as String?,
            incomeGroup: freezed == incomeGroup
                ? _value.incomeGroup
                : incomeGroup // ignore: cast_nullable_to_non_nullable
                      as String?,
            dependants: freezed == dependants
                ? _value.dependants
                : dependants // ignore: cast_nullable_to_non_nullable
                      as int?,
            investmentAge: freezed == investmentAge
                ? _value.investmentAge
                : investmentAge // ignore: cast_nullable_to_non_nullable
                      as int?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            zeroSip: freezed == zeroSip
                ? _value.zeroSip
                : zeroSip // ignore: cast_nullable_to_non_nullable
                      as bool?,
            zeroAum: freezed == zeroAum
                ? _value.zeroAum
                : zeroAum // ignore: cast_nullable_to_non_nullable
                      as bool?,
            noGoals: freezed == noGoals
                ? _value.noGoals
                : noGoals // ignore: cast_nullable_to_non_nullable
                      as bool?,
            bestCallTime: freezed == bestCallTime
                ? _value.bestCallTime
                : bestCallTime // ignore: cast_nullable_to_non_nullable
                      as String?,
            clientCreationYear: freezed == clientCreationYear
                ? _value.clientCreationYear
                : clientCreationYear // ignore: cast_nullable_to_non_nullable
                      as int?,
            sourceDescription: freezed == sourceDescription
                ? _value.sourceDescription
                : sourceDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            term: freezed == term
                ? _value.term
                : term // ignore: cast_nullable_to_non_nullable
                      as double?,
            health: freezed == health
                ? _value.health
                : health // ignore: cast_nullable_to_non_nullable
                      as double?,
            pa: freezed == pa
                ? _value.pa
                : pa // ignore: cast_nullable_to_non_nullable
                      as double?,
            swpCorpus: freezed == swpCorpus
                ? _value.swpCorpus
                : swpCorpus // ignore: cast_nullable_to_non_nullable
                      as double?,
            pmsAif: freezed == pmsAif
                ? _value.pmsAif
                : pmsAif // ignore: cast_nullable_to_non_nullable
                      as double?,
            las: freezed == las
                ? _value.las
                : las // ignore: cast_nullable_to_non_nullable
                      as double?,
            liPremium: freezed == liPremium
                ? _value.liPremium
                : liPremium // ignore: cast_nullable_to_non_nullable
                      as double?,
            ulips: freezed == ulips
                ? _value.ulips
                : ulips // ignore: cast_nullable_to_non_nullable
                      as double?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ClientImplCopyWith<$Res> implements $ClientCopyWith<$Res> {
  factory _$$ClientImplCopyWith(
    _$ClientImpl value,
    $Res Function(_$ClientImpl) then,
  ) = __$$ClientImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    int age,
    String riskProfile,
    String? area,
    String? source,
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
    String? profilePicturePath,
    DateTime? dateOfBirth,
    @JsonKey(name: 'retirement_age') int? retirementAge,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<Meeting>? meetings,
    List<UsedTool>? goalIdentificationTools,
    bool? newsletterOptIn,
    List<NetWorthPoint> netWorthHistory,
    List<Event> events,
    List<Task> tasks,
    String? notes,
    String? gender,
    String? maritalStatus,
    String? occupation,
    String? incomeGroup,
    int? dependants,
    int? investmentAge,
    String? assignedMfdUserId,
    bool? zeroSip,
    bool? zeroAum,
    bool? noGoals,
    @JsonKey(name: 'best_call_time') String? bestCallTime,
    @JsonKey(name: 'client_creation_year') int? clientCreationYear,
    @JsonKey(name: 'source_description') String? sourceDescription,
    double? term,
    double? health,
    double? pa,
    @JsonKey(name: 'swp_corpus') double? swpCorpus,
    @JsonKey(name: 'pms_aif') double? pmsAif,
    double? las,
    @JsonKey(name: 'li_premium') double? liPremium,
    double? ulips,
  });
}

/// @nodoc
class __$$ClientImplCopyWithImpl<$Res>
    extends _$ClientCopyWithImpl<$Res, _$ClientImpl>
    implements _$$ClientImplCopyWith<$Res> {
  __$$ClientImplCopyWithImpl(
    _$ClientImpl _value,
    $Res Function(_$ClientImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? age = null,
    Object? riskProfile = null,
    Object? area = freezed,
    Object? source = freezed,
    Object? sourcedBy = freezed,
    Object? hlv = freezed,
    Object? mediclaimNeed = freezed,
    Object? aadhaarNumber = freezed,
    Object? panNumber = freezed,
    Object? dematAccountNumber = freezed,
    Object? sipAmount = freezed,
    Object? aum = freezed,
    Object? insurances = freezed,
    Object? email = freezed,
    Object? phone = freezed,
    Object? address = freezed,
    Object? profilePicturePath = freezed,
    Object? dateOfBirth = freezed,
    Object? retirementAge = freezed,
    Object? goals = freezed,
    Object? touchpoints = freezed,
    Object? meetings = freezed,
    Object? goalIdentificationTools = freezed,
    Object? newsletterOptIn = freezed,
    Object? netWorthHistory = null,
    Object? events = null,
    Object? tasks = null,
    Object? notes = freezed,
    Object? gender = freezed,
    Object? maritalStatus = freezed,
    Object? occupation = freezed,
    Object? incomeGroup = freezed,
    Object? dependants = freezed,
    Object? investmentAge = freezed,
    Object? assignedMfdUserId = freezed,
    Object? zeroSip = freezed,
    Object? zeroAum = freezed,
    Object? noGoals = freezed,
    Object? bestCallTime = freezed,
    Object? clientCreationYear = freezed,
    Object? sourceDescription = freezed,
    Object? term = freezed,
    Object? health = freezed,
    Object? pa = freezed,
    Object? swpCorpus = freezed,
    Object? pmsAif = freezed,
    Object? las = freezed,
    Object? liPremium = freezed,
    Object? ulips = freezed,
  }) {
    return _then(
      _$ClientImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        age: null == age
            ? _value.age
            : age // ignore: cast_nullable_to_non_nullable
                  as int,
        riskProfile: null == riskProfile
            ? _value.riskProfile
            : riskProfile // ignore: cast_nullable_to_non_nullable
                  as String,
        area: freezed == area
            ? _value.area
            : area // ignore: cast_nullable_to_non_nullable
                  as String?,
        source: freezed == source
            ? _value.source
            : source // ignore: cast_nullable_to_non_nullable
                  as String?,
        sourcedBy: freezed == sourcedBy
            ? _value.sourcedBy
            : sourcedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
        hlv: freezed == hlv
            ? _value.hlv
            : hlv // ignore: cast_nullable_to_non_nullable
                  as double?,
        mediclaimNeed: freezed == mediclaimNeed
            ? _value.mediclaimNeed
            : mediclaimNeed // ignore: cast_nullable_to_non_nullable
                  as double?,
        aadhaarNumber: freezed == aadhaarNumber
            ? _value.aadhaarNumber
            : aadhaarNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        panNumber: freezed == panNumber
            ? _value.panNumber
            : panNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        dematAccountNumber: freezed == dematAccountNumber
            ? _value.dematAccountNumber
            : dematAccountNumber // ignore: cast_nullable_to_non_nullable
                  as String?,
        sipAmount: freezed == sipAmount
            ? _value.sipAmount
            : sipAmount // ignore: cast_nullable_to_non_nullable
                  as double?,
        aum: freezed == aum
            ? _value.aum
            : aum // ignore: cast_nullable_to_non_nullable
                  as double?,
        insurances: freezed == insurances
            ? _value._insurances
            : insurances // ignore: cast_nullable_to_non_nullable
                  as List<Insurance>?,
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        phone: freezed == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        profilePicturePath: freezed == profilePicturePath
            ? _value.profilePicturePath
            : profilePicturePath // ignore: cast_nullable_to_non_nullable
                  as String?,
        dateOfBirth: freezed == dateOfBirth
            ? _value.dateOfBirth
            : dateOfBirth // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        retirementAge: freezed == retirementAge
            ? _value.retirementAge
            : retirementAge // ignore: cast_nullable_to_non_nullable
                  as int?,
        goals: freezed == goals
            ? _value._goals
            : goals // ignore: cast_nullable_to_non_nullable
                  as List<Goal>?,
        touchpoints: freezed == touchpoints
            ? _value._touchpoints
            : touchpoints // ignore: cast_nullable_to_non_nullable
                  as List<Touchpoint>?,
        meetings: freezed == meetings
            ? _value._meetings
            : meetings // ignore: cast_nullable_to_non_nullable
                  as List<Meeting>?,
        goalIdentificationTools: freezed == goalIdentificationTools
            ? _value._goalIdentificationTools
            : goalIdentificationTools // ignore: cast_nullable_to_non_nullable
                  as List<UsedTool>?,
        newsletterOptIn: freezed == newsletterOptIn
            ? _value.newsletterOptIn
            : newsletterOptIn // ignore: cast_nullable_to_non_nullable
                  as bool?,
        netWorthHistory: null == netWorthHistory
            ? _value._netWorthHistory
            : netWorthHistory // ignore: cast_nullable_to_non_nullable
                  as List<NetWorthPoint>,
        events: null == events
            ? _value._events
            : events // ignore: cast_nullable_to_non_nullable
                  as List<Event>,
        tasks: null == tasks
            ? _value._tasks
            : tasks // ignore: cast_nullable_to_non_nullable
                  as List<Task>,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        gender: freezed == gender
            ? _value.gender
            : gender // ignore: cast_nullable_to_non_nullable
                  as String?,
        maritalStatus: freezed == maritalStatus
            ? _value.maritalStatus
            : maritalStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        occupation: freezed == occupation
            ? _value.occupation
            : occupation // ignore: cast_nullable_to_non_nullable
                  as String?,
        incomeGroup: freezed == incomeGroup
            ? _value.incomeGroup
            : incomeGroup // ignore: cast_nullable_to_non_nullable
                  as String?,
        dependants: freezed == dependants
            ? _value.dependants
            : dependants // ignore: cast_nullable_to_non_nullable
                  as int?,
        investmentAge: freezed == investmentAge
            ? _value.investmentAge
            : investmentAge // ignore: cast_nullable_to_non_nullable
                  as int?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        zeroSip: freezed == zeroSip
            ? _value.zeroSip
            : zeroSip // ignore: cast_nullable_to_non_nullable
                  as bool?,
        zeroAum: freezed == zeroAum
            ? _value.zeroAum
            : zeroAum // ignore: cast_nullable_to_non_nullable
                  as bool?,
        noGoals: freezed == noGoals
            ? _value.noGoals
            : noGoals // ignore: cast_nullable_to_non_nullable
                  as bool?,
        bestCallTime: freezed == bestCallTime
            ? _value.bestCallTime
            : bestCallTime // ignore: cast_nullable_to_non_nullable
                  as String?,
        clientCreationYear: freezed == clientCreationYear
            ? _value.clientCreationYear
            : clientCreationYear // ignore: cast_nullable_to_non_nullable
                  as int?,
        sourceDescription: freezed == sourceDescription
            ? _value.sourceDescription
            : sourceDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        term: freezed == term
            ? _value.term
            : term // ignore: cast_nullable_to_non_nullable
                  as double?,
        health: freezed == health
            ? _value.health
            : health // ignore: cast_nullable_to_non_nullable
                  as double?,
        pa: freezed == pa
            ? _value.pa
            : pa // ignore: cast_nullable_to_non_nullable
                  as double?,
        swpCorpus: freezed == swpCorpus
            ? _value.swpCorpus
            : swpCorpus // ignore: cast_nullable_to_non_nullable
                  as double?,
        pmsAif: freezed == pmsAif
            ? _value.pmsAif
            : pmsAif // ignore: cast_nullable_to_non_nullable
                  as double?,
        las: freezed == las
            ? _value.las
            : las // ignore: cast_nullable_to_non_nullable
                  as double?,
        liPremium: freezed == liPremium
            ? _value.liPremium
            : liPremium // ignore: cast_nullable_to_non_nullable
                  as double?,
        ulips: freezed == ulips
            ? _value.ulips
            : ulips // ignore: cast_nullable_to_non_nullable
                  as double?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ClientImpl implements _Client {
  const _$ClientImpl({
    required this.id,
    required this.name,
    required this.age,
    required this.riskProfile,
    this.area,
    this.source,
    this.sourcedBy,
    this.hlv,
    this.mediclaimNeed,
    this.aadhaarNumber,
    this.panNumber,
    this.dematAccountNumber,
    this.sipAmount,
    this.aum,
    final List<Insurance>? insurances,
    this.email,
    this.phone,
    this.address,
    this.profilePicturePath,
    this.dateOfBirth,
    @JsonKey(name: 'retirement_age') this.retirementAge,
    final List<Goal>? goals,
    final List<Touchpoint>? touchpoints,
    final List<Meeting>? meetings,
    final List<UsedTool>? goalIdentificationTools,
    this.newsletterOptIn,
    required final List<NetWorthPoint> netWorthHistory,
    required final List<Event> events,
    required final List<Task> tasks,
    this.notes,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.incomeGroup,
    this.dependants,
    this.investmentAge,
    this.assignedMfdUserId,
    this.zeroSip,
    this.zeroAum,
    this.noGoals,
    @JsonKey(name: 'best_call_time') this.bestCallTime,
    @JsonKey(name: 'client_creation_year') this.clientCreationYear,
    @JsonKey(name: 'source_description') this.sourceDescription,
    this.term,
    this.health,
    this.pa,
    @JsonKey(name: 'swp_corpus') this.swpCorpus,
    @JsonKey(name: 'pms_aif') this.pmsAif,
    this.las,
    @JsonKey(name: 'li_premium') this.liPremium,
    this.ulips,
  }) : _insurances = insurances,
       _goals = goals,
       _touchpoints = touchpoints,
       _meetings = meetings,
       _goalIdentificationTools = goalIdentificationTools,
       _netWorthHistory = netWorthHistory,
       _events = events,
       _tasks = tasks;

  factory _$ClientImpl.fromJson(Map<String, dynamic> json) =>
      _$$ClientImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final int age;
  @override
  final String riskProfile;
  // Personal details
  @override
  final String? area;
  @override
  final String? source;
  // natural market, business club, social club, referral
  @override
  final String? sourcedBy;
  @override
  final double? hlv;
  @override
  final double? mediclaimNeed;
  @override
  final String? aadhaarNumber;
  @override
  final String? panNumber;
  @override
  final String? dematAccountNumber;
  @override
  final double? sipAmount;
  @override
  final double? aum;
  final List<Insurance>? _insurances;
  @override
  List<Insurance>? get insurances {
    final value = _insurances;
    if (value == null) return null;
    if (_insurances is EqualUnmodifiableListView) return _insurances;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? email;
  @override
  final String? phone;
  @override
  final String? address;
  @override
  final String? profilePicturePath;
  // Path to profile picture
  @override
  final DateTime? dateOfBirth;
  @override
  @JsonKey(name: 'retirement_age')
  final int? retirementAge;
  final List<Goal>? _goals;
  @override
  List<Goal>? get goals {
    final value = _goals;
    if (value == null) return null;
    if (_goals is EqualUnmodifiableListView) return _goals;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<Touchpoint>? _touchpoints;
  @override
  List<Touchpoint>? get touchpoints {
    final value = _touchpoints;
    if (value == null) return null;
    if (_touchpoints is EqualUnmodifiableListView) return _touchpoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<Meeting>? _meetings;
  @override
  List<Meeting>? get meetings {
    final value = _meetings;
    if (value == null) return null;
    if (_meetings is EqualUnmodifiableListView) return _meetings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<UsedTool>? _goalIdentificationTools;
  @override
  List<UsedTool>? get goalIdentificationTools {
    final value = _goalIdentificationTools;
    if (value == null) return null;
    if (_goalIdentificationTools is EqualUnmodifiableListView)
      return _goalIdentificationTools;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final bool? newsletterOptIn;
  final List<NetWorthPoint> _netWorthHistory;
  @override
  List<NetWorthPoint> get netWorthHistory {
    if (_netWorthHistory is EqualUnmodifiableListView) return _netWorthHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_netWorthHistory);
  }

  final List<Event> _events;
  @override
  List<Event> get events {
    if (_events is EqualUnmodifiableListView) return _events;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_events);
  }

  final List<Task> _tasks;
  @override
  List<Task> get tasks {
    if (_tasks is EqualUnmodifiableListView) return _tasks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tasks);
  }

  // Additional fields for comprehensive client information
  @override
  final String? notes;
  @override
  final String? gender;
  @override
  final String? maritalStatus;
  @override
  final String? occupation;
  @override
  final String? incomeGroup;
  @override
  final int? dependants;
  @override
  final int? investmentAge;
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // Client flags for quick identification
  @override
  final bool? zeroSip;
  @override
  final bool? zeroAum;
  @override
  final bool? noGoals;
  // Best time to call field
  @override
  @JsonKey(name: 'best_call_time')
  final String? bestCallTime;
  // Format: "morning", "afternoon", "evening", or "HH:mm" for custom time
  // Source Profile fields
  @override
  @JsonKey(name: 'client_creation_year')
  final int? clientCreationYear;
  @override
  @JsonKey(name: 'source_description')
  final String? sourceDescription;
  // Product Profile fields
  @override
  final double? term;
  @override
  final double? health;
  @override
  final double? pa;
  @override
  @JsonKey(name: 'swp_corpus')
  final double? swpCorpus;
  @override
  @JsonKey(name: 'pms_aif')
  final double? pmsAif;
  @override
  final double? las;
  @override
  @JsonKey(name: 'li_premium')
  final double? liPremium;
  // Life Insurance Premium (Savings Plan)
  @override
  final double? ulips;

  @override
  String toString() {
    return 'Client(id: $id, name: $name, age: $age, riskProfile: $riskProfile, area: $area, source: $source, sourcedBy: $sourcedBy, hlv: $hlv, mediclaimNeed: $mediclaimNeed, aadhaarNumber: $aadhaarNumber, panNumber: $panNumber, dematAccountNumber: $dematAccountNumber, sipAmount: $sipAmount, aum: $aum, insurances: $insurances, email: $email, phone: $phone, address: $address, profilePicturePath: $profilePicturePath, dateOfBirth: $dateOfBirth, retirementAge: $retirementAge, goals: $goals, touchpoints: $touchpoints, meetings: $meetings, goalIdentificationTools: $goalIdentificationTools, newsletterOptIn: $newsletterOptIn, netWorthHistory: $netWorthHistory, events: $events, tasks: $tasks, notes: $notes, gender: $gender, maritalStatus: $maritalStatus, occupation: $occupation, incomeGroup: $incomeGroup, dependants: $dependants, investmentAge: $investmentAge, assignedMfdUserId: $assignedMfdUserId, zeroSip: $zeroSip, zeroAum: $zeroAum, noGoals: $noGoals, bestCallTime: $bestCallTime, clientCreationYear: $clientCreationYear, sourceDescription: $sourceDescription, term: $term, health: $health, pa: $pa, swpCorpus: $swpCorpus, pmsAif: $pmsAif, las: $las, liPremium: $liPremium, ulips: $ulips)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClientImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.age, age) || other.age == age) &&
            (identical(other.riskProfile, riskProfile) ||
                other.riskProfile == riskProfile) &&
            (identical(other.area, area) || other.area == area) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.sourcedBy, sourcedBy) ||
                other.sourcedBy == sourcedBy) &&
            (identical(other.hlv, hlv) || other.hlv == hlv) &&
            (identical(other.mediclaimNeed, mediclaimNeed) ||
                other.mediclaimNeed == mediclaimNeed) &&
            (identical(other.aadhaarNumber, aadhaarNumber) ||
                other.aadhaarNumber == aadhaarNumber) &&
            (identical(other.panNumber, panNumber) ||
                other.panNumber == panNumber) &&
            (identical(other.dematAccountNumber, dematAccountNumber) ||
                other.dematAccountNumber == dematAccountNumber) &&
            (identical(other.sipAmount, sipAmount) ||
                other.sipAmount == sipAmount) &&
            (identical(other.aum, aum) || other.aum == aum) &&
            const DeepCollectionEquality().equals(
              other._insurances,
              _insurances,
            ) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.profilePicturePath, profilePicturePath) ||
                other.profilePicturePath == profilePicturePath) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.retirementAge, retirementAge) ||
                other.retirementAge == retirementAge) &&
            const DeepCollectionEquality().equals(other._goals, _goals) &&
            const DeepCollectionEquality().equals(
              other._touchpoints,
              _touchpoints,
            ) &&
            const DeepCollectionEquality().equals(other._meetings, _meetings) &&
            const DeepCollectionEquality().equals(
              other._goalIdentificationTools,
              _goalIdentificationTools,
            ) &&
            (identical(other.newsletterOptIn, newsletterOptIn) ||
                other.newsletterOptIn == newsletterOptIn) &&
            const DeepCollectionEquality().equals(
              other._netWorthHistory,
              _netWorthHistory,
            ) &&
            const DeepCollectionEquality().equals(other._events, _events) &&
            const DeepCollectionEquality().equals(other._tasks, _tasks) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.maritalStatus, maritalStatus) ||
                other.maritalStatus == maritalStatus) &&
            (identical(other.occupation, occupation) ||
                other.occupation == occupation) &&
            (identical(other.incomeGroup, incomeGroup) ||
                other.incomeGroup == incomeGroup) &&
            (identical(other.dependants, dependants) ||
                other.dependants == dependants) &&
            (identical(other.investmentAge, investmentAge) ||
                other.investmentAge == investmentAge) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.zeroSip, zeroSip) || other.zeroSip == zeroSip) &&
            (identical(other.zeroAum, zeroAum) || other.zeroAum == zeroAum) &&
            (identical(other.noGoals, noGoals) || other.noGoals == noGoals) &&
            (identical(other.bestCallTime, bestCallTime) ||
                other.bestCallTime == bestCallTime) &&
            (identical(other.clientCreationYear, clientCreationYear) ||
                other.clientCreationYear == clientCreationYear) &&
            (identical(other.sourceDescription, sourceDescription) ||
                other.sourceDescription == sourceDescription) &&
            (identical(other.term, term) || other.term == term) &&
            (identical(other.health, health) || other.health == health) &&
            (identical(other.pa, pa) || other.pa == pa) &&
            (identical(other.swpCorpus, swpCorpus) ||
                other.swpCorpus == swpCorpus) &&
            (identical(other.pmsAif, pmsAif) || other.pmsAif == pmsAif) &&
            (identical(other.las, las) || other.las == las) &&
            (identical(other.liPremium, liPremium) ||
                other.liPremium == liPremium) &&
            (identical(other.ulips, ulips) || other.ulips == ulips));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    name,
    age,
    riskProfile,
    area,
    source,
    sourcedBy,
    hlv,
    mediclaimNeed,
    aadhaarNumber,
    panNumber,
    dematAccountNumber,
    sipAmount,
    aum,
    const DeepCollectionEquality().hash(_insurances),
    email,
    phone,
    address,
    profilePicturePath,
    dateOfBirth,
    retirementAge,
    const DeepCollectionEquality().hash(_goals),
    const DeepCollectionEquality().hash(_touchpoints),
    const DeepCollectionEquality().hash(_meetings),
    const DeepCollectionEquality().hash(_goalIdentificationTools),
    newsletterOptIn,
    const DeepCollectionEquality().hash(_netWorthHistory),
    const DeepCollectionEquality().hash(_events),
    const DeepCollectionEquality().hash(_tasks),
    notes,
    gender,
    maritalStatus,
    occupation,
    incomeGroup,
    dependants,
    investmentAge,
    assignedMfdUserId,
    zeroSip,
    zeroAum,
    noGoals,
    bestCallTime,
    clientCreationYear,
    sourceDescription,
    term,
    health,
    pa,
    swpCorpus,
    pmsAif,
    las,
    liPremium,
    ulips,
  ]);

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClientImplCopyWith<_$ClientImpl> get copyWith =>
      __$$ClientImplCopyWithImpl<_$ClientImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ClientImplToJson(this);
  }
}

abstract class _Client implements Client {
  const factory _Client({
    required final String id,
    required final String name,
    required final int age,
    required final String riskProfile,
    final String? area,
    final String? source,
    final String? sourcedBy,
    final double? hlv,
    final double? mediclaimNeed,
    final String? aadhaarNumber,
    final String? panNumber,
    final String? dematAccountNumber,
    final double? sipAmount,
    final double? aum,
    final List<Insurance>? insurances,
    final String? email,
    final String? phone,
    final String? address,
    final String? profilePicturePath,
    final DateTime? dateOfBirth,
    @JsonKey(name: 'retirement_age') final int? retirementAge,
    final List<Goal>? goals,
    final List<Touchpoint>? touchpoints,
    final List<Meeting>? meetings,
    final List<UsedTool>? goalIdentificationTools,
    final bool? newsletterOptIn,
    required final List<NetWorthPoint> netWorthHistory,
    required final List<Event> events,
    required final List<Task> tasks,
    final String? notes,
    final String? gender,
    final String? maritalStatus,
    final String? occupation,
    final String? incomeGroup,
    final int? dependants,
    final int? investmentAge,
    final String? assignedMfdUserId,
    final bool? zeroSip,
    final bool? zeroAum,
    final bool? noGoals,
    @JsonKey(name: 'best_call_time') final String? bestCallTime,
    @JsonKey(name: 'client_creation_year') final int? clientCreationYear,
    @JsonKey(name: 'source_description') final String? sourceDescription,
    final double? term,
    final double? health,
    final double? pa,
    @JsonKey(name: 'swp_corpus') final double? swpCorpus,
    @JsonKey(name: 'pms_aif') final double? pmsAif,
    final double? las,
    @JsonKey(name: 'li_premium') final double? liPremium,
    final double? ulips,
  }) = _$ClientImpl;

  factory _Client.fromJson(Map<String, dynamic> json) = _$ClientImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  int get age;
  @override
  String get riskProfile; // Personal details
  @override
  String? get area;
  @override
  String? get source; // natural market, business club, social club, referral
  @override
  String? get sourcedBy;
  @override
  double? get hlv;
  @override
  double? get mediclaimNeed;
  @override
  String? get aadhaarNumber;
  @override
  String? get panNumber;
  @override
  String? get dematAccountNumber;
  @override
  double? get sipAmount;
  @override
  double? get aum;
  @override
  List<Insurance>? get insurances;
  @override
  String? get email;
  @override
  String? get phone;
  @override
  String? get address;
  @override
  String? get profilePicturePath; // Path to profile picture
  @override
  DateTime? get dateOfBirth;
  @override
  @JsonKey(name: 'retirement_age')
  int? get retirementAge;
  @override
  List<Goal>? get goals;
  @override
  List<Touchpoint>? get touchpoints;
  @override
  List<Meeting>? get meetings;
  @override
  List<UsedTool>? get goalIdentificationTools;
  @override
  bool? get newsletterOptIn;
  @override
  List<NetWorthPoint> get netWorthHistory;
  @override
  List<Event> get events;
  @override
  List<Task> get tasks; // Additional fields for comprehensive client information
  @override
  String? get notes;
  @override
  String? get gender;
  @override
  String? get maritalStatus;
  @override
  String? get occupation;
  @override
  String? get incomeGroup;
  @override
  int? get dependants;
  @override
  int? get investmentAge; // MFD assignment field
  @override
  String? get assignedMfdUserId; // Client flags for quick identification
  @override
  bool? get zeroSip;
  @override
  bool? get zeroAum;
  @override
  bool? get noGoals; // Best time to call field
  @override
  @JsonKey(name: 'best_call_time')
  String? get bestCallTime; // Format: "morning", "afternoon", "evening", or "HH:mm" for custom time
  // Source Profile fields
  @override
  @JsonKey(name: 'client_creation_year')
  int? get clientCreationYear;
  @override
  @JsonKey(name: 'source_description')
  String? get sourceDescription; // Product Profile fields
  @override
  double? get term;
  @override
  double? get health;
  @override
  double? get pa;
  @override
  @JsonKey(name: 'swp_corpus')
  double? get swpCorpus;
  @override
  @JsonKey(name: 'pms_aif')
  double? get pmsAif;
  @override
  double? get las;
  @override
  @JsonKey(name: 'li_premium')
  double? get liPremium; // Life Insurance Premium (Savings Plan)
  @override
  double? get ulips;

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClientImplCopyWith<_$ClientImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Mfd _$MfdFromJson(Map<String, dynamic> json) {
  return _Mfd.fromJson(json);
}

/// @nodoc
mixin _$Mfd {
  String get id => throw _privateConstructorUsedError;
  String get userId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  bool? get isActive => throw _privateConstructorUsedError;
  int? get clientCount => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Mfd to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Mfd
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MfdCopyWith<Mfd> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MfdCopyWith<$Res> {
  factory $MfdCopyWith(Mfd value, $Res Function(Mfd) then) =
      _$MfdCopyWithImpl<$Res, Mfd>;
  @useResult
  $Res call({
    String id,
    String userId,
    String name,
    String email,
    String? phone,
    String? address,
    bool? isActive,
    int? clientCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$MfdCopyWithImpl<$Res, $Val extends Mfd> implements $MfdCopyWith<$Res> {
  _$MfdCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Mfd
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? email = null,
    Object? phone = freezed,
    Object? address = freezed,
    Object? isActive = freezed,
    Object? clientCount = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            userId: null == userId
                ? _value.userId
                : userId // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            phone: freezed == phone
                ? _value.phone
                : phone // ignore: cast_nullable_to_non_nullable
                      as String?,
            address: freezed == address
                ? _value.address
                : address // ignore: cast_nullable_to_non_nullable
                      as String?,
            isActive: freezed == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool?,
            clientCount: freezed == clientCount
                ? _value.clientCount
                : clientCount // ignore: cast_nullable_to_non_nullable
                      as int?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MfdImplCopyWith<$Res> implements $MfdCopyWith<$Res> {
  factory _$$MfdImplCopyWith(_$MfdImpl value, $Res Function(_$MfdImpl) then) =
      __$$MfdImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String userId,
    String name,
    String email,
    String? phone,
    String? address,
    bool? isActive,
    int? clientCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$MfdImplCopyWithImpl<$Res> extends _$MfdCopyWithImpl<$Res, _$MfdImpl>
    implements _$$MfdImplCopyWith<$Res> {
  __$$MfdImplCopyWithImpl(_$MfdImpl _value, $Res Function(_$MfdImpl) _then)
    : super(_value, _then);

  /// Create a copy of Mfd
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? name = null,
    Object? email = null,
    Object? phone = freezed,
    Object? address = freezed,
    Object? isActive = freezed,
    Object? clientCount = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$MfdImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        userId: null == userId
            ? _value.userId
            : userId // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        phone: freezed == phone
            ? _value.phone
            : phone // ignore: cast_nullable_to_non_nullable
                  as String?,
        address: freezed == address
            ? _value.address
            : address // ignore: cast_nullable_to_non_nullable
                  as String?,
        isActive: freezed == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool?,
        clientCount: freezed == clientCount
            ? _value.clientCount
            : clientCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MfdImpl implements _Mfd {
  const _$MfdImpl({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.isActive,
    this.clientCount,
    this.createdAt,
    this.updatedAt,
  });

  factory _$MfdImpl.fromJson(Map<String, dynamic> json) =>
      _$$MfdImplFromJson(json);

  @override
  final String id;
  @override
  final String userId;
  @override
  final String name;
  @override
  final String email;
  @override
  final String? phone;
  @override
  final String? address;
  @override
  final bool? isActive;
  @override
  final int? clientCount;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Mfd(id: $id, userId: $userId, name: $name, email: $email, phone: $phone, address: $address, isActive: $isActive, clientCount: $clientCount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MfdImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.clientCount, clientCount) ||
                other.clientCount == clientCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    userId,
    name,
    email,
    phone,
    address,
    isActive,
    clientCount,
    createdAt,
    updatedAt,
  );

  /// Create a copy of Mfd
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MfdImplCopyWith<_$MfdImpl> get copyWith =>
      __$$MfdImplCopyWithImpl<_$MfdImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MfdImplToJson(this);
  }
}

abstract class _Mfd implements Mfd {
  const factory _Mfd({
    required final String id,
    required final String userId,
    required final String name,
    required final String email,
    final String? phone,
    final String? address,
    final bool? isActive,
    final int? clientCount,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$MfdImpl;

  factory _Mfd.fromJson(Map<String, dynamic> json) = _$MfdImpl.fromJson;

  @override
  String get id;
  @override
  String get userId;
  @override
  String get name;
  @override
  String get email;
  @override
  String? get phone;
  @override
  String? get address;
  @override
  bool? get isActive;
  @override
  int? get clientCount;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Mfd
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MfdImplCopyWith<_$MfdImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NetWorthPoint _$NetWorthPointFromJson(Map<String, dynamic> json) {
  return _NetWorthPoint.fromJson(json);
}

/// @nodoc
mixin _$NetWorthPoint {
  String get date => throw _privateConstructorUsedError;
  double get value => throw _privateConstructorUsedError;

  /// Serializes this NetWorthPoint to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NetWorthPoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NetWorthPointCopyWith<NetWorthPoint> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NetWorthPointCopyWith<$Res> {
  factory $NetWorthPointCopyWith(
    NetWorthPoint value,
    $Res Function(NetWorthPoint) then,
  ) = _$NetWorthPointCopyWithImpl<$Res, NetWorthPoint>;
  @useResult
  $Res call({String date, double value});
}

/// @nodoc
class _$NetWorthPointCopyWithImpl<$Res, $Val extends NetWorthPoint>
    implements $NetWorthPointCopyWith<$Res> {
  _$NetWorthPointCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NetWorthPoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? value = null}) {
    return _then(
      _value.copyWith(
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as String,
            value: null == value
                ? _value.value
                : value // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NetWorthPointImplCopyWith<$Res>
    implements $NetWorthPointCopyWith<$Res> {
  factory _$$NetWorthPointImplCopyWith(
    _$NetWorthPointImpl value,
    $Res Function(_$NetWorthPointImpl) then,
  ) = __$$NetWorthPointImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String date, double value});
}

/// @nodoc
class __$$NetWorthPointImplCopyWithImpl<$Res>
    extends _$NetWorthPointCopyWithImpl<$Res, _$NetWorthPointImpl>
    implements _$$NetWorthPointImplCopyWith<$Res> {
  __$$NetWorthPointImplCopyWithImpl(
    _$NetWorthPointImpl _value,
    $Res Function(_$NetWorthPointImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NetWorthPoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? date = null, Object? value = null}) {
    return _then(
      _$NetWorthPointImpl(
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        value: null == value
            ? _value.value
            : value // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NetWorthPointImpl implements _NetWorthPoint {
  const _$NetWorthPointImpl({required this.date, required this.value});

  factory _$NetWorthPointImpl.fromJson(Map<String, dynamic> json) =>
      _$$NetWorthPointImplFromJson(json);

  @override
  final String date;
  @override
  final double value;

  @override
  String toString() {
    return 'NetWorthPoint(date: $date, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetWorthPointImpl &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, date, value);

  /// Create a copy of NetWorthPoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NetWorthPointImplCopyWith<_$NetWorthPointImpl> get copyWith =>
      __$$NetWorthPointImplCopyWithImpl<_$NetWorthPointImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NetWorthPointImplToJson(this);
  }
}

abstract class _NetWorthPoint implements NetWorthPoint {
  const factory _NetWorthPoint({
    required final String date,
    required final double value,
  }) = _$NetWorthPointImpl;

  factory _NetWorthPoint.fromJson(Map<String, dynamic> json) =
      _$NetWorthPointImpl.fromJson;

  @override
  String get date;
  @override
  double get value;

  /// Create a copy of NetWorthPoint
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NetWorthPointImplCopyWith<_$NetWorthPointImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Event _$EventFromJson(Map<String, dynamic> json) {
  return _Event.fromJson(json);
}

/// @nodoc
mixin _$Event {
  String get id => throw _privateConstructorUsedError;
  String get date => throw _privateConstructorUsedError;
  EventType get type => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;

  /// Serializes this Event to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Event
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EventCopyWith<Event> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EventCopyWith<$Res> {
  factory $EventCopyWith(Event value, $Res Function(Event) then) =
      _$EventCopyWithImpl<$Res, Event>;
  @useResult
  $Res call({String id, String date, EventType type, String description});
}

/// @nodoc
class _$EventCopyWithImpl<$Res, $Val extends Event>
    implements $EventCopyWith<$Res> {
  _$EventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Event
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? type = null,
    Object? description = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as EventType,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EventImplCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory _$$EventImplCopyWith(
    _$EventImpl value,
    $Res Function(_$EventImpl) then,
  ) = __$$EventImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String date, EventType type, String description});
}

/// @nodoc
class __$$EventImplCopyWithImpl<$Res>
    extends _$EventCopyWithImpl<$Res, _$EventImpl>
    implements _$$EventImplCopyWith<$Res> {
  __$$EventImplCopyWithImpl(
    _$EventImpl _value,
    $Res Function(_$EventImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Event
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? type = null,
    Object? description = null,
  }) {
    return _then(
      _$EventImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as EventType,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$EventImpl implements _Event {
  const _$EventImpl({
    required this.id,
    required this.date,
    required this.type,
    required this.description,
  });

  factory _$EventImpl.fromJson(Map<String, dynamic> json) =>
      _$$EventImplFromJson(json);

  @override
  final String id;
  @override
  final String date;
  @override
  final EventType type;
  @override
  final String description;

  @override
  String toString() {
    return 'Event(id: $id, date: $date, type: $type, description: $description)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EventImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.description, description) ||
                other.description == description));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, date, type, description);

  /// Create a copy of Event
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EventImplCopyWith<_$EventImpl> get copyWith =>
      __$$EventImplCopyWithImpl<_$EventImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EventImplToJson(this);
  }
}

abstract class _Event implements Event {
  const factory _Event({
    required final String id,
    required final String date,
    required final EventType type,
    required final String description,
  }) = _$EventImpl;

  factory _Event.fromJson(Map<String, dynamic> json) = _$EventImpl.fromJson;

  @override
  String get id;
  @override
  String get date;
  @override
  EventType get type;
  @override
  String get description;

  /// Create a copy of Event
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EventImplCopyWith<_$EventImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Task _$TaskFromJson(Map<String, dynamic> json) {
  return _Task.fromJson(json);
}

/// @nodoc
mixin _$Task {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get dueDate => throw _privateConstructorUsedError;
  TaskStatus get status => throw _privateConstructorUsedError;
  String? get clientName => throw _privateConstructorUsedError;
  double? get amount => throw _privateConstructorUsedError;
  String? get remark => throw _privateConstructorUsedError;
  String? get closingDate => throw _privateConstructorUsedError;
  String? get businessOpportunity => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  TaskSubcategory? get taskSubcategory =>
      throw _privateConstructorUsedError; // MFD assignment field
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // Completion fields (similar to DailyTask)
  @JsonKey(name: 'is_completed')
  bool get isCompleted => throw _privateConstructorUsedError;
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt => throw _privateConstructorUsedError; // Date history for revert functionality
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory =>
      throw _privateConstructorUsedError;

  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TaskCopyWith<Task> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TaskCopyWith<$Res> {
  factory $TaskCopyWith(Task value, $Res Function(Task) then) =
      _$TaskCopyWithImpl<$Res, Task>;
  @useResult
  $Res call({
    String id,
    String title,
    String dueDate,
    TaskStatus status,
    String? clientName,
    double? amount,
    String? remark,
    String? closingDate,
    String? businessOpportunity,
    TaskPriority priority,
    TaskSubcategory? taskSubcategory,
    String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
  });
}

/// @nodoc
class _$TaskCopyWithImpl<$Res, $Val extends Task>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? dueDate = null,
    Object? status = null,
    Object? clientName = freezed,
    Object? amount = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? businessOpportunity = freezed,
    Object? priority = null,
    Object? taskSubcategory = freezed,
    Object? assignedMfdUserId = freezed,
    Object? isCompleted = null,
    Object? completedAt = freezed,
    Object? dateHistory = freezed,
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
            dueDate: null == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TaskStatus,
            clientName: freezed == clientName
                ? _value.clientName
                : clientName // ignore: cast_nullable_to_non_nullable
                      as String?,
            amount: freezed == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double?,
            remark: freezed == remark
                ? _value.remark
                : remark // ignore: cast_nullable_to_non_nullable
                      as String?,
            closingDate: freezed == closingDate
                ? _value.closingDate
                : closingDate // ignore: cast_nullable_to_non_nullable
                      as String?,
            businessOpportunity: freezed == businessOpportunity
                ? _value.businessOpportunity
                : businessOpportunity // ignore: cast_nullable_to_non_nullable
                      as String?,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriority,
            taskSubcategory: freezed == taskSubcategory
                ? _value.taskSubcategory
                : taskSubcategory // ignore: cast_nullable_to_non_nullable
                      as TaskSubcategory?,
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
            dateHistory: freezed == dateHistory
                ? _value.dateHistory
                : dateHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TaskImplCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$$TaskImplCopyWith(
    _$TaskImpl value,
    $Res Function(_$TaskImpl) then,
  ) = __$$TaskImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String dueDate,
    TaskStatus status,
    String? clientName,
    double? amount,
    String? remark,
    String? closingDate,
    String? businessOpportunity,
    TaskPriority priority,
    TaskSubcategory? taskSubcategory,
    String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') bool isCompleted,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
  });
}

/// @nodoc
class __$$TaskImplCopyWithImpl<$Res>
    extends _$TaskCopyWithImpl<$Res, _$TaskImpl>
    implements _$$TaskImplCopyWith<$Res> {
  __$$TaskImplCopyWithImpl(_$TaskImpl _value, $Res Function(_$TaskImpl) _then)
    : super(_value, _then);

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? dueDate = null,
    Object? status = null,
    Object? clientName = freezed,
    Object? amount = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? businessOpportunity = freezed,
    Object? priority = null,
    Object? taskSubcategory = freezed,
    Object? assignedMfdUserId = freezed,
    Object? isCompleted = null,
    Object? completedAt = freezed,
    Object? dateHistory = freezed,
  }) {
    return _then(
      _$TaskImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        dueDate: null == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TaskStatus,
        clientName: freezed == clientName
            ? _value.clientName
            : clientName // ignore: cast_nullable_to_non_nullable
                  as String?,
        amount: freezed == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double?,
        remark: freezed == remark
            ? _value.remark
            : remark // ignore: cast_nullable_to_non_nullable
                  as String?,
        closingDate: freezed == closingDate
            ? _value.closingDate
            : closingDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        businessOpportunity: freezed == businessOpportunity
            ? _value.businessOpportunity
            : businessOpportunity // ignore: cast_nullable_to_non_nullable
                  as String?,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriority,
        taskSubcategory: freezed == taskSubcategory
            ? _value.taskSubcategory
            : taskSubcategory // ignore: cast_nullable_to_non_nullable
                  as TaskSubcategory?,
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
        dateHistory: freezed == dateHistory
            ? _value._dateHistory
            : dateHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TaskImpl implements _Task {
  const _$TaskImpl({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.status,
    this.clientName,
    this.amount,
    this.remark,
    this.closingDate,
    this.businessOpportunity,
    this.priority = TaskPriority.p1,
    this.taskSubcategory,
    this.assignedMfdUserId,
    @JsonKey(name: 'is_completed') this.isCompleted = false,
    @JsonKey(name: 'completed_at') this.completedAt,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
  }) : _dateHistory = dateHistory;

  factory _$TaskImpl.fromJson(Map<String, dynamic> json) =>
      _$$TaskImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String dueDate;
  @override
  final TaskStatus status;
  @override
  final String? clientName;
  @override
  final double? amount;
  @override
  final String? remark;
  @override
  final String? closingDate;
  @override
  final String? businessOpportunity;
  @override
  @JsonKey()
  final TaskPriority priority;
  @override
  final TaskSubcategory? taskSubcategory;
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // Completion fields (similar to DailyTask)
  @override
  @JsonKey(name: 'is_completed')
  final bool isCompleted;
  @override
  @JsonKey(name: 'completed_at')
  final DateTime? completedAt;
  // Date history for revert functionality
  final List<Map<String, dynamic>>? _dateHistory;
  // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory {
    final value = _dateHistory;
    if (value == null) return null;
    if (_dateHistory is EqualUnmodifiableListView) return _dateHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, dueDate: $dueDate, status: $status, clientName: $clientName, amount: $amount, remark: $remark, closingDate: $closingDate, businessOpportunity: $businessOpportunity, priority: $priority, taskSubcategory: $taskSubcategory, assignedMfdUserId: $assignedMfdUserId, isCompleted: $isCompleted, completedAt: $completedAt, dateHistory: $dateHistory)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TaskImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.clientName, clientName) ||
                other.clientName == clientName) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.remark, remark) || other.remark == remark) &&
            (identical(other.closingDate, closingDate) ||
                other.closingDate == closingDate) &&
            (identical(other.businessOpportunity, businessOpportunity) ||
                other.businessOpportunity == businessOpportunity) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.taskSubcategory, taskSubcategory) ||
                other.taskSubcategory == taskSubcategory) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            const DeepCollectionEquality().equals(
              other._dateHistory,
              _dateHistory,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    dueDate,
    status,
    clientName,
    amount,
    remark,
    closingDate,
    businessOpportunity,
    priority,
    taskSubcategory,
    assignedMfdUserId,
    isCompleted,
    completedAt,
    const DeepCollectionEquality().hash(_dateHistory),
  );

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TaskImplCopyWith<_$TaskImpl> get copyWith =>
      __$$TaskImplCopyWithImpl<_$TaskImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TaskImplToJson(this);
  }
}

abstract class _Task implements Task {
  const factory _Task({
    required final String id,
    required final String title,
    required final String dueDate,
    required final TaskStatus status,
    final String? clientName,
    final double? amount,
    final String? remark,
    final String? closingDate,
    final String? businessOpportunity,
    final TaskPriority priority,
    final TaskSubcategory? taskSubcategory,
    final String? assignedMfdUserId,
    @JsonKey(name: 'is_completed') final bool isCompleted,
    @JsonKey(name: 'completed_at') final DateTime? completedAt,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
  }) = _$TaskImpl;

  factory _Task.fromJson(Map<String, dynamic> json) = _$TaskImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get dueDate;
  @override
  TaskStatus get status;
  @override
  String? get clientName;
  @override
  double? get amount;
  @override
  String? get remark;
  @override
  String? get closingDate;
  @override
  String? get businessOpportunity;
  @override
  TaskPriority get priority;
  @override
  TaskSubcategory? get taskSubcategory; // MFD assignment field
  @override
  String? get assignedMfdUserId; // Completion fields (similar to DailyTask)
  @override
  @JsonKey(name: 'is_completed')
  bool get isCompleted;
  @override
  @JsonKey(name: 'completed_at')
  DateTime? get completedAt; // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory;

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskImplCopyWith<_$TaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Reminder _$ReminderFromJson(Map<String, dynamic> json) {
  return _Reminder.fromJson(json);
}

/// @nodoc
mixin _$Reminder {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Reminder to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReminderCopyWith<Reminder> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReminderCopyWith<$Res> {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) then) =
      _$ReminderCopyWithImpl<$Res, Reminder>;
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    DateTime date,
    TaskPriority priority,
    bool isCompleted,
    String? notes,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$ReminderCopyWithImpl<$Res, $Val extends Reminder>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? date = null,
    Object? priority = null,
    Object? isCompleted = null,
    Object? notes = freezed,
    Object? category = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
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
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriority,
            isCompleted: null == isCompleted
                ? _value.isCompleted
                : isCompleted // ignore: cast_nullable_to_non_nullable
                      as bool,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            category: freezed == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReminderImplCopyWith<$Res>
    implements $ReminderCopyWith<$Res> {
  factory _$$ReminderImplCopyWith(
    _$ReminderImpl value,
    $Res Function(_$ReminderImpl) then,
  ) = __$$ReminderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String description,
    DateTime date,
    TaskPriority priority,
    bool isCompleted,
    String? notes,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ReminderImplCopyWithImpl<$Res>
    extends _$ReminderCopyWithImpl<$Res, _$ReminderImpl>
    implements _$$ReminderImplCopyWith<$Res> {
  __$$ReminderImplCopyWithImpl(
    _$ReminderImpl _value,
    $Res Function(_$ReminderImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = null,
    Object? date = null,
    Object? priority = null,
    Object? isCompleted = null,
    Object? notes = freezed,
    Object? category = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ReminderImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriority,
        isCompleted: null == isCompleted
            ? _value.isCompleted
            : isCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        category: freezed == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ReminderImpl implements _Reminder {
  const _$ReminderImpl({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.isCompleted,
    this.notes,
    this.category,
    this.createdAt,
    this.updatedAt,
  });

  factory _$ReminderImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReminderImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String description;
  @override
  final DateTime date;
  @override
  final TaskPriority priority;
  @override
  final bool isCompleted;
  @override
  final String? notes;
  @override
  final String? category;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Reminder(id: $id, title: $title, description: $description, date: $date, priority: $priority, isCompleted: $isCompleted, notes: $notes, category: $category, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReminderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    description,
    date,
    priority,
    isCompleted,
    notes,
    category,
    createdAt,
    updatedAt,
  );

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      __$$ReminderImplCopyWithImpl<_$ReminderImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReminderImplToJson(this);
  }
}

abstract class _Reminder implements Reminder {
  const factory _Reminder({
    required final String id,
    required final String title,
    required final String description,
    required final DateTime date,
    required final TaskPriority priority,
    required final bool isCompleted,
    final String? notes,
    final String? category,
    final DateTime? createdAt,
    final DateTime? updatedAt,
  }) = _$ReminderImpl;

  factory _Reminder.fromJson(Map<String, dynamic> json) =
      _$ReminderImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get description;
  @override
  DateTime get date;
  @override
  TaskPriority get priority;
  @override
  bool get isCompleted;
  @override
  String? get notes;
  @override
  String? get category;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Reminder
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DiaryNote _$DiaryNoteFromJson(Map<String, dynamic> json) {
  return _DiaryNote.fromJson(json);
}

/// @nodoc
mixin _$DiaryNote {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  List<String>? get tags => throw _privateConstructorUsedError;
  bool? get isImportant => throw _privateConstructorUsedError;

  /// Serializes this DiaryNote to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DiaryNote
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DiaryNoteCopyWith<DiaryNote> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DiaryNoteCopyWith<$Res> {
  factory $DiaryNoteCopyWith(DiaryNote value, $Res Function(DiaryNote) then) =
      _$DiaryNoteCopyWithImpl<$Res, DiaryNote>;
  @useResult
  $Res call({
    String id,
    String title,
    String content,
    String category,
    DateTime createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isImportant,
  });
}

/// @nodoc
class _$DiaryNoteCopyWithImpl<$Res, $Val extends DiaryNote>
    implements $DiaryNoteCopyWith<$Res> {
  _$DiaryNoteCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DiaryNote
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? content = null,
    Object? category = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? tags = freezed,
    Object? isImportant = freezed,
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
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            tags: freezed == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            isImportant: freezed == isImportant
                ? _value.isImportant
                : isImportant // ignore: cast_nullable_to_non_nullable
                      as bool?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DiaryNoteImplCopyWith<$Res>
    implements $DiaryNoteCopyWith<$Res> {
  factory _$$DiaryNoteImplCopyWith(
    _$DiaryNoteImpl value,
    $Res Function(_$DiaryNoteImpl) then,
  ) = __$$DiaryNoteImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String content,
    String category,
    DateTime createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isImportant,
  });
}

/// @nodoc
class __$$DiaryNoteImplCopyWithImpl<$Res>
    extends _$DiaryNoteCopyWithImpl<$Res, _$DiaryNoteImpl>
    implements _$$DiaryNoteImplCopyWith<$Res> {
  __$$DiaryNoteImplCopyWithImpl(
    _$DiaryNoteImpl _value,
    $Res Function(_$DiaryNoteImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DiaryNote
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? content = null,
    Object? category = null,
    Object? createdAt = null,
    Object? updatedAt = freezed,
    Object? tags = freezed,
    Object? isImportant = freezed,
  }) {
    return _then(
      _$DiaryNoteImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        tags: freezed == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        isImportant: freezed == isImportant
            ? _value.isImportant
            : isImportant // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DiaryNoteImpl implements _DiaryNote {
  const _$DiaryNoteImpl({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.createdAt,
    this.updatedAt,
    final List<String>? tags,
    this.isImportant,
  }) : _tags = tags;

  factory _$DiaryNoteImpl.fromJson(Map<String, dynamic> json) =>
      _$$DiaryNoteImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String content;
  @override
  final String category;
  @override
  final DateTime createdAt;
  @override
  final DateTime? updatedAt;
  final List<String>? _tags;
  @override
  List<String>? get tags {
    final value = _tags;
    if (value == null) return null;
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final bool? isImportant;

  @override
  String toString() {
    return 'DiaryNote(id: $id, title: $title, content: $content, category: $category, createdAt: $createdAt, updatedAt: $updatedAt, tags: $tags, isImportant: $isImportant)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DiaryNoteImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            (identical(other.isImportant, isImportant) ||
                other.isImportant == isImportant));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    content,
    category,
    createdAt,
    updatedAt,
    const DeepCollectionEquality().hash(_tags),
    isImportant,
  );

  /// Create a copy of DiaryNote
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DiaryNoteImplCopyWith<_$DiaryNoteImpl> get copyWith =>
      __$$DiaryNoteImplCopyWithImpl<_$DiaryNoteImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DiaryNoteImplToJson(this);
  }
}

abstract class _DiaryNote implements DiaryNote {
  const factory _DiaryNote({
    required final String id,
    required final String title,
    required final String content,
    required final String category,
    required final DateTime createdAt,
    final DateTime? updatedAt,
    final List<String>? tags,
    final bool? isImportant,
  }) = _$DiaryNoteImpl;

  factory _DiaryNote.fromJson(Map<String, dynamic> json) =
      _$DiaryNoteImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get content;
  @override
  String get category;
  @override
  DateTime get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  List<String>? get tags;
  @override
  bool? get isImportant;

  /// Create a copy of DiaryNote
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DiaryNoteImplCopyWith<_$DiaryNoteImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DailyTask _$DailyTaskFromJson(Map<String, dynamic> json) {
  return _DailyTask.fromJson(json);
}

/// @nodoc
mixin _$DailyTask {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get time => throw _privateConstructorUsedError;
  bool get isCompleted => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  bool get carriedForward =>
      throw _privateConstructorUsedError; // Date history for revert functionality
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory =>
      throw _privateConstructorUsedError;

  /// Serializes this DailyTask to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DailyTask
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailyTaskCopyWith<DailyTask> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyTaskCopyWith<$Res> {
  factory $DailyTaskCopyWith(DailyTask value, $Res Function(DailyTask) then) =
      _$DailyTaskCopyWithImpl<$Res, DailyTask>;
  @useResult
  $Res call({
    String id,
    String title,
    String time,
    bool isCompleted,
    String? notes,
    TaskPriority priority,
    DateTime? dueDate,
    String? category,
    bool carriedForward,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
  });
}

/// @nodoc
class _$DailyTaskCopyWithImpl<$Res, $Val extends DailyTask>
    implements $DailyTaskCopyWith<$Res> {
  _$DailyTaskCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailyTask
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? time = null,
    Object? isCompleted = null,
    Object? notes = freezed,
    Object? priority = null,
    Object? dueDate = freezed,
    Object? category = freezed,
    Object? carriedForward = null,
    Object? dateHistory = freezed,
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
            time: null == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String,
            isCompleted: null == isCompleted
                ? _value.isCompleted
                : isCompleted // ignore: cast_nullable_to_non_nullable
                      as bool,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriority,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            category: freezed == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String?,
            carriedForward: null == carriedForward
                ? _value.carriedForward
                : carriedForward // ignore: cast_nullable_to_non_nullable
                      as bool,
            dateHistory: freezed == dateHistory
                ? _value.dateHistory
                : dateHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DailyTaskImplCopyWith<$Res>
    implements $DailyTaskCopyWith<$Res> {
  factory _$$DailyTaskImplCopyWith(
    _$DailyTaskImpl value,
    $Res Function(_$DailyTaskImpl) then,
  ) = __$$DailyTaskImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String time,
    bool isCompleted,
    String? notes,
    TaskPriority priority,
    DateTime? dueDate,
    String? category,
    bool carriedForward,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
  });
}

/// @nodoc
class __$$DailyTaskImplCopyWithImpl<$Res>
    extends _$DailyTaskCopyWithImpl<$Res, _$DailyTaskImpl>
    implements _$$DailyTaskImplCopyWith<$Res> {
  __$$DailyTaskImplCopyWithImpl(
    _$DailyTaskImpl _value,
    $Res Function(_$DailyTaskImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DailyTask
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? time = null,
    Object? isCompleted = null,
    Object? notes = freezed,
    Object? priority = null,
    Object? dueDate = freezed,
    Object? category = freezed,
    Object? carriedForward = null,
    Object? dateHistory = freezed,
  }) {
    return _then(
      _$DailyTaskImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        time: null == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String,
        isCompleted: null == isCompleted
            ? _value.isCompleted
            : isCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriority,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        category: freezed == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String?,
        carriedForward: null == carriedForward
            ? _value.carriedForward
            : carriedForward // ignore: cast_nullable_to_non_nullable
                  as bool,
        dateHistory: freezed == dateHistory
            ? _value._dateHistory
            : dateHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DailyTaskImpl implements _DailyTask {
  const _$DailyTaskImpl({
    required this.id,
    required this.title,
    required this.time,
    required this.isCompleted,
    this.notes,
    required this.priority,
    this.dueDate,
    this.category,
    this.carriedForward = false,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
  }) : _dateHistory = dateHistory;

  factory _$DailyTaskImpl.fromJson(Map<String, dynamic> json) =>
      _$$DailyTaskImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String time;
  @override
  final bool isCompleted;
  @override
  final String? notes;
  @override
  final TaskPriority priority;
  @override
  final DateTime? dueDate;
  @override
  final String? category;
  @override
  @JsonKey()
  final bool carriedForward;
  // Date history for revert functionality
  final List<Map<String, dynamic>>? _dateHistory;
  // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory {
    final value = _dateHistory;
    if (value == null) return null;
    if (_dateHistory is EqualUnmodifiableListView) return _dateHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'DailyTask(id: $id, title: $title, time: $time, isCompleted: $isCompleted, notes: $notes, priority: $priority, dueDate: $dueDate, category: $category, carriedForward: $carriedForward, dateHistory: $dateHistory)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyTaskImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.carriedForward, carriedForward) ||
                other.carriedForward == carriedForward) &&
            const DeepCollectionEquality().equals(
              other._dateHistory,
              _dateHistory,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    time,
    isCompleted,
    notes,
    priority,
    dueDate,
    category,
    carriedForward,
    const DeepCollectionEquality().hash(_dateHistory),
  );

  /// Create a copy of DailyTask
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyTaskImplCopyWith<_$DailyTaskImpl> get copyWith =>
      __$$DailyTaskImplCopyWithImpl<_$DailyTaskImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DailyTaskImplToJson(this);
  }
}

abstract class _DailyTask implements DailyTask {
  const factory _DailyTask({
    required final String id,
    required final String title,
    required final String time,
    required final bool isCompleted,
    final String? notes,
    required final TaskPriority priority,
    final DateTime? dueDate,
    final String? category,
    final bool carriedForward,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
  }) = _$DailyTaskImpl;

  factory _DailyTask.fromJson(Map<String, dynamic> json) =
      _$DailyTaskImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String get time;
  @override
  bool get isCompleted;
  @override
  String? get notes;
  @override
  TaskPriority get priority;
  @override
  DateTime? get dueDate;
  @override
  String? get category;
  @override
  bool get carriedForward; // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory;

  /// Create a copy of DailyTask
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailyTaskImplCopyWith<_$DailyTaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

DailySchedule _$DailyScheduleFromJson(Map<String, dynamic> json) {
  return _DailySchedule.fromJson(json);
}

/// @nodoc
mixin _$DailySchedule {
  String get id => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  List<DailyTask> get tasks => throw _privateConstructorUsedError;
  String? get dailyNotes => throw _privateConstructorUsedError;
  int? get completedTasks => throw _privateConstructorUsedError;
  int? get totalTasks => throw _privateConstructorUsedError;

  /// Serializes this DailySchedule to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DailySchedule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailyScheduleCopyWith<DailySchedule> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyScheduleCopyWith<$Res> {
  factory $DailyScheduleCopyWith(
    DailySchedule value,
    $Res Function(DailySchedule) then,
  ) = _$DailyScheduleCopyWithImpl<$Res, DailySchedule>;
  @useResult
  $Res call({
    String id,
    DateTime date,
    List<DailyTask> tasks,
    String? dailyNotes,
    int? completedTasks,
    int? totalTasks,
  });
}

/// @nodoc
class _$DailyScheduleCopyWithImpl<$Res, $Val extends DailySchedule>
    implements $DailyScheduleCopyWith<$Res> {
  _$DailyScheduleCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailySchedule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? tasks = null,
    Object? dailyNotes = freezed,
    Object? completedTasks = freezed,
    Object? totalTasks = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            tasks: null == tasks
                ? _value.tasks
                : tasks // ignore: cast_nullable_to_non_nullable
                      as List<DailyTask>,
            dailyNotes: freezed == dailyNotes
                ? _value.dailyNotes
                : dailyNotes // ignore: cast_nullable_to_non_nullable
                      as String?,
            completedTasks: freezed == completedTasks
                ? _value.completedTasks
                : completedTasks // ignore: cast_nullable_to_non_nullable
                      as int?,
            totalTasks: freezed == totalTasks
                ? _value.totalTasks
                : totalTasks // ignore: cast_nullable_to_non_nullable
                      as int?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DailyScheduleImplCopyWith<$Res>
    implements $DailyScheduleCopyWith<$Res> {
  factory _$$DailyScheduleImplCopyWith(
    _$DailyScheduleImpl value,
    $Res Function(_$DailyScheduleImpl) then,
  ) = __$$DailyScheduleImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    DateTime date,
    List<DailyTask> tasks,
    String? dailyNotes,
    int? completedTasks,
    int? totalTasks,
  });
}

/// @nodoc
class __$$DailyScheduleImplCopyWithImpl<$Res>
    extends _$DailyScheduleCopyWithImpl<$Res, _$DailyScheduleImpl>
    implements _$$DailyScheduleImplCopyWith<$Res> {
  __$$DailyScheduleImplCopyWithImpl(
    _$DailyScheduleImpl _value,
    $Res Function(_$DailyScheduleImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DailySchedule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? date = null,
    Object? tasks = null,
    Object? dailyNotes = freezed,
    Object? completedTasks = freezed,
    Object? totalTasks = freezed,
  }) {
    return _then(
      _$DailyScheduleImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        tasks: null == tasks
            ? _value._tasks
            : tasks // ignore: cast_nullable_to_non_nullable
                  as List<DailyTask>,
        dailyNotes: freezed == dailyNotes
            ? _value.dailyNotes
            : dailyNotes // ignore: cast_nullable_to_non_nullable
                  as String?,
        completedTasks: freezed == completedTasks
            ? _value.completedTasks
            : completedTasks // ignore: cast_nullable_to_non_nullable
                  as int?,
        totalTasks: freezed == totalTasks
            ? _value.totalTasks
            : totalTasks // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DailyScheduleImpl implements _DailySchedule {
  const _$DailyScheduleImpl({
    required this.id,
    required this.date,
    required final List<DailyTask> tasks,
    this.dailyNotes,
    this.completedTasks,
    this.totalTasks,
  }) : _tasks = tasks;

  factory _$DailyScheduleImpl.fromJson(Map<String, dynamic> json) =>
      _$$DailyScheduleImplFromJson(json);

  @override
  final String id;
  @override
  final DateTime date;
  final List<DailyTask> _tasks;
  @override
  List<DailyTask> get tasks {
    if (_tasks is EqualUnmodifiableListView) return _tasks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tasks);
  }

  @override
  final String? dailyNotes;
  @override
  final int? completedTasks;
  @override
  final int? totalTasks;

  @override
  String toString() {
    return 'DailySchedule(id: $id, date: $date, tasks: $tasks, dailyNotes: $dailyNotes, completedTasks: $completedTasks, totalTasks: $totalTasks)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyScheduleImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.date, date) || other.date == date) &&
            const DeepCollectionEquality().equals(other._tasks, _tasks) &&
            (identical(other.dailyNotes, dailyNotes) ||
                other.dailyNotes == dailyNotes) &&
            (identical(other.completedTasks, completedTasks) ||
                other.completedTasks == completedTasks) &&
            (identical(other.totalTasks, totalTasks) ||
                other.totalTasks == totalTasks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    date,
    const DeepCollectionEquality().hash(_tasks),
    dailyNotes,
    completedTasks,
    totalTasks,
  );

  /// Create a copy of DailySchedule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyScheduleImplCopyWith<_$DailyScheduleImpl> get copyWith =>
      __$$DailyScheduleImplCopyWithImpl<_$DailyScheduleImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DailyScheduleImplToJson(this);
  }
}

abstract class _DailySchedule implements DailySchedule {
  const factory _DailySchedule({
    required final String id,
    required final DateTime date,
    required final List<DailyTask> tasks,
    final String? dailyNotes,
    final int? completedTasks,
    final int? totalTasks,
  }) = _$DailyScheduleImpl;

  factory _DailySchedule.fromJson(Map<String, dynamic> json) =
      _$DailyScheduleImpl.fromJson;

  @override
  String get id;
  @override
  DateTime get date;
  @override
  List<DailyTask> get tasks;
  @override
  String? get dailyNotes;
  @override
  int? get completedTasks;
  @override
  int? get totalTasks;

  /// Create a copy of DailySchedule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailyScheduleImplCopyWith<_$DailyScheduleImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PriorityTask _$PriorityTaskFromJson(Map<String, dynamic> json) {
  return _PriorityTask.fromJson(json);
}

/// @nodoc
mixin _$PriorityTask {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  PriorityTaskStatus get status => throw _privateConstructorUsedError;
  TaskPriority get priority => throw _privateConstructorUsedError;
  PriorityTaskType get taskType => throw _privateConstructorUsedError;
  String? get sourceId =>
      throw _privateConstructorUsedError; // ID of the original task/entry
  String? get clientId => throw _privateConstructorUsedError;
  String? get clientName => throw _privateConstructorUsedError;
  double? get amount => throw _privateConstructorUsedError;
  String? get remark => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;
  String? get assignedMfdUserId => throw _privateConstructorUsedError;

  /// Serializes this PriorityTask to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PriorityTask
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PriorityTaskCopyWith<PriorityTask> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PriorityTaskCopyWith<$Res> {
  factory $PriorityTaskCopyWith(
    PriorityTask value,
    $Res Function(PriorityTask) then,
  ) = _$PriorityTaskCopyWithImpl<$Res, PriorityTask>;
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    DateTime? dueDate,
    PriorityTaskStatus status,
    TaskPriority priority,
    PriorityTaskType taskType,
    String? sourceId,
    String? clientId,
    String? clientName,
    double? amount,
    String? remark,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
  });
}

/// @nodoc
class _$PriorityTaskCopyWithImpl<$Res, $Val extends PriorityTask>
    implements $PriorityTaskCopyWith<$Res> {
  _$PriorityTaskCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PriorityTask
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = freezed,
    Object? status = null,
    Object? priority = null,
    Object? taskType = null,
    Object? sourceId = freezed,
    Object? clientId = freezed,
    Object? clientName = freezed,
    Object? amount = freezed,
    Object? remark = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? assignedMfdUserId = freezed,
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
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as PriorityTaskStatus,
            priority: null == priority
                ? _value.priority
                : priority // ignore: cast_nullable_to_non_nullable
                      as TaskPriority,
            taskType: null == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as PriorityTaskType,
            sourceId: freezed == sourceId
                ? _value.sourceId
                : sourceId // ignore: cast_nullable_to_non_nullable
                      as String?,
            clientId: freezed == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String?,
            clientName: freezed == clientName
                ? _value.clientName
                : clientName // ignore: cast_nullable_to_non_nullable
                      as String?,
            amount: freezed == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double?,
            remark: freezed == remark
                ? _value.remark
                : remark // ignore: cast_nullable_to_non_nullable
                      as String?,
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
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PriorityTaskImplCopyWith<$Res>
    implements $PriorityTaskCopyWith<$Res> {
  factory _$$PriorityTaskImplCopyWith(
    _$PriorityTaskImpl value,
    $Res Function(_$PriorityTaskImpl) then,
  ) = __$$PriorityTaskImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    DateTime? dueDate,
    PriorityTaskStatus status,
    TaskPriority priority,
    PriorityTaskType taskType,
    String? sourceId,
    String? clientId,
    String? clientName,
    double? amount,
    String? remark,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? assignedMfdUserId,
  });
}

/// @nodoc
class __$$PriorityTaskImplCopyWithImpl<$Res>
    extends _$PriorityTaskCopyWithImpl<$Res, _$PriorityTaskImpl>
    implements _$$PriorityTaskImplCopyWith<$Res> {
  __$$PriorityTaskImplCopyWithImpl(
    _$PriorityTaskImpl _value,
    $Res Function(_$PriorityTaskImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PriorityTask
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? dueDate = freezed,
    Object? status = null,
    Object? priority = null,
    Object? taskType = null,
    Object? sourceId = freezed,
    Object? clientId = freezed,
    Object? clientName = freezed,
    Object? amount = freezed,
    Object? remark = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? assignedMfdUserId = freezed,
  }) {
    return _then(
      _$PriorityTaskImpl(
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
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PriorityTaskStatus,
        priority: null == priority
            ? _value.priority
            : priority // ignore: cast_nullable_to_non_nullable
                  as TaskPriority,
        taskType: null == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as PriorityTaskType,
        sourceId: freezed == sourceId
            ? _value.sourceId
            : sourceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        clientId: freezed == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String?,
        clientName: freezed == clientName
            ? _value.clientName
            : clientName // ignore: cast_nullable_to_non_nullable
                  as String?,
        amount: freezed == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double?,
        remark: freezed == remark
            ? _value.remark
            : remark // ignore: cast_nullable_to_non_nullable
                  as String?,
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
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PriorityTaskImpl implements _PriorityTask {
  const _$PriorityTaskImpl({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.status = PriorityTaskStatus.pending,
    this.priority = TaskPriority.p1,
    this.taskType = PriorityTaskType.daily,
    this.sourceId,
    this.clientId,
    this.clientName,
    this.amount,
    this.remark,
    this.createdAt,
    this.updatedAt,
    this.assignedMfdUserId,
  });

  factory _$PriorityTaskImpl.fromJson(Map<String, dynamic> json) =>
      _$$PriorityTaskImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final DateTime? dueDate;
  @override
  @JsonKey()
  final PriorityTaskStatus status;
  @override
  @JsonKey()
  final TaskPriority priority;
  @override
  @JsonKey()
  final PriorityTaskType taskType;
  @override
  final String? sourceId;
  // ID of the original task/entry
  @override
  final String? clientId;
  @override
  final String? clientName;
  @override
  final double? amount;
  @override
  final String? remark;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? updatedAt;
  @override
  final String? assignedMfdUserId;

  @override
  String toString() {
    return 'PriorityTask(id: $id, title: $title, description: $description, dueDate: $dueDate, status: $status, priority: $priority, taskType: $taskType, sourceId: $sourceId, clientId: $clientId, clientName: $clientName, amount: $amount, remark: $remark, createdAt: $createdAt, updatedAt: $updatedAt, assignedMfdUserId: $assignedMfdUserId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PriorityTaskImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            (identical(other.sourceId, sourceId) ||
                other.sourceId == sourceId) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.clientName, clientName) ||
                other.clientName == clientName) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.remark, remark) || other.remark == remark) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    description,
    dueDate,
    status,
    priority,
    taskType,
    sourceId,
    clientId,
    clientName,
    amount,
    remark,
    createdAt,
    updatedAt,
    assignedMfdUserId,
  );

  /// Create a copy of PriorityTask
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PriorityTaskImplCopyWith<_$PriorityTaskImpl> get copyWith =>
      __$$PriorityTaskImplCopyWithImpl<_$PriorityTaskImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$PriorityTaskImplToJson(this);
  }
}

abstract class _PriorityTask implements PriorityTask {
  const factory _PriorityTask({
    required final String id,
    required final String title,
    final String? description,
    final DateTime? dueDate,
    final PriorityTaskStatus status,
    final TaskPriority priority,
    final PriorityTaskType taskType,
    final String? sourceId,
    final String? clientId,
    final String? clientName,
    final double? amount,
    final String? remark,
    final DateTime? createdAt,
    final DateTime? updatedAt,
    final String? assignedMfdUserId,
  }) = _$PriorityTaskImpl;

  factory _PriorityTask.fromJson(Map<String, dynamic> json) =
      _$PriorityTaskImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get description;
  @override
  DateTime? get dueDate;
  @override
  PriorityTaskStatus get status;
  @override
  TaskPriority get priority;
  @override
  PriorityTaskType get taskType;
  @override
  String? get sourceId; // ID of the original task/entry
  @override
  String? get clientId;
  @override
  String? get clientName;
  @override
  double? get amount;
  @override
  String? get remark;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get updatedAt;
  @override
  String? get assignedMfdUserId;

  /// Create a copy of PriorityTask
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PriorityTaskImplCopyWith<_$PriorityTaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Insurance _$InsuranceFromJson(Map<String, dynamic> json) {
  return _Insurance.fromJson(json);
}

/// @nodoc
mixin _$Insurance {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  String get type => throw _privateConstructorUsedError;
  String get policyNumber => throw _privateConstructorUsedError;
  double get premium => throw _privateConstructorUsedError;
  String get premiumFrequency => throw _privateConstructorUsedError;
  DateTime get startDate => throw _privateConstructorUsedError;
  DateTime get endDate => throw _privateConstructorUsedError;
  double get sumAssured => throw _privateConstructorUsedError;
  String? get company => throw _privateConstructorUsedError;
  String? get nominee => throw _privateConstructorUsedError;

  /// Serializes this Insurance to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Insurance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InsuranceCopyWith<Insurance> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InsuranceCopyWith<$Res> {
  factory $InsuranceCopyWith(Insurance value, $Res Function(Insurance) then) =
      _$InsuranceCopyWithImpl<$Res, Insurance>;
  @useResult
  $Res call({
    String id,
    String clientId,
    String type,
    String policyNumber,
    double premium,
    String premiumFrequency,
    DateTime startDate,
    DateTime endDate,
    double sumAssured,
    String? company,
    String? nominee,
  });
}

/// @nodoc
class _$InsuranceCopyWithImpl<$Res, $Val extends Insurance>
    implements $InsuranceCopyWith<$Res> {
  _$InsuranceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Insurance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? type = null,
    Object? policyNumber = null,
    Object? premium = null,
    Object? premiumFrequency = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? sumAssured = null,
    Object? company = freezed,
    Object? nominee = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            policyNumber: null == policyNumber
                ? _value.policyNumber
                : policyNumber // ignore: cast_nullable_to_non_nullable
                      as String,
            premium: null == premium
                ? _value.premium
                : premium // ignore: cast_nullable_to_non_nullable
                      as double,
            premiumFrequency: null == premiumFrequency
                ? _value.premiumFrequency
                : premiumFrequency // ignore: cast_nullable_to_non_nullable
                      as String,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            endDate: null == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            sumAssured: null == sumAssured
                ? _value.sumAssured
                : sumAssured // ignore: cast_nullable_to_non_nullable
                      as double,
            company: freezed == company
                ? _value.company
                : company // ignore: cast_nullable_to_non_nullable
                      as String?,
            nominee: freezed == nominee
                ? _value.nominee
                : nominee // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InsuranceImplCopyWith<$Res>
    implements $InsuranceCopyWith<$Res> {
  factory _$$InsuranceImplCopyWith(
    _$InsuranceImpl value,
    $Res Function(_$InsuranceImpl) then,
  ) = __$$InsuranceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    String type,
    String policyNumber,
    double premium,
    String premiumFrequency,
    DateTime startDate,
    DateTime endDate,
    double sumAssured,
    String? company,
    String? nominee,
  });
}

/// @nodoc
class __$$InsuranceImplCopyWithImpl<$Res>
    extends _$InsuranceCopyWithImpl<$Res, _$InsuranceImpl>
    implements _$$InsuranceImplCopyWith<$Res> {
  __$$InsuranceImplCopyWithImpl(
    _$InsuranceImpl _value,
    $Res Function(_$InsuranceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Insurance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? type = null,
    Object? policyNumber = null,
    Object? premium = null,
    Object? premiumFrequency = null,
    Object? startDate = null,
    Object? endDate = null,
    Object? sumAssured = null,
    Object? company = freezed,
    Object? nominee = freezed,
  }) {
    return _then(
      _$InsuranceImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        policyNumber: null == policyNumber
            ? _value.policyNumber
            : policyNumber // ignore: cast_nullable_to_non_nullable
                  as String,
        premium: null == premium
            ? _value.premium
            : premium // ignore: cast_nullable_to_non_nullable
                  as double,
        premiumFrequency: null == premiumFrequency
            ? _value.premiumFrequency
            : premiumFrequency // ignore: cast_nullable_to_non_nullable
                  as String,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        endDate: null == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        sumAssured: null == sumAssured
            ? _value.sumAssured
            : sumAssured // ignore: cast_nullable_to_non_nullable
                  as double,
        company: freezed == company
            ? _value.company
            : company // ignore: cast_nullable_to_non_nullable
                  as String?,
        nominee: freezed == nominee
            ? _value.nominee
            : nominee // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$InsuranceImpl implements _Insurance {
  const _$InsuranceImpl({
    required this.id,
    required this.clientId,
    required this.type,
    required this.policyNumber,
    required this.premium,
    required this.premiumFrequency,
    required this.startDate,
    required this.endDate,
    required this.sumAssured,
    this.company,
    this.nominee,
  });

  factory _$InsuranceImpl.fromJson(Map<String, dynamic> json) =>
      _$$InsuranceImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final String type;
  @override
  final String policyNumber;
  @override
  final double premium;
  @override
  final String premiumFrequency;
  @override
  final DateTime startDate;
  @override
  final DateTime endDate;
  @override
  final double sumAssured;
  @override
  final String? company;
  @override
  final String? nominee;

  @override
  String toString() {
    return 'Insurance(id: $id, clientId: $clientId, type: $type, policyNumber: $policyNumber, premium: $premium, premiumFrequency: $premiumFrequency, startDate: $startDate, endDate: $endDate, sumAssured: $sumAssured, company: $company, nominee: $nominee)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InsuranceImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.policyNumber, policyNumber) ||
                other.policyNumber == policyNumber) &&
            (identical(other.premium, premium) || other.premium == premium) &&
            (identical(other.premiumFrequency, premiumFrequency) ||
                other.premiumFrequency == premiumFrequency) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.sumAssured, sumAssured) ||
                other.sumAssured == sumAssured) &&
            (identical(other.company, company) || other.company == company) &&
            (identical(other.nominee, nominee) || other.nominee == nominee));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientId,
    type,
    policyNumber,
    premium,
    premiumFrequency,
    startDate,
    endDate,
    sumAssured,
    company,
    nominee,
  );

  /// Create a copy of Insurance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InsuranceImplCopyWith<_$InsuranceImpl> get copyWith =>
      __$$InsuranceImplCopyWithImpl<_$InsuranceImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$InsuranceImplToJson(this);
  }
}

abstract class _Insurance implements Insurance {
  const factory _Insurance({
    required final String id,
    required final String clientId,
    required final String type,
    required final String policyNumber,
    required final double premium,
    required final String premiumFrequency,
    required final DateTime startDate,
    required final DateTime endDate,
    required final double sumAssured,
    final String? company,
    final String? nominee,
  }) = _$InsuranceImpl;

  factory _Insurance.fromJson(Map<String, dynamic> json) =
      _$InsuranceImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  String get type;
  @override
  String get policyNumber;
  @override
  double get premium;
  @override
  String get premiumFrequency;
  @override
  DateTime get startDate;
  @override
  DateTime get endDate;
  @override
  double get sumAssured;
  @override
  String? get company;
  @override
  String? get nominee;

  /// Create a copy of Insurance
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InsuranceImplCopyWith<_$InsuranceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Goal _$GoalFromJson(Map<String, dynamic> json) {
  return _Goal.fromJson(json);
}

/// @nodoc
mixin _$Goal {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  GoalType get type => throw _privateConstructorUsedError;
  DateTime get targetDate => throw _privateConstructorUsedError;
  double get targetAmount => throw _privateConstructorUsedError;
  double? get currentAmount => throw _privateConstructorUsedError;
  String? get notes =>
      throw _privateConstructorUsedError; // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
  List<GoalMilestone>? get milestones =>
      throw _privateConstructorUsedError; // Child Education Plan grouping fields
  String? get stage => throw _privateConstructorUsedError;
  String? get timelineGroup => throw _privateConstructorUsedError;
  int? get targetYear => throw _privateConstructorUsedError;
  String? get parentGoal => throw _privateConstructorUsedError;
  String? get icon => throw _privateConstructorUsedError;
  double? get monthlySip => throw _privateConstructorUsedError;
  String? get targetAgeRange => throw _privateConstructorUsedError;

  /// Serializes this Goal to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalCopyWith<Goal> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalCopyWith<$Res> {
  factory $GoalCopyWith(Goal value, $Res Function(Goal) then) =
      _$GoalCopyWithImpl<$Res, Goal>;
  @useResult
  $Res call({
    String id,
    String clientId,
    String name,
    GoalType type,
    DateTime targetDate,
    double targetAmount,
    double? currentAmount,
    String? notes,
    List<GoalMilestone>? milestones,
    String? stage,
    String? timelineGroup,
    int? targetYear,
    String? parentGoal,
    String? icon,
    double? monthlySip,
    String? targetAgeRange,
  });
}

/// @nodoc
class _$GoalCopyWithImpl<$Res, $Val extends Goal>
    implements $GoalCopyWith<$Res> {
  _$GoalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? name = null,
    Object? type = null,
    Object? targetDate = null,
    Object? targetAmount = null,
    Object? currentAmount = freezed,
    Object? notes = freezed,
    Object? milestones = freezed,
    Object? stage = freezed,
    Object? timelineGroup = freezed,
    Object? targetYear = freezed,
    Object? parentGoal = freezed,
    Object? icon = freezed,
    Object? monthlySip = freezed,
    Object? targetAgeRange = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as GoalType,
            targetDate: null == targetDate
                ? _value.targetDate
                : targetDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            targetAmount: null == targetAmount
                ? _value.targetAmount
                : targetAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            currentAmount: freezed == currentAmount
                ? _value.currentAmount
                : currentAmount // ignore: cast_nullable_to_non_nullable
                      as double?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            milestones: freezed == milestones
                ? _value.milestones
                : milestones // ignore: cast_nullable_to_non_nullable
                      as List<GoalMilestone>?,
            stage: freezed == stage
                ? _value.stage
                : stage // ignore: cast_nullable_to_non_nullable
                      as String?,
            timelineGroup: freezed == timelineGroup
                ? _value.timelineGroup
                : timelineGroup // ignore: cast_nullable_to_non_nullable
                      as String?,
            targetYear: freezed == targetYear
                ? _value.targetYear
                : targetYear // ignore: cast_nullable_to_non_nullable
                      as int?,
            parentGoal: freezed == parentGoal
                ? _value.parentGoal
                : parentGoal // ignore: cast_nullable_to_non_nullable
                      as String?,
            icon: freezed == icon
                ? _value.icon
                : icon // ignore: cast_nullable_to_non_nullable
                      as String?,
            monthlySip: freezed == monthlySip
                ? _value.monthlySip
                : monthlySip // ignore: cast_nullable_to_non_nullable
                      as double?,
            targetAgeRange: freezed == targetAgeRange
                ? _value.targetAgeRange
                : targetAgeRange // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GoalImplCopyWith<$Res> implements $GoalCopyWith<$Res> {
  factory _$$GoalImplCopyWith(
    _$GoalImpl value,
    $Res Function(_$GoalImpl) then,
  ) = __$$GoalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    String name,
    GoalType type,
    DateTime targetDate,
    double targetAmount,
    double? currentAmount,
    String? notes,
    List<GoalMilestone>? milestones,
    String? stage,
    String? timelineGroup,
    int? targetYear,
    String? parentGoal,
    String? icon,
    double? monthlySip,
    String? targetAgeRange,
  });
}

/// @nodoc
class __$$GoalImplCopyWithImpl<$Res>
    extends _$GoalCopyWithImpl<$Res, _$GoalImpl>
    implements _$$GoalImplCopyWith<$Res> {
  __$$GoalImplCopyWithImpl(_$GoalImpl _value, $Res Function(_$GoalImpl) _then)
    : super(_value, _then);

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? name = null,
    Object? type = null,
    Object? targetDate = null,
    Object? targetAmount = null,
    Object? currentAmount = freezed,
    Object? notes = freezed,
    Object? milestones = freezed,
    Object? stage = freezed,
    Object? timelineGroup = freezed,
    Object? targetYear = freezed,
    Object? parentGoal = freezed,
    Object? icon = freezed,
    Object? monthlySip = freezed,
    Object? targetAgeRange = freezed,
  }) {
    return _then(
      _$GoalImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as GoalType,
        targetDate: null == targetDate
            ? _value.targetDate
            : targetDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        targetAmount: null == targetAmount
            ? _value.targetAmount
            : targetAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        currentAmount: freezed == currentAmount
            ? _value.currentAmount
            : currentAmount // ignore: cast_nullable_to_non_nullable
                  as double?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        milestones: freezed == milestones
            ? _value._milestones
            : milestones // ignore: cast_nullable_to_non_nullable
                  as List<GoalMilestone>?,
        stage: freezed == stage
            ? _value.stage
            : stage // ignore: cast_nullable_to_non_nullable
                  as String?,
        timelineGroup: freezed == timelineGroup
            ? _value.timelineGroup
            : timelineGroup // ignore: cast_nullable_to_non_nullable
                  as String?,
        targetYear: freezed == targetYear
            ? _value.targetYear
            : targetYear // ignore: cast_nullable_to_non_nullable
                  as int?,
        parentGoal: freezed == parentGoal
            ? _value.parentGoal
            : parentGoal // ignore: cast_nullable_to_non_nullable
                  as String?,
        icon: freezed == icon
            ? _value.icon
            : icon // ignore: cast_nullable_to_non_nullable
                  as String?,
        monthlySip: freezed == monthlySip
            ? _value.monthlySip
            : monthlySip // ignore: cast_nullable_to_non_nullable
                  as double?,
        targetAgeRange: freezed == targetAgeRange
            ? _value.targetAgeRange
            : targetAgeRange // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$GoalImpl implements _Goal {
  const _$GoalImpl({
    required this.id,
    required this.clientId,
    required this.name,
    required this.type,
    required this.targetDate,
    required this.targetAmount,
    this.currentAmount,
    this.notes,
    final List<GoalMilestone>? milestones,
    this.stage,
    this.timelineGroup,
    this.targetYear,
    this.parentGoal,
    this.icon,
    this.monthlySip,
    this.targetAgeRange,
  }) : _milestones = milestones;

  factory _$GoalImpl.fromJson(Map<String, dynamic> json) =>
      _$$GoalImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final String name;
  @override
  final GoalType type;
  @override
  final DateTime targetDate;
  @override
  final double targetAmount;
  @override
  final double? currentAmount;
  @override
  final String? notes;
  // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
  final List<GoalMilestone>? _milestones;
  // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
  @override
  List<GoalMilestone>? get milestones {
    final value = _milestones;
    if (value == null) return null;
    if (_milestones is EqualUnmodifiableListView) return _milestones;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Child Education Plan grouping fields
  @override
  final String? stage;
  @override
  final String? timelineGroup;
  @override
  final int? targetYear;
  @override
  final String? parentGoal;
  @override
  final String? icon;
  @override
  final double? monthlySip;
  @override
  final String? targetAgeRange;

  @override
  String toString() {
    return 'Goal(id: $id, clientId: $clientId, name: $name, type: $type, targetDate: $targetDate, targetAmount: $targetAmount, currentAmount: $currentAmount, notes: $notes, milestones: $milestones, stage: $stage, timelineGroup: $timelineGroup, targetYear: $targetYear, parentGoal: $parentGoal, icon: $icon, monthlySip: $monthlySip, targetAgeRange: $targetAgeRange)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.targetDate, targetDate) ||
                other.targetDate == targetDate) &&
            (identical(other.targetAmount, targetAmount) ||
                other.targetAmount == targetAmount) &&
            (identical(other.currentAmount, currentAmount) ||
                other.currentAmount == currentAmount) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(
              other._milestones,
              _milestones,
            ) &&
            (identical(other.stage, stage) || other.stage == stage) &&
            (identical(other.timelineGroup, timelineGroup) ||
                other.timelineGroup == timelineGroup) &&
            (identical(other.targetYear, targetYear) ||
                other.targetYear == targetYear) &&
            (identical(other.parentGoal, parentGoal) ||
                other.parentGoal == parentGoal) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.monthlySip, monthlySip) ||
                other.monthlySip == monthlySip) &&
            (identical(other.targetAgeRange, targetAgeRange) ||
                other.targetAgeRange == targetAgeRange));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientId,
    name,
    type,
    targetDate,
    targetAmount,
    currentAmount,
    notes,
    const DeepCollectionEquality().hash(_milestones),
    stage,
    timelineGroup,
    targetYear,
    parentGoal,
    icon,
    monthlySip,
    targetAgeRange,
  );

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      __$$GoalImplCopyWithImpl<_$GoalImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GoalImplToJson(this);
  }
}

abstract class _Goal implements Goal {
  const factory _Goal({
    required final String id,
    required final String clientId,
    required final String name,
    required final GoalType type,
    required final DateTime targetDate,
    required final double targetAmount,
    final double? currentAmount,
    final String? notes,
    final List<GoalMilestone>? milestones,
    final String? stage,
    final String? timelineGroup,
    final int? targetYear,
    final String? parentGoal,
    final String? icon,
    final double? monthlySip,
    final String? targetAgeRange,
  }) = _$GoalImpl;

  factory _Goal.fromJson(Map<String, dynamic> json) = _$GoalImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  String get name;
  @override
  GoalType get type;
  @override
  DateTime get targetDate;
  @override
  double get targetAmount;
  @override
  double? get currentAmount;
  @override
  String? get notes; // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
  @override
  List<GoalMilestone>? get milestones; // Child Education Plan grouping fields
  @override
  String? get stage;
  @override
  String? get timelineGroup;
  @override
  int? get targetYear;
  @override
  String? get parentGoal;
  @override
  String? get icon;
  @override
  double? get monthlySip;
  @override
  String? get targetAgeRange;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

GoalMilestone _$GoalMilestoneFromJson(Map<String, dynamic> json) {
  return _GoalMilestone.fromJson(json);
}

/// @nodoc
mixin _$GoalMilestone {
  String get label => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get amountNeeded => throw _privateConstructorUsedError;

  /// Serializes this GoalMilestone to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of GoalMilestone
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalMilestoneCopyWith<GoalMilestone> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalMilestoneCopyWith<$Res> {
  factory $GoalMilestoneCopyWith(
    GoalMilestone value,
    $Res Function(GoalMilestone) then,
  ) = _$GoalMilestoneCopyWithImpl<$Res, GoalMilestone>;
  @useResult
  $Res call({String label, DateTime date, double amountNeeded});
}

/// @nodoc
class _$GoalMilestoneCopyWithImpl<$Res, $Val extends GoalMilestone>
    implements $GoalMilestoneCopyWith<$Res> {
  _$GoalMilestoneCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GoalMilestone
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? date = null,
    Object? amountNeeded = null,
  }) {
    return _then(
      _value.copyWith(
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            amountNeeded: null == amountNeeded
                ? _value.amountNeeded
                : amountNeeded // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$GoalMilestoneImplCopyWith<$Res>
    implements $GoalMilestoneCopyWith<$Res> {
  factory _$$GoalMilestoneImplCopyWith(
    _$GoalMilestoneImpl value,
    $Res Function(_$GoalMilestoneImpl) then,
  ) = __$$GoalMilestoneImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String label, DateTime date, double amountNeeded});
}

/// @nodoc
class __$$GoalMilestoneImplCopyWithImpl<$Res>
    extends _$GoalMilestoneCopyWithImpl<$Res, _$GoalMilestoneImpl>
    implements _$$GoalMilestoneImplCopyWith<$Res> {
  __$$GoalMilestoneImplCopyWithImpl(
    _$GoalMilestoneImpl _value,
    $Res Function(_$GoalMilestoneImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of GoalMilestone
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? label = null,
    Object? date = null,
    Object? amountNeeded = null,
  }) {
    return _then(
      _$GoalMilestoneImpl(
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        amountNeeded: null == amountNeeded
            ? _value.amountNeeded
            : amountNeeded // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$GoalMilestoneImpl implements _GoalMilestone {
  const _$GoalMilestoneImpl({
    required this.label,
    required this.date,
    required this.amountNeeded,
  });

  factory _$GoalMilestoneImpl.fromJson(Map<String, dynamic> json) =>
      _$$GoalMilestoneImplFromJson(json);

  @override
  final String label;
  @override
  final DateTime date;
  @override
  final double amountNeeded;

  @override
  String toString() {
    return 'GoalMilestone(label: $label, date: $date, amountNeeded: $amountNeeded)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalMilestoneImpl &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.amountNeeded, amountNeeded) ||
                other.amountNeeded == amountNeeded));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, date, amountNeeded);

  /// Create a copy of GoalMilestone
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalMilestoneImplCopyWith<_$GoalMilestoneImpl> get copyWith =>
      __$$GoalMilestoneImplCopyWithImpl<_$GoalMilestoneImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GoalMilestoneImplToJson(this);
  }
}

abstract class _GoalMilestone implements GoalMilestone {
  const factory _GoalMilestone({
    required final String label,
    required final DateTime date,
    required final double amountNeeded,
  }) = _$GoalMilestoneImpl;

  factory _GoalMilestone.fromJson(Map<String, dynamic> json) =
      _$GoalMilestoneImpl.fromJson;

  @override
  String get label;
  @override
  DateTime get date;
  @override
  double get amountNeeded;

  /// Create a copy of GoalMilestone
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalMilestoneImplCopyWith<_$GoalMilestoneImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

MfdGoal _$MfdGoalFromJson(Map<String, dynamic> json) {
  return _MfdGoal.fromJson(json);
}

/// @nodoc
mixin _$MfdGoal {
  String get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError; // What it is
  String get category =>
      throw _privateConstructorUsedError; // What it pertains to (AUM, SIP, Number of clients)
  DateTime get timeToExecute => throw _privateConstructorUsedError; // Deadline
  double? get targetValue =>
      throw _privateConstructorUsedError; // Numeric target value (for AUM/SIP in currency, for clients as number)
  MfdGoalStatus get status => throw _privateConstructorUsedError;
  String? get assignedMfdUserId => throw _privateConstructorUsedError;
  DateTime? get createdAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;

  /// Serializes this MfdGoal to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of MfdGoal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MfdGoalCopyWith<MfdGoal> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MfdGoalCopyWith<$Res> {
  factory $MfdGoalCopyWith(MfdGoal value, $Res Function(MfdGoal) then) =
      _$MfdGoalCopyWithImpl<$Res, MfdGoal>;
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String category,
    DateTime timeToExecute,
    double? targetValue,
    MfdGoalStatus status,
    String? assignedMfdUserId,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
  });
}

/// @nodoc
class _$MfdGoalCopyWithImpl<$Res, $Val extends MfdGoal>
    implements $MfdGoalCopyWith<$Res> {
  _$MfdGoalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MfdGoal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? category = null,
    Object? timeToExecute = null,
    Object? targetValue = freezed,
    Object? status = null,
    Object? assignedMfdUserId = freezed,
    Object? createdAt = freezed,
    Object? completedAt = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            description: null == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            timeToExecute: null == timeToExecute
                ? _value.timeToExecute
                : timeToExecute // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            targetValue: freezed == targetValue
                ? _value.targetValue
                : targetValue // ignore: cast_nullable_to_non_nullable
                      as double?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as MfdGoalStatus,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MfdGoalImplCopyWith<$Res> implements $MfdGoalCopyWith<$Res> {
  factory _$$MfdGoalImplCopyWith(
    _$MfdGoalImpl value,
    $Res Function(_$MfdGoalImpl) then,
  ) = __$$MfdGoalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String description,
    String category,
    DateTime timeToExecute,
    double? targetValue,
    MfdGoalStatus status,
    String? assignedMfdUserId,
    DateTime? createdAt,
    DateTime? completedAt,
    String? notes,
  });
}

/// @nodoc
class __$$MfdGoalImplCopyWithImpl<$Res>
    extends _$MfdGoalCopyWithImpl<$Res, _$MfdGoalImpl>
    implements _$$MfdGoalImplCopyWith<$Res> {
  __$$MfdGoalImplCopyWithImpl(
    _$MfdGoalImpl _value,
    $Res Function(_$MfdGoalImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MfdGoal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = null,
    Object? category = null,
    Object? timeToExecute = null,
    Object? targetValue = freezed,
    Object? status = null,
    Object? assignedMfdUserId = freezed,
    Object? createdAt = freezed,
    Object? completedAt = freezed,
    Object? notes = freezed,
  }) {
    return _then(
      _$MfdGoalImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        timeToExecute: null == timeToExecute
            ? _value.timeToExecute
            : timeToExecute // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        targetValue: freezed == targetValue
            ? _value.targetValue
            : targetValue // ignore: cast_nullable_to_non_nullable
                  as double?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as MfdGoalStatus,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MfdGoalImpl implements _MfdGoal {
  const _$MfdGoalImpl({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.timeToExecute,
    this.targetValue,
    this.status = MfdGoalStatus.pending,
    this.assignedMfdUserId,
    this.createdAt,
    this.completedAt,
    this.notes,
  });

  factory _$MfdGoalImpl.fromJson(Map<String, dynamic> json) =>
      _$$MfdGoalImplFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String description;
  // What it is
  @override
  final String category;
  // What it pertains to (AUM, SIP, Number of clients)
  @override
  final DateTime timeToExecute;
  // Deadline
  @override
  final double? targetValue;
  // Numeric target value (for AUM/SIP in currency, for clients as number)
  @override
  @JsonKey()
  final MfdGoalStatus status;
  @override
  final String? assignedMfdUserId;
  @override
  final DateTime? createdAt;
  @override
  final DateTime? completedAt;
  @override
  final String? notes;

  @override
  String toString() {
    return 'MfdGoal(id: $id, name: $name, description: $description, category: $category, timeToExecute: $timeToExecute, targetValue: $targetValue, status: $status, assignedMfdUserId: $assignedMfdUserId, createdAt: $createdAt, completedAt: $completedAt, notes: $notes)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MfdGoalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.timeToExecute, timeToExecute) ||
                other.timeToExecute == timeToExecute) &&
            (identical(other.targetValue, targetValue) ||
                other.targetValue == targetValue) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    description,
    category,
    timeToExecute,
    targetValue,
    status,
    assignedMfdUserId,
    createdAt,
    completedAt,
    notes,
  );

  /// Create a copy of MfdGoal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MfdGoalImplCopyWith<_$MfdGoalImpl> get copyWith =>
      __$$MfdGoalImplCopyWithImpl<_$MfdGoalImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MfdGoalImplToJson(this);
  }
}

abstract class _MfdGoal implements MfdGoal {
  const factory _MfdGoal({
    required final String id,
    required final String name,
    required final String description,
    required final String category,
    required final DateTime timeToExecute,
    final double? targetValue,
    final MfdGoalStatus status,
    final String? assignedMfdUserId,
    final DateTime? createdAt,
    final DateTime? completedAt,
    final String? notes,
  }) = _$MfdGoalImpl;

  factory _MfdGoal.fromJson(Map<String, dynamic> json) = _$MfdGoalImpl.fromJson;

  @override
  String get id;
  @override
  String get name;
  @override
  String get description; // What it is
  @override
  String get category; // What it pertains to (AUM, SIP, Number of clients)
  @override
  DateTime get timeToExecute; // Deadline
  @override
  double? get targetValue; // Numeric target value (for AUM/SIP in currency, for clients as number)
  @override
  MfdGoalStatus get status;
  @override
  String? get assignedMfdUserId;
  @override
  DateTime? get createdAt;
  @override
  DateTime? get completedAt;
  @override
  String? get notes;

  /// Create a copy of MfdGoal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MfdGoalImplCopyWith<_$MfdGoalImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Touchpoint _$TouchpointFromJson(Map<String, dynamic> json) {
  return _Touchpoint.fromJson(json);
}

/// @nodoc
mixin _$Touchpoint {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  @JsonKey(name: 'type')
  String get type => throw _privateConstructorUsedError; // Maps to 'type' column in database
  String? get notes => throw _privateConstructorUsedError;
  TouchpointStatus? get status => throw _privateConstructorUsedError;
  List<String>? get tags =>
      throw _privateConstructorUsedError; // Added tags field
  // MFD assignment field
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // Creation timestamp
  DateTime? get createdAt =>
      throw _privateConstructorUsedError; // Date history for revert functionality
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory =>
      throw _privateConstructorUsedError; // Time fields
  @JsonKey(name: 'time')
  String? get time => throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  @JsonKey(name: 'is_all_day')
  bool get isAllDay => throw _privateConstructorUsedError;

  /// Serializes this Touchpoint to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TouchpointCopyWith<Touchpoint> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TouchpointCopyWith<$Res> {
  factory $TouchpointCopyWith(
    Touchpoint value,
    $Res Function(Touchpoint) then,
  ) = _$TouchpointCopyWithImpl<$Res, Touchpoint>;
  @useResult
  $Res call({
    String id,
    String clientId,
    String title,
    DateTime date,
    @JsonKey(name: 'type') String type,
    String? notes,
    TouchpointStatus? status,
    List<String>? tags,
    String? assignedMfdUserId,
    DateTime? createdAt,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class _$TouchpointCopyWithImpl<$Res, $Val extends Touchpoint>
    implements $TouchpointCopyWith<$Res> {
  _$TouchpointCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? title = null,
    Object? date = null,
    Object? type = null,
    Object? notes = freezed,
    Object? status = freezed,
    Object? tags = freezed,
    Object? assignedMfdUserId = freezed,
    Object? createdAt = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TouchpointStatus?,
            tags: freezed == tags
                ? _value.tags
                : tags // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            dateHistory: freezed == dateHistory
                ? _value.dateHistory
                : dateHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            isAllDay: null == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TouchpointImplCopyWith<$Res>
    implements $TouchpointCopyWith<$Res> {
  factory _$$TouchpointImplCopyWith(
    _$TouchpointImpl value,
    $Res Function(_$TouchpointImpl) then,
  ) = __$$TouchpointImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    String title,
    DateTime date,
    @JsonKey(name: 'type') String type,
    String? notes,
    TouchpointStatus? status,
    List<String>? tags,
    String? assignedMfdUserId,
    DateTime? createdAt,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class __$$TouchpointImplCopyWithImpl<$Res>
    extends _$TouchpointCopyWithImpl<$Res, _$TouchpointImpl>
    implements _$$TouchpointImplCopyWith<$Res> {
  __$$TouchpointImplCopyWithImpl(
    _$TouchpointImpl _value,
    $Res Function(_$TouchpointImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? title = null,
    Object? date = null,
    Object? type = null,
    Object? notes = freezed,
    Object? status = freezed,
    Object? tags = freezed,
    Object? assignedMfdUserId = freezed,
    Object? createdAt = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _$TouchpointImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TouchpointStatus?,
        tags: freezed == tags
            ? _value._tags
            : tags // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        dateHistory: freezed == dateHistory
            ? _value._dateHistory
            : dateHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        isAllDay: null == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TouchpointImpl implements _Touchpoint {
  const _$TouchpointImpl({
    required this.id,
    required this.clientId,
    required this.title,
    required this.date,
    @JsonKey(name: 'type') required this.type,
    this.notes,
    this.status,
    final List<String>? tags,
    this.assignedMfdUserId,
    this.createdAt,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') this.time,
    @JsonKey(name: 'is_all_day') this.isAllDay = false,
  }) : _tags = tags,
       _dateHistory = dateHistory;

  factory _$TouchpointImpl.fromJson(Map<String, dynamic> json) =>
      _$$TouchpointImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final String title;
  @override
  final DateTime date;
  @override
  @JsonKey(name: 'type')
  final String type;
  // Maps to 'type' column in database
  @override
  final String? notes;
  @override
  final TouchpointStatus? status;
  final List<String>? _tags;
  @override
  List<String>? get tags {
    final value = _tags;
    if (value == null) return null;
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Added tags field
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // Creation timestamp
  @override
  final DateTime? createdAt;
  // Date history for revert functionality
  final List<Map<String, dynamic>>? _dateHistory;
  // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory {
    final value = _dateHistory;
    if (value == null) return null;
    if (_dateHistory is EqualUnmodifiableListView) return _dateHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Time fields
  @override
  @JsonKey(name: 'time')
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  final bool isAllDay;

  @override
  String toString() {
    return 'Touchpoint(id: $id, clientId: $clientId, title: $title, date: $date, type: $type, notes: $notes, status: $status, tags: $tags, assignedMfdUserId: $assignedMfdUserId, createdAt: $createdAt, dateHistory: $dateHistory, time: $time, isAllDay: $isAllDay)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TouchpointImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            const DeepCollectionEquality().equals(
              other._dateHistory,
              _dateHistory,
            ) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientId,
    title,
    date,
    type,
    notes,
    status,
    const DeepCollectionEquality().hash(_tags),
    assignedMfdUserId,
    createdAt,
    const DeepCollectionEquality().hash(_dateHistory),
    time,
    isAllDay,
  );

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TouchpointImplCopyWith<_$TouchpointImpl> get copyWith =>
      __$$TouchpointImplCopyWithImpl<_$TouchpointImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TouchpointImplToJson(this);
  }
}

abstract class _Touchpoint implements Touchpoint {
  const factory _Touchpoint({
    required final String id,
    required final String clientId,
    required final String title,
    required final DateTime date,
    @JsonKey(name: 'type') required final String type,
    final String? notes,
    final TouchpointStatus? status,
    final List<String>? tags,
    final String? assignedMfdUserId,
    final DateTime? createdAt,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') final String? time,
    @JsonKey(name: 'is_all_day') final bool isAllDay,
  }) = _$TouchpointImpl;

  factory _Touchpoint.fromJson(Map<String, dynamic> json) =
      _$TouchpointImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  String get title;
  @override
  DateTime get date;
  @override
  @JsonKey(name: 'type')
  String get type; // Maps to 'type' column in database
  @override
  String? get notes;
  @override
  TouchpointStatus? get status;
  @override
  List<String>? get tags; // Added tags field
  // MFD assignment field
  @override
  String? get assignedMfdUserId; // Creation timestamp
  @override
  DateTime? get createdAt; // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory; // Time fields
  @override
  @JsonKey(name: 'time')
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  bool get isAllDay;

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TouchpointImplCopyWith<_$TouchpointImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Meeting _$MeetingFromJson(Map<String, dynamic> json) {
  return _Meeting.fromJson(json);
}

/// @nodoc
mixin _$Meeting {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  String get summary =>
      throw _privateConstructorUsedError; // Well-structured meeting summary
  DateTime get date => throw _privateConstructorUsedError;
  DateTime get createdAt =>
      throw _privateConstructorUsedError; // When the meeting record was created
  String? get notes => throw _privateConstructorUsedError; // Additional notes
  // MFD assignment field
  String? get assignedMfdUserId => throw _privateConstructorUsedError;
  // Source type: 'text' for text input, 'voice' for voice recording
  String get sourceType => throw _privateConstructorUsedError;
  // New fields for enhanced MOM functionality
  String? get title => throw _privateConstructorUsedError;
  String? get rawTranscript => throw _privateConstructorUsedError;
  int? get recordingDuration => throw _privateConstructorUsedError;
  String? get audioFilePath => throw _privateConstructorUsedError;
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this Meeting to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Meeting
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MeetingCopyWith<Meeting> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MeetingCopyWith<$Res> {
  factory $MeetingCopyWith(Meeting value, $Res Function(Meeting) then) =
      _$MeetingCopyWithImpl<$Res, Meeting>;
  @useResult
  $Res call({
    String id,
    String clientId,
    String summary,
    DateTime date,
    DateTime createdAt,
    String? notes,
    String? assignedMfdUserId,
    String sourceType,
    String? title,
    String? rawTranscript,
    int? recordingDuration,
    String? audioFilePath,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$MeetingCopyWithImpl<$Res, $Val extends Meeting>
    implements $MeetingCopyWith<$Res> {
  _$MeetingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Meeting
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? summary = null,
    Object? date = null,
    Object? createdAt = null,
    Object? notes = freezed,
    Object? assignedMfdUserId = freezed,
    Object? sourceType = null,
    Object? title = freezed,
    Object? rawTranscript = freezed,
    Object? recordingDuration = freezed,
    Object? audioFilePath = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            summary: null == summary
                ? _value.summary
                : summary // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            sourceType: null == sourceType
                ? _value.sourceType
                : sourceType // ignore: cast_nullable_to_non_nullable
                      as String,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            rawTranscript: freezed == rawTranscript
                ? _value.rawTranscript
                : rawTranscript // ignore: cast_nullable_to_non_nullable
                      as String?,
            recordingDuration: freezed == recordingDuration
                ? _value.recordingDuration
                : recordingDuration // ignore: cast_nullable_to_non_nullable
                      as int?,
            audioFilePath: freezed == audioFilePath
                ? _value.audioFilePath
                : audioFilePath // ignore: cast_nullable_to_non_nullable
                      as String?,
            updatedAt: freezed == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MeetingImplCopyWith<$Res> implements $MeetingCopyWith<$Res> {
  factory _$$MeetingImplCopyWith(
    _$MeetingImpl value,
    $Res Function(_$MeetingImpl) then,
  ) = __$$MeetingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    String summary,
    DateTime date,
    DateTime createdAt,
    String? notes,
    String? assignedMfdUserId,
    String sourceType,
    String? title,
    String? rawTranscript,
    int? recordingDuration,
    String? audioFilePath,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$$MeetingImplCopyWithImpl<$Res>
    extends _$MeetingCopyWithImpl<$Res, _$MeetingImpl>
    implements _$$MeetingImplCopyWith<$Res> {
  __$$MeetingImplCopyWithImpl(
    _$MeetingImpl _value,
    $Res Function(_$MeetingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Meeting
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? summary = null,
    Object? date = null,
    Object? createdAt = null,
    Object? notes = freezed,
    Object? assignedMfdUserId = freezed,
    Object? sourceType = null,
    Object? title = freezed,
    Object? rawTranscript = freezed,
    Object? recordingDuration = freezed,
    Object? audioFilePath = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$MeetingImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        summary: null == summary
            ? _value.summary
            : summary // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        sourceType: null == sourceType
            ? _value.sourceType
            : sourceType // ignore: cast_nullable_to_non_nullable
                  as String,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        rawTranscript: freezed == rawTranscript
            ? _value.rawTranscript
            : rawTranscript // ignore: cast_nullable_to_non_nullable
                  as String?,
        recordingDuration: freezed == recordingDuration
            ? _value.recordingDuration
            : recordingDuration // ignore: cast_nullable_to_non_nullable
                  as int?,
        audioFilePath: freezed == audioFilePath
            ? _value.audioFilePath
            : audioFilePath // ignore: cast_nullable_to_non_nullable
                  as String?,
        updatedAt: freezed == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$MeetingImpl implements _Meeting {
  const _$MeetingImpl({
    required this.id,
    required this.clientId,
    required this.summary,
    required this.date,
    required this.createdAt,
    this.notes,
    this.assignedMfdUserId,
    this.sourceType = 'text',
    this.title,
    this.rawTranscript,
    this.recordingDuration,
    this.audioFilePath,
    this.updatedAt,
  });

  factory _$MeetingImpl.fromJson(Map<String, dynamic> json) =>
      _$$MeetingImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final String summary;
  // Well-structured meeting summary
  @override
  final DateTime date;
  @override
  final DateTime createdAt;
  // When the meeting record was created
  @override
  final String? notes;
  // Additional notes
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // Source type: 'text' for text input, 'voice' for voice recording
  @override
  final String sourceType;
  // New fields for enhanced MOM functionality
  @override
  final String? title;
  @override
  final String? rawTranscript;
  @override
  final int? recordingDuration;
  @override
  final String? audioFilePath;
  @override
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'Meeting(id: $id, clientId: $clientId, summary: $summary, date: $date, createdAt: $createdAt, notes: $notes, assignedMfdUserId: $assignedMfdUserId, sourceType: $sourceType, title: $title, rawTranscript: $rawTranscript, recordingDuration: $recordingDuration, audioFilePath: $audioFilePath, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MeetingImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.sourceType, sourceType) ||
                other.sourceType == sourceType) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.rawTranscript, rawTranscript) ||
                other.rawTranscript == rawTranscript) &&
            (identical(other.recordingDuration, recordingDuration) ||
                other.recordingDuration == recordingDuration) &&
            (identical(other.audioFilePath, audioFilePath) ||
                other.audioFilePath == audioFilePath) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientId,
    summary,
    date,
    createdAt,
    notes,
    assignedMfdUserId,
    sourceType,
    title,
    rawTranscript,
    recordingDuration,
    audioFilePath,
    updatedAt,
  );

  /// Create a copy of Meeting
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MeetingImplCopyWith<_$MeetingImpl> get copyWith =>
      __$$MeetingImplCopyWithImpl<_$MeetingImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$MeetingImplToJson(this);
  }
}

abstract class _Meeting implements Meeting {
  const factory _Meeting({
    required final String id,
    required final String clientId,
    required final String summary,
    required final DateTime date,
    required final DateTime createdAt,
    final String? notes,
    final String? assignedMfdUserId,
    final String sourceType,
    final String? title,
    final String? rawTranscript,
    final int? recordingDuration,
    final String? audioFilePath,
    final DateTime? updatedAt,
  }) = _$MeetingImpl;

  factory _Meeting.fromJson(Map<String, dynamic> json) = _$MeetingImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  String get summary; // Well-structured meeting summary
  @override
  DateTime get date;
  @override
  DateTime get createdAt; // When the meeting record was created
  @override
  String? get notes; // Additional notes
  // MFD assignment field
  @override
  String? get assignedMfdUserId;
  // Source type: 'text' for text input, 'voice' for voice recording
  @override
  String get sourceType;
  // New fields for enhanced MOM functionality
  @override
  String? get title;
  @override
  String? get rawTranscript;
  @override
  int? get recordingDuration;
  @override
  String? get audioFilePath;
  @override
  DateTime? get updatedAt;

  /// Create a copy of Meeting
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MeetingImplCopyWith<_$MeetingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UsedTool _$UsedToolFromJson(Map<String, dynamic> json) {
  return _UsedTool.fromJson(json);
}

/// @nodoc
mixin _$UsedTool {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  ToolType get type => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  Map<String, dynamic>? get results => throw _privateConstructorUsedError;

  /// Serializes this UsedTool to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of UsedTool
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $UsedToolCopyWith<UsedTool> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UsedToolCopyWith<$Res> {
  factory $UsedToolCopyWith(UsedTool value, $Res Function(UsedTool) then) =
      _$UsedToolCopyWithImpl<$Res, UsedTool>;
  @useResult
  $Res call({
    String id,
    String clientId,
    ToolType type,
    DateTime date,
    String? notes,
    Map<String, dynamic>? results,
  });
}

/// @nodoc
class _$UsedToolCopyWithImpl<$Res, $Val extends UsedTool>
    implements $UsedToolCopyWith<$Res> {
  _$UsedToolCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of UsedTool
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? type = null,
    Object? date = null,
    Object? notes = freezed,
    Object? results = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as ToolType,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            results: freezed == results
                ? _value.results
                : results // ignore: cast_nullable_to_non_nullable
                      as Map<String, dynamic>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$UsedToolImplCopyWith<$Res>
    implements $UsedToolCopyWith<$Res> {
  factory _$$UsedToolImplCopyWith(
    _$UsedToolImpl value,
    $Res Function(_$UsedToolImpl) then,
  ) = __$$UsedToolImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    ToolType type,
    DateTime date,
    String? notes,
    Map<String, dynamic>? results,
  });
}

/// @nodoc
class __$$UsedToolImplCopyWithImpl<$Res>
    extends _$UsedToolCopyWithImpl<$Res, _$UsedToolImpl>
    implements _$$UsedToolImplCopyWith<$Res> {
  __$$UsedToolImplCopyWithImpl(
    _$UsedToolImpl _value,
    $Res Function(_$UsedToolImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of UsedTool
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? type = null,
    Object? date = null,
    Object? notes = freezed,
    Object? results = freezed,
  }) {
    return _then(
      _$UsedToolImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as ToolType,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        results: freezed == results
            ? _value._results
            : results // ignore: cast_nullable_to_non_nullable
                  as Map<String, dynamic>?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$UsedToolImpl implements _UsedTool {
  const _$UsedToolImpl({
    required this.id,
    required this.clientId,
    required this.type,
    required this.date,
    this.notes,
    final Map<String, dynamic>? results,
  }) : _results = results;

  factory _$UsedToolImpl.fromJson(Map<String, dynamic> json) =>
      _$$UsedToolImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final ToolType type;
  @override
  final DateTime date;
  @override
  final String? notes;
  final Map<String, dynamic>? _results;
  @override
  Map<String, dynamic>? get results {
    final value = _results;
    if (value == null) return null;
    if (_results is EqualUnmodifiableMapView) return _results;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'UsedTool(id: $id, clientId: $clientId, type: $type, date: $date, notes: $notes, results: $results)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UsedToolImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(other._results, _results));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientId,
    type,
    date,
    notes,
    const DeepCollectionEquality().hash(_results),
  );

  /// Create a copy of UsedTool
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UsedToolImplCopyWith<_$UsedToolImpl> get copyWith =>
      __$$UsedToolImplCopyWithImpl<_$UsedToolImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UsedToolImplToJson(this);
  }
}

abstract class _UsedTool implements UsedTool {
  const factory _UsedTool({
    required final String id,
    required final String clientId,
    required final ToolType type,
    required final DateTime date,
    final String? notes,
    final Map<String, dynamic>? results,
  }) = _$UsedToolImpl;

  factory _UsedTool.fromJson(Map<String, dynamic> json) =
      _$UsedToolImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  ToolType get type;
  @override
  DateTime get date;
  @override
  String? get notes;
  @override
  Map<String, dynamic>? get results;

  /// Create a copy of UsedTool
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UsedToolImplCopyWith<_$UsedToolImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NCA _$NCAFromJson(Map<String, dynamic> json) {
  return _NCA.fromJson(json);
}

/// @nodoc
mixin _$NCA {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String? get month => throw _privateConstructorUsedError;
  String? get process => throw _privateConstructorUsedError;
  String? get productType => throw _privateConstructorUsedError;
  String? get taskType => throw _privateConstructorUsedError;
  String? get taskDescription => throw _privateConstructorUsedError;
  String? get taskMedium => throw _privateConstructorUsedError;
  String? get remark => throw _privateConstructorUsedError;
  DateTime? get closingDate => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  int? get turnaroundTime => throw _privateConstructorUsedError; // TAT in days
  String? get product =>
      throw _privateConstructorUsedError; // For backward compatibility
  String? get notes =>
      throw _privateConstructorUsedError; // For backward compatibility
  // Tools used (multiple selection)
  List<String>? get toolsUsed =>
      throw _privateConstructorUsedError; // Status system (like EBU)
  NcaStatus? get status =>
      throw _privateConstructorUsedError; // Priority system
  int? get calculatedPriority => throw _privateConstructorUsedError;
  String? get priorityReason =>
      throw _privateConstructorUsedError; // Additional fields for UI
  String? get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  bool? get isPriority =>
      throw _privateConstructorUsedError; // MFD assignment field
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // New NCA fields
  String? get prospectName => throw _privateConstructorUsedError;
  String? get ageGroup => throw _privateConstructorUsedError;
  String? get gender => throw _privateConstructorUsedError;
  String? get maritalStatus => throw _privateConstructorUsedError;
  String? get occupation => throw _privateConstructorUsedError;
  String? get incomeGroup => throw _privateConstructorUsedError;
  String? get contact => throw _privateConstructorUsedError;
  String? get area => throw _privateConstructorUsedError;
  String? get source => throw _privateConstructorUsedError;
  String? get sourceDescription => throw _privateConstructorUsedError;
  int? get dependants => throw _privateConstructorUsedError;
  String? get sourcedBy => throw _privateConstructorUsedError;
  DateTime? get conversionDate =>
      throw _privateConstructorUsedError; // Date history for revert functionality
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory =>
      throw _privateConstructorUsedError; // Time fields
  @JsonKey(name: 'time')
  String? get time => throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  @JsonKey(name: 'is_all_day')
  bool get isAllDay => throw _privateConstructorUsedError;

  /// Serializes this NCA to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NCA
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NCACopyWith<NCA> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NCACopyWith<$Res> {
  factory $NCACopyWith(NCA value, $Res Function(NCA) then) =
      _$NCACopyWithImpl<$Res, NCA>;
  @useResult
  $Res call({
    String id,
    String clientId,
    DateTime date,
    double amount,
    String? month,
    String? process,
    String? productType,
    String? taskType,
    String? taskDescription,
    String? taskMedium,
    String? remark,
    DateTime? closingDate,
    DateTime? dueDate,
    int? turnaroundTime,
    String? product,
    String? notes,
    List<String>? toolsUsed,
    NcaStatus? status,
    int? calculatedPriority,
    String? priorityReason,
    String? title,
    String? description,
    bool? isPriority,
    String? assignedMfdUserId,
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
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class _$NCACopyWithImpl<$Res, $Val extends NCA> implements $NCACopyWith<$Res> {
  _$NCACopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NCA
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? date = null,
    Object? amount = null,
    Object? month = freezed,
    Object? process = freezed,
    Object? productType = freezed,
    Object? taskType = freezed,
    Object? taskDescription = freezed,
    Object? taskMedium = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? dueDate = freezed,
    Object? turnaroundTime = freezed,
    Object? product = freezed,
    Object? notes = freezed,
    Object? toolsUsed = freezed,
    Object? status = freezed,
    Object? calculatedPriority = freezed,
    Object? priorityReason = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? isPriority = freezed,
    Object? assignedMfdUserId = freezed,
    Object? prospectName = freezed,
    Object? ageGroup = freezed,
    Object? gender = freezed,
    Object? maritalStatus = freezed,
    Object? occupation = freezed,
    Object? incomeGroup = freezed,
    Object? contact = freezed,
    Object? area = freezed,
    Object? source = freezed,
    Object? sourceDescription = freezed,
    Object? dependants = freezed,
    Object? sourcedBy = freezed,
    Object? conversionDate = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            month: freezed == month
                ? _value.month
                : month // ignore: cast_nullable_to_non_nullable
                      as String?,
            process: freezed == process
                ? _value.process
                : process // ignore: cast_nullable_to_non_nullable
                      as String?,
            productType: freezed == productType
                ? _value.productType
                : productType // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskType: freezed == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskDescription: freezed == taskDescription
                ? _value.taskDescription
                : taskDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskMedium: freezed == taskMedium
                ? _value.taskMedium
                : taskMedium // ignore: cast_nullable_to_non_nullable
                      as String?,
            remark: freezed == remark
                ? _value.remark
                : remark // ignore: cast_nullable_to_non_nullable
                      as String?,
            closingDate: freezed == closingDate
                ? _value.closingDate
                : closingDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            turnaroundTime: freezed == turnaroundTime
                ? _value.turnaroundTime
                : turnaroundTime // ignore: cast_nullable_to_non_nullable
                      as int?,
            product: freezed == product
                ? _value.product
                : product // ignore: cast_nullable_to_non_nullable
                      as String?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            toolsUsed: freezed == toolsUsed
                ? _value.toolsUsed
                : toolsUsed // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as NcaStatus?,
            calculatedPriority: freezed == calculatedPriority
                ? _value.calculatedPriority
                : calculatedPriority // ignore: cast_nullable_to_non_nullable
                      as int?,
            priorityReason: freezed == priorityReason
                ? _value.priorityReason
                : priorityReason // ignore: cast_nullable_to_non_nullable
                      as String?,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            isPriority: freezed == isPriority
                ? _value.isPriority
                : isPriority // ignore: cast_nullable_to_non_nullable
                      as bool?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            prospectName: freezed == prospectName
                ? _value.prospectName
                : prospectName // ignore: cast_nullable_to_non_nullable
                      as String?,
            ageGroup: freezed == ageGroup
                ? _value.ageGroup
                : ageGroup // ignore: cast_nullable_to_non_nullable
                      as String?,
            gender: freezed == gender
                ? _value.gender
                : gender // ignore: cast_nullable_to_non_nullable
                      as String?,
            maritalStatus: freezed == maritalStatus
                ? _value.maritalStatus
                : maritalStatus // ignore: cast_nullable_to_non_nullable
                      as String?,
            occupation: freezed == occupation
                ? _value.occupation
                : occupation // ignore: cast_nullable_to_non_nullable
                      as String?,
            incomeGroup: freezed == incomeGroup
                ? _value.incomeGroup
                : incomeGroup // ignore: cast_nullable_to_non_nullable
                      as String?,
            contact: freezed == contact
                ? _value.contact
                : contact // ignore: cast_nullable_to_non_nullable
                      as String?,
            area: freezed == area
                ? _value.area
                : area // ignore: cast_nullable_to_non_nullable
                      as String?,
            source: freezed == source
                ? _value.source
                : source // ignore: cast_nullable_to_non_nullable
                      as String?,
            sourceDescription: freezed == sourceDescription
                ? _value.sourceDescription
                : sourceDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            dependants: freezed == dependants
                ? _value.dependants
                : dependants // ignore: cast_nullable_to_non_nullable
                      as int?,
            sourcedBy: freezed == sourcedBy
                ? _value.sourcedBy
                : sourcedBy // ignore: cast_nullable_to_non_nullable
                      as String?,
            conversionDate: freezed == conversionDate
                ? _value.conversionDate
                : conversionDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            dateHistory: freezed == dateHistory
                ? _value.dateHistory
                : dateHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            isAllDay: null == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NCAImplCopyWith<$Res> implements $NCACopyWith<$Res> {
  factory _$$NCAImplCopyWith(_$NCAImpl value, $Res Function(_$NCAImpl) then) =
      __$$NCAImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    DateTime date,
    double amount,
    String? month,
    String? process,
    String? productType,
    String? taskType,
    String? taskDescription,
    String? taskMedium,
    String? remark,
    DateTime? closingDate,
    DateTime? dueDate,
    int? turnaroundTime,
    String? product,
    String? notes,
    List<String>? toolsUsed,
    NcaStatus? status,
    int? calculatedPriority,
    String? priorityReason,
    String? title,
    String? description,
    bool? isPriority,
    String? assignedMfdUserId,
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
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class __$$NCAImplCopyWithImpl<$Res> extends _$NCACopyWithImpl<$Res, _$NCAImpl>
    implements _$$NCAImplCopyWith<$Res> {
  __$$NCAImplCopyWithImpl(_$NCAImpl _value, $Res Function(_$NCAImpl) _then)
    : super(_value, _then);

  /// Create a copy of NCA
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? date = null,
    Object? amount = null,
    Object? month = freezed,
    Object? process = freezed,
    Object? productType = freezed,
    Object? taskType = freezed,
    Object? taskDescription = freezed,
    Object? taskMedium = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? dueDate = freezed,
    Object? turnaroundTime = freezed,
    Object? product = freezed,
    Object? notes = freezed,
    Object? toolsUsed = freezed,
    Object? status = freezed,
    Object? calculatedPriority = freezed,
    Object? priorityReason = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? isPriority = freezed,
    Object? assignedMfdUserId = freezed,
    Object? prospectName = freezed,
    Object? ageGroup = freezed,
    Object? gender = freezed,
    Object? maritalStatus = freezed,
    Object? occupation = freezed,
    Object? incomeGroup = freezed,
    Object? contact = freezed,
    Object? area = freezed,
    Object? source = freezed,
    Object? sourceDescription = freezed,
    Object? dependants = freezed,
    Object? sourcedBy = freezed,
    Object? conversionDate = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _$NCAImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        month: freezed == month
            ? _value.month
            : month // ignore: cast_nullable_to_non_nullable
                  as String?,
        process: freezed == process
            ? _value.process
            : process // ignore: cast_nullable_to_non_nullable
                  as String?,
        productType: freezed == productType
            ? _value.productType
            : productType // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskType: freezed == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskDescription: freezed == taskDescription
            ? _value.taskDescription
            : taskDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskMedium: freezed == taskMedium
            ? _value.taskMedium
            : taskMedium // ignore: cast_nullable_to_non_nullable
                  as String?,
        remark: freezed == remark
            ? _value.remark
            : remark // ignore: cast_nullable_to_non_nullable
                  as String?,
        closingDate: freezed == closingDate
            ? _value.closingDate
            : closingDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        turnaroundTime: freezed == turnaroundTime
            ? _value.turnaroundTime
            : turnaroundTime // ignore: cast_nullable_to_non_nullable
                  as int?,
        product: freezed == product
            ? _value.product
            : product // ignore: cast_nullable_to_non_nullable
                  as String?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        toolsUsed: freezed == toolsUsed
            ? _value._toolsUsed
            : toolsUsed // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as NcaStatus?,
        calculatedPriority: freezed == calculatedPriority
            ? _value.calculatedPriority
            : calculatedPriority // ignore: cast_nullable_to_non_nullable
                  as int?,
        priorityReason: freezed == priorityReason
            ? _value.priorityReason
            : priorityReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPriority: freezed == isPriority
            ? _value.isPriority
            : isPriority // ignore: cast_nullable_to_non_nullable
                  as bool?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        prospectName: freezed == prospectName
            ? _value.prospectName
            : prospectName // ignore: cast_nullable_to_non_nullable
                  as String?,
        ageGroup: freezed == ageGroup
            ? _value.ageGroup
            : ageGroup // ignore: cast_nullable_to_non_nullable
                  as String?,
        gender: freezed == gender
            ? _value.gender
            : gender // ignore: cast_nullable_to_non_nullable
                  as String?,
        maritalStatus: freezed == maritalStatus
            ? _value.maritalStatus
            : maritalStatus // ignore: cast_nullable_to_non_nullable
                  as String?,
        occupation: freezed == occupation
            ? _value.occupation
            : occupation // ignore: cast_nullable_to_non_nullable
                  as String?,
        incomeGroup: freezed == incomeGroup
            ? _value.incomeGroup
            : incomeGroup // ignore: cast_nullable_to_non_nullable
                  as String?,
        contact: freezed == contact
            ? _value.contact
            : contact // ignore: cast_nullable_to_non_nullable
                  as String?,
        area: freezed == area
            ? _value.area
            : area // ignore: cast_nullable_to_non_nullable
                  as String?,
        source: freezed == source
            ? _value.source
            : source // ignore: cast_nullable_to_non_nullable
                  as String?,
        sourceDescription: freezed == sourceDescription
            ? _value.sourceDescription
            : sourceDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        dependants: freezed == dependants
            ? _value.dependants
            : dependants // ignore: cast_nullable_to_non_nullable
                  as int?,
        sourcedBy: freezed == sourcedBy
            ? _value.sourcedBy
            : sourcedBy // ignore: cast_nullable_to_non_nullable
                  as String?,
        conversionDate: freezed == conversionDate
            ? _value.conversionDate
            : conversionDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        dateHistory: freezed == dateHistory
            ? _value._dateHistory
            : dateHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        isAllDay: null == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NCAImpl implements _NCA {
  const _$NCAImpl({
    required this.id,
    required this.clientId,
    required this.date,
    required this.amount,
    this.month,
    this.process,
    this.productType,
    this.taskType,
    this.taskDescription,
    this.taskMedium,
    this.remark,
    this.closingDate,
    this.dueDate,
    this.turnaroundTime,
    this.product,
    this.notes,
    final List<String>? toolsUsed,
    this.status,
    this.calculatedPriority,
    this.priorityReason,
    this.title,
    this.description,
    this.isPriority,
    this.assignedMfdUserId,
    this.prospectName,
    this.ageGroup,
    this.gender,
    this.maritalStatus,
    this.occupation,
    this.incomeGroup,
    this.contact,
    this.area,
    this.source,
    this.sourceDescription,
    this.dependants,
    this.sourcedBy,
    this.conversionDate,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') this.time,
    @JsonKey(name: 'is_all_day') this.isAllDay = false,
  }) : _toolsUsed = toolsUsed,
       _dateHistory = dateHistory;

  factory _$NCAImpl.fromJson(Map<String, dynamic> json) =>
      _$$NCAImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final DateTime date;
  @override
  final double amount;
  @override
  final String? month;
  @override
  final String? process;
  @override
  final String? productType;
  @override
  final String? taskType;
  @override
  final String? taskDescription;
  @override
  final String? taskMedium;
  @override
  final String? remark;
  @override
  final DateTime? closingDate;
  @override
  final DateTime? dueDate;
  @override
  final int? turnaroundTime;
  // TAT in days
  @override
  final String? product;
  // For backward compatibility
  @override
  final String? notes;
  // For backward compatibility
  // Tools used (multiple selection)
  final List<String>? _toolsUsed;
  // For backward compatibility
  // Tools used (multiple selection)
  @override
  List<String>? get toolsUsed {
    final value = _toolsUsed;
    if (value == null) return null;
    if (_toolsUsed is EqualUnmodifiableListView) return _toolsUsed;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Status system (like EBU)
  @override
  final NcaStatus? status;
  // Priority system
  @override
  final int? calculatedPriority;
  @override
  final String? priorityReason;
  // Additional fields for UI
  @override
  final String? title;
  @override
  final String? description;
  @override
  final bool? isPriority;
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // New NCA fields
  @override
  final String? prospectName;
  @override
  final String? ageGroup;
  @override
  final String? gender;
  @override
  final String? maritalStatus;
  @override
  final String? occupation;
  @override
  final String? incomeGroup;
  @override
  final String? contact;
  @override
  final String? area;
  @override
  final String? source;
  @override
  final String? sourceDescription;
  @override
  final int? dependants;
  @override
  final String? sourcedBy;
  @override
  final DateTime? conversionDate;
  // Date history for revert functionality
  final List<Map<String, dynamic>>? _dateHistory;
  // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory {
    final value = _dateHistory;
    if (value == null) return null;
    if (_dateHistory is EqualUnmodifiableListView) return _dateHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Time fields
  @override
  @JsonKey(name: 'time')
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  final bool isAllDay;

  @override
  String toString() {
    return 'NCA(id: $id, clientId: $clientId, date: $date, amount: $amount, month: $month, process: $process, productType: $productType, taskType: $taskType, taskDescription: $taskDescription, taskMedium: $taskMedium, remark: $remark, closingDate: $closingDate, dueDate: $dueDate, turnaroundTime: $turnaroundTime, product: $product, notes: $notes, toolsUsed: $toolsUsed, status: $status, calculatedPriority: $calculatedPriority, priorityReason: $priorityReason, title: $title, description: $description, isPriority: $isPriority, assignedMfdUserId: $assignedMfdUserId, prospectName: $prospectName, ageGroup: $ageGroup, gender: $gender, maritalStatus: $maritalStatus, occupation: $occupation, incomeGroup: $incomeGroup, contact: $contact, area: $area, source: $source, sourceDescription: $sourceDescription, dependants: $dependants, sourcedBy: $sourcedBy, conversionDate: $conversionDate, dateHistory: $dateHistory, time: $time, isAllDay: $isAllDay)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NCAImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.month, month) || other.month == month) &&
            (identical(other.process, process) || other.process == process) &&
            (identical(other.productType, productType) ||
                other.productType == productType) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            (identical(other.taskDescription, taskDescription) ||
                other.taskDescription == taskDescription) &&
            (identical(other.taskMedium, taskMedium) ||
                other.taskMedium == taskMedium) &&
            (identical(other.remark, remark) || other.remark == remark) &&
            (identical(other.closingDate, closingDate) ||
                other.closingDate == closingDate) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(other.turnaroundTime, turnaroundTime) ||
                other.turnaroundTime == turnaroundTime) &&
            (identical(other.product, product) || other.product == product) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(
              other._toolsUsed,
              _toolsUsed,
            ) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.calculatedPriority, calculatedPriority) ||
                other.calculatedPriority == calculatedPriority) &&
            (identical(other.priorityReason, priorityReason) ||
                other.priorityReason == priorityReason) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isPriority, isPriority) ||
                other.isPriority == isPriority) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            (identical(other.prospectName, prospectName) ||
                other.prospectName == prospectName) &&
            (identical(other.ageGroup, ageGroup) ||
                other.ageGroup == ageGroup) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.maritalStatus, maritalStatus) ||
                other.maritalStatus == maritalStatus) &&
            (identical(other.occupation, occupation) ||
                other.occupation == occupation) &&
            (identical(other.incomeGroup, incomeGroup) ||
                other.incomeGroup == incomeGroup) &&
            (identical(other.contact, contact) || other.contact == contact) &&
            (identical(other.area, area) || other.area == area) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.sourceDescription, sourceDescription) ||
                other.sourceDescription == sourceDescription) &&
            (identical(other.dependants, dependants) ||
                other.dependants == dependants) &&
            (identical(other.sourcedBy, sourcedBy) ||
                other.sourcedBy == sourcedBy) &&
            (identical(other.conversionDate, conversionDate) ||
                other.conversionDate == conversionDate) &&
            const DeepCollectionEquality().equals(
              other._dateHistory,
              _dateHistory,
            ) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    clientId,
    date,
    amount,
    month,
    process,
    productType,
    taskType,
    taskDescription,
    taskMedium,
    remark,
    closingDate,
    dueDate,
    turnaroundTime,
    product,
    notes,
    const DeepCollectionEquality().hash(_toolsUsed),
    status,
    calculatedPriority,
    priorityReason,
    title,
    description,
    isPriority,
    assignedMfdUserId,
    prospectName,
    ageGroup,
    gender,
    maritalStatus,
    occupation,
    incomeGroup,
    contact,
    area,
    source,
    sourceDescription,
    dependants,
    sourcedBy,
    conversionDate,
    const DeepCollectionEquality().hash(_dateHistory),
    time,
    isAllDay,
  ]);

  /// Create a copy of NCA
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NCAImplCopyWith<_$NCAImpl> get copyWith =>
      __$$NCAImplCopyWithImpl<_$NCAImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NCAImplToJson(this);
  }
}

abstract class _NCA implements NCA {
  const factory _NCA({
    required final String id,
    required final String clientId,
    required final DateTime date,
    required final double amount,
    final String? month,
    final String? process,
    final String? productType,
    final String? taskType,
    final String? taskDescription,
    final String? taskMedium,
    final String? remark,
    final DateTime? closingDate,
    final DateTime? dueDate,
    final int? turnaroundTime,
    final String? product,
    final String? notes,
    final List<String>? toolsUsed,
    final NcaStatus? status,
    final int? calculatedPriority,
    final String? priorityReason,
    final String? title,
    final String? description,
    final bool? isPriority,
    final String? assignedMfdUserId,
    final String? prospectName,
    final String? ageGroup,
    final String? gender,
    final String? maritalStatus,
    final String? occupation,
    final String? incomeGroup,
    final String? contact,
    final String? area,
    final String? source,
    final String? sourceDescription,
    final int? dependants,
    final String? sourcedBy,
    final DateTime? conversionDate,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') final String? time,
    @JsonKey(name: 'is_all_day') final bool isAllDay,
  }) = _$NCAImpl;

  factory _NCA.fromJson(Map<String, dynamic> json) = _$NCAImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  DateTime get date;
  @override
  double get amount;
  @override
  String? get month;
  @override
  String? get process;
  @override
  String? get productType;
  @override
  String? get taskType;
  @override
  String? get taskDescription;
  @override
  String? get taskMedium;
  @override
  String? get remark;
  @override
  DateTime? get closingDate;
  @override
  DateTime? get dueDate;
  @override
  int? get turnaroundTime; // TAT in days
  @override
  String? get product; // For backward compatibility
  @override
  String? get notes; // For backward compatibility
  // Tools used (multiple selection)
  @override
  List<String>? get toolsUsed; // Status system (like EBU)
  @override
  NcaStatus? get status; // Priority system
  @override
  int? get calculatedPriority;
  @override
  String? get priorityReason; // Additional fields for UI
  @override
  String? get title;
  @override
  String? get description;
  @override
  bool? get isPriority; // MFD assignment field
  @override
  String? get assignedMfdUserId; // New NCA fields
  @override
  String? get prospectName;
  @override
  String? get ageGroup;
  @override
  String? get gender;
  @override
  String? get maritalStatus;
  @override
  String? get occupation;
  @override
  String? get incomeGroup;
  @override
  String? get contact;
  @override
  String? get area;
  @override
  String? get source;
  @override
  String? get sourceDescription;
  @override
  int? get dependants;
  @override
  String? get sourcedBy;
  @override
  DateTime? get conversionDate; // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory; // Time fields
  @override
  @JsonKey(name: 'time')
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  bool get isAllDay;

  /// Create a copy of NCA
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NCAImplCopyWith<_$NCAImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

EBU _$EBUFromJson(Map<String, dynamic> json) {
  return _EBU.fromJson(json);
}

/// @nodoc
mixin _$EBU {
  String get id => throw _privateConstructorUsedError;
  String get clientId => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  double get amount => throw _privateConstructorUsedError;
  String? get month => throw _privateConstructorUsedError;
  String? get process => throw _privateConstructorUsedError;
  String? get taskMedium => throw _privateConstructorUsedError;
  String? get taskSubType => throw _privateConstructorUsedError;
  String? get taskType => throw _privateConstructorUsedError;
  String? get taskDescription => throw _privateConstructorUsedError;
  String? get remark => throw _privateConstructorUsedError;
  DateTime? get closingDate => throw _privateConstructorUsedError;
  DateTime? get dueDate => throw _privateConstructorUsedError;
  bool? get businessOpportunityOpened => throw _privateConstructorUsedError;
  BusinessOpportunity? get businessOpportunityType =>
      throw _privateConstructorUsedError;
  EbuStatus? get status => throw _privateConstructorUsedError;
  String? get product =>
      throw _privateConstructorUsedError; // For backward compatibility
  String? get notes =>
      throw _privateConstructorUsedError; // For backward compatibility
  // Tools used (multiple selection)
  List<String>? get toolsUsed =>
      throw _privateConstructorUsedError; // Priority system
  int? get calculatedPriority => throw _privateConstructorUsedError;
  String? get priorityReason =>
      throw _privateConstructorUsedError; // Additional fields for UI
  String? get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  bool? get isPriority =>
      throw _privateConstructorUsedError; // MFD assignment field
  String? get assignedMfdUserId =>
      throw _privateConstructorUsedError; // Date history for revert functionality
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory =>
      throw _privateConstructorUsedError; // Time fields
  @JsonKey(name: 'time')
  String? get time => throw _privateConstructorUsedError; // Time in HH:mm format (e.g., "09:00")
  @JsonKey(name: 'is_all_day')
  bool get isAllDay => throw _privateConstructorUsedError;

  /// Serializes this EBU to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of EBU
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $EBUCopyWith<EBU> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $EBUCopyWith<$Res> {
  factory $EBUCopyWith(EBU value, $Res Function(EBU) then) =
      _$EBUCopyWithImpl<$Res, EBU>;
  @useResult
  $Res call({
    String id,
    String clientId,
    DateTime date,
    double amount,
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
    String? product,
    String? notes,
    List<String>? toolsUsed,
    int? calculatedPriority,
    String? priorityReason,
    String? title,
    String? description,
    bool? isPriority,
    String? assignedMfdUserId,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class _$EBUCopyWithImpl<$Res, $Val extends EBU> implements $EBUCopyWith<$Res> {
  _$EBUCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of EBU
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? date = null,
    Object? amount = null,
    Object? month = freezed,
    Object? process = freezed,
    Object? taskMedium = freezed,
    Object? taskSubType = freezed,
    Object? taskType = freezed,
    Object? taskDescription = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? dueDate = freezed,
    Object? businessOpportunityOpened = freezed,
    Object? businessOpportunityType = freezed,
    Object? status = freezed,
    Object? product = freezed,
    Object? notes = freezed,
    Object? toolsUsed = freezed,
    Object? calculatedPriority = freezed,
    Object? priorityReason = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? isPriority = freezed,
    Object? assignedMfdUserId = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            amount: null == amount
                ? _value.amount
                : amount // ignore: cast_nullable_to_non_nullable
                      as double,
            month: freezed == month
                ? _value.month
                : month // ignore: cast_nullable_to_non_nullable
                      as String?,
            process: freezed == process
                ? _value.process
                : process // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskMedium: freezed == taskMedium
                ? _value.taskMedium
                : taskMedium // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskSubType: freezed == taskSubType
                ? _value.taskSubType
                : taskSubType // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskType: freezed == taskType
                ? _value.taskType
                : taskType // ignore: cast_nullable_to_non_nullable
                      as String?,
            taskDescription: freezed == taskDescription
                ? _value.taskDescription
                : taskDescription // ignore: cast_nullable_to_non_nullable
                      as String?,
            remark: freezed == remark
                ? _value.remark
                : remark // ignore: cast_nullable_to_non_nullable
                      as String?,
            closingDate: freezed == closingDate
                ? _value.closingDate
                : closingDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            dueDate: freezed == dueDate
                ? _value.dueDate
                : dueDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            businessOpportunityOpened: freezed == businessOpportunityOpened
                ? _value.businessOpportunityOpened
                : businessOpportunityOpened // ignore: cast_nullable_to_non_nullable
                      as bool?,
            businessOpportunityType: freezed == businessOpportunityType
                ? _value.businessOpportunityType
                : businessOpportunityType // ignore: cast_nullable_to_non_nullable
                      as BusinessOpportunity?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as EbuStatus?,
            product: freezed == product
                ? _value.product
                : product // ignore: cast_nullable_to_non_nullable
                      as String?,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            toolsUsed: freezed == toolsUsed
                ? _value.toolsUsed
                : toolsUsed // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
            calculatedPriority: freezed == calculatedPriority
                ? _value.calculatedPriority
                : calculatedPriority // ignore: cast_nullable_to_non_nullable
                      as int?,
            priorityReason: freezed == priorityReason
                ? _value.priorityReason
                : priorityReason // ignore: cast_nullable_to_non_nullable
                      as String?,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            isPriority: freezed == isPriority
                ? _value.isPriority
                : isPriority // ignore: cast_nullable_to_non_nullable
                      as bool?,
            assignedMfdUserId: freezed == assignedMfdUserId
                ? _value.assignedMfdUserId
                : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                      as String?,
            dateHistory: freezed == dateHistory
                ? _value.dateHistory
                : dateHistory // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>?,
            time: freezed == time
                ? _value.time
                : time // ignore: cast_nullable_to_non_nullable
                      as String?,
            isAllDay: null == isAllDay
                ? _value.isAllDay
                : isAllDay // ignore: cast_nullable_to_non_nullable
                      as bool,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$EBUImplCopyWith<$Res> implements $EBUCopyWith<$Res> {
  factory _$$EBUImplCopyWith(_$EBUImpl value, $Res Function(_$EBUImpl) then) =
      __$$EBUImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientId,
    DateTime date,
    double amount,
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
    String? product,
    String? notes,
    List<String>? toolsUsed,
    int? calculatedPriority,
    String? priorityReason,
    String? title,
    String? description,
    bool? isPriority,
    String? assignedMfdUserId,
    @JsonKey(name: 'date_history') List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') String? time,
    @JsonKey(name: 'is_all_day') bool isAllDay,
  });
}

/// @nodoc
class __$$EBUImplCopyWithImpl<$Res> extends _$EBUCopyWithImpl<$Res, _$EBUImpl>
    implements _$$EBUImplCopyWith<$Res> {
  __$$EBUImplCopyWithImpl(_$EBUImpl _value, $Res Function(_$EBUImpl) _then)
    : super(_value, _then);

  /// Create a copy of EBU
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? date = null,
    Object? amount = null,
    Object? month = freezed,
    Object? process = freezed,
    Object? taskMedium = freezed,
    Object? taskSubType = freezed,
    Object? taskType = freezed,
    Object? taskDescription = freezed,
    Object? remark = freezed,
    Object? closingDate = freezed,
    Object? dueDate = freezed,
    Object? businessOpportunityOpened = freezed,
    Object? businessOpportunityType = freezed,
    Object? status = freezed,
    Object? product = freezed,
    Object? notes = freezed,
    Object? toolsUsed = freezed,
    Object? calculatedPriority = freezed,
    Object? priorityReason = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? isPriority = freezed,
    Object? assignedMfdUserId = freezed,
    Object? dateHistory = freezed,
    Object? time = freezed,
    Object? isAllDay = null,
  }) {
    return _then(
      _$EBUImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        amount: null == amount
            ? _value.amount
            : amount // ignore: cast_nullable_to_non_nullable
                  as double,
        month: freezed == month
            ? _value.month
            : month // ignore: cast_nullable_to_non_nullable
                  as String?,
        process: freezed == process
            ? _value.process
            : process // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskMedium: freezed == taskMedium
            ? _value.taskMedium
            : taskMedium // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskSubType: freezed == taskSubType
            ? _value.taskSubType
            : taskSubType // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskType: freezed == taskType
            ? _value.taskType
            : taskType // ignore: cast_nullable_to_non_nullable
                  as String?,
        taskDescription: freezed == taskDescription
            ? _value.taskDescription
            : taskDescription // ignore: cast_nullable_to_non_nullable
                  as String?,
        remark: freezed == remark
            ? _value.remark
            : remark // ignore: cast_nullable_to_non_nullable
                  as String?,
        closingDate: freezed == closingDate
            ? _value.closingDate
            : closingDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        dueDate: freezed == dueDate
            ? _value.dueDate
            : dueDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        businessOpportunityOpened: freezed == businessOpportunityOpened
            ? _value.businessOpportunityOpened
            : businessOpportunityOpened // ignore: cast_nullable_to_non_nullable
                  as bool?,
        businessOpportunityType: freezed == businessOpportunityType
            ? _value.businessOpportunityType
            : businessOpportunityType // ignore: cast_nullable_to_non_nullable
                  as BusinessOpportunity?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as EbuStatus?,
        product: freezed == product
            ? _value.product
            : product // ignore: cast_nullable_to_non_nullable
                  as String?,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        toolsUsed: freezed == toolsUsed
            ? _value._toolsUsed
            : toolsUsed // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        calculatedPriority: freezed == calculatedPriority
            ? _value.calculatedPriority
            : calculatedPriority // ignore: cast_nullable_to_non_nullable
                  as int?,
        priorityReason: freezed == priorityReason
            ? _value.priorityReason
            : priorityReason // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPriority: freezed == isPriority
            ? _value.isPriority
            : isPriority // ignore: cast_nullable_to_non_nullable
                  as bool?,
        assignedMfdUserId: freezed == assignedMfdUserId
            ? _value.assignedMfdUserId
            : assignedMfdUserId // ignore: cast_nullable_to_non_nullable
                  as String?,
        dateHistory: freezed == dateHistory
            ? _value._dateHistory
            : dateHistory // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>?,
        time: freezed == time
            ? _value.time
            : time // ignore: cast_nullable_to_non_nullable
                  as String?,
        isAllDay: null == isAllDay
            ? _value.isAllDay
            : isAllDay // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$EBUImpl implements _EBU {
  const _$EBUImpl({
    required this.id,
    required this.clientId,
    required this.date,
    required this.amount,
    this.month,
    this.process,
    this.taskMedium,
    this.taskSubType,
    this.taskType,
    this.taskDescription,
    this.remark,
    this.closingDate,
    this.dueDate,
    this.businessOpportunityOpened,
    this.businessOpportunityType,
    this.status,
    this.product,
    this.notes,
    final List<String>? toolsUsed,
    this.calculatedPriority,
    this.priorityReason,
    this.title,
    this.description,
    this.isPriority,
    this.assignedMfdUserId,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') this.time,
    @JsonKey(name: 'is_all_day') this.isAllDay = false,
  }) : _toolsUsed = toolsUsed,
       _dateHistory = dateHistory;

  factory _$EBUImpl.fromJson(Map<String, dynamic> json) =>
      _$$EBUImplFromJson(json);

  @override
  final String id;
  @override
  final String clientId;
  @override
  final DateTime date;
  @override
  final double amount;
  @override
  final String? month;
  @override
  final String? process;
  @override
  final String? taskMedium;
  @override
  final String? taskSubType;
  @override
  final String? taskType;
  @override
  final String? taskDescription;
  @override
  final String? remark;
  @override
  final DateTime? closingDate;
  @override
  final DateTime? dueDate;
  @override
  final bool? businessOpportunityOpened;
  @override
  final BusinessOpportunity? businessOpportunityType;
  @override
  final EbuStatus? status;
  @override
  final String? product;
  // For backward compatibility
  @override
  final String? notes;
  // For backward compatibility
  // Tools used (multiple selection)
  final List<String>? _toolsUsed;
  // For backward compatibility
  // Tools used (multiple selection)
  @override
  List<String>? get toolsUsed {
    final value = _toolsUsed;
    if (value == null) return null;
    if (_toolsUsed is EqualUnmodifiableListView) return _toolsUsed;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Priority system
  @override
  final int? calculatedPriority;
  @override
  final String? priorityReason;
  // Additional fields for UI
  @override
  final String? title;
  @override
  final String? description;
  @override
  final bool? isPriority;
  // MFD assignment field
  @override
  final String? assignedMfdUserId;
  // Date history for revert functionality
  final List<Map<String, dynamic>>? _dateHistory;
  // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory {
    final value = _dateHistory;
    if (value == null) return null;
    if (_dateHistory is EqualUnmodifiableListView) return _dateHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  // Time fields
  @override
  @JsonKey(name: 'time')
  final String? time;
  // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  final bool isAllDay;

  @override
  String toString() {
    return 'EBU(id: $id, clientId: $clientId, date: $date, amount: $amount, month: $month, process: $process, taskMedium: $taskMedium, taskSubType: $taskSubType, taskType: $taskType, taskDescription: $taskDescription, remark: $remark, closingDate: $closingDate, dueDate: $dueDate, businessOpportunityOpened: $businessOpportunityOpened, businessOpportunityType: $businessOpportunityType, status: $status, product: $product, notes: $notes, toolsUsed: $toolsUsed, calculatedPriority: $calculatedPriority, priorityReason: $priorityReason, title: $title, description: $description, isPriority: $isPriority, assignedMfdUserId: $assignedMfdUserId, dateHistory: $dateHistory, time: $time, isAllDay: $isAllDay)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$EBUImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.amount, amount) || other.amount == amount) &&
            (identical(other.month, month) || other.month == month) &&
            (identical(other.process, process) || other.process == process) &&
            (identical(other.taskMedium, taskMedium) ||
                other.taskMedium == taskMedium) &&
            (identical(other.taskSubType, taskSubType) ||
                other.taskSubType == taskSubType) &&
            (identical(other.taskType, taskType) ||
                other.taskType == taskType) &&
            (identical(other.taskDescription, taskDescription) ||
                other.taskDescription == taskDescription) &&
            (identical(other.remark, remark) || other.remark == remark) &&
            (identical(other.closingDate, closingDate) ||
                other.closingDate == closingDate) &&
            (identical(other.dueDate, dueDate) || other.dueDate == dueDate) &&
            (identical(
                  other.businessOpportunityOpened,
                  businessOpportunityOpened,
                ) ||
                other.businessOpportunityOpened == businessOpportunityOpened) &&
            (identical(
                  other.businessOpportunityType,
                  businessOpportunityType,
                ) ||
                other.businessOpportunityType == businessOpportunityType) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.product, product) || other.product == product) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            const DeepCollectionEquality().equals(
              other._toolsUsed,
              _toolsUsed,
            ) &&
            (identical(other.calculatedPriority, calculatedPriority) ||
                other.calculatedPriority == calculatedPriority) &&
            (identical(other.priorityReason, priorityReason) ||
                other.priorityReason == priorityReason) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.isPriority, isPriority) ||
                other.isPriority == isPriority) &&
            (identical(other.assignedMfdUserId, assignedMfdUserId) ||
                other.assignedMfdUserId == assignedMfdUserId) &&
            const DeepCollectionEquality().equals(
              other._dateHistory,
              _dateHistory,
            ) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.isAllDay, isAllDay) ||
                other.isAllDay == isAllDay));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    clientId,
    date,
    amount,
    month,
    process,
    taskMedium,
    taskSubType,
    taskType,
    taskDescription,
    remark,
    closingDate,
    dueDate,
    businessOpportunityOpened,
    businessOpportunityType,
    status,
    product,
    notes,
    const DeepCollectionEquality().hash(_toolsUsed),
    calculatedPriority,
    priorityReason,
    title,
    description,
    isPriority,
    assignedMfdUserId,
    const DeepCollectionEquality().hash(_dateHistory),
    time,
    isAllDay,
  ]);

  /// Create a copy of EBU
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$EBUImplCopyWith<_$EBUImpl> get copyWith =>
      __$$EBUImplCopyWithImpl<_$EBUImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$EBUImplToJson(this);
  }
}

abstract class _EBU implements EBU {
  const factory _EBU({
    required final String id,
    required final String clientId,
    required final DateTime date,
    required final double amount,
    final String? month,
    final String? process,
    final String? taskMedium,
    final String? taskSubType,
    final String? taskType,
    final String? taskDescription,
    final String? remark,
    final DateTime? closingDate,
    final DateTime? dueDate,
    final bool? businessOpportunityOpened,
    final BusinessOpportunity? businessOpportunityType,
    final EbuStatus? status,
    final String? product,
    final String? notes,
    final List<String>? toolsUsed,
    final int? calculatedPriority,
    final String? priorityReason,
    final String? title,
    final String? description,
    final bool? isPriority,
    final String? assignedMfdUserId,
    @JsonKey(name: 'date_history')
    final List<Map<String, dynamic>>? dateHistory,
    @JsonKey(name: 'time') final String? time,
    @JsonKey(name: 'is_all_day') final bool isAllDay,
  }) = _$EBUImpl;

  factory _EBU.fromJson(Map<String, dynamic> json) = _$EBUImpl.fromJson;

  @override
  String get id;
  @override
  String get clientId;
  @override
  DateTime get date;
  @override
  double get amount;
  @override
  String? get month;
  @override
  String? get process;
  @override
  String? get taskMedium;
  @override
  String? get taskSubType;
  @override
  String? get taskType;
  @override
  String? get taskDescription;
  @override
  String? get remark;
  @override
  DateTime? get closingDate;
  @override
  DateTime? get dueDate;
  @override
  bool? get businessOpportunityOpened;
  @override
  BusinessOpportunity? get businessOpportunityType;
  @override
  EbuStatus? get status;
  @override
  String? get product; // For backward compatibility
  @override
  String? get notes; // For backward compatibility
  // Tools used (multiple selection)
  @override
  List<String>? get toolsUsed; // Priority system
  @override
  int? get calculatedPriority;
  @override
  String? get priorityReason; // Additional fields for UI
  @override
  String? get title;
  @override
  String? get description;
  @override
  bool? get isPriority; // MFD assignment field
  @override
  String? get assignedMfdUserId; // Date history for revert functionality
  @override
  @JsonKey(name: 'date_history')
  List<Map<String, dynamic>>? get dateHistory; // Time fields
  @override
  @JsonKey(name: 'time')
  String? get time; // Time in HH:mm format (e.g., "09:00")
  @override
  @JsonKey(name: 'is_all_day')
  bool get isAllDay;

  /// Create a copy of EBU
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$EBUImplCopyWith<_$EBUImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Newsletter _$NewsletterFromJson(Map<String, dynamic> json) {
  return _Newsletter.fromJson(json);
}

/// @nodoc
mixin _$Newsletter {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  bool get sent => throw _privateConstructorUsedError;
  List<String>? get sentToClientIds => throw _privateConstructorUsedError;

  /// Serializes this Newsletter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Newsletter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NewsletterCopyWith<Newsletter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NewsletterCopyWith<$Res> {
  factory $NewsletterCopyWith(
    Newsletter value,
    $Res Function(Newsletter) then,
  ) = _$NewsletterCopyWithImpl<$Res, Newsletter>;
  @useResult
  $Res call({
    String id,
    String title,
    DateTime date,
    String content,
    bool sent,
    List<String>? sentToClientIds,
  });
}

/// @nodoc
class _$NewsletterCopyWithImpl<$Res, $Val extends Newsletter>
    implements $NewsletterCopyWith<$Res> {
  _$NewsletterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Newsletter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? date = null,
    Object? content = null,
    Object? sent = null,
    Object? sentToClientIds = freezed,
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
            date: null == date
                ? _value.date
                : date // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            sent: null == sent
                ? _value.sent
                : sent // ignore: cast_nullable_to_non_nullable
                      as bool,
            sentToClientIds: freezed == sentToClientIds
                ? _value.sentToClientIds
                : sentToClientIds // ignore: cast_nullable_to_non_nullable
                      as List<String>?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NewsletterImplCopyWith<$Res>
    implements $NewsletterCopyWith<$Res> {
  factory _$$NewsletterImplCopyWith(
    _$NewsletterImpl value,
    $Res Function(_$NewsletterImpl) then,
  ) = __$$NewsletterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    DateTime date,
    String content,
    bool sent,
    List<String>? sentToClientIds,
  });
}

/// @nodoc
class __$$NewsletterImplCopyWithImpl<$Res>
    extends _$NewsletterCopyWithImpl<$Res, _$NewsletterImpl>
    implements _$$NewsletterImplCopyWith<$Res> {
  __$$NewsletterImplCopyWithImpl(
    _$NewsletterImpl _value,
    $Res Function(_$NewsletterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Newsletter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? date = null,
    Object? content = null,
    Object? sent = null,
    Object? sentToClientIds = freezed,
  }) {
    return _then(
      _$NewsletterImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        date: null == date
            ? _value.date
            : date // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        sent: null == sent
            ? _value.sent
            : sent // ignore: cast_nullable_to_non_nullable
                  as bool,
        sentToClientIds: freezed == sentToClientIds
            ? _value._sentToClientIds
            : sentToClientIds // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NewsletterImpl implements _Newsletter {
  const _$NewsletterImpl({
    required this.id,
    required this.title,
    required this.date,
    required this.content,
    required this.sent,
    final List<String>? sentToClientIds,
  }) : _sentToClientIds = sentToClientIds;

  factory _$NewsletterImpl.fromJson(Map<String, dynamic> json) =>
      _$$NewsletterImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final DateTime date;
  @override
  final String content;
  @override
  final bool sent;
  final List<String>? _sentToClientIds;
  @override
  List<String>? get sentToClientIds {
    final value = _sentToClientIds;
    if (value == null) return null;
    if (_sentToClientIds is EqualUnmodifiableListView) return _sentToClientIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'Newsletter(id: $id, title: $title, date: $date, content: $content, sent: $sent, sentToClientIds: $sentToClientIds)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NewsletterImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.sent, sent) || other.sent == sent) &&
            const DeepCollectionEquality().equals(
              other._sentToClientIds,
              _sentToClientIds,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    title,
    date,
    content,
    sent,
    const DeepCollectionEquality().hash(_sentToClientIds),
  );

  /// Create a copy of Newsletter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NewsletterImplCopyWith<_$NewsletterImpl> get copyWith =>
      __$$NewsletterImplCopyWithImpl<_$NewsletterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NewsletterImplToJson(this);
  }
}

abstract class _Newsletter implements Newsletter {
  const factory _Newsletter({
    required final String id,
    required final String title,
    required final DateTime date,
    required final String content,
    required final bool sent,
    final List<String>? sentToClientIds,
  }) = _$NewsletterImpl;

  factory _Newsletter.fromJson(Map<String, dynamic> json) =
      _$NewsletterImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  DateTime get date;
  @override
  String get content;
  @override
  bool get sent;
  @override
  List<String>? get sentToClientIds;

  /// Create a copy of Newsletter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NewsletterImplCopyWith<_$NewsletterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
