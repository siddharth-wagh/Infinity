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
  DateTime? get dateOfBirth => throw _privateConstructorUsedError;
  List<Goal>? get goals => throw _privateConstructorUsedError;
  List<Touchpoint>? get touchpoints => throw _privateConstructorUsedError;
  List<UsedTool>? get usedTools => throw _privateConstructorUsedError;
  bool? get newsletterOptIn => throw _privateConstructorUsedError;
  List<NetWorthPoint> get netWorthHistory => throw _privateConstructorUsedError;
  List<Event> get events => throw _privateConstructorUsedError;
  List<Task> get tasks => throw _privateConstructorUsedError;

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
    DateTime? dateOfBirth,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<UsedTool>? usedTools,
    bool? newsletterOptIn,
    List<NetWorthPoint> netWorthHistory,
    List<Event> events,
    List<Task> tasks,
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
    Object? dateOfBirth = freezed,
    Object? goals = freezed,
    Object? touchpoints = freezed,
    Object? usedTools = freezed,
    Object? newsletterOptIn = freezed,
    Object? netWorthHistory = null,
    Object? events = null,
    Object? tasks = null,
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
            dateOfBirth: freezed == dateOfBirth
                ? _value.dateOfBirth
                : dateOfBirth // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            goals: freezed == goals
                ? _value.goals
                : goals // ignore: cast_nullable_to_non_nullable
                      as List<Goal>?,
            touchpoints: freezed == touchpoints
                ? _value.touchpoints
                : touchpoints // ignore: cast_nullable_to_non_nullable
                      as List<Touchpoint>?,
            usedTools: freezed == usedTools
                ? _value.usedTools
                : usedTools // ignore: cast_nullable_to_non_nullable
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
    DateTime? dateOfBirth,
    List<Goal>? goals,
    List<Touchpoint>? touchpoints,
    List<UsedTool>? usedTools,
    bool? newsletterOptIn,
    List<NetWorthPoint> netWorthHistory,
    List<Event> events,
    List<Task> tasks,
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
    Object? dateOfBirth = freezed,
    Object? goals = freezed,
    Object? touchpoints = freezed,
    Object? usedTools = freezed,
    Object? newsletterOptIn = freezed,
    Object? netWorthHistory = null,
    Object? events = null,
    Object? tasks = null,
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
        dateOfBirth: freezed == dateOfBirth
            ? _value.dateOfBirth
            : dateOfBirth // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        goals: freezed == goals
            ? _value._goals
            : goals // ignore: cast_nullable_to_non_nullable
                  as List<Goal>?,
        touchpoints: freezed == touchpoints
            ? _value._touchpoints
            : touchpoints // ignore: cast_nullable_to_non_nullable
                  as List<Touchpoint>?,
        usedTools: freezed == usedTools
            ? _value._usedTools
            : usedTools // ignore: cast_nullable_to_non_nullable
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
    this.dateOfBirth,
    final List<Goal>? goals,
    final List<Touchpoint>? touchpoints,
    final List<UsedTool>? usedTools,
    this.newsletterOptIn,
    required final List<NetWorthPoint> netWorthHistory,
    required final List<Event> events,
    required final List<Task> tasks,
  }) : _insurances = insurances,
       _goals = goals,
       _touchpoints = touchpoints,
       _usedTools = usedTools,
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
  final DateTime? dateOfBirth;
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

  final List<UsedTool>? _usedTools;
  @override
  List<UsedTool>? get usedTools {
    final value = _usedTools;
    if (value == null) return null;
    if (_usedTools is EqualUnmodifiableListView) return _usedTools;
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

  @override
  String toString() {
    return 'Client(id: $id, name: $name, age: $age, riskProfile: $riskProfile, area: $area, source: $source, sourcedBy: $sourcedBy, hlv: $hlv, mediclaimNeed: $mediclaimNeed, aadhaarNumber: $aadhaarNumber, panNumber: $panNumber, dematAccountNumber: $dematAccountNumber, sipAmount: $sipAmount, aum: $aum, insurances: $insurances, email: $email, phone: $phone, address: $address, dateOfBirth: $dateOfBirth, goals: $goals, touchpoints: $touchpoints, usedTools: $usedTools, newsletterOptIn: $newsletterOptIn, netWorthHistory: $netWorthHistory, events: $events, tasks: $tasks)';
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
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            const DeepCollectionEquality().equals(other._goals, _goals) &&
            const DeepCollectionEquality().equals(
              other._touchpoints,
              _touchpoints,
            ) &&
            const DeepCollectionEquality().equals(
              other._usedTools,
              _usedTools,
            ) &&
            (identical(other.newsletterOptIn, newsletterOptIn) ||
                other.newsletterOptIn == newsletterOptIn) &&
            const DeepCollectionEquality().equals(
              other._netWorthHistory,
              _netWorthHistory,
            ) &&
            const DeepCollectionEquality().equals(other._events, _events) &&
            const DeepCollectionEquality().equals(other._tasks, _tasks));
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
    dateOfBirth,
    const DeepCollectionEquality().hash(_goals),
    const DeepCollectionEquality().hash(_touchpoints),
    const DeepCollectionEquality().hash(_usedTools),
    newsletterOptIn,
    const DeepCollectionEquality().hash(_netWorthHistory),
    const DeepCollectionEquality().hash(_events),
    const DeepCollectionEquality().hash(_tasks),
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
    final DateTime? dateOfBirth,
    final List<Goal>? goals,
    final List<Touchpoint>? touchpoints,
    final List<UsedTool>? usedTools,
    final bool? newsletterOptIn,
    required final List<NetWorthPoint> netWorthHistory,
    required final List<Event> events,
    required final List<Task> tasks,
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
  DateTime? get dateOfBirth;
  @override
  List<Goal>? get goals;
  @override
  List<Touchpoint>? get touchpoints;
  @override
  List<UsedTool>? get usedTools;
  @override
  bool? get newsletterOptIn;
  @override
  List<NetWorthPoint> get netWorthHistory;
  @override
  List<Event> get events;
  @override
  List<Task> get tasks;

  /// Create a copy of Client
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClientImplCopyWith<_$ClientImpl> get copyWith =>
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
  });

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
  String toString() {
    return 'Task(id: $id, title: $title, dueDate: $dueDate, status: $status, clientName: $clientName, amount: $amount, remark: $remark, closingDate: $closingDate, businessOpportunity: $businessOpportunity, priority: $priority)';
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
                other.priority == priority));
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

  /// Create a copy of Task
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TaskImplCopyWith<_$TaskImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Insurance _$InsuranceFromJson(Map<String, dynamic> json) {
  return _Insurance.fromJson(json);
}

/// @nodoc
mixin _$Insurance {
  String get id => throw _privateConstructorUsedError;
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
    return 'Insurance(id: $id, type: $type, policyNumber: $policyNumber, premium: $premium, premiumFrequency: $premiumFrequency, startDate: $startDate, endDate: $endDate, sumAssured: $sumAssured, company: $company, nominee: $nominee)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InsuranceImpl &&
            (identical(other.id, id) || other.id == id) &&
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
  String get name => throw _privateConstructorUsedError;
  GoalType get type => throw _privateConstructorUsedError;
  DateTime get targetDate => throw _privateConstructorUsedError;
  double get targetAmount => throw _privateConstructorUsedError;
  double? get currentAmount => throw _privateConstructorUsedError;
  String? get notes =>
      throw _privateConstructorUsedError; // Optional milestones for education goals (e.g., 10th, 12th, college, post-grad)
  List<GoalMilestone>? get milestones => throw _privateConstructorUsedError;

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
    String name,
    GoalType type,
    DateTime targetDate,
    double targetAmount,
    double? currentAmount,
    String? notes,
    List<GoalMilestone>? milestones,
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
    Object? name = null,
    Object? type = null,
    Object? targetDate = null,
    Object? targetAmount = null,
    Object? currentAmount = freezed,
    Object? notes = freezed,
    Object? milestones = freezed,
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
    String name,
    GoalType type,
    DateTime targetDate,
    double targetAmount,
    double? currentAmount,
    String? notes,
    List<GoalMilestone>? milestones,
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
    Object? name = null,
    Object? type = null,
    Object? targetDate = null,
    Object? targetAmount = null,
    Object? currentAmount = freezed,
    Object? notes = freezed,
    Object? milestones = freezed,
  }) {
    return _then(
      _$GoalImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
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
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$GoalImpl implements _Goal {
  const _$GoalImpl({
    required this.id,
    required this.name,
    required this.type,
    required this.targetDate,
    required this.targetAmount,
    this.currentAmount,
    this.notes,
    final List<GoalMilestone>? milestones,
  }) : _milestones = milestones;

  factory _$GoalImpl.fromJson(Map<String, dynamic> json) =>
      _$$GoalImplFromJson(json);

  @override
  final String id;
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

  @override
  String toString() {
    return 'Goal(id: $id, name: $name, type: $type, targetDate: $targetDate, targetAmount: $targetAmount, currentAmount: $currentAmount, notes: $notes, milestones: $milestones)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalImpl &&
            (identical(other.id, id) || other.id == id) &&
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
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    name,
    type,
    targetDate,
    targetAmount,
    currentAmount,
    notes,
    const DeepCollectionEquality().hash(_milestones),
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
    required final String name,
    required final GoalType type,
    required final DateTime targetDate,
    required final double targetAmount,
    final double? currentAmount,
    final String? notes,
    final List<GoalMilestone>? milestones,
  }) = _$GoalImpl;

  factory _Goal.fromJson(Map<String, dynamic> json) = _$GoalImpl.fromJson;

  @override
  String get id;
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
  List<GoalMilestone>? get milestones;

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

Touchpoint _$TouchpointFromJson(Map<String, dynamic> json) {
  return _Touchpoint.fromJson(json);
}

/// @nodoc
mixin _$Touchpoint {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime get date => throw _privateConstructorUsedError;
  TouchpointType get type => throw _privateConstructorUsedError;
  String? get notes => throw _privateConstructorUsedError;
  TouchpointStatus? get status => throw _privateConstructorUsedError;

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
    String title,
    DateTime date,
    TouchpointType type,
    String? notes,
    TouchpointStatus? status,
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
    Object? title = null,
    Object? date = null,
    Object? type = null,
    Object? notes = freezed,
    Object? status = freezed,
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
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as TouchpointType,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: freezed == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as TouchpointStatus?,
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
    String title,
    DateTime date,
    TouchpointType type,
    String? notes,
    TouchpointStatus? status,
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
    Object? title = null,
    Object? date = null,
    Object? type = null,
    Object? notes = freezed,
    Object? status = freezed,
  }) {
    return _then(
      _$TouchpointImpl(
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
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as TouchpointType,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: freezed == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as TouchpointStatus?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$TouchpointImpl implements _Touchpoint {
  const _$TouchpointImpl({
    required this.id,
    required this.title,
    required this.date,
    required this.type,
    this.notes,
    this.status,
  });

  factory _$TouchpointImpl.fromJson(Map<String, dynamic> json) =>
      _$$TouchpointImplFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  final DateTime date;
  @override
  final TouchpointType type;
  @override
  final String? notes;
  @override
  final TouchpointStatus? status;

  @override
  String toString() {
    return 'Touchpoint(id: $id, title: $title, date: $date, type: $type, notes: $notes, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TouchpointImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, title, date, type, notes, status);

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
    required final String title,
    required final DateTime date,
    required final TouchpointType type,
    final String? notes,
    final TouchpointStatus? status,
  }) = _$TouchpointImpl;

  factory _Touchpoint.fromJson(Map<String, dynamic> json) =
      _$TouchpointImpl.fromJson;

  @override
  String get id;
  @override
  String get title;
  @override
  DateTime get date;
  @override
  TouchpointType get type;
  @override
  String? get notes;
  @override
  TouchpointStatus? get status;

  /// Create a copy of Touchpoint
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TouchpointImplCopyWith<_$TouchpointImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

UsedTool _$UsedToolFromJson(Map<String, dynamic> json) {
  return _UsedTool.fromJson(json);
}

/// @nodoc
mixin _$UsedTool {
  String get id => throw _privateConstructorUsedError;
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
    return 'UsedTool(id: $id, type: $type, date: $date, notes: $notes, results: $results)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UsedToolImpl &&
            (identical(other.id, id) || other.id == id) &&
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
  String? get notes => throw _privateConstructorUsedError;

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
  });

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

  @override
  String toString() {
    return 'NCA(id: $id, clientId: $clientId, date: $date, amount: $amount, month: $month, process: $process, productType: $productType, taskType: $taskType, taskDescription: $taskDescription, taskMedium: $taskMedium, remark: $remark, closingDate: $closingDate, dueDate: $dueDate, turnaroundTime: $turnaroundTime, product: $product, notes: $notes)';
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
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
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
  );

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
  String? get notes;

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
  String? get notes => throw _privateConstructorUsedError;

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
  });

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

  @override
  String toString() {
    return 'EBU(id: $id, clientId: $clientId, date: $date, amount: $amount, month: $month, process: $process, taskMedium: $taskMedium, taskSubType: $taskSubType, taskType: $taskType, taskDescription: $taskDescription, remark: $remark, closingDate: $closingDate, dueDate: $dueDate, businessOpportunityOpened: $businessOpportunityOpened, businessOpportunityType: $businessOpportunityType, status: $status, product: $product, notes: $notes)';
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
            (identical(other.notes, notes) || other.notes == notes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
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
  );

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
  String? get notes;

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
