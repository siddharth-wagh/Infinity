// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fund_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

FundMaster _$FundMasterFromJson(Map<String, dynamic> json) {
  return _FundMaster.fromJson(json);
}

/// @nodoc
mixin _$FundMaster {
  String get schemeCode => throw _privateConstructorUsedError;
  String get schemeName => throw _privateConstructorUsedError;
  String get amcName => throw _privateConstructorUsedError;
  String? get category => throw _privateConstructorUsedError;
  String? get subCategory => throw _privateConstructorUsedError;
  @JsonKey(name: 'fund_type')
  String? get fundType => throw _privateConstructorUsedError;
  @JsonKey(name: 'launch_date')
  DateTime? get launchDate => throw _privateConstructorUsedError;
  String? get isin => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;
  @JsonKey(name: 'closure_date')
  DateTime? get closureDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this FundMaster to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundMaster
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundMasterCopyWith<FundMaster> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundMasterCopyWith<$Res> {
  factory $FundMasterCopyWith(
    FundMaster value,
    $Res Function(FundMaster) then,
  ) = _$FundMasterCopyWithImpl<$Res, FundMaster>;
  @useResult
  $Res call({
    String schemeCode,
    String schemeName,
    String amcName,
    String? category,
    String? subCategory,
    @JsonKey(name: 'fund_type') String? fundType,
    @JsonKey(name: 'launch_date') DateTime? launchDate,
    String? isin,
    @JsonKey(name: 'is_active') bool isActive,
    @JsonKey(name: 'closure_date') DateTime? closureDate,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$FundMasterCopyWithImpl<$Res, $Val extends FundMaster>
    implements $FundMasterCopyWith<$Res> {
  _$FundMasterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundMaster
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? schemeName = null,
    Object? amcName = null,
    Object? category = freezed,
    Object? subCategory = freezed,
    Object? fundType = freezed,
    Object? launchDate = freezed,
    Object? isin = freezed,
    Object? isActive = null,
    Object? closureDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            schemeName: null == schemeName
                ? _value.schemeName
                : schemeName // ignore: cast_nullable_to_non_nullable
                      as String,
            amcName: null == amcName
                ? _value.amcName
                : amcName // ignore: cast_nullable_to_non_nullable
                      as String,
            category: freezed == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String?,
            subCategory: freezed == subCategory
                ? _value.subCategory
                : subCategory // ignore: cast_nullable_to_non_nullable
                      as String?,
            fundType: freezed == fundType
                ? _value.fundType
                : fundType // ignore: cast_nullable_to_non_nullable
                      as String?,
            launchDate: freezed == launchDate
                ? _value.launchDate
                : launchDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            isin: freezed == isin
                ? _value.isin
                : isin // ignore: cast_nullable_to_non_nullable
                      as String?,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
            closureDate: freezed == closureDate
                ? _value.closureDate
                : closureDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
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
abstract class _$$FundMasterImplCopyWith<$Res>
    implements $FundMasterCopyWith<$Res> {
  factory _$$FundMasterImplCopyWith(
    _$FundMasterImpl value,
    $Res Function(_$FundMasterImpl) then,
  ) = __$$FundMasterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String schemeCode,
    String schemeName,
    String amcName,
    String? category,
    String? subCategory,
    @JsonKey(name: 'fund_type') String? fundType,
    @JsonKey(name: 'launch_date') DateTime? launchDate,
    String? isin,
    @JsonKey(name: 'is_active') bool isActive,
    @JsonKey(name: 'closure_date') DateTime? closureDate,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$FundMasterImplCopyWithImpl<$Res>
    extends _$FundMasterCopyWithImpl<$Res, _$FundMasterImpl>
    implements _$$FundMasterImplCopyWith<$Res> {
  __$$FundMasterImplCopyWithImpl(
    _$FundMasterImpl _value,
    $Res Function(_$FundMasterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundMaster
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? schemeName = null,
    Object? amcName = null,
    Object? category = freezed,
    Object? subCategory = freezed,
    Object? fundType = freezed,
    Object? launchDate = freezed,
    Object? isin = freezed,
    Object? isActive = null,
    Object? closureDate = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$FundMasterImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        schemeName: null == schemeName
            ? _value.schemeName
            : schemeName // ignore: cast_nullable_to_non_nullable
                  as String,
        amcName: null == amcName
            ? _value.amcName
            : amcName // ignore: cast_nullable_to_non_nullable
                  as String,
        category: freezed == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String?,
        subCategory: freezed == subCategory
            ? _value.subCategory
            : subCategory // ignore: cast_nullable_to_non_nullable
                  as String?,
        fundType: freezed == fundType
            ? _value.fundType
            : fundType // ignore: cast_nullable_to_non_nullable
                  as String?,
        launchDate: freezed == launchDate
            ? _value.launchDate
            : launchDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        isin: freezed == isin
            ? _value.isin
            : isin // ignore: cast_nullable_to_non_nullable
                  as String?,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
        closureDate: freezed == closureDate
            ? _value.closureDate
            : closureDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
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
class _$FundMasterImpl implements _FundMaster {
  const _$FundMasterImpl({
    required this.schemeCode,
    required this.schemeName,
    required this.amcName,
    this.category,
    this.subCategory,
    @JsonKey(name: 'fund_type') this.fundType,
    @JsonKey(name: 'launch_date') this.launchDate,
    this.isin,
    @JsonKey(name: 'is_active') this.isActive = true,
    @JsonKey(name: 'closure_date') this.closureDate,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$FundMasterImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundMasterImplFromJson(json);

  @override
  final String schemeCode;
  @override
  final String schemeName;
  @override
  final String amcName;
  @override
  final String? category;
  @override
  final String? subCategory;
  @override
  @JsonKey(name: 'fund_type')
  final String? fundType;
  @override
  @JsonKey(name: 'launch_date')
  final DateTime? launchDate;
  @override
  final String? isin;
  @override
  @JsonKey(name: 'is_active')
  final bool isActive;
  @override
  @JsonKey(name: 'closure_date')
  final DateTime? closureDate;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'FundMaster(schemeCode: $schemeCode, schemeName: $schemeName, amcName: $amcName, category: $category, subCategory: $subCategory, fundType: $fundType, launchDate: $launchDate, isin: $isin, isActive: $isActive, closureDate: $closureDate, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundMasterImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.schemeName, schemeName) ||
                other.schemeName == schemeName) &&
            (identical(other.amcName, amcName) || other.amcName == amcName) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.subCategory, subCategory) ||
                other.subCategory == subCategory) &&
            (identical(other.fundType, fundType) ||
                other.fundType == fundType) &&
            (identical(other.launchDate, launchDate) ||
                other.launchDate == launchDate) &&
            (identical(other.isin, isin) || other.isin == isin) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.closureDate, closureDate) ||
                other.closureDate == closureDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    schemeName,
    amcName,
    category,
    subCategory,
    fundType,
    launchDate,
    isin,
    isActive,
    closureDate,
    createdAt,
    updatedAt,
  );

  /// Create a copy of FundMaster
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundMasterImplCopyWith<_$FundMasterImpl> get copyWith =>
      __$$FundMasterImplCopyWithImpl<_$FundMasterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundMasterImplToJson(this);
  }
}

abstract class _FundMaster implements FundMaster {
  const factory _FundMaster({
    required final String schemeCode,
    required final String schemeName,
    required final String amcName,
    final String? category,
    final String? subCategory,
    @JsonKey(name: 'fund_type') final String? fundType,
    @JsonKey(name: 'launch_date') final DateTime? launchDate,
    final String? isin,
    @JsonKey(name: 'is_active') final bool isActive,
    @JsonKey(name: 'closure_date') final DateTime? closureDate,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$FundMasterImpl;

  factory _FundMaster.fromJson(Map<String, dynamic> json) =
      _$FundMasterImpl.fromJson;

  @override
  String get schemeCode;
  @override
  String get schemeName;
  @override
  String get amcName;
  @override
  String? get category;
  @override
  String? get subCategory;
  @override
  @JsonKey(name: 'fund_type')
  String? get fundType;
  @override
  @JsonKey(name: 'launch_date')
  DateTime? get launchDate;
  @override
  String? get isin;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;
  @override
  @JsonKey(name: 'closure_date')
  DateTime? get closureDate;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of FundMaster
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundMasterImplCopyWith<_$FundMasterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

NavHistory _$NavHistoryFromJson(Map<String, dynamic> json) {
  return _NavHistory.fromJson(json);
}

/// @nodoc
mixin _$NavHistory {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'nav_date')
  DateTime get navDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'nav_value')
  double get navValue => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this NavHistory to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of NavHistory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $NavHistoryCopyWith<NavHistory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $NavHistoryCopyWith<$Res> {
  factory $NavHistoryCopyWith(
    NavHistory value,
    $Res Function(NavHistory) then,
  ) = _$NavHistoryCopyWithImpl<$Res, NavHistory>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'nav_date') DateTime navDate,
    @JsonKey(name: 'nav_value') double navValue,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$NavHistoryCopyWithImpl<$Res, $Val extends NavHistory>
    implements $NavHistoryCopyWith<$Res> {
  _$NavHistoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of NavHistory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? navDate = null,
    Object? navValue = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            navDate: null == navDate
                ? _value.navDate
                : navDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            navValue: null == navValue
                ? _value.navValue
                : navValue // ignore: cast_nullable_to_non_nullable
                      as double,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NavHistoryImplCopyWith<$Res>
    implements $NavHistoryCopyWith<$Res> {
  factory _$$NavHistoryImplCopyWith(
    _$NavHistoryImpl value,
    $Res Function(_$NavHistoryImpl) then,
  ) = __$$NavHistoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'nav_date') DateTime navDate,
    @JsonKey(name: 'nav_value') double navValue,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$NavHistoryImplCopyWithImpl<$Res>
    extends _$NavHistoryCopyWithImpl<$Res, _$NavHistoryImpl>
    implements _$$NavHistoryImplCopyWith<$Res> {
  __$$NavHistoryImplCopyWithImpl(
    _$NavHistoryImpl _value,
    $Res Function(_$NavHistoryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of NavHistory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? navDate = null,
    Object? navValue = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$NavHistoryImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        navDate: null == navDate
            ? _value.navDate
            : navDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        navValue: null == navValue
            ? _value.navValue
            : navValue // ignore: cast_nullable_to_non_nullable
                  as double,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$NavHistoryImpl implements _NavHistory {
  const _$NavHistoryImpl({
    required this.id,
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'nav_date') required this.navDate,
    @JsonKey(name: 'nav_value') required this.navValue,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$NavHistoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$NavHistoryImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'nav_date')
  final DateTime navDate;
  @override
  @JsonKey(name: 'nav_value')
  final double navValue;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'NavHistory(id: $id, schemeCode: $schemeCode, navDate: $navDate, navValue: $navValue, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NavHistoryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.navDate, navDate) || other.navDate == navDate) &&
            (identical(other.navValue, navValue) ||
                other.navValue == navValue) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, schemeCode, navDate, navValue, createdAt);

  /// Create a copy of NavHistory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NavHistoryImplCopyWith<_$NavHistoryImpl> get copyWith =>
      __$$NavHistoryImplCopyWithImpl<_$NavHistoryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$NavHistoryImplToJson(this);
  }
}

abstract class _NavHistory implements NavHistory {
  const factory _NavHistory({
    required final int id,
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'nav_date') required final DateTime navDate,
    @JsonKey(name: 'nav_value') required final double navValue,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$NavHistoryImpl;

  factory _NavHistory.fromJson(Map<String, dynamic> json) =
      _$NavHistoryImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'nav_date')
  DateTime get navDate;
  @override
  @JsonKey(name: 'nav_value')
  double get navValue;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of NavHistory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NavHistoryImplCopyWith<_$NavHistoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundPerformance _$FundPerformanceFromJson(Map<String, dynamic> json) {
  return _FundPerformance.fromJson(json);
}

/// @nodoc
mixin _$FundPerformance {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_1m')
  double? get return1m => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_3m')
  double? get return3m => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_6m')
  double? get return6m => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_1y')
  double? get return1y => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_3y')
  double? get return3y => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_5y')
  double? get return5y => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_10y')
  double? get return10y => throw _privateConstructorUsedError;
  @JsonKey(name: 'return_since_inception')
  double? get returnSinceInception => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this FundPerformance to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundPerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundPerformanceCopyWith<FundPerformance> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundPerformanceCopyWith<$Res> {
  factory $FundPerformanceCopyWith(
    FundPerformance value,
    $Res Function(FundPerformance) then,
  ) = _$FundPerformanceCopyWithImpl<$Res, FundPerformance>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'return_1m') double? return1m,
    @JsonKey(name: 'return_3m') double? return3m,
    @JsonKey(name: 'return_6m') double? return6m,
    @JsonKey(name: 'return_1y') double? return1y,
    @JsonKey(name: 'return_3y') double? return3y,
    @JsonKey(name: 'return_5y') double? return5y,
    @JsonKey(name: 'return_10y') double? return10y,
    @JsonKey(name: 'return_since_inception') double? returnSinceInception,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$FundPerformanceCopyWithImpl<$Res, $Val extends FundPerformance>
    implements $FundPerformanceCopyWith<$Res> {
  _$FundPerformanceCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundPerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? return1m = freezed,
    Object? return3m = freezed,
    Object? return6m = freezed,
    Object? return1y = freezed,
    Object? return3y = freezed,
    Object? return5y = freezed,
    Object? return10y = freezed,
    Object? returnSinceInception = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            return1m: freezed == return1m
                ? _value.return1m
                : return1m // ignore: cast_nullable_to_non_nullable
                      as double?,
            return3m: freezed == return3m
                ? _value.return3m
                : return3m // ignore: cast_nullable_to_non_nullable
                      as double?,
            return6m: freezed == return6m
                ? _value.return6m
                : return6m // ignore: cast_nullable_to_non_nullable
                      as double?,
            return1y: freezed == return1y
                ? _value.return1y
                : return1y // ignore: cast_nullable_to_non_nullable
                      as double?,
            return3y: freezed == return3y
                ? _value.return3y
                : return3y // ignore: cast_nullable_to_non_nullable
                      as double?,
            return5y: freezed == return5y
                ? _value.return5y
                : return5y // ignore: cast_nullable_to_non_nullable
                      as double?,
            return10y: freezed == return10y
                ? _value.return10y
                : return10y // ignore: cast_nullable_to_non_nullable
                      as double?,
            returnSinceInception: freezed == returnSinceInception
                ? _value.returnSinceInception
                : returnSinceInception // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$FundPerformanceImplCopyWith<$Res>
    implements $FundPerformanceCopyWith<$Res> {
  factory _$$FundPerformanceImplCopyWith(
    _$FundPerformanceImpl value,
    $Res Function(_$FundPerformanceImpl) then,
  ) = __$$FundPerformanceImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'return_1m') double? return1m,
    @JsonKey(name: 'return_3m') double? return3m,
    @JsonKey(name: 'return_6m') double? return6m,
    @JsonKey(name: 'return_1y') double? return1y,
    @JsonKey(name: 'return_3y') double? return3y,
    @JsonKey(name: 'return_5y') double? return5y,
    @JsonKey(name: 'return_10y') double? return10y,
    @JsonKey(name: 'return_since_inception') double? returnSinceInception,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$FundPerformanceImplCopyWithImpl<$Res>
    extends _$FundPerformanceCopyWithImpl<$Res, _$FundPerformanceImpl>
    implements _$$FundPerformanceImplCopyWith<$Res> {
  __$$FundPerformanceImplCopyWithImpl(
    _$FundPerformanceImpl _value,
    $Res Function(_$FundPerformanceImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundPerformance
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? return1m = freezed,
    Object? return3m = freezed,
    Object? return6m = freezed,
    Object? return1y = freezed,
    Object? return3y = freezed,
    Object? return5y = freezed,
    Object? return10y = freezed,
    Object? returnSinceInception = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$FundPerformanceImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        return1m: freezed == return1m
            ? _value.return1m
            : return1m // ignore: cast_nullable_to_non_nullable
                  as double?,
        return3m: freezed == return3m
            ? _value.return3m
            : return3m // ignore: cast_nullable_to_non_nullable
                  as double?,
        return6m: freezed == return6m
            ? _value.return6m
            : return6m // ignore: cast_nullable_to_non_nullable
                  as double?,
        return1y: freezed == return1y
            ? _value.return1y
            : return1y // ignore: cast_nullable_to_non_nullable
                  as double?,
        return3y: freezed == return3y
            ? _value.return3y
            : return3y // ignore: cast_nullable_to_non_nullable
                  as double?,
        return5y: freezed == return5y
            ? _value.return5y
            : return5y // ignore: cast_nullable_to_non_nullable
                  as double?,
        return10y: freezed == return10y
            ? _value.return10y
            : return10y // ignore: cast_nullable_to_non_nullable
                  as double?,
        returnSinceInception: freezed == returnSinceInception
            ? _value.returnSinceInception
            : returnSinceInception // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$FundPerformanceImpl implements _FundPerformance {
  const _$FundPerformanceImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    @JsonKey(name: 'return_1m') this.return1m,
    @JsonKey(name: 'return_3m') this.return3m,
    @JsonKey(name: 'return_6m') this.return6m,
    @JsonKey(name: 'return_1y') this.return1y,
    @JsonKey(name: 'return_3y') this.return3y,
    @JsonKey(name: 'return_5y') this.return5y,
    @JsonKey(name: 'return_10y') this.return10y,
    @JsonKey(name: 'return_since_inception') this.returnSinceInception,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$FundPerformanceImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundPerformanceImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  @JsonKey(name: 'return_1m')
  final double? return1m;
  @override
  @JsonKey(name: 'return_3m')
  final double? return3m;
  @override
  @JsonKey(name: 'return_6m')
  final double? return6m;
  @override
  @JsonKey(name: 'return_1y')
  final double? return1y;
  @override
  @JsonKey(name: 'return_3y')
  final double? return3y;
  @override
  @JsonKey(name: 'return_5y')
  final double? return5y;
  @override
  @JsonKey(name: 'return_10y')
  final double? return10y;
  @override
  @JsonKey(name: 'return_since_inception')
  final double? returnSinceInception;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'FundPerformance(schemeCode: $schemeCode, asOfDate: $asOfDate, return1m: $return1m, return3m: $return3m, return6m: $return6m, return1y: $return1y, return3y: $return3y, return5y: $return5y, return10y: $return10y, returnSinceInception: $returnSinceInception, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundPerformanceImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.return1m, return1m) ||
                other.return1m == return1m) &&
            (identical(other.return3m, return3m) ||
                other.return3m == return3m) &&
            (identical(other.return6m, return6m) ||
                other.return6m == return6m) &&
            (identical(other.return1y, return1y) ||
                other.return1y == return1y) &&
            (identical(other.return3y, return3y) ||
                other.return3y == return3y) &&
            (identical(other.return5y, return5y) ||
                other.return5y == return5y) &&
            (identical(other.return10y, return10y) ||
                other.return10y == return10y) &&
            (identical(other.returnSinceInception, returnSinceInception) ||
                other.returnSinceInception == returnSinceInception) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    asOfDate,
    return1m,
    return3m,
    return6m,
    return1y,
    return3y,
    return5y,
    return10y,
    returnSinceInception,
    createdAt,
    updatedAt,
  );

  /// Create a copy of FundPerformance
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundPerformanceImplCopyWith<_$FundPerformanceImpl> get copyWith =>
      __$$FundPerformanceImplCopyWithImpl<_$FundPerformanceImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$FundPerformanceImplToJson(this);
  }
}

abstract class _FundPerformance implements FundPerformance {
  const factory _FundPerformance({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    @JsonKey(name: 'return_1m') final double? return1m,
    @JsonKey(name: 'return_3m') final double? return3m,
    @JsonKey(name: 'return_6m') final double? return6m,
    @JsonKey(name: 'return_1y') final double? return1y,
    @JsonKey(name: 'return_3y') final double? return3y,
    @JsonKey(name: 'return_5y') final double? return5y,
    @JsonKey(name: 'return_10y') final double? return10y,
    @JsonKey(name: 'return_since_inception') final double? returnSinceInception,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$FundPerformanceImpl;

  factory _FundPerformance.fromJson(Map<String, dynamic> json) =
      _$FundPerformanceImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  @JsonKey(name: 'return_1m')
  double? get return1m;
  @override
  @JsonKey(name: 'return_3m')
  double? get return3m;
  @override
  @JsonKey(name: 'return_6m')
  double? get return6m;
  @override
  @JsonKey(name: 'return_1y')
  double? get return1y;
  @override
  @JsonKey(name: 'return_3y')
  double? get return3y;
  @override
  @JsonKey(name: 'return_5y')
  double? get return5y;
  @override
  @JsonKey(name: 'return_10y')
  double? get return10y;
  @override
  @JsonKey(name: 'return_since_inception')
  double? get returnSinceInception;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of FundPerformance
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundPerformanceImplCopyWith<_$FundPerformanceImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundMetrics _$FundMetricsFromJson(Map<String, dynamic> json) {
  return _FundMetrics.fromJson(json);
}

/// @nodoc
mixin _$FundMetrics {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  double? get aum => throw _privateConstructorUsedError; // in Crores
  @JsonKey(name: 'expense_ratio')
  double? get expenseRatio => throw _privateConstructorUsedError;
  @JsonKey(name: 'exit_load')
  String? get exitLoad => throw _privateConstructorUsedError;
  @JsonKey(name: 'minimum_investment')
  double? get minimumInvestment => throw _privateConstructorUsedError;
  @JsonKey(name: 'minimum_sip')
  double? get minimumSip => throw _privateConstructorUsedError;
  @JsonKey(name: 'sharpe_ratio')
  double? get sharpeRatio => throw _privateConstructorUsedError;
  @JsonKey(name: 'sortino_ratio')
  double? get sortinoRatio => throw _privateConstructorUsedError;
  @JsonKey(name: 'standard_deviation')
  double? get standardDeviation => throw _privateConstructorUsedError;
  double? get beta => throw _privateConstructorUsedError;
  double? get alpha => throw _privateConstructorUsedError;
  @JsonKey(name: 'r_squared')
  double? get rSquared => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this FundMetrics to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundMetricsCopyWith<FundMetrics> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundMetricsCopyWith<$Res> {
  factory $FundMetricsCopyWith(
    FundMetrics value,
    $Res Function(FundMetrics) then,
  ) = _$FundMetricsCopyWithImpl<$Res, FundMetrics>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    double? aum,
    @JsonKey(name: 'expense_ratio') double? expenseRatio,
    @JsonKey(name: 'exit_load') String? exitLoad,
    @JsonKey(name: 'minimum_investment') double? minimumInvestment,
    @JsonKey(name: 'minimum_sip') double? minimumSip,
    @JsonKey(name: 'sharpe_ratio') double? sharpeRatio,
    @JsonKey(name: 'sortino_ratio') double? sortinoRatio,
    @JsonKey(name: 'standard_deviation') double? standardDeviation,
    double? beta,
    double? alpha,
    @JsonKey(name: 'r_squared') double? rSquared,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$FundMetricsCopyWithImpl<$Res, $Val extends FundMetrics>
    implements $FundMetricsCopyWith<$Res> {
  _$FundMetricsCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? aum = freezed,
    Object? expenseRatio = freezed,
    Object? exitLoad = freezed,
    Object? minimumInvestment = freezed,
    Object? minimumSip = freezed,
    Object? sharpeRatio = freezed,
    Object? sortinoRatio = freezed,
    Object? standardDeviation = freezed,
    Object? beta = freezed,
    Object? alpha = freezed,
    Object? rSquared = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            aum: freezed == aum
                ? _value.aum
                : aum // ignore: cast_nullable_to_non_nullable
                      as double?,
            expenseRatio: freezed == expenseRatio
                ? _value.expenseRatio
                : expenseRatio // ignore: cast_nullable_to_non_nullable
                      as double?,
            exitLoad: freezed == exitLoad
                ? _value.exitLoad
                : exitLoad // ignore: cast_nullable_to_non_nullable
                      as String?,
            minimumInvestment: freezed == minimumInvestment
                ? _value.minimumInvestment
                : minimumInvestment // ignore: cast_nullable_to_non_nullable
                      as double?,
            minimumSip: freezed == minimumSip
                ? _value.minimumSip
                : minimumSip // ignore: cast_nullable_to_non_nullable
                      as double?,
            sharpeRatio: freezed == sharpeRatio
                ? _value.sharpeRatio
                : sharpeRatio // ignore: cast_nullable_to_non_nullable
                      as double?,
            sortinoRatio: freezed == sortinoRatio
                ? _value.sortinoRatio
                : sortinoRatio // ignore: cast_nullable_to_non_nullable
                      as double?,
            standardDeviation: freezed == standardDeviation
                ? _value.standardDeviation
                : standardDeviation // ignore: cast_nullable_to_non_nullable
                      as double?,
            beta: freezed == beta
                ? _value.beta
                : beta // ignore: cast_nullable_to_non_nullable
                      as double?,
            alpha: freezed == alpha
                ? _value.alpha
                : alpha // ignore: cast_nullable_to_non_nullable
                      as double?,
            rSquared: freezed == rSquared
                ? _value.rSquared
                : rSquared // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$FundMetricsImplCopyWith<$Res>
    implements $FundMetricsCopyWith<$Res> {
  factory _$$FundMetricsImplCopyWith(
    _$FundMetricsImpl value,
    $Res Function(_$FundMetricsImpl) then,
  ) = __$$FundMetricsImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    double? aum,
    @JsonKey(name: 'expense_ratio') double? expenseRatio,
    @JsonKey(name: 'exit_load') String? exitLoad,
    @JsonKey(name: 'minimum_investment') double? minimumInvestment,
    @JsonKey(name: 'minimum_sip') double? minimumSip,
    @JsonKey(name: 'sharpe_ratio') double? sharpeRatio,
    @JsonKey(name: 'sortino_ratio') double? sortinoRatio,
    @JsonKey(name: 'standard_deviation') double? standardDeviation,
    double? beta,
    double? alpha,
    @JsonKey(name: 'r_squared') double? rSquared,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$FundMetricsImplCopyWithImpl<$Res>
    extends _$FundMetricsCopyWithImpl<$Res, _$FundMetricsImpl>
    implements _$$FundMetricsImplCopyWith<$Res> {
  __$$FundMetricsImplCopyWithImpl(
    _$FundMetricsImpl _value,
    $Res Function(_$FundMetricsImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundMetrics
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? aum = freezed,
    Object? expenseRatio = freezed,
    Object? exitLoad = freezed,
    Object? minimumInvestment = freezed,
    Object? minimumSip = freezed,
    Object? sharpeRatio = freezed,
    Object? sortinoRatio = freezed,
    Object? standardDeviation = freezed,
    Object? beta = freezed,
    Object? alpha = freezed,
    Object? rSquared = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$FundMetricsImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        aum: freezed == aum
            ? _value.aum
            : aum // ignore: cast_nullable_to_non_nullable
                  as double?,
        expenseRatio: freezed == expenseRatio
            ? _value.expenseRatio
            : expenseRatio // ignore: cast_nullable_to_non_nullable
                  as double?,
        exitLoad: freezed == exitLoad
            ? _value.exitLoad
            : exitLoad // ignore: cast_nullable_to_non_nullable
                  as String?,
        minimumInvestment: freezed == minimumInvestment
            ? _value.minimumInvestment
            : minimumInvestment // ignore: cast_nullable_to_non_nullable
                  as double?,
        minimumSip: freezed == minimumSip
            ? _value.minimumSip
            : minimumSip // ignore: cast_nullable_to_non_nullable
                  as double?,
        sharpeRatio: freezed == sharpeRatio
            ? _value.sharpeRatio
            : sharpeRatio // ignore: cast_nullable_to_non_nullable
                  as double?,
        sortinoRatio: freezed == sortinoRatio
            ? _value.sortinoRatio
            : sortinoRatio // ignore: cast_nullable_to_non_nullable
                  as double?,
        standardDeviation: freezed == standardDeviation
            ? _value.standardDeviation
            : standardDeviation // ignore: cast_nullable_to_non_nullable
                  as double?,
        beta: freezed == beta
            ? _value.beta
            : beta // ignore: cast_nullable_to_non_nullable
                  as double?,
        alpha: freezed == alpha
            ? _value.alpha
            : alpha // ignore: cast_nullable_to_non_nullable
                  as double?,
        rSquared: freezed == rSquared
            ? _value.rSquared
            : rSquared // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$FundMetricsImpl implements _FundMetrics {
  const _$FundMetricsImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    this.aum,
    @JsonKey(name: 'expense_ratio') this.expenseRatio,
    @JsonKey(name: 'exit_load') this.exitLoad,
    @JsonKey(name: 'minimum_investment') this.minimumInvestment,
    @JsonKey(name: 'minimum_sip') this.minimumSip,
    @JsonKey(name: 'sharpe_ratio') this.sharpeRatio,
    @JsonKey(name: 'sortino_ratio') this.sortinoRatio,
    @JsonKey(name: 'standard_deviation') this.standardDeviation,
    this.beta,
    this.alpha,
    @JsonKey(name: 'r_squared') this.rSquared,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$FundMetricsImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundMetricsImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  final double? aum;
  // in Crores
  @override
  @JsonKey(name: 'expense_ratio')
  final double? expenseRatio;
  @override
  @JsonKey(name: 'exit_load')
  final String? exitLoad;
  @override
  @JsonKey(name: 'minimum_investment')
  final double? minimumInvestment;
  @override
  @JsonKey(name: 'minimum_sip')
  final double? minimumSip;
  @override
  @JsonKey(name: 'sharpe_ratio')
  final double? sharpeRatio;
  @override
  @JsonKey(name: 'sortino_ratio')
  final double? sortinoRatio;
  @override
  @JsonKey(name: 'standard_deviation')
  final double? standardDeviation;
  @override
  final double? beta;
  @override
  final double? alpha;
  @override
  @JsonKey(name: 'r_squared')
  final double? rSquared;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'FundMetrics(schemeCode: $schemeCode, asOfDate: $asOfDate, aum: $aum, expenseRatio: $expenseRatio, exitLoad: $exitLoad, minimumInvestment: $minimumInvestment, minimumSip: $minimumSip, sharpeRatio: $sharpeRatio, sortinoRatio: $sortinoRatio, standardDeviation: $standardDeviation, beta: $beta, alpha: $alpha, rSquared: $rSquared, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundMetricsImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.aum, aum) || other.aum == aum) &&
            (identical(other.expenseRatio, expenseRatio) ||
                other.expenseRatio == expenseRatio) &&
            (identical(other.exitLoad, exitLoad) ||
                other.exitLoad == exitLoad) &&
            (identical(other.minimumInvestment, minimumInvestment) ||
                other.minimumInvestment == minimumInvestment) &&
            (identical(other.minimumSip, minimumSip) ||
                other.minimumSip == minimumSip) &&
            (identical(other.sharpeRatio, sharpeRatio) ||
                other.sharpeRatio == sharpeRatio) &&
            (identical(other.sortinoRatio, sortinoRatio) ||
                other.sortinoRatio == sortinoRatio) &&
            (identical(other.standardDeviation, standardDeviation) ||
                other.standardDeviation == standardDeviation) &&
            (identical(other.beta, beta) || other.beta == beta) &&
            (identical(other.alpha, alpha) || other.alpha == alpha) &&
            (identical(other.rSquared, rSquared) ||
                other.rSquared == rSquared) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    asOfDate,
    aum,
    expenseRatio,
    exitLoad,
    minimumInvestment,
    minimumSip,
    sharpeRatio,
    sortinoRatio,
    standardDeviation,
    beta,
    alpha,
    rSquared,
    createdAt,
    updatedAt,
  );

  /// Create a copy of FundMetrics
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundMetricsImplCopyWith<_$FundMetricsImpl> get copyWith =>
      __$$FundMetricsImplCopyWithImpl<_$FundMetricsImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundMetricsImplToJson(this);
  }
}

abstract class _FundMetrics implements FundMetrics {
  const factory _FundMetrics({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    final double? aum,
    @JsonKey(name: 'expense_ratio') final double? expenseRatio,
    @JsonKey(name: 'exit_load') final String? exitLoad,
    @JsonKey(name: 'minimum_investment') final double? minimumInvestment,
    @JsonKey(name: 'minimum_sip') final double? minimumSip,
    @JsonKey(name: 'sharpe_ratio') final double? sharpeRatio,
    @JsonKey(name: 'sortino_ratio') final double? sortinoRatio,
    @JsonKey(name: 'standard_deviation') final double? standardDeviation,
    final double? beta,
    final double? alpha,
    @JsonKey(name: 'r_squared') final double? rSquared,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$FundMetricsImpl;

  factory _FundMetrics.fromJson(Map<String, dynamic> json) =
      _$FundMetricsImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  double? get aum; // in Crores
  @override
  @JsonKey(name: 'expense_ratio')
  double? get expenseRatio;
  @override
  @JsonKey(name: 'exit_load')
  String? get exitLoad;
  @override
  @JsonKey(name: 'minimum_investment')
  double? get minimumInvestment;
  @override
  @JsonKey(name: 'minimum_sip')
  double? get minimumSip;
  @override
  @JsonKey(name: 'sharpe_ratio')
  double? get sharpeRatio;
  @override
  @JsonKey(name: 'sortino_ratio')
  double? get sortinoRatio;
  @override
  @JsonKey(name: 'standard_deviation')
  double? get standardDeviation;
  @override
  double? get beta;
  @override
  double? get alpha;
  @override
  @JsonKey(name: 'r_squared')
  double? get rSquared;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of FundMetrics
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundMetricsImplCopyWith<_$FundMetricsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PortfolioHolding _$PortfolioHoldingFromJson(Map<String, dynamic> json) {
  return _PortfolioHolding.fromJson(json);
}

/// @nodoc
mixin _$PortfolioHolding {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'holding_type')
  String? get holdingType => throw _privateConstructorUsedError;
  @JsonKey(name: 'security_name')
  String get securityName => throw _privateConstructorUsedError;
  String? get isin => throw _privateConstructorUsedError;
  String? get sector => throw _privateConstructorUsedError;
  double get percentage => throw _privateConstructorUsedError;
  @JsonKey(name: 'market_value')
  double? get marketValue => throw _privateConstructorUsedError;
  double? get quantity => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this PortfolioHolding to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PortfolioHolding
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PortfolioHoldingCopyWith<PortfolioHolding> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PortfolioHoldingCopyWith<$Res> {
  factory $PortfolioHoldingCopyWith(
    PortfolioHolding value,
    $Res Function(PortfolioHolding) then,
  ) = _$PortfolioHoldingCopyWithImpl<$Res, PortfolioHolding>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'holding_type') String? holdingType,
    @JsonKey(name: 'security_name') String securityName,
    String? isin,
    String? sector,
    double percentage,
    @JsonKey(name: 'market_value') double? marketValue,
    double? quantity,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$PortfolioHoldingCopyWithImpl<$Res, $Val extends PortfolioHolding>
    implements $PortfolioHoldingCopyWith<$Res> {
  _$PortfolioHoldingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PortfolioHolding
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? holdingType = freezed,
    Object? securityName = null,
    Object? isin = freezed,
    Object? sector = freezed,
    Object? percentage = null,
    Object? marketValue = freezed,
    Object? quantity = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            holdingType: freezed == holdingType
                ? _value.holdingType
                : holdingType // ignore: cast_nullable_to_non_nullable
                      as String?,
            securityName: null == securityName
                ? _value.securityName
                : securityName // ignore: cast_nullable_to_non_nullable
                      as String,
            isin: freezed == isin
                ? _value.isin
                : isin // ignore: cast_nullable_to_non_nullable
                      as String?,
            sector: freezed == sector
                ? _value.sector
                : sector // ignore: cast_nullable_to_non_nullable
                      as String?,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as double,
            marketValue: freezed == marketValue
                ? _value.marketValue
                : marketValue // ignore: cast_nullable_to_non_nullable
                      as double?,
            quantity: freezed == quantity
                ? _value.quantity
                : quantity // ignore: cast_nullable_to_non_nullable
                      as double?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PortfolioHoldingImplCopyWith<$Res>
    implements $PortfolioHoldingCopyWith<$Res> {
  factory _$$PortfolioHoldingImplCopyWith(
    _$PortfolioHoldingImpl value,
    $Res Function(_$PortfolioHoldingImpl) then,
  ) = __$$PortfolioHoldingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'holding_type') String? holdingType,
    @JsonKey(name: 'security_name') String securityName,
    String? isin,
    String? sector,
    double percentage,
    @JsonKey(name: 'market_value') double? marketValue,
    double? quantity,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$PortfolioHoldingImplCopyWithImpl<$Res>
    extends _$PortfolioHoldingCopyWithImpl<$Res, _$PortfolioHoldingImpl>
    implements _$$PortfolioHoldingImplCopyWith<$Res> {
  __$$PortfolioHoldingImplCopyWithImpl(
    _$PortfolioHoldingImpl _value,
    $Res Function(_$PortfolioHoldingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PortfolioHolding
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? holdingType = freezed,
    Object? securityName = null,
    Object? isin = freezed,
    Object? sector = freezed,
    Object? percentage = null,
    Object? marketValue = freezed,
    Object? quantity = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$PortfolioHoldingImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        holdingType: freezed == holdingType
            ? _value.holdingType
            : holdingType // ignore: cast_nullable_to_non_nullable
                  as String?,
        securityName: null == securityName
            ? _value.securityName
            : securityName // ignore: cast_nullable_to_non_nullable
                  as String,
        isin: freezed == isin
            ? _value.isin
            : isin // ignore: cast_nullable_to_non_nullable
                  as String?,
        sector: freezed == sector
            ? _value.sector
            : sector // ignore: cast_nullable_to_non_nullable
                  as String?,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as double,
        marketValue: freezed == marketValue
            ? _value.marketValue
            : marketValue // ignore: cast_nullable_to_non_nullable
                  as double?,
        quantity: freezed == quantity
            ? _value.quantity
            : quantity // ignore: cast_nullable_to_non_nullable
                  as double?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PortfolioHoldingImpl implements _PortfolioHolding {
  const _$PortfolioHoldingImpl({
    required this.id,
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    @JsonKey(name: 'holding_type') this.holdingType,
    @JsonKey(name: 'security_name') required this.securityName,
    this.isin,
    this.sector,
    required this.percentage,
    @JsonKey(name: 'market_value') this.marketValue,
    this.quantity,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$PortfolioHoldingImpl.fromJson(Map<String, dynamic> json) =>
      _$$PortfolioHoldingImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  @JsonKey(name: 'holding_type')
  final String? holdingType;
  @override
  @JsonKey(name: 'security_name')
  final String securityName;
  @override
  final String? isin;
  @override
  final String? sector;
  @override
  final double percentage;
  @override
  @JsonKey(name: 'market_value')
  final double? marketValue;
  @override
  final double? quantity;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'PortfolioHolding(id: $id, schemeCode: $schemeCode, asOfDate: $asOfDate, holdingType: $holdingType, securityName: $securityName, isin: $isin, sector: $sector, percentage: $percentage, marketValue: $marketValue, quantity: $quantity, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PortfolioHoldingImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.holdingType, holdingType) ||
                other.holdingType == holdingType) &&
            (identical(other.securityName, securityName) ||
                other.securityName == securityName) &&
            (identical(other.isin, isin) || other.isin == isin) &&
            (identical(other.sector, sector) || other.sector == sector) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.marketValue, marketValue) ||
                other.marketValue == marketValue) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    schemeCode,
    asOfDate,
    holdingType,
    securityName,
    isin,
    sector,
    percentage,
    marketValue,
    quantity,
    createdAt,
  );

  /// Create a copy of PortfolioHolding
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PortfolioHoldingImplCopyWith<_$PortfolioHoldingImpl> get copyWith =>
      __$$PortfolioHoldingImplCopyWithImpl<_$PortfolioHoldingImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PortfolioHoldingImplToJson(this);
  }
}

abstract class _PortfolioHolding implements PortfolioHolding {
  const factory _PortfolioHolding({
    required final int id,
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    @JsonKey(name: 'holding_type') final String? holdingType,
    @JsonKey(name: 'security_name') required final String securityName,
    final String? isin,
    final String? sector,
    required final double percentage,
    @JsonKey(name: 'market_value') final double? marketValue,
    final double? quantity,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$PortfolioHoldingImpl;

  factory _PortfolioHolding.fromJson(Map<String, dynamic> json) =
      _$PortfolioHoldingImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  @JsonKey(name: 'holding_type')
  String? get holdingType;
  @override
  @JsonKey(name: 'security_name')
  String get securityName;
  @override
  String? get isin;
  @override
  String? get sector;
  @override
  double get percentage;
  @override
  @JsonKey(name: 'market_value')
  double? get marketValue;
  @override
  double? get quantity;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of PortfolioHolding
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PortfolioHoldingImplCopyWith<_$PortfolioHoldingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

AssetAllocation _$AssetAllocationFromJson(Map<String, dynamic> json) {
  return _AssetAllocation.fromJson(json);
}

/// @nodoc
mixin _$AssetAllocation {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'asset_type')
  String get assetType => throw _privateConstructorUsedError;
  @JsonKey(name: 'sub_type')
  String? get subType => throw _privateConstructorUsedError;
  double get percentage => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this AssetAllocation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AssetAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AssetAllocationCopyWith<AssetAllocation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AssetAllocationCopyWith<$Res> {
  factory $AssetAllocationCopyWith(
    AssetAllocation value,
    $Res Function(AssetAllocation) then,
  ) = _$AssetAllocationCopyWithImpl<$Res, AssetAllocation>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'asset_type') String assetType,
    @JsonKey(name: 'sub_type') String? subType,
    double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$AssetAllocationCopyWithImpl<$Res, $Val extends AssetAllocation>
    implements $AssetAllocationCopyWith<$Res> {
  _$AssetAllocationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AssetAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? assetType = null,
    Object? subType = freezed,
    Object? percentage = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            assetType: null == assetType
                ? _value.assetType
                : assetType // ignore: cast_nullable_to_non_nullable
                      as String,
            subType: freezed == subType
                ? _value.subType
                : subType // ignore: cast_nullable_to_non_nullable
                      as String?,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as double,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AssetAllocationImplCopyWith<$Res>
    implements $AssetAllocationCopyWith<$Res> {
  factory _$$AssetAllocationImplCopyWith(
    _$AssetAllocationImpl value,
    $Res Function(_$AssetAllocationImpl) then,
  ) = __$$AssetAllocationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'asset_type') String assetType,
    @JsonKey(name: 'sub_type') String? subType,
    double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$AssetAllocationImplCopyWithImpl<$Res>
    extends _$AssetAllocationCopyWithImpl<$Res, _$AssetAllocationImpl>
    implements _$$AssetAllocationImplCopyWith<$Res> {
  __$$AssetAllocationImplCopyWithImpl(
    _$AssetAllocationImpl _value,
    $Res Function(_$AssetAllocationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AssetAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? assetType = null,
    Object? subType = freezed,
    Object? percentage = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$AssetAllocationImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        assetType: null == assetType
            ? _value.assetType
            : assetType // ignore: cast_nullable_to_non_nullable
                  as String,
        subType: freezed == subType
            ? _value.subType
            : subType // ignore: cast_nullable_to_non_nullable
                  as String?,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as double,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AssetAllocationImpl implements _AssetAllocation {
  const _$AssetAllocationImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    @JsonKey(name: 'asset_type') required this.assetType,
    @JsonKey(name: 'sub_type') this.subType,
    required this.percentage,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$AssetAllocationImpl.fromJson(Map<String, dynamic> json) =>
      _$$AssetAllocationImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  @JsonKey(name: 'asset_type')
  final String assetType;
  @override
  @JsonKey(name: 'sub_type')
  final String? subType;
  @override
  final double percentage;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'AssetAllocation(schemeCode: $schemeCode, asOfDate: $asOfDate, assetType: $assetType, subType: $subType, percentage: $percentage, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AssetAllocationImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.assetType, assetType) ||
                other.assetType == assetType) &&
            (identical(other.subType, subType) || other.subType == subType) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    asOfDate,
    assetType,
    subType,
    percentage,
    createdAt,
  );

  /// Create a copy of AssetAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AssetAllocationImplCopyWith<_$AssetAllocationImpl> get copyWith =>
      __$$AssetAllocationImplCopyWithImpl<_$AssetAllocationImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AssetAllocationImplToJson(this);
  }
}

abstract class _AssetAllocation implements AssetAllocation {
  const factory _AssetAllocation({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    @JsonKey(name: 'asset_type') required final String assetType,
    @JsonKey(name: 'sub_type') final String? subType,
    required final double percentage,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$AssetAllocationImpl;

  factory _AssetAllocation.fromJson(Map<String, dynamic> json) =
      _$AssetAllocationImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  @JsonKey(name: 'asset_type')
  String get assetType;
  @override
  @JsonKey(name: 'sub_type')
  String? get subType;
  @override
  double get percentage;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of AssetAllocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AssetAllocationImplCopyWith<_$AssetAllocationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SectorAllocation _$SectorAllocationFromJson(Map<String, dynamic> json) {
  return _SectorAllocation.fromJson(json);
}

/// @nodoc
mixin _$SectorAllocation {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'sector_name')
  String get sectorName => throw _privateConstructorUsedError;
  double get percentage => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SectorAllocation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SectorAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SectorAllocationCopyWith<SectorAllocation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SectorAllocationCopyWith<$Res> {
  factory $SectorAllocationCopyWith(
    SectorAllocation value,
    $Res Function(SectorAllocation) then,
  ) = _$SectorAllocationCopyWithImpl<$Res, SectorAllocation>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'sector_name') String sectorName,
    double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$SectorAllocationCopyWithImpl<$Res, $Val extends SectorAllocation>
    implements $SectorAllocationCopyWith<$Res> {
  _$SectorAllocationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SectorAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? sectorName = null,
    Object? percentage = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            sectorName: null == sectorName
                ? _value.sectorName
                : sectorName // ignore: cast_nullable_to_non_nullable
                      as String,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as double,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SectorAllocationImplCopyWith<$Res>
    implements $SectorAllocationCopyWith<$Res> {
  factory _$$SectorAllocationImplCopyWith(
    _$SectorAllocationImpl value,
    $Res Function(_$SectorAllocationImpl) then,
  ) = __$$SectorAllocationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'sector_name') String sectorName,
    double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$SectorAllocationImplCopyWithImpl<$Res>
    extends _$SectorAllocationCopyWithImpl<$Res, _$SectorAllocationImpl>
    implements _$$SectorAllocationImplCopyWith<$Res> {
  __$$SectorAllocationImplCopyWithImpl(
    _$SectorAllocationImpl _value,
    $Res Function(_$SectorAllocationImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SectorAllocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? sectorName = null,
    Object? percentage = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$SectorAllocationImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        sectorName: null == sectorName
            ? _value.sectorName
            : sectorName // ignore: cast_nullable_to_non_nullable
                  as String,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as double,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SectorAllocationImpl implements _SectorAllocation {
  const _$SectorAllocationImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    @JsonKey(name: 'sector_name') required this.sectorName,
    required this.percentage,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$SectorAllocationImpl.fromJson(Map<String, dynamic> json) =>
      _$$SectorAllocationImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  @JsonKey(name: 'sector_name')
  final String sectorName;
  @override
  final double percentage;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'SectorAllocation(schemeCode: $schemeCode, asOfDate: $asOfDate, sectorName: $sectorName, percentage: $percentage, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SectorAllocationImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.sectorName, sectorName) ||
                other.sectorName == sectorName) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    asOfDate,
    sectorName,
    percentage,
    createdAt,
  );

  /// Create a copy of SectorAllocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SectorAllocationImplCopyWith<_$SectorAllocationImpl> get copyWith =>
      __$$SectorAllocationImplCopyWithImpl<_$SectorAllocationImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SectorAllocationImplToJson(this);
  }
}

abstract class _SectorAllocation implements SectorAllocation {
  const factory _SectorAllocation({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    @JsonKey(name: 'sector_name') required final String sectorName,
    required final double percentage,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$SectorAllocationImpl;

  factory _SectorAllocation.fromJson(Map<String, dynamic> json) =
      _$SectorAllocationImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  @JsonKey(name: 'sector_name')
  String get sectorName;
  @override
  double get percentage;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of SectorAllocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SectorAllocationImplCopyWith<_$SectorAllocationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

RiskProfile _$RiskProfileFromJson(Map<String, dynamic> json) {
  return _RiskProfile.fromJson(json);
}

/// @nodoc
mixin _$RiskProfile {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'risk_o_meter')
  String? get riskOMeter => throw _privateConstructorUsedError;
  @JsonKey(name: 'volatility_3y')
  double? get volatility3y => throw _privateConstructorUsedError;
  @JsonKey(name: 'max_drawdown')
  double? get maxDrawdown => throw _privateConstructorUsedError;
  @JsonKey(name: 'value_at_risk')
  double? get valueAtRisk => throw _privateConstructorUsedError;
  @JsonKey(name: 'downside_capture')
  double? get downsideCapture => throw _privateConstructorUsedError;
  @JsonKey(name: 'upside_capture')
  double? get upsideCapture => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this RiskProfile to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RiskProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RiskProfileCopyWith<RiskProfile> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RiskProfileCopyWith<$Res> {
  factory $RiskProfileCopyWith(
    RiskProfile value,
    $Res Function(RiskProfile) then,
  ) = _$RiskProfileCopyWithImpl<$Res, RiskProfile>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'risk_o_meter') String? riskOMeter,
    @JsonKey(name: 'volatility_3y') double? volatility3y,
    @JsonKey(name: 'max_drawdown') double? maxDrawdown,
    @JsonKey(name: 'value_at_risk') double? valueAtRisk,
    @JsonKey(name: 'downside_capture') double? downsideCapture,
    @JsonKey(name: 'upside_capture') double? upsideCapture,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$RiskProfileCopyWithImpl<$Res, $Val extends RiskProfile>
    implements $RiskProfileCopyWith<$Res> {
  _$RiskProfileCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RiskProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? riskOMeter = freezed,
    Object? volatility3y = freezed,
    Object? maxDrawdown = freezed,
    Object? valueAtRisk = freezed,
    Object? downsideCapture = freezed,
    Object? upsideCapture = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            asOfDate: null == asOfDate
                ? _value.asOfDate
                : asOfDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            riskOMeter: freezed == riskOMeter
                ? _value.riskOMeter
                : riskOMeter // ignore: cast_nullable_to_non_nullable
                      as String?,
            volatility3y: freezed == volatility3y
                ? _value.volatility3y
                : volatility3y // ignore: cast_nullable_to_non_nullable
                      as double?,
            maxDrawdown: freezed == maxDrawdown
                ? _value.maxDrawdown
                : maxDrawdown // ignore: cast_nullable_to_non_nullable
                      as double?,
            valueAtRisk: freezed == valueAtRisk
                ? _value.valueAtRisk
                : valueAtRisk // ignore: cast_nullable_to_non_nullable
                      as double?,
            downsideCapture: freezed == downsideCapture
                ? _value.downsideCapture
                : downsideCapture // ignore: cast_nullable_to_non_nullable
                      as double?,
            upsideCapture: freezed == upsideCapture
                ? _value.upsideCapture
                : upsideCapture // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$RiskProfileImplCopyWith<$Res>
    implements $RiskProfileCopyWith<$Res> {
  factory _$$RiskProfileImplCopyWith(
    _$RiskProfileImpl value,
    $Res Function(_$RiskProfileImpl) then,
  ) = __$$RiskProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'as_of_date') DateTime asOfDate,
    @JsonKey(name: 'risk_o_meter') String? riskOMeter,
    @JsonKey(name: 'volatility_3y') double? volatility3y,
    @JsonKey(name: 'max_drawdown') double? maxDrawdown,
    @JsonKey(name: 'value_at_risk') double? valueAtRisk,
    @JsonKey(name: 'downside_capture') double? downsideCapture,
    @JsonKey(name: 'upside_capture') double? upsideCapture,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$RiskProfileImplCopyWithImpl<$Res>
    extends _$RiskProfileCopyWithImpl<$Res, _$RiskProfileImpl>
    implements _$$RiskProfileImplCopyWith<$Res> {
  __$$RiskProfileImplCopyWithImpl(
    _$RiskProfileImpl _value,
    $Res Function(_$RiskProfileImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RiskProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? asOfDate = null,
    Object? riskOMeter = freezed,
    Object? volatility3y = freezed,
    Object? maxDrawdown = freezed,
    Object? valueAtRisk = freezed,
    Object? downsideCapture = freezed,
    Object? upsideCapture = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$RiskProfileImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        asOfDate: null == asOfDate
            ? _value.asOfDate
            : asOfDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        riskOMeter: freezed == riskOMeter
            ? _value.riskOMeter
            : riskOMeter // ignore: cast_nullable_to_non_nullable
                  as String?,
        volatility3y: freezed == volatility3y
            ? _value.volatility3y
            : volatility3y // ignore: cast_nullable_to_non_nullable
                  as double?,
        maxDrawdown: freezed == maxDrawdown
            ? _value.maxDrawdown
            : maxDrawdown // ignore: cast_nullable_to_non_nullable
                  as double?,
        valueAtRisk: freezed == valueAtRisk
            ? _value.valueAtRisk
            : valueAtRisk // ignore: cast_nullable_to_non_nullable
                  as double?,
        downsideCapture: freezed == downsideCapture
            ? _value.downsideCapture
            : downsideCapture // ignore: cast_nullable_to_non_nullable
                  as double?,
        upsideCapture: freezed == upsideCapture
            ? _value.upsideCapture
            : upsideCapture // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$RiskProfileImpl implements _RiskProfile {
  const _$RiskProfileImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'as_of_date') required this.asOfDate,
    @JsonKey(name: 'risk_o_meter') this.riskOMeter,
    @JsonKey(name: 'volatility_3y') this.volatility3y,
    @JsonKey(name: 'max_drawdown') this.maxDrawdown,
    @JsonKey(name: 'value_at_risk') this.valueAtRisk,
    @JsonKey(name: 'downside_capture') this.downsideCapture,
    @JsonKey(name: 'upside_capture') this.upsideCapture,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$RiskProfileImpl.fromJson(Map<String, dynamic> json) =>
      _$$RiskProfileImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  final DateTime asOfDate;
  @override
  @JsonKey(name: 'risk_o_meter')
  final String? riskOMeter;
  @override
  @JsonKey(name: 'volatility_3y')
  final double? volatility3y;
  @override
  @JsonKey(name: 'max_drawdown')
  final double? maxDrawdown;
  @override
  @JsonKey(name: 'value_at_risk')
  final double? valueAtRisk;
  @override
  @JsonKey(name: 'downside_capture')
  final double? downsideCapture;
  @override
  @JsonKey(name: 'upside_capture')
  final double? upsideCapture;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'RiskProfile(schemeCode: $schemeCode, asOfDate: $asOfDate, riskOMeter: $riskOMeter, volatility3y: $volatility3y, maxDrawdown: $maxDrawdown, valueAtRisk: $valueAtRisk, downsideCapture: $downsideCapture, upsideCapture: $upsideCapture, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RiskProfileImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.asOfDate, asOfDate) ||
                other.asOfDate == asOfDate) &&
            (identical(other.riskOMeter, riskOMeter) ||
                other.riskOMeter == riskOMeter) &&
            (identical(other.volatility3y, volatility3y) ||
                other.volatility3y == volatility3y) &&
            (identical(other.maxDrawdown, maxDrawdown) ||
                other.maxDrawdown == maxDrawdown) &&
            (identical(other.valueAtRisk, valueAtRisk) ||
                other.valueAtRisk == valueAtRisk) &&
            (identical(other.downsideCapture, downsideCapture) ||
                other.downsideCapture == downsideCapture) &&
            (identical(other.upsideCapture, upsideCapture) ||
                other.upsideCapture == upsideCapture) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    asOfDate,
    riskOMeter,
    volatility3y,
    maxDrawdown,
    valueAtRisk,
    downsideCapture,
    upsideCapture,
    createdAt,
    updatedAt,
  );

  /// Create a copy of RiskProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RiskProfileImplCopyWith<_$RiskProfileImpl> get copyWith =>
      __$$RiskProfileImplCopyWithImpl<_$RiskProfileImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RiskProfileImplToJson(this);
  }
}

abstract class _RiskProfile implements RiskProfile {
  const factory _RiskProfile({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'as_of_date') required final DateTime asOfDate,
    @JsonKey(name: 'risk_o_meter') final String? riskOMeter,
    @JsonKey(name: 'volatility_3y') final double? volatility3y,
    @JsonKey(name: 'max_drawdown') final double? maxDrawdown,
    @JsonKey(name: 'value_at_risk') final double? valueAtRisk,
    @JsonKey(name: 'downside_capture') final double? downsideCapture,
    @JsonKey(name: 'upside_capture') final double? upsideCapture,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$RiskProfileImpl;

  factory _RiskProfile.fromJson(Map<String, dynamic> json) =
      _$RiskProfileImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'as_of_date')
  DateTime get asOfDate;
  @override
  @JsonKey(name: 'risk_o_meter')
  String? get riskOMeter;
  @override
  @JsonKey(name: 'volatility_3y')
  double? get volatility3y;
  @override
  @JsonKey(name: 'max_drawdown')
  double? get maxDrawdown;
  @override
  @JsonKey(name: 'value_at_risk')
  double? get valueAtRisk;
  @override
  @JsonKey(name: 'downside_capture')
  double? get downsideCapture;
  @override
  @JsonKey(name: 'upside_capture')
  double? get upsideCapture;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of RiskProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RiskProfileImplCopyWith<_$RiskProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundManager _$FundManagerFromJson(Map<String, dynamic> json) {
  return _FundManager.fromJson(json);
}

/// @nodoc
mixin _$FundManager {
  @JsonKey(name: 'manager_id')
  int get managerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'manager_name')
  String get managerName => throw _privateConstructorUsedError;
  String? get qualification => throw _privateConstructorUsedError;
  @JsonKey(name: 'experience_years')
  int? get experienceYears => throw _privateConstructorUsedError;
  String? get bio => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this FundManager to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundManager
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundManagerCopyWith<FundManager> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundManagerCopyWith<$Res> {
  factory $FundManagerCopyWith(
    FundManager value,
    $Res Function(FundManager) then,
  ) = _$FundManagerCopyWithImpl<$Res, FundManager>;
  @useResult
  $Res call({
    @JsonKey(name: 'manager_id') int managerId,
    @JsonKey(name: 'manager_name') String managerName,
    String? qualification,
    @JsonKey(name: 'experience_years') int? experienceYears,
    String? bio,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$FundManagerCopyWithImpl<$Res, $Val extends FundManager>
    implements $FundManagerCopyWith<$Res> {
  _$FundManagerCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundManager
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? managerId = null,
    Object? managerName = null,
    Object? qualification = freezed,
    Object? experienceYears = freezed,
    Object? bio = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            managerId: null == managerId
                ? _value.managerId
                : managerId // ignore: cast_nullable_to_non_nullable
                      as int,
            managerName: null == managerName
                ? _value.managerName
                : managerName // ignore: cast_nullable_to_non_nullable
                      as String,
            qualification: freezed == qualification
                ? _value.qualification
                : qualification // ignore: cast_nullable_to_non_nullable
                      as String?,
            experienceYears: freezed == experienceYears
                ? _value.experienceYears
                : experienceYears // ignore: cast_nullable_to_non_nullable
                      as int?,
            bio: freezed == bio
                ? _value.bio
                : bio // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FundManagerImplCopyWith<$Res>
    implements $FundManagerCopyWith<$Res> {
  factory _$$FundManagerImplCopyWith(
    _$FundManagerImpl value,
    $Res Function(_$FundManagerImpl) then,
  ) = __$$FundManagerImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'manager_id') int managerId,
    @JsonKey(name: 'manager_name') String managerName,
    String? qualification,
    @JsonKey(name: 'experience_years') int? experienceYears,
    String? bio,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$FundManagerImplCopyWithImpl<$Res>
    extends _$FundManagerCopyWithImpl<$Res, _$FundManagerImpl>
    implements _$$FundManagerImplCopyWith<$Res> {
  __$$FundManagerImplCopyWithImpl(
    _$FundManagerImpl _value,
    $Res Function(_$FundManagerImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundManager
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? managerId = null,
    Object? managerName = null,
    Object? qualification = freezed,
    Object? experienceYears = freezed,
    Object? bio = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$FundManagerImpl(
        managerId: null == managerId
            ? _value.managerId
            : managerId // ignore: cast_nullable_to_non_nullable
                  as int,
        managerName: null == managerName
            ? _value.managerName
            : managerName // ignore: cast_nullable_to_non_nullable
                  as String,
        qualification: freezed == qualification
            ? _value.qualification
            : qualification // ignore: cast_nullable_to_non_nullable
                  as String?,
        experienceYears: freezed == experienceYears
            ? _value.experienceYears
            : experienceYears // ignore: cast_nullable_to_non_nullable
                  as int?,
        bio: freezed == bio
            ? _value.bio
            : bio // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FundManagerImpl implements _FundManager {
  const _$FundManagerImpl({
    @JsonKey(name: 'manager_id') required this.managerId,
    @JsonKey(name: 'manager_name') required this.managerName,
    this.qualification,
    @JsonKey(name: 'experience_years') this.experienceYears,
    this.bio,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$FundManagerImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundManagerImplFromJson(json);

  @override
  @JsonKey(name: 'manager_id')
  final int managerId;
  @override
  @JsonKey(name: 'manager_name')
  final String managerName;
  @override
  final String? qualification;
  @override
  @JsonKey(name: 'experience_years')
  final int? experienceYears;
  @override
  final String? bio;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'FundManager(managerId: $managerId, managerName: $managerName, qualification: $qualification, experienceYears: $experienceYears, bio: $bio, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundManagerImpl &&
            (identical(other.managerId, managerId) ||
                other.managerId == managerId) &&
            (identical(other.managerName, managerName) ||
                other.managerName == managerName) &&
            (identical(other.qualification, qualification) ||
                other.qualification == qualification) &&
            (identical(other.experienceYears, experienceYears) ||
                other.experienceYears == experienceYears) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    managerId,
    managerName,
    qualification,
    experienceYears,
    bio,
    createdAt,
  );

  /// Create a copy of FundManager
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundManagerImplCopyWith<_$FundManagerImpl> get copyWith =>
      __$$FundManagerImplCopyWithImpl<_$FundManagerImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundManagerImplToJson(this);
  }
}

abstract class _FundManager implements FundManager {
  const factory _FundManager({
    @JsonKey(name: 'manager_id') required final int managerId,
    @JsonKey(name: 'manager_name') required final String managerName,
    final String? qualification,
    @JsonKey(name: 'experience_years') final int? experienceYears,
    final String? bio,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$FundManagerImpl;

  factory _FundManager.fromJson(Map<String, dynamic> json) =
      _$FundManagerImpl.fromJson;

  @override
  @JsonKey(name: 'manager_id')
  int get managerId;
  @override
  @JsonKey(name: 'manager_name')
  String get managerName;
  @override
  String? get qualification;
  @override
  @JsonKey(name: 'experience_years')
  int? get experienceYears;
  @override
  String? get bio;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of FundManager
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundManagerImplCopyWith<_$FundManagerImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SchemeManager _$SchemeManagerFromJson(Map<String, dynamic> json) {
  return _SchemeManager.fromJson(json);
}

/// @nodoc
mixin _$SchemeManager {
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'manager_id')
  int get managerId => throw _privateConstructorUsedError;
  @JsonKey(name: 'start_date')
  DateTime get startDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'end_date')
  DateTime? get endDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_current')
  bool get isCurrent => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this SchemeManager to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SchemeManager
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SchemeManagerCopyWith<SchemeManager> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SchemeManagerCopyWith<$Res> {
  factory $SchemeManagerCopyWith(
    SchemeManager value,
    $Res Function(SchemeManager) then,
  ) = _$SchemeManagerCopyWithImpl<$Res, SchemeManager>;
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'manager_id') int managerId,
    @JsonKey(name: 'start_date') DateTime startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    @JsonKey(name: 'is_current') bool isCurrent,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$SchemeManagerCopyWithImpl<$Res, $Val extends SchemeManager>
    implements $SchemeManagerCopyWith<$Res> {
  _$SchemeManagerCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SchemeManager
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? managerId = null,
    Object? startDate = null,
    Object? endDate = freezed,
    Object? isCurrent = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            managerId: null == managerId
                ? _value.managerId
                : managerId // ignore: cast_nullable_to_non_nullable
                      as int,
            startDate: null == startDate
                ? _value.startDate
                : startDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            endDate: freezed == endDate
                ? _value.endDate
                : endDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            isCurrent: null == isCurrent
                ? _value.isCurrent
                : isCurrent // ignore: cast_nullable_to_non_nullable
                      as bool,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SchemeManagerImplCopyWith<$Res>
    implements $SchemeManagerCopyWith<$Res> {
  factory _$$SchemeManagerImplCopyWith(
    _$SchemeManagerImpl value,
    $Res Function(_$SchemeManagerImpl) then,
  ) = __$$SchemeManagerImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'manager_id') int managerId,
    @JsonKey(name: 'start_date') DateTime startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    @JsonKey(name: 'is_current') bool isCurrent,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$SchemeManagerImplCopyWithImpl<$Res>
    extends _$SchemeManagerCopyWithImpl<$Res, _$SchemeManagerImpl>
    implements _$$SchemeManagerImplCopyWith<$Res> {
  __$$SchemeManagerImplCopyWithImpl(
    _$SchemeManagerImpl _value,
    $Res Function(_$SchemeManagerImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SchemeManager
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? schemeCode = null,
    Object? managerId = null,
    Object? startDate = null,
    Object? endDate = freezed,
    Object? isCurrent = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$SchemeManagerImpl(
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        managerId: null == managerId
            ? _value.managerId
            : managerId // ignore: cast_nullable_to_non_nullable
                  as int,
        startDate: null == startDate
            ? _value.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        endDate: freezed == endDate
            ? _value.endDate
            : endDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        isCurrent: null == isCurrent
            ? _value.isCurrent
            : isCurrent // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SchemeManagerImpl implements _SchemeManager {
  const _$SchemeManagerImpl({
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'manager_id') required this.managerId,
    @JsonKey(name: 'start_date') required this.startDate,
    @JsonKey(name: 'end_date') this.endDate,
    @JsonKey(name: 'is_current') this.isCurrent = true,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$SchemeManagerImpl.fromJson(Map<String, dynamic> json) =>
      _$$SchemeManagerImplFromJson(json);

  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'manager_id')
  final int managerId;
  @override
  @JsonKey(name: 'start_date')
  final DateTime startDate;
  @override
  @JsonKey(name: 'end_date')
  final DateTime? endDate;
  @override
  @JsonKey(name: 'is_current')
  final bool isCurrent;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'SchemeManager(schemeCode: $schemeCode, managerId: $managerId, startDate: $startDate, endDate: $endDate, isCurrent: $isCurrent, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SchemeManagerImpl &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.managerId, managerId) ||
                other.managerId == managerId) &&
            (identical(other.startDate, startDate) ||
                other.startDate == startDate) &&
            (identical(other.endDate, endDate) || other.endDate == endDate) &&
            (identical(other.isCurrent, isCurrent) ||
                other.isCurrent == isCurrent) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    schemeCode,
    managerId,
    startDate,
    endDate,
    isCurrent,
    createdAt,
  );

  /// Create a copy of SchemeManager
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SchemeManagerImplCopyWith<_$SchemeManagerImpl> get copyWith =>
      __$$SchemeManagerImplCopyWithImpl<_$SchemeManagerImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SchemeManagerImplToJson(this);
  }
}

abstract class _SchemeManager implements SchemeManager {
  const factory _SchemeManager({
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'manager_id') required final int managerId,
    @JsonKey(name: 'start_date') required final DateTime startDate,
    @JsonKey(name: 'end_date') final DateTime? endDate,
    @JsonKey(name: 'is_current') final bool isCurrent,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$SchemeManagerImpl;

  factory _SchemeManager.fromJson(Map<String, dynamic> json) =
      _$SchemeManagerImpl.fromJson;

  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'manager_id')
  int get managerId;
  @override
  @JsonKey(name: 'start_date')
  DateTime get startDate;
  @override
  @JsonKey(name: 'end_date')
  DateTime? get endDate;
  @override
  @JsonKey(name: 'is_current')
  bool get isCurrent;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of SchemeManager
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SchemeManagerImplCopyWith<_$SchemeManagerImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

Benchmark _$BenchmarkFromJson(Map<String, dynamic> json) {
  return _Benchmark.fromJson(json);
}

/// @nodoc
mixin _$Benchmark {
  @JsonKey(name: 'benchmark_id')
  int get benchmarkId => throw _privateConstructorUsedError;
  @JsonKey(name: 'benchmark_name')
  String get benchmarkName => throw _privateConstructorUsedError;
  @JsonKey(name: 'index_type')
  String? get indexType => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this Benchmark to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of Benchmark
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BenchmarkCopyWith<Benchmark> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BenchmarkCopyWith<$Res> {
  factory $BenchmarkCopyWith(Benchmark value, $Res Function(Benchmark) then) =
      _$BenchmarkCopyWithImpl<$Res, Benchmark>;
  @useResult
  $Res call({
    @JsonKey(name: 'benchmark_id') int benchmarkId,
    @JsonKey(name: 'benchmark_name') String benchmarkName,
    @JsonKey(name: 'index_type') String? indexType,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$BenchmarkCopyWithImpl<$Res, $Val extends Benchmark>
    implements $BenchmarkCopyWith<$Res> {
  _$BenchmarkCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Benchmark
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? benchmarkId = null,
    Object? benchmarkName = null,
    Object? indexType = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            benchmarkId: null == benchmarkId
                ? _value.benchmarkId
                : benchmarkId // ignore: cast_nullable_to_non_nullable
                      as int,
            benchmarkName: null == benchmarkName
                ? _value.benchmarkName
                : benchmarkName // ignore: cast_nullable_to_non_nullable
                      as String,
            indexType: freezed == indexType
                ? _value.indexType
                : indexType // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$BenchmarkImplCopyWith<$Res>
    implements $BenchmarkCopyWith<$Res> {
  factory _$$BenchmarkImplCopyWith(
    _$BenchmarkImpl value,
    $Res Function(_$BenchmarkImpl) then,
  ) = __$$BenchmarkImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'benchmark_id') int benchmarkId,
    @JsonKey(name: 'benchmark_name') String benchmarkName,
    @JsonKey(name: 'index_type') String? indexType,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$BenchmarkImplCopyWithImpl<$Res>
    extends _$BenchmarkCopyWithImpl<$Res, _$BenchmarkImpl>
    implements _$$BenchmarkImplCopyWith<$Res> {
  __$$BenchmarkImplCopyWithImpl(
    _$BenchmarkImpl _value,
    $Res Function(_$BenchmarkImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Benchmark
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? benchmarkId = null,
    Object? benchmarkName = null,
    Object? indexType = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$BenchmarkImpl(
        benchmarkId: null == benchmarkId
            ? _value.benchmarkId
            : benchmarkId // ignore: cast_nullable_to_non_nullable
                  as int,
        benchmarkName: null == benchmarkName
            ? _value.benchmarkName
            : benchmarkName // ignore: cast_nullable_to_non_nullable
                  as String,
        indexType: freezed == indexType
            ? _value.indexType
            : indexType // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BenchmarkImpl implements _Benchmark {
  const _$BenchmarkImpl({
    @JsonKey(name: 'benchmark_id') required this.benchmarkId,
    @JsonKey(name: 'benchmark_name') required this.benchmarkName,
    @JsonKey(name: 'index_type') this.indexType,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$BenchmarkImpl.fromJson(Map<String, dynamic> json) =>
      _$$BenchmarkImplFromJson(json);

  @override
  @JsonKey(name: 'benchmark_id')
  final int benchmarkId;
  @override
  @JsonKey(name: 'benchmark_name')
  final String benchmarkName;
  @override
  @JsonKey(name: 'index_type')
  final String? indexType;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'Benchmark(benchmarkId: $benchmarkId, benchmarkName: $benchmarkName, indexType: $indexType, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BenchmarkImpl &&
            (identical(other.benchmarkId, benchmarkId) ||
                other.benchmarkId == benchmarkId) &&
            (identical(other.benchmarkName, benchmarkName) ||
                other.benchmarkName == benchmarkName) &&
            (identical(other.indexType, indexType) ||
                other.indexType == indexType) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    benchmarkId,
    benchmarkName,
    indexType,
    createdAt,
  );

  /// Create a copy of Benchmark
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BenchmarkImplCopyWith<_$BenchmarkImpl> get copyWith =>
      __$$BenchmarkImplCopyWithImpl<_$BenchmarkImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BenchmarkImplToJson(this);
  }
}

abstract class _Benchmark implements Benchmark {
  const factory _Benchmark({
    @JsonKey(name: 'benchmark_id') required final int benchmarkId,
    @JsonKey(name: 'benchmark_name') required final String benchmarkName,
    @JsonKey(name: 'index_type') final String? indexType,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$BenchmarkImpl;

  factory _Benchmark.fromJson(Map<String, dynamic> json) =
      _$BenchmarkImpl.fromJson;

  @override
  @JsonKey(name: 'benchmark_id')
  int get benchmarkId;
  @override
  @JsonKey(name: 'benchmark_name')
  String get benchmarkName;
  @override
  @JsonKey(name: 'index_type')
  String? get indexType;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of Benchmark
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BenchmarkImplCopyWith<_$BenchmarkImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundAlert _$FundAlertFromJson(Map<String, dynamic> json) {
  return _FundAlert.fromJson(json);
}

/// @nodoc
mixin _$FundAlert {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'alert_type')
  String get alertType => throw _privateConstructorUsedError;
  @JsonKey(name: 'alert_message')
  String get alertMessage => throw _privateConstructorUsedError;
  @JsonKey(name: 'old_value')
  String? get oldValue => throw _privateConstructorUsedError;
  @JsonKey(name: 'new_value')
  String? get newValue => throw _privateConstructorUsedError;
  @JsonKey(name: 'alert_date')
  DateTime get alertDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_read')
  bool get isRead => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this FundAlert to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundAlert
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundAlertCopyWith<FundAlert> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundAlertCopyWith<$Res> {
  factory $FundAlertCopyWith(FundAlert value, $Res Function(FundAlert) then) =
      _$FundAlertCopyWithImpl<$Res, FundAlert>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'alert_type') String alertType,
    @JsonKey(name: 'alert_message') String alertMessage,
    @JsonKey(name: 'old_value') String? oldValue,
    @JsonKey(name: 'new_value') String? newValue,
    @JsonKey(name: 'alert_date') DateTime alertDate,
    @JsonKey(name: 'is_read') bool isRead,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$FundAlertCopyWithImpl<$Res, $Val extends FundAlert>
    implements $FundAlertCopyWith<$Res> {
  _$FundAlertCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundAlert
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? alertType = null,
    Object? alertMessage = null,
    Object? oldValue = freezed,
    Object? newValue = freezed,
    Object? alertDate = null,
    Object? isRead = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            alertType: null == alertType
                ? _value.alertType
                : alertType // ignore: cast_nullable_to_non_nullable
                      as String,
            alertMessage: null == alertMessage
                ? _value.alertMessage
                : alertMessage // ignore: cast_nullable_to_non_nullable
                      as String,
            oldValue: freezed == oldValue
                ? _value.oldValue
                : oldValue // ignore: cast_nullable_to_non_nullable
                      as String?,
            newValue: freezed == newValue
                ? _value.newValue
                : newValue // ignore: cast_nullable_to_non_nullable
                      as String?,
            alertDate: null == alertDate
                ? _value.alertDate
                : alertDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            isRead: null == isRead
                ? _value.isRead
                : isRead // ignore: cast_nullable_to_non_nullable
                      as bool,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FundAlertImplCopyWith<$Res>
    implements $FundAlertCopyWith<$Res> {
  factory _$$FundAlertImplCopyWith(
    _$FundAlertImpl value,
    $Res Function(_$FundAlertImpl) then,
  ) = __$$FundAlertImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'alert_type') String alertType,
    @JsonKey(name: 'alert_message') String alertMessage,
    @JsonKey(name: 'old_value') String? oldValue,
    @JsonKey(name: 'new_value') String? newValue,
    @JsonKey(name: 'alert_date') DateTime alertDate,
    @JsonKey(name: 'is_read') bool isRead,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$FundAlertImplCopyWithImpl<$Res>
    extends _$FundAlertCopyWithImpl<$Res, _$FundAlertImpl>
    implements _$$FundAlertImplCopyWith<$Res> {
  __$$FundAlertImplCopyWithImpl(
    _$FundAlertImpl _value,
    $Res Function(_$FundAlertImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundAlert
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? schemeCode = null,
    Object? alertType = null,
    Object? alertMessage = null,
    Object? oldValue = freezed,
    Object? newValue = freezed,
    Object? alertDate = null,
    Object? isRead = null,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$FundAlertImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        alertType: null == alertType
            ? _value.alertType
            : alertType // ignore: cast_nullable_to_non_nullable
                  as String,
        alertMessage: null == alertMessage
            ? _value.alertMessage
            : alertMessage // ignore: cast_nullable_to_non_nullable
                  as String,
        oldValue: freezed == oldValue
            ? _value.oldValue
            : oldValue // ignore: cast_nullable_to_non_nullable
                  as String?,
        newValue: freezed == newValue
            ? _value.newValue
            : newValue // ignore: cast_nullable_to_non_nullable
                  as String?,
        alertDate: null == alertDate
            ? _value.alertDate
            : alertDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        isRead: null == isRead
            ? _value.isRead
            : isRead // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FundAlertImpl implements _FundAlert {
  const _$FundAlertImpl({
    required this.id,
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'alert_type') required this.alertType,
    @JsonKey(name: 'alert_message') required this.alertMessage,
    @JsonKey(name: 'old_value') this.oldValue,
    @JsonKey(name: 'new_value') this.newValue,
    @JsonKey(name: 'alert_date') required this.alertDate,
    @JsonKey(name: 'is_read') this.isRead = false,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$FundAlertImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundAlertImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'alert_type')
  final String alertType;
  @override
  @JsonKey(name: 'alert_message')
  final String alertMessage;
  @override
  @JsonKey(name: 'old_value')
  final String? oldValue;
  @override
  @JsonKey(name: 'new_value')
  final String? newValue;
  @override
  @JsonKey(name: 'alert_date')
  final DateTime alertDate;
  @override
  @JsonKey(name: 'is_read')
  final bool isRead;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'FundAlert(id: $id, schemeCode: $schemeCode, alertType: $alertType, alertMessage: $alertMessage, oldValue: $oldValue, newValue: $newValue, alertDate: $alertDate, isRead: $isRead, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundAlertImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.alertType, alertType) ||
                other.alertType == alertType) &&
            (identical(other.alertMessage, alertMessage) ||
                other.alertMessage == alertMessage) &&
            (identical(other.oldValue, oldValue) ||
                other.oldValue == oldValue) &&
            (identical(other.newValue, newValue) ||
                other.newValue == newValue) &&
            (identical(other.alertDate, alertDate) ||
                other.alertDate == alertDate) &&
            (identical(other.isRead, isRead) || other.isRead == isRead) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    schemeCode,
    alertType,
    alertMessage,
    oldValue,
    newValue,
    alertDate,
    isRead,
    createdAt,
  );

  /// Create a copy of FundAlert
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundAlertImplCopyWith<_$FundAlertImpl> get copyWith =>
      __$$FundAlertImplCopyWithImpl<_$FundAlertImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundAlertImplToJson(this);
  }
}

abstract class _FundAlert implements FundAlert {
  const factory _FundAlert({
    required final int id,
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'alert_type') required final String alertType,
    @JsonKey(name: 'alert_message') required final String alertMessage,
    @JsonKey(name: 'old_value') final String? oldValue,
    @JsonKey(name: 'new_value') final String? newValue,
    @JsonKey(name: 'alert_date') required final DateTime alertDate,
    @JsonKey(name: 'is_read') final bool isRead,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$FundAlertImpl;

  factory _FundAlert.fromJson(Map<String, dynamic> json) =
      _$FundAlertImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'alert_type')
  String get alertType;
  @override
  @JsonKey(name: 'alert_message')
  String get alertMessage;
  @override
  @JsonKey(name: 'old_value')
  String? get oldValue;
  @override
  @JsonKey(name: 'new_value')
  String? get newValue;
  @override
  @JsonKey(name: 'alert_date')
  DateTime get alertDate;
  @override
  @JsonKey(name: 'is_read')
  bool get isRead;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of FundAlert
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundAlertImplCopyWith<_$FundAlertImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ClientFundHolding _$ClientFundHoldingFromJson(Map<String, dynamic> json) {
  return _ClientFundHolding.fromJson(json);
}

/// @nodoc
mixin _$ClientFundHolding {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'client_id')
  String get clientId => throw _privateConstructorUsedError;
  @JsonKey(name: 'scheme_code')
  String get schemeCode => throw _privateConstructorUsedError;
  @JsonKey(name: 'purchase_date')
  DateTime get purchaseDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'purchase_nav')
  double get purchaseNav => throw _privateConstructorUsedError;
  double get units => throw _privateConstructorUsedError;
  @JsonKey(name: 'investment_amount')
  double get investmentAmount => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_sip')
  bool get isSip => throw _privateConstructorUsedError;
  @JsonKey(name: 'sip_frequency')
  String? get sipFrequency => throw _privateConstructorUsedError;
  @JsonKey(name: 'sip_amount')
  double? get sipAmount => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_active')
  bool get isActive => throw _privateConstructorUsedError;
  @JsonKey(name: 'redemption_date')
  DateTime? get redemptionDate => throw _privateConstructorUsedError;
  @JsonKey(name: 'redemption_nav')
  double? get redemptionNav => throw _privateConstructorUsedError;
  @JsonKey(name: 'redemption_amount')
  double? get redemptionAmount => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt => throw _privateConstructorUsedError;

  /// Serializes this ClientFundHolding to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ClientFundHolding
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ClientFundHoldingCopyWith<ClientFundHolding> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClientFundHoldingCopyWith<$Res> {
  factory $ClientFundHoldingCopyWith(
    ClientFundHolding value,
    $Res Function(ClientFundHolding) then,
  ) = _$ClientFundHoldingCopyWithImpl<$Res, ClientFundHolding>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'client_id') String clientId,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'purchase_date') DateTime purchaseDate,
    @JsonKey(name: 'purchase_nav') double purchaseNav,
    double units,
    @JsonKey(name: 'investment_amount') double investmentAmount,
    @JsonKey(name: 'is_sip') bool isSip,
    @JsonKey(name: 'sip_frequency') String? sipFrequency,
    @JsonKey(name: 'sip_amount') double? sipAmount,
    @JsonKey(name: 'is_active') bool isActive,
    @JsonKey(name: 'redemption_date') DateTime? redemptionDate,
    @JsonKey(name: 'redemption_nav') double? redemptionNav,
    @JsonKey(name: 'redemption_amount') double? redemptionAmount,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class _$ClientFundHoldingCopyWithImpl<$Res, $Val extends ClientFundHolding>
    implements $ClientFundHoldingCopyWith<$Res> {
  _$ClientFundHoldingCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ClientFundHolding
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? schemeCode = null,
    Object? purchaseDate = null,
    Object? purchaseNav = null,
    Object? units = null,
    Object? investmentAmount = null,
    Object? isSip = null,
    Object? sipFrequency = freezed,
    Object? sipAmount = freezed,
    Object? isActive = null,
    Object? redemptionDate = freezed,
    Object? redemptionNav = freezed,
    Object? redemptionAmount = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            clientId: null == clientId
                ? _value.clientId
                : clientId // ignore: cast_nullable_to_non_nullable
                      as String,
            schemeCode: null == schemeCode
                ? _value.schemeCode
                : schemeCode // ignore: cast_nullable_to_non_nullable
                      as String,
            purchaseDate: null == purchaseDate
                ? _value.purchaseDate
                : purchaseDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            purchaseNav: null == purchaseNav
                ? _value.purchaseNav
                : purchaseNav // ignore: cast_nullable_to_non_nullable
                      as double,
            units: null == units
                ? _value.units
                : units // ignore: cast_nullable_to_non_nullable
                      as double,
            investmentAmount: null == investmentAmount
                ? _value.investmentAmount
                : investmentAmount // ignore: cast_nullable_to_non_nullable
                      as double,
            isSip: null == isSip
                ? _value.isSip
                : isSip // ignore: cast_nullable_to_non_nullable
                      as bool,
            sipFrequency: freezed == sipFrequency
                ? _value.sipFrequency
                : sipFrequency // ignore: cast_nullable_to_non_nullable
                      as String?,
            sipAmount: freezed == sipAmount
                ? _value.sipAmount
                : sipAmount // ignore: cast_nullable_to_non_nullable
                      as double?,
            isActive: null == isActive
                ? _value.isActive
                : isActive // ignore: cast_nullable_to_non_nullable
                      as bool,
            redemptionDate: freezed == redemptionDate
                ? _value.redemptionDate
                : redemptionDate // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            redemptionNav: freezed == redemptionNav
                ? _value.redemptionNav
                : redemptionNav // ignore: cast_nullable_to_non_nullable
                      as double?,
            redemptionAmount: freezed == redemptionAmount
                ? _value.redemptionAmount
                : redemptionAmount // ignore: cast_nullable_to_non_nullable
                      as double?,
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
abstract class _$$ClientFundHoldingImplCopyWith<$Res>
    implements $ClientFundHoldingCopyWith<$Res> {
  factory _$$ClientFundHoldingImplCopyWith(
    _$ClientFundHoldingImpl value,
    $Res Function(_$ClientFundHoldingImpl) then,
  ) = __$$ClientFundHoldingImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'client_id') String clientId,
    @JsonKey(name: 'scheme_code') String schemeCode,
    @JsonKey(name: 'purchase_date') DateTime purchaseDate,
    @JsonKey(name: 'purchase_nav') double purchaseNav,
    double units,
    @JsonKey(name: 'investment_amount') double investmentAmount,
    @JsonKey(name: 'is_sip') bool isSip,
    @JsonKey(name: 'sip_frequency') String? sipFrequency,
    @JsonKey(name: 'sip_amount') double? sipAmount,
    @JsonKey(name: 'is_active') bool isActive,
    @JsonKey(name: 'redemption_date') DateTime? redemptionDate,
    @JsonKey(name: 'redemption_nav') double? redemptionNav,
    @JsonKey(name: 'redemption_amount') double? redemptionAmount,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  });
}

/// @nodoc
class __$$ClientFundHoldingImplCopyWithImpl<$Res>
    extends _$ClientFundHoldingCopyWithImpl<$Res, _$ClientFundHoldingImpl>
    implements _$$ClientFundHoldingImplCopyWith<$Res> {
  __$$ClientFundHoldingImplCopyWithImpl(
    _$ClientFundHoldingImpl _value,
    $Res Function(_$ClientFundHoldingImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ClientFundHolding
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientId = null,
    Object? schemeCode = null,
    Object? purchaseDate = null,
    Object? purchaseNav = null,
    Object? units = null,
    Object? investmentAmount = null,
    Object? isSip = null,
    Object? sipFrequency = freezed,
    Object? sipAmount = freezed,
    Object? isActive = null,
    Object? redemptionDate = freezed,
    Object? redemptionNav = freezed,
    Object? redemptionAmount = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _$ClientFundHoldingImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        clientId: null == clientId
            ? _value.clientId
            : clientId // ignore: cast_nullable_to_non_nullable
                  as String,
        schemeCode: null == schemeCode
            ? _value.schemeCode
            : schemeCode // ignore: cast_nullable_to_non_nullable
                  as String,
        purchaseDate: null == purchaseDate
            ? _value.purchaseDate
            : purchaseDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        purchaseNav: null == purchaseNav
            ? _value.purchaseNav
            : purchaseNav // ignore: cast_nullable_to_non_nullable
                  as double,
        units: null == units
            ? _value.units
            : units // ignore: cast_nullable_to_non_nullable
                  as double,
        investmentAmount: null == investmentAmount
            ? _value.investmentAmount
            : investmentAmount // ignore: cast_nullable_to_non_nullable
                  as double,
        isSip: null == isSip
            ? _value.isSip
            : isSip // ignore: cast_nullable_to_non_nullable
                  as bool,
        sipFrequency: freezed == sipFrequency
            ? _value.sipFrequency
            : sipFrequency // ignore: cast_nullable_to_non_nullable
                  as String?,
        sipAmount: freezed == sipAmount
            ? _value.sipAmount
            : sipAmount // ignore: cast_nullable_to_non_nullable
                  as double?,
        isActive: null == isActive
            ? _value.isActive
            : isActive // ignore: cast_nullable_to_non_nullable
                  as bool,
        redemptionDate: freezed == redemptionDate
            ? _value.redemptionDate
            : redemptionDate // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        redemptionNav: freezed == redemptionNav
            ? _value.redemptionNav
            : redemptionNav // ignore: cast_nullable_to_non_nullable
                  as double?,
        redemptionAmount: freezed == redemptionAmount
            ? _value.redemptionAmount
            : redemptionAmount // ignore: cast_nullable_to_non_nullable
                  as double?,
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
class _$ClientFundHoldingImpl implements _ClientFundHolding {
  const _$ClientFundHoldingImpl({
    required this.id,
    @JsonKey(name: 'client_id') required this.clientId,
    @JsonKey(name: 'scheme_code') required this.schemeCode,
    @JsonKey(name: 'purchase_date') required this.purchaseDate,
    @JsonKey(name: 'purchase_nav') required this.purchaseNav,
    required this.units,
    @JsonKey(name: 'investment_amount') required this.investmentAmount,
    @JsonKey(name: 'is_sip') this.isSip = false,
    @JsonKey(name: 'sip_frequency') this.sipFrequency,
    @JsonKey(name: 'sip_amount') this.sipAmount,
    @JsonKey(name: 'is_active') this.isActive = true,
    @JsonKey(name: 'redemption_date') this.redemptionDate,
    @JsonKey(name: 'redemption_nav') this.redemptionNav,
    @JsonKey(name: 'redemption_amount') this.redemptionAmount,
    @JsonKey(name: 'created_at') this.createdAt,
    @JsonKey(name: 'updated_at') this.updatedAt,
  });

  factory _$ClientFundHoldingImpl.fromJson(Map<String, dynamic> json) =>
      _$$ClientFundHoldingImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'client_id')
  final String clientId;
  @override
  @JsonKey(name: 'scheme_code')
  final String schemeCode;
  @override
  @JsonKey(name: 'purchase_date')
  final DateTime purchaseDate;
  @override
  @JsonKey(name: 'purchase_nav')
  final double purchaseNav;
  @override
  final double units;
  @override
  @JsonKey(name: 'investment_amount')
  final double investmentAmount;
  @override
  @JsonKey(name: 'is_sip')
  final bool isSip;
  @override
  @JsonKey(name: 'sip_frequency')
  final String? sipFrequency;
  @override
  @JsonKey(name: 'sip_amount')
  final double? sipAmount;
  @override
  @JsonKey(name: 'is_active')
  final bool isActive;
  @override
  @JsonKey(name: 'redemption_date')
  final DateTime? redemptionDate;
  @override
  @JsonKey(name: 'redemption_nav')
  final double? redemptionNav;
  @override
  @JsonKey(name: 'redemption_amount')
  final double? redemptionAmount;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  @override
  String toString() {
    return 'ClientFundHolding(id: $id, clientId: $clientId, schemeCode: $schemeCode, purchaseDate: $purchaseDate, purchaseNav: $purchaseNav, units: $units, investmentAmount: $investmentAmount, isSip: $isSip, sipFrequency: $sipFrequency, sipAmount: $sipAmount, isActive: $isActive, redemptionDate: $redemptionDate, redemptionNav: $redemptionNav, redemptionAmount: $redemptionAmount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClientFundHoldingImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientId, clientId) ||
                other.clientId == clientId) &&
            (identical(other.schemeCode, schemeCode) ||
                other.schemeCode == schemeCode) &&
            (identical(other.purchaseDate, purchaseDate) ||
                other.purchaseDate == purchaseDate) &&
            (identical(other.purchaseNav, purchaseNav) ||
                other.purchaseNav == purchaseNav) &&
            (identical(other.units, units) || other.units == units) &&
            (identical(other.investmentAmount, investmentAmount) ||
                other.investmentAmount == investmentAmount) &&
            (identical(other.isSip, isSip) || other.isSip == isSip) &&
            (identical(other.sipFrequency, sipFrequency) ||
                other.sipFrequency == sipFrequency) &&
            (identical(other.sipAmount, sipAmount) ||
                other.sipAmount == sipAmount) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.redemptionDate, redemptionDate) ||
                other.redemptionDate == redemptionDate) &&
            (identical(other.redemptionNav, redemptionNav) ||
                other.redemptionNav == redemptionNav) &&
            (identical(other.redemptionAmount, redemptionAmount) ||
                other.redemptionAmount == redemptionAmount) &&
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
    clientId,
    schemeCode,
    purchaseDate,
    purchaseNav,
    units,
    investmentAmount,
    isSip,
    sipFrequency,
    sipAmount,
    isActive,
    redemptionDate,
    redemptionNav,
    redemptionAmount,
    createdAt,
    updatedAt,
  );

  /// Create a copy of ClientFundHolding
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ClientFundHoldingImplCopyWith<_$ClientFundHoldingImpl> get copyWith =>
      __$$ClientFundHoldingImplCopyWithImpl<_$ClientFundHoldingImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ClientFundHoldingImplToJson(this);
  }
}

abstract class _ClientFundHolding implements ClientFundHolding {
  const factory _ClientFundHolding({
    required final int id,
    @JsonKey(name: 'client_id') required final String clientId,
    @JsonKey(name: 'scheme_code') required final String schemeCode,
    @JsonKey(name: 'purchase_date') required final DateTime purchaseDate,
    @JsonKey(name: 'purchase_nav') required final double purchaseNav,
    required final double units,
    @JsonKey(name: 'investment_amount') required final double investmentAmount,
    @JsonKey(name: 'is_sip') final bool isSip,
    @JsonKey(name: 'sip_frequency') final String? sipFrequency,
    @JsonKey(name: 'sip_amount') final double? sipAmount,
    @JsonKey(name: 'is_active') final bool isActive,
    @JsonKey(name: 'redemption_date') final DateTime? redemptionDate,
    @JsonKey(name: 'redemption_nav') final double? redemptionNav,
    @JsonKey(name: 'redemption_amount') final double? redemptionAmount,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
    @JsonKey(name: 'updated_at') final DateTime? updatedAt,
  }) = _$ClientFundHoldingImpl;

  factory _ClientFundHolding.fromJson(Map<String, dynamic> json) =
      _$ClientFundHoldingImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'client_id')
  String get clientId;
  @override
  @JsonKey(name: 'scheme_code')
  String get schemeCode;
  @override
  @JsonKey(name: 'purchase_date')
  DateTime get purchaseDate;
  @override
  @JsonKey(name: 'purchase_nav')
  double get purchaseNav;
  @override
  double get units;
  @override
  @JsonKey(name: 'investment_amount')
  double get investmentAmount;
  @override
  @JsonKey(name: 'is_sip')
  bool get isSip;
  @override
  @JsonKey(name: 'sip_frequency')
  String? get sipFrequency;
  @override
  @JsonKey(name: 'sip_amount')
  double? get sipAmount;
  @override
  @JsonKey(name: 'is_active')
  bool get isActive;
  @override
  @JsonKey(name: 'redemption_date')
  DateTime? get redemptionDate;
  @override
  @JsonKey(name: 'redemption_nav')
  double? get redemptionNav;
  @override
  @JsonKey(name: 'redemption_amount')
  double? get redemptionAmount;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  DateTime? get updatedAt;

  /// Create a copy of ClientFundHolding
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ClientFundHoldingImplCopyWith<_$ClientFundHoldingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundDetail _$FundDetailFromJson(Map<String, dynamic> json) {
  return _FundDetail.fromJson(json);
}

/// @nodoc
mixin _$FundDetail {
  FundMaster get fund => throw _privateConstructorUsedError;
  FundPerformance? get performance => throw _privateConstructorUsedError;
  FundMetrics? get metrics => throw _privateConstructorUsedError;
  RiskProfile? get riskProfile => throw _privateConstructorUsedError;
  List<PortfolioHolding>? get topHoldings => throw _privateConstructorUsedError;
  List<AssetAllocation>? get assetAllocation =>
      throw _privateConstructorUsedError;
  List<SectorAllocation>? get sectorAllocation =>
      throw _privateConstructorUsedError;
  List<FundManager>? get managers => throw _privateConstructorUsedError;
  Benchmark? get primaryBenchmark => throw _privateConstructorUsedError;
  NavHistory? get latestNav => throw _privateConstructorUsedError;

  /// Serializes this FundDetail to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundDetailCopyWith<FundDetail> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundDetailCopyWith<$Res> {
  factory $FundDetailCopyWith(
    FundDetail value,
    $Res Function(FundDetail) then,
  ) = _$FundDetailCopyWithImpl<$Res, FundDetail>;
  @useResult
  $Res call({
    FundMaster fund,
    FundPerformance? performance,
    FundMetrics? metrics,
    RiskProfile? riskProfile,
    List<PortfolioHolding>? topHoldings,
    List<AssetAllocation>? assetAllocation,
    List<SectorAllocation>? sectorAllocation,
    List<FundManager>? managers,
    Benchmark? primaryBenchmark,
    NavHistory? latestNav,
  });

  $FundMasterCopyWith<$Res> get fund;
  $FundPerformanceCopyWith<$Res>? get performance;
  $FundMetricsCopyWith<$Res>? get metrics;
  $RiskProfileCopyWith<$Res>? get riskProfile;
  $BenchmarkCopyWith<$Res>? get primaryBenchmark;
  $NavHistoryCopyWith<$Res>? get latestNav;
}

/// @nodoc
class _$FundDetailCopyWithImpl<$Res, $Val extends FundDetail>
    implements $FundDetailCopyWith<$Res> {
  _$FundDetailCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fund = null,
    Object? performance = freezed,
    Object? metrics = freezed,
    Object? riskProfile = freezed,
    Object? topHoldings = freezed,
    Object? assetAllocation = freezed,
    Object? sectorAllocation = freezed,
    Object? managers = freezed,
    Object? primaryBenchmark = freezed,
    Object? latestNav = freezed,
  }) {
    return _then(
      _value.copyWith(
            fund: null == fund
                ? _value.fund
                : fund // ignore: cast_nullable_to_non_nullable
                      as FundMaster,
            performance: freezed == performance
                ? _value.performance
                : performance // ignore: cast_nullable_to_non_nullable
                      as FundPerformance?,
            metrics: freezed == metrics
                ? _value.metrics
                : metrics // ignore: cast_nullable_to_non_nullable
                      as FundMetrics?,
            riskProfile: freezed == riskProfile
                ? _value.riskProfile
                : riskProfile // ignore: cast_nullable_to_non_nullable
                      as RiskProfile?,
            topHoldings: freezed == topHoldings
                ? _value.topHoldings
                : topHoldings // ignore: cast_nullable_to_non_nullable
                      as List<PortfolioHolding>?,
            assetAllocation: freezed == assetAllocation
                ? _value.assetAllocation
                : assetAllocation // ignore: cast_nullable_to_non_nullable
                      as List<AssetAllocation>?,
            sectorAllocation: freezed == sectorAllocation
                ? _value.sectorAllocation
                : sectorAllocation // ignore: cast_nullable_to_non_nullable
                      as List<SectorAllocation>?,
            managers: freezed == managers
                ? _value.managers
                : managers // ignore: cast_nullable_to_non_nullable
                      as List<FundManager>?,
            primaryBenchmark: freezed == primaryBenchmark
                ? _value.primaryBenchmark
                : primaryBenchmark // ignore: cast_nullable_to_non_nullable
                      as Benchmark?,
            latestNav: freezed == latestNav
                ? _value.latestNav
                : latestNav // ignore: cast_nullable_to_non_nullable
                      as NavHistory?,
          )
          as $Val,
    );
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FundMasterCopyWith<$Res> get fund {
    return $FundMasterCopyWith<$Res>(_value.fund, (value) {
      return _then(_value.copyWith(fund: value) as $Val);
    });
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FundPerformanceCopyWith<$Res>? get performance {
    if (_value.performance == null) {
      return null;
    }

    return $FundPerformanceCopyWith<$Res>(_value.performance!, (value) {
      return _then(_value.copyWith(performance: value) as $Val);
    });
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $FundMetricsCopyWith<$Res>? get metrics {
    if (_value.metrics == null) {
      return null;
    }

    return $FundMetricsCopyWith<$Res>(_value.metrics!, (value) {
      return _then(_value.copyWith(metrics: value) as $Val);
    });
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RiskProfileCopyWith<$Res>? get riskProfile {
    if (_value.riskProfile == null) {
      return null;
    }

    return $RiskProfileCopyWith<$Res>(_value.riskProfile!, (value) {
      return _then(_value.copyWith(riskProfile: value) as $Val);
    });
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BenchmarkCopyWith<$Res>? get primaryBenchmark {
    if (_value.primaryBenchmark == null) {
      return null;
    }

    return $BenchmarkCopyWith<$Res>(_value.primaryBenchmark!, (value) {
      return _then(_value.copyWith(primaryBenchmark: value) as $Val);
    });
  }

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NavHistoryCopyWith<$Res>? get latestNav {
    if (_value.latestNav == null) {
      return null;
    }

    return $NavHistoryCopyWith<$Res>(_value.latestNav!, (value) {
      return _then(_value.copyWith(latestNav: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$FundDetailImplCopyWith<$Res>
    implements $FundDetailCopyWith<$Res> {
  factory _$$FundDetailImplCopyWith(
    _$FundDetailImpl value,
    $Res Function(_$FundDetailImpl) then,
  ) = __$$FundDetailImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    FundMaster fund,
    FundPerformance? performance,
    FundMetrics? metrics,
    RiskProfile? riskProfile,
    List<PortfolioHolding>? topHoldings,
    List<AssetAllocation>? assetAllocation,
    List<SectorAllocation>? sectorAllocation,
    List<FundManager>? managers,
    Benchmark? primaryBenchmark,
    NavHistory? latestNav,
  });

  @override
  $FundMasterCopyWith<$Res> get fund;
  @override
  $FundPerformanceCopyWith<$Res>? get performance;
  @override
  $FundMetricsCopyWith<$Res>? get metrics;
  @override
  $RiskProfileCopyWith<$Res>? get riskProfile;
  @override
  $BenchmarkCopyWith<$Res>? get primaryBenchmark;
  @override
  $NavHistoryCopyWith<$Res>? get latestNav;
}

/// @nodoc
class __$$FundDetailImplCopyWithImpl<$Res>
    extends _$FundDetailCopyWithImpl<$Res, _$FundDetailImpl>
    implements _$$FundDetailImplCopyWith<$Res> {
  __$$FundDetailImplCopyWithImpl(
    _$FundDetailImpl _value,
    $Res Function(_$FundDetailImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fund = null,
    Object? performance = freezed,
    Object? metrics = freezed,
    Object? riskProfile = freezed,
    Object? topHoldings = freezed,
    Object? assetAllocation = freezed,
    Object? sectorAllocation = freezed,
    Object? managers = freezed,
    Object? primaryBenchmark = freezed,
    Object? latestNav = freezed,
  }) {
    return _then(
      _$FundDetailImpl(
        fund: null == fund
            ? _value.fund
            : fund // ignore: cast_nullable_to_non_nullable
                  as FundMaster,
        performance: freezed == performance
            ? _value.performance
            : performance // ignore: cast_nullable_to_non_nullable
                  as FundPerformance?,
        metrics: freezed == metrics
            ? _value.metrics
            : metrics // ignore: cast_nullable_to_non_nullable
                  as FundMetrics?,
        riskProfile: freezed == riskProfile
            ? _value.riskProfile
            : riskProfile // ignore: cast_nullable_to_non_nullable
                  as RiskProfile?,
        topHoldings: freezed == topHoldings
            ? _value._topHoldings
            : topHoldings // ignore: cast_nullable_to_non_nullable
                  as List<PortfolioHolding>?,
        assetAllocation: freezed == assetAllocation
            ? _value._assetAllocation
            : assetAllocation // ignore: cast_nullable_to_non_nullable
                  as List<AssetAllocation>?,
        sectorAllocation: freezed == sectorAllocation
            ? _value._sectorAllocation
            : sectorAllocation // ignore: cast_nullable_to_non_nullable
                  as List<SectorAllocation>?,
        managers: freezed == managers
            ? _value._managers
            : managers // ignore: cast_nullable_to_non_nullable
                  as List<FundManager>?,
        primaryBenchmark: freezed == primaryBenchmark
            ? _value.primaryBenchmark
            : primaryBenchmark // ignore: cast_nullable_to_non_nullable
                  as Benchmark?,
        latestNav: freezed == latestNav
            ? _value.latestNav
            : latestNav // ignore: cast_nullable_to_non_nullable
                  as NavHistory?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FundDetailImpl implements _FundDetail {
  const _$FundDetailImpl({
    required this.fund,
    this.performance,
    this.metrics,
    this.riskProfile,
    final List<PortfolioHolding>? topHoldings,
    final List<AssetAllocation>? assetAllocation,
    final List<SectorAllocation>? sectorAllocation,
    final List<FundManager>? managers,
    this.primaryBenchmark,
    this.latestNav,
  }) : _topHoldings = topHoldings,
       _assetAllocation = assetAllocation,
       _sectorAllocation = sectorAllocation,
       _managers = managers;

  factory _$FundDetailImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundDetailImplFromJson(json);

  @override
  final FundMaster fund;
  @override
  final FundPerformance? performance;
  @override
  final FundMetrics? metrics;
  @override
  final RiskProfile? riskProfile;
  final List<PortfolioHolding>? _topHoldings;
  @override
  List<PortfolioHolding>? get topHoldings {
    final value = _topHoldings;
    if (value == null) return null;
    if (_topHoldings is EqualUnmodifiableListView) return _topHoldings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<AssetAllocation>? _assetAllocation;
  @override
  List<AssetAllocation>? get assetAllocation {
    final value = _assetAllocation;
    if (value == null) return null;
    if (_assetAllocation is EqualUnmodifiableListView) return _assetAllocation;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<SectorAllocation>? _sectorAllocation;
  @override
  List<SectorAllocation>? get sectorAllocation {
    final value = _sectorAllocation;
    if (value == null) return null;
    if (_sectorAllocation is EqualUnmodifiableListView)
      return _sectorAllocation;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<FundManager>? _managers;
  @override
  List<FundManager>? get managers {
    final value = _managers;
    if (value == null) return null;
    if (_managers is EqualUnmodifiableListView) return _managers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final Benchmark? primaryBenchmark;
  @override
  final NavHistory? latestNav;

  @override
  String toString() {
    return 'FundDetail(fund: $fund, performance: $performance, metrics: $metrics, riskProfile: $riskProfile, topHoldings: $topHoldings, assetAllocation: $assetAllocation, sectorAllocation: $sectorAllocation, managers: $managers, primaryBenchmark: $primaryBenchmark, latestNav: $latestNav)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundDetailImpl &&
            (identical(other.fund, fund) || other.fund == fund) &&
            (identical(other.performance, performance) ||
                other.performance == performance) &&
            (identical(other.metrics, metrics) || other.metrics == metrics) &&
            (identical(other.riskProfile, riskProfile) ||
                other.riskProfile == riskProfile) &&
            const DeepCollectionEquality().equals(
              other._topHoldings,
              _topHoldings,
            ) &&
            const DeepCollectionEquality().equals(
              other._assetAllocation,
              _assetAllocation,
            ) &&
            const DeepCollectionEquality().equals(
              other._sectorAllocation,
              _sectorAllocation,
            ) &&
            const DeepCollectionEquality().equals(other._managers, _managers) &&
            (identical(other.primaryBenchmark, primaryBenchmark) ||
                other.primaryBenchmark == primaryBenchmark) &&
            (identical(other.latestNav, latestNav) ||
                other.latestNav == latestNav));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    fund,
    performance,
    metrics,
    riskProfile,
    const DeepCollectionEquality().hash(_topHoldings),
    const DeepCollectionEquality().hash(_assetAllocation),
    const DeepCollectionEquality().hash(_sectorAllocation),
    const DeepCollectionEquality().hash(_managers),
    primaryBenchmark,
    latestNav,
  );

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundDetailImplCopyWith<_$FundDetailImpl> get copyWith =>
      __$$FundDetailImplCopyWithImpl<_$FundDetailImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundDetailImplToJson(this);
  }
}

abstract class _FundDetail implements FundDetail {
  const factory _FundDetail({
    required final FundMaster fund,
    final FundPerformance? performance,
    final FundMetrics? metrics,
    final RiskProfile? riskProfile,
    final List<PortfolioHolding>? topHoldings,
    final List<AssetAllocation>? assetAllocation,
    final List<SectorAllocation>? sectorAllocation,
    final List<FundManager>? managers,
    final Benchmark? primaryBenchmark,
    final NavHistory? latestNav,
  }) = _$FundDetailImpl;

  factory _FundDetail.fromJson(Map<String, dynamic> json) =
      _$FundDetailImpl.fromJson;

  @override
  FundMaster get fund;
  @override
  FundPerformance? get performance;
  @override
  FundMetrics? get metrics;
  @override
  RiskProfile? get riskProfile;
  @override
  List<PortfolioHolding>? get topHoldings;
  @override
  List<AssetAllocation>? get assetAllocation;
  @override
  List<SectorAllocation>? get sectorAllocation;
  @override
  List<FundManager>? get managers;
  @override
  Benchmark? get primaryBenchmark;
  @override
  NavHistory? get latestNav;

  /// Create a copy of FundDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundDetailImplCopyWith<_$FundDetailImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

FundCategory _$FundCategoryFromJson(Map<String, dynamic> json) {
  return _FundCategory.fromJson(json);
}

/// @nodoc
mixin _$FundCategory {
  @JsonKey(name: 'category_id')
  int get categoryId => throw _privateConstructorUsedError;
  @JsonKey(name: 'fund_type')
  String get fundType => throw _privateConstructorUsedError;
  String get category => throw _privateConstructorUsedError;
  @JsonKey(name: 'sub_category')
  String? get subCategory => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  @JsonKey(name: 'typical_risk')
  String? get typicalRisk => throw _privateConstructorUsedError;
  @JsonKey(name: 'ideal_horizon')
  String? get idealHorizon => throw _privateConstructorUsedError;
  @JsonKey(name: 'best_for')
  String? get bestFor => throw _privateConstructorUsedError;
  @JsonKey(name: 'not_suitable_for')
  String? get notSuitableFor => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  DateTime? get createdAt => throw _privateConstructorUsedError;

  /// Serializes this FundCategory to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of FundCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $FundCategoryCopyWith<FundCategory> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $FundCategoryCopyWith<$Res> {
  factory $FundCategoryCopyWith(
    FundCategory value,
    $Res Function(FundCategory) then,
  ) = _$FundCategoryCopyWithImpl<$Res, FundCategory>;
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryId,
    @JsonKey(name: 'fund_type') String fundType,
    String category,
    @JsonKey(name: 'sub_category') String? subCategory,
    String? description,
    @JsonKey(name: 'typical_risk') String? typicalRisk,
    @JsonKey(name: 'ideal_horizon') String? idealHorizon,
    @JsonKey(name: 'best_for') String? bestFor,
    @JsonKey(name: 'not_suitable_for') String? notSuitableFor,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class _$FundCategoryCopyWithImpl<$Res, $Val extends FundCategory>
    implements $FundCategoryCopyWith<$Res> {
  _$FundCategoryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of FundCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? fundType = null,
    Object? category = null,
    Object? subCategory = freezed,
    Object? description = freezed,
    Object? typicalRisk = freezed,
    Object? idealHorizon = freezed,
    Object? bestFor = freezed,
    Object? notSuitableFor = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            categoryId: null == categoryId
                ? _value.categoryId
                : categoryId // ignore: cast_nullable_to_non_nullable
                      as int,
            fundType: null == fundType
                ? _value.fundType
                : fundType // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            subCategory: freezed == subCategory
                ? _value.subCategory
                : subCategory // ignore: cast_nullable_to_non_nullable
                      as String?,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            typicalRisk: freezed == typicalRisk
                ? _value.typicalRisk
                : typicalRisk // ignore: cast_nullable_to_non_nullable
                      as String?,
            idealHorizon: freezed == idealHorizon
                ? _value.idealHorizon
                : idealHorizon // ignore: cast_nullable_to_non_nullable
                      as String?,
            bestFor: freezed == bestFor
                ? _value.bestFor
                : bestFor // ignore: cast_nullable_to_non_nullable
                      as String?,
            notSuitableFor: freezed == notSuitableFor
                ? _value.notSuitableFor
                : notSuitableFor // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: freezed == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$FundCategoryImplCopyWith<$Res>
    implements $FundCategoryCopyWith<$Res> {
  factory _$$FundCategoryImplCopyWith(
    _$FundCategoryImpl value,
    $Res Function(_$FundCategoryImpl) then,
  ) = __$$FundCategoryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryId,
    @JsonKey(name: 'fund_type') String fundType,
    String category,
    @JsonKey(name: 'sub_category') String? subCategory,
    String? description,
    @JsonKey(name: 'typical_risk') String? typicalRisk,
    @JsonKey(name: 'ideal_horizon') String? idealHorizon,
    @JsonKey(name: 'best_for') String? bestFor,
    @JsonKey(name: 'not_suitable_for') String? notSuitableFor,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  });
}

/// @nodoc
class __$$FundCategoryImplCopyWithImpl<$Res>
    extends _$FundCategoryCopyWithImpl<$Res, _$FundCategoryImpl>
    implements _$$FundCategoryImplCopyWith<$Res> {
  __$$FundCategoryImplCopyWithImpl(
    _$FundCategoryImpl _value,
    $Res Function(_$FundCategoryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of FundCategory
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryId = null,
    Object? fundType = null,
    Object? category = null,
    Object? subCategory = freezed,
    Object? description = freezed,
    Object? typicalRisk = freezed,
    Object? idealHorizon = freezed,
    Object? bestFor = freezed,
    Object? notSuitableFor = freezed,
    Object? createdAt = freezed,
  }) {
    return _then(
      _$FundCategoryImpl(
        categoryId: null == categoryId
            ? _value.categoryId
            : categoryId // ignore: cast_nullable_to_non_nullable
                  as int,
        fundType: null == fundType
            ? _value.fundType
            : fundType // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        subCategory: freezed == subCategory
            ? _value.subCategory
            : subCategory // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        typicalRisk: freezed == typicalRisk
            ? _value.typicalRisk
            : typicalRisk // ignore: cast_nullable_to_non_nullable
                  as String?,
        idealHorizon: freezed == idealHorizon
            ? _value.idealHorizon
            : idealHorizon // ignore: cast_nullable_to_non_nullable
                  as String?,
        bestFor: freezed == bestFor
            ? _value.bestFor
            : bestFor // ignore: cast_nullable_to_non_nullable
                  as String?,
        notSuitableFor: freezed == notSuitableFor
            ? _value.notSuitableFor
            : notSuitableFor // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: freezed == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$FundCategoryImpl implements _FundCategory {
  const _$FundCategoryImpl({
    @JsonKey(name: 'category_id') required this.categoryId,
    @JsonKey(name: 'fund_type') required this.fundType,
    required this.category,
    @JsonKey(name: 'sub_category') this.subCategory,
    this.description,
    @JsonKey(name: 'typical_risk') this.typicalRisk,
    @JsonKey(name: 'ideal_horizon') this.idealHorizon,
    @JsonKey(name: 'best_for') this.bestFor,
    @JsonKey(name: 'not_suitable_for') this.notSuitableFor,
    @JsonKey(name: 'created_at') this.createdAt,
  });

  factory _$FundCategoryImpl.fromJson(Map<String, dynamic> json) =>
      _$$FundCategoryImplFromJson(json);

  @override
  @JsonKey(name: 'category_id')
  final int categoryId;
  @override
  @JsonKey(name: 'fund_type')
  final String fundType;
  @override
  final String category;
  @override
  @JsonKey(name: 'sub_category')
  final String? subCategory;
  @override
  final String? description;
  @override
  @JsonKey(name: 'typical_risk')
  final String? typicalRisk;
  @override
  @JsonKey(name: 'ideal_horizon')
  final String? idealHorizon;
  @override
  @JsonKey(name: 'best_for')
  final String? bestFor;
  @override
  @JsonKey(name: 'not_suitable_for')
  final String? notSuitableFor;
  @override
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  @override
  String toString() {
    return 'FundCategory(categoryId: $categoryId, fundType: $fundType, category: $category, subCategory: $subCategory, description: $description, typicalRisk: $typicalRisk, idealHorizon: $idealHorizon, bestFor: $bestFor, notSuitableFor: $notSuitableFor, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FundCategoryImpl &&
            (identical(other.categoryId, categoryId) ||
                other.categoryId == categoryId) &&
            (identical(other.fundType, fundType) ||
                other.fundType == fundType) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.subCategory, subCategory) ||
                other.subCategory == subCategory) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.typicalRisk, typicalRisk) ||
                other.typicalRisk == typicalRisk) &&
            (identical(other.idealHorizon, idealHorizon) ||
                other.idealHorizon == idealHorizon) &&
            (identical(other.bestFor, bestFor) || other.bestFor == bestFor) &&
            (identical(other.notSuitableFor, notSuitableFor) ||
                other.notSuitableFor == notSuitableFor) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    categoryId,
    fundType,
    category,
    subCategory,
    description,
    typicalRisk,
    idealHorizon,
    bestFor,
    notSuitableFor,
    createdAt,
  );

  /// Create a copy of FundCategory
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$FundCategoryImplCopyWith<_$FundCategoryImpl> get copyWith =>
      __$$FundCategoryImplCopyWithImpl<_$FundCategoryImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$FundCategoryImplToJson(this);
  }
}

abstract class _FundCategory implements FundCategory {
  const factory _FundCategory({
    @JsonKey(name: 'category_id') required final int categoryId,
    @JsonKey(name: 'fund_type') required final String fundType,
    required final String category,
    @JsonKey(name: 'sub_category') final String? subCategory,
    final String? description,
    @JsonKey(name: 'typical_risk') final String? typicalRisk,
    @JsonKey(name: 'ideal_horizon') final String? idealHorizon,
    @JsonKey(name: 'best_for') final String? bestFor,
    @JsonKey(name: 'not_suitable_for') final String? notSuitableFor,
    @JsonKey(name: 'created_at') final DateTime? createdAt,
  }) = _$FundCategoryImpl;

  factory _FundCategory.fromJson(Map<String, dynamic> json) =
      _$FundCategoryImpl.fromJson;

  @override
  @JsonKey(name: 'category_id')
  int get categoryId;
  @override
  @JsonKey(name: 'fund_type')
  String get fundType;
  @override
  String get category;
  @override
  @JsonKey(name: 'sub_category')
  String? get subCategory;
  @override
  String? get description;
  @override
  @JsonKey(name: 'typical_risk')
  String? get typicalRisk;
  @override
  @JsonKey(name: 'ideal_horizon')
  String? get idealHorizon;
  @override
  @JsonKey(name: 'best_for')
  String? get bestFor;
  @override
  @JsonKey(name: 'not_suitable_for')
  String? get notSuitableFor;
  @override
  @JsonKey(name: 'created_at')
  DateTime? get createdAt;

  /// Create a copy of FundCategory
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$FundCategoryImplCopyWith<_$FundCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

PortfolioOverlap _$PortfolioOverlapFromJson(Map<String, dynamic> json) {
  return _PortfolioOverlap.fromJson(json);
}

/// @nodoc
mixin _$PortfolioOverlap {
  double get overlapPercentage => throw _privateConstructorUsedError;
  @JsonKey(name: 'common_securities')
  int get commonSecurities => throw _privateConstructorUsedError;
  @JsonKey(name: 'common_holdings')
  List<String> get commonHoldings => throw _privateConstructorUsedError;
  List<Map<String, dynamic>> get details => throw _privateConstructorUsedError;

  /// Serializes this PortfolioOverlap to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of PortfolioOverlap
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $PortfolioOverlapCopyWith<PortfolioOverlap> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $PortfolioOverlapCopyWith<$Res> {
  factory $PortfolioOverlapCopyWith(
    PortfolioOverlap value,
    $Res Function(PortfolioOverlap) then,
  ) = _$PortfolioOverlapCopyWithImpl<$Res, PortfolioOverlap>;
  @useResult
  $Res call({
    double overlapPercentage,
    @JsonKey(name: 'common_securities') int commonSecurities,
    @JsonKey(name: 'common_holdings') List<String> commonHoldings,
    List<Map<String, dynamic>> details,
  });
}

/// @nodoc
class _$PortfolioOverlapCopyWithImpl<$Res, $Val extends PortfolioOverlap>
    implements $PortfolioOverlapCopyWith<$Res> {
  _$PortfolioOverlapCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of PortfolioOverlap
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? overlapPercentage = null,
    Object? commonSecurities = null,
    Object? commonHoldings = null,
    Object? details = null,
  }) {
    return _then(
      _value.copyWith(
            overlapPercentage: null == overlapPercentage
                ? _value.overlapPercentage
                : overlapPercentage // ignore: cast_nullable_to_non_nullable
                      as double,
            commonSecurities: null == commonSecurities
                ? _value.commonSecurities
                : commonSecurities // ignore: cast_nullable_to_non_nullable
                      as int,
            commonHoldings: null == commonHoldings
                ? _value.commonHoldings
                : commonHoldings // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            details: null == details
                ? _value.details
                : details // ignore: cast_nullable_to_non_nullable
                      as List<Map<String, dynamic>>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$PortfolioOverlapImplCopyWith<$Res>
    implements $PortfolioOverlapCopyWith<$Res> {
  factory _$$PortfolioOverlapImplCopyWith(
    _$PortfolioOverlapImpl value,
    $Res Function(_$PortfolioOverlapImpl) then,
  ) = __$$PortfolioOverlapImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    double overlapPercentage,
    @JsonKey(name: 'common_securities') int commonSecurities,
    @JsonKey(name: 'common_holdings') List<String> commonHoldings,
    List<Map<String, dynamic>> details,
  });
}

/// @nodoc
class __$$PortfolioOverlapImplCopyWithImpl<$Res>
    extends _$PortfolioOverlapCopyWithImpl<$Res, _$PortfolioOverlapImpl>
    implements _$$PortfolioOverlapImplCopyWith<$Res> {
  __$$PortfolioOverlapImplCopyWithImpl(
    _$PortfolioOverlapImpl _value,
    $Res Function(_$PortfolioOverlapImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of PortfolioOverlap
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? overlapPercentage = null,
    Object? commonSecurities = null,
    Object? commonHoldings = null,
    Object? details = null,
  }) {
    return _then(
      _$PortfolioOverlapImpl(
        overlapPercentage: null == overlapPercentage
            ? _value.overlapPercentage
            : overlapPercentage // ignore: cast_nullable_to_non_nullable
                  as double,
        commonSecurities: null == commonSecurities
            ? _value.commonSecurities
            : commonSecurities // ignore: cast_nullable_to_non_nullable
                  as int,
        commonHoldings: null == commonHoldings
            ? _value._commonHoldings
            : commonHoldings // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        details: null == details
            ? _value._details
            : details // ignore: cast_nullable_to_non_nullable
                  as List<Map<String, dynamic>>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$PortfolioOverlapImpl implements _PortfolioOverlap {
  const _$PortfolioOverlapImpl({
    required this.overlapPercentage,
    @JsonKey(name: 'common_securities') required this.commonSecurities,
    @JsonKey(name: 'common_holdings')
    required final List<String> commonHoldings,
    required final List<Map<String, dynamic>> details,
  }) : _commonHoldings = commonHoldings,
       _details = details;

  factory _$PortfolioOverlapImpl.fromJson(Map<String, dynamic> json) =>
      _$$PortfolioOverlapImplFromJson(json);

  @override
  final double overlapPercentage;
  @override
  @JsonKey(name: 'common_securities')
  final int commonSecurities;
  final List<String> _commonHoldings;
  @override
  @JsonKey(name: 'common_holdings')
  List<String> get commonHoldings {
    if (_commonHoldings is EqualUnmodifiableListView) return _commonHoldings;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_commonHoldings);
  }

  final List<Map<String, dynamic>> _details;
  @override
  List<Map<String, dynamic>> get details {
    if (_details is EqualUnmodifiableListView) return _details;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_details);
  }

  @override
  String toString() {
    return 'PortfolioOverlap(overlapPercentage: $overlapPercentage, commonSecurities: $commonSecurities, commonHoldings: $commonHoldings, details: $details)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PortfolioOverlapImpl &&
            (identical(other.overlapPercentage, overlapPercentage) ||
                other.overlapPercentage == overlapPercentage) &&
            (identical(other.commonSecurities, commonSecurities) ||
                other.commonSecurities == commonSecurities) &&
            const DeepCollectionEquality().equals(
              other._commonHoldings,
              _commonHoldings,
            ) &&
            const DeepCollectionEquality().equals(other._details, _details));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    overlapPercentage,
    commonSecurities,
    const DeepCollectionEquality().hash(_commonHoldings),
    const DeepCollectionEquality().hash(_details),
  );

  /// Create a copy of PortfolioOverlap
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$PortfolioOverlapImplCopyWith<_$PortfolioOverlapImpl> get copyWith =>
      __$$PortfolioOverlapImplCopyWithImpl<_$PortfolioOverlapImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$PortfolioOverlapImplToJson(this);
  }
}

abstract class _PortfolioOverlap implements PortfolioOverlap {
  const factory _PortfolioOverlap({
    required final double overlapPercentage,
    @JsonKey(name: 'common_securities') required final int commonSecurities,
    @JsonKey(name: 'common_holdings')
    required final List<String> commonHoldings,
    required final List<Map<String, dynamic>> details,
  }) = _$PortfolioOverlapImpl;

  factory _PortfolioOverlap.fromJson(Map<String, dynamic> json) =
      _$PortfolioOverlapImpl.fromJson;

  @override
  double get overlapPercentage;
  @override
  @JsonKey(name: 'common_securities')
  int get commonSecurities;
  @override
  @JsonKey(name: 'common_holdings')
  List<String> get commonHoldings;
  @override
  List<Map<String, dynamic>> get details;

  /// Create a copy of PortfolioOverlap
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$PortfolioOverlapImplCopyWith<_$PortfolioOverlapImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

SipCalculationResult _$SipCalculationResultFromJson(Map<String, dynamic> json) {
  return _SipCalculationResult.fromJson(json);
}

/// @nodoc
mixin _$SipCalculationResult {
  @JsonKey(name: 'total_invested')
  double get totalInvested => throw _privateConstructorUsedError;
  @JsonKey(name: 'current_value')
  double get currentValue => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_units')
  double get totalUnits => throw _privateConstructorUsedError;
  @JsonKey(name: 'absolute_return')
  double get absoluteReturn => throw _privateConstructorUsedError;
  double? get xirr => throw _privateConstructorUsedError;
  double get gain => throw _privateConstructorUsedError;
  @JsonKey(name: 'number_of_installments')
  int get numberOfInstallments => throw _privateConstructorUsedError;

  /// Serializes this SipCalculationResult to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SipCalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SipCalculationResultCopyWith<SipCalculationResult> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SipCalculationResultCopyWith<$Res> {
  factory $SipCalculationResultCopyWith(
    SipCalculationResult value,
    $Res Function(SipCalculationResult) then,
  ) = _$SipCalculationResultCopyWithImpl<$Res, SipCalculationResult>;
  @useResult
  $Res call({
    @JsonKey(name: 'total_invested') double totalInvested,
    @JsonKey(name: 'current_value') double currentValue,
    @JsonKey(name: 'total_units') double totalUnits,
    @JsonKey(name: 'absolute_return') double absoluteReturn,
    double? xirr,
    double gain,
    @JsonKey(name: 'number_of_installments') int numberOfInstallments,
  });
}

/// @nodoc
class _$SipCalculationResultCopyWithImpl<
  $Res,
  $Val extends SipCalculationResult
>
    implements $SipCalculationResultCopyWith<$Res> {
  _$SipCalculationResultCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SipCalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalInvested = null,
    Object? currentValue = null,
    Object? totalUnits = null,
    Object? absoluteReturn = null,
    Object? xirr = freezed,
    Object? gain = null,
    Object? numberOfInstallments = null,
  }) {
    return _then(
      _value.copyWith(
            totalInvested: null == totalInvested
                ? _value.totalInvested
                : totalInvested // ignore: cast_nullable_to_non_nullable
                      as double,
            currentValue: null == currentValue
                ? _value.currentValue
                : currentValue // ignore: cast_nullable_to_non_nullable
                      as double,
            totalUnits: null == totalUnits
                ? _value.totalUnits
                : totalUnits // ignore: cast_nullable_to_non_nullable
                      as double,
            absoluteReturn: null == absoluteReturn
                ? _value.absoluteReturn
                : absoluteReturn // ignore: cast_nullable_to_non_nullable
                      as double,
            xirr: freezed == xirr
                ? _value.xirr
                : xirr // ignore: cast_nullable_to_non_nullable
                      as double?,
            gain: null == gain
                ? _value.gain
                : gain // ignore: cast_nullable_to_non_nullable
                      as double,
            numberOfInstallments: null == numberOfInstallments
                ? _value.numberOfInstallments
                : numberOfInstallments // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SipCalculationResultImplCopyWith<$Res>
    implements $SipCalculationResultCopyWith<$Res> {
  factory _$$SipCalculationResultImplCopyWith(
    _$SipCalculationResultImpl value,
    $Res Function(_$SipCalculationResultImpl) then,
  ) = __$$SipCalculationResultImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'total_invested') double totalInvested,
    @JsonKey(name: 'current_value') double currentValue,
    @JsonKey(name: 'total_units') double totalUnits,
    @JsonKey(name: 'absolute_return') double absoluteReturn,
    double? xirr,
    double gain,
    @JsonKey(name: 'number_of_installments') int numberOfInstallments,
  });
}

/// @nodoc
class __$$SipCalculationResultImplCopyWithImpl<$Res>
    extends _$SipCalculationResultCopyWithImpl<$Res, _$SipCalculationResultImpl>
    implements _$$SipCalculationResultImplCopyWith<$Res> {
  __$$SipCalculationResultImplCopyWithImpl(
    _$SipCalculationResultImpl _value,
    $Res Function(_$SipCalculationResultImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SipCalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalInvested = null,
    Object? currentValue = null,
    Object? totalUnits = null,
    Object? absoluteReturn = null,
    Object? xirr = freezed,
    Object? gain = null,
    Object? numberOfInstallments = null,
  }) {
    return _then(
      _$SipCalculationResultImpl(
        totalInvested: null == totalInvested
            ? _value.totalInvested
            : totalInvested // ignore: cast_nullable_to_non_nullable
                  as double,
        currentValue: null == currentValue
            ? _value.currentValue
            : currentValue // ignore: cast_nullable_to_non_nullable
                  as double,
        totalUnits: null == totalUnits
            ? _value.totalUnits
            : totalUnits // ignore: cast_nullable_to_non_nullable
                  as double,
        absoluteReturn: null == absoluteReturn
            ? _value.absoluteReturn
            : absoluteReturn // ignore: cast_nullable_to_non_nullable
                  as double,
        xirr: freezed == xirr
            ? _value.xirr
            : xirr // ignore: cast_nullable_to_non_nullable
                  as double?,
        gain: null == gain
            ? _value.gain
            : gain // ignore: cast_nullable_to_non_nullable
                  as double,
        numberOfInstallments: null == numberOfInstallments
            ? _value.numberOfInstallments
            : numberOfInstallments // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SipCalculationResultImpl implements _SipCalculationResult {
  const _$SipCalculationResultImpl({
    @JsonKey(name: 'total_invested') required this.totalInvested,
    @JsonKey(name: 'current_value') required this.currentValue,
    @JsonKey(name: 'total_units') required this.totalUnits,
    @JsonKey(name: 'absolute_return') required this.absoluteReturn,
    this.xirr,
    required this.gain,
    @JsonKey(name: 'number_of_installments') required this.numberOfInstallments,
  });

  factory _$SipCalculationResultImpl.fromJson(Map<String, dynamic> json) =>
      _$$SipCalculationResultImplFromJson(json);

  @override
  @JsonKey(name: 'total_invested')
  final double totalInvested;
  @override
  @JsonKey(name: 'current_value')
  final double currentValue;
  @override
  @JsonKey(name: 'total_units')
  final double totalUnits;
  @override
  @JsonKey(name: 'absolute_return')
  final double absoluteReturn;
  @override
  final double? xirr;
  @override
  final double gain;
  @override
  @JsonKey(name: 'number_of_installments')
  final int numberOfInstallments;

  @override
  String toString() {
    return 'SipCalculationResult(totalInvested: $totalInvested, currentValue: $currentValue, totalUnits: $totalUnits, absoluteReturn: $absoluteReturn, xirr: $xirr, gain: $gain, numberOfInstallments: $numberOfInstallments)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SipCalculationResultImpl &&
            (identical(other.totalInvested, totalInvested) ||
                other.totalInvested == totalInvested) &&
            (identical(other.currentValue, currentValue) ||
                other.currentValue == currentValue) &&
            (identical(other.totalUnits, totalUnits) ||
                other.totalUnits == totalUnits) &&
            (identical(other.absoluteReturn, absoluteReturn) ||
                other.absoluteReturn == absoluteReturn) &&
            (identical(other.xirr, xirr) || other.xirr == xirr) &&
            (identical(other.gain, gain) || other.gain == gain) &&
            (identical(other.numberOfInstallments, numberOfInstallments) ||
                other.numberOfInstallments == numberOfInstallments));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalInvested,
    currentValue,
    totalUnits,
    absoluteReturn,
    xirr,
    gain,
    numberOfInstallments,
  );

  /// Create a copy of SipCalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SipCalculationResultImplCopyWith<_$SipCalculationResultImpl>
  get copyWith =>
      __$$SipCalculationResultImplCopyWithImpl<_$SipCalculationResultImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SipCalculationResultImplToJson(this);
  }
}

abstract class _SipCalculationResult implements SipCalculationResult {
  const factory _SipCalculationResult({
    @JsonKey(name: 'total_invested') required final double totalInvested,
    @JsonKey(name: 'current_value') required final double currentValue,
    @JsonKey(name: 'total_units') required final double totalUnits,
    @JsonKey(name: 'absolute_return') required final double absoluteReturn,
    final double? xirr,
    required final double gain,
    @JsonKey(name: 'number_of_installments')
    required final int numberOfInstallments,
  }) = _$SipCalculationResultImpl;

  factory _SipCalculationResult.fromJson(Map<String, dynamic> json) =
      _$SipCalculationResultImpl.fromJson;

  @override
  @JsonKey(name: 'total_invested')
  double get totalInvested;
  @override
  @JsonKey(name: 'current_value')
  double get currentValue;
  @override
  @JsonKey(name: 'total_units')
  double get totalUnits;
  @override
  @JsonKey(name: 'absolute_return')
  double get absoluteReturn;
  @override
  double? get xirr;
  @override
  double get gain;
  @override
  @JsonKey(name: 'number_of_installments')
  int get numberOfInstallments;

  /// Create a copy of SipCalculationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SipCalculationResultImplCopyWith<_$SipCalculationResultImpl>
  get copyWith => throw _privateConstructorUsedError;
}

SuitabilityScore _$SuitabilityScoreFromJson(Map<String, dynamic> json) {
  return _SuitabilityScore.fromJson(json);
}

/// @nodoc
mixin _$SuitabilityScore {
  int get score => throw _privateConstructorUsedError; // 0-100
  String get rating =>
      throw _privateConstructorUsedError; // Highly Suitable, Suitable, etc.
  List<String> get reasons => throw _privateConstructorUsedError;

  /// Serializes this SuitabilityScore to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SuitabilityScore
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SuitabilityScoreCopyWith<SuitabilityScore> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SuitabilityScoreCopyWith<$Res> {
  factory $SuitabilityScoreCopyWith(
    SuitabilityScore value,
    $Res Function(SuitabilityScore) then,
  ) = _$SuitabilityScoreCopyWithImpl<$Res, SuitabilityScore>;
  @useResult
  $Res call({int score, String rating, List<String> reasons});
}

/// @nodoc
class _$SuitabilityScoreCopyWithImpl<$Res, $Val extends SuitabilityScore>
    implements $SuitabilityScoreCopyWith<$Res> {
  _$SuitabilityScoreCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SuitabilityScore
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? score = null,
    Object? rating = null,
    Object? reasons = null,
  }) {
    return _then(
      _value.copyWith(
            score: null == score
                ? _value.score
                : score // ignore: cast_nullable_to_non_nullable
                      as int,
            rating: null == rating
                ? _value.rating
                : rating // ignore: cast_nullable_to_non_nullable
                      as String,
            reasons: null == reasons
                ? _value.reasons
                : reasons // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SuitabilityScoreImplCopyWith<$Res>
    implements $SuitabilityScoreCopyWith<$Res> {
  factory _$$SuitabilityScoreImplCopyWith(
    _$SuitabilityScoreImpl value,
    $Res Function(_$SuitabilityScoreImpl) then,
  ) = __$$SuitabilityScoreImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int score, String rating, List<String> reasons});
}

/// @nodoc
class __$$SuitabilityScoreImplCopyWithImpl<$Res>
    extends _$SuitabilityScoreCopyWithImpl<$Res, _$SuitabilityScoreImpl>
    implements _$$SuitabilityScoreImplCopyWith<$Res> {
  __$$SuitabilityScoreImplCopyWithImpl(
    _$SuitabilityScoreImpl _value,
    $Res Function(_$SuitabilityScoreImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SuitabilityScore
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? score = null,
    Object? rating = null,
    Object? reasons = null,
  }) {
    return _then(
      _$SuitabilityScoreImpl(
        score: null == score
            ? _value.score
            : score // ignore: cast_nullable_to_non_nullable
                  as int,
        rating: null == rating
            ? _value.rating
            : rating // ignore: cast_nullable_to_non_nullable
                  as String,
        reasons: null == reasons
            ? _value._reasons
            : reasons // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$SuitabilityScoreImpl implements _SuitabilityScore {
  const _$SuitabilityScoreImpl({
    required this.score,
    required this.rating,
    required final List<String> reasons,
  }) : _reasons = reasons;

  factory _$SuitabilityScoreImpl.fromJson(Map<String, dynamic> json) =>
      _$$SuitabilityScoreImplFromJson(json);

  @override
  final int score;
  // 0-100
  @override
  final String rating;
  // Highly Suitable, Suitable, etc.
  final List<String> _reasons;
  // Highly Suitable, Suitable, etc.
  @override
  List<String> get reasons {
    if (_reasons is EqualUnmodifiableListView) return _reasons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_reasons);
  }

  @override
  String toString() {
    return 'SuitabilityScore(score: $score, rating: $rating, reasons: $reasons)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SuitabilityScoreImpl &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            const DeepCollectionEquality().equals(other._reasons, _reasons));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    score,
    rating,
    const DeepCollectionEquality().hash(_reasons),
  );

  /// Create a copy of SuitabilityScore
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SuitabilityScoreImplCopyWith<_$SuitabilityScoreImpl> get copyWith =>
      __$$SuitabilityScoreImplCopyWithImpl<_$SuitabilityScoreImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$SuitabilityScoreImplToJson(this);
  }
}

abstract class _SuitabilityScore implements SuitabilityScore {
  const factory _SuitabilityScore({
    required final int score,
    required final String rating,
    required final List<String> reasons,
  }) = _$SuitabilityScoreImpl;

  factory _SuitabilityScore.fromJson(Map<String, dynamic> json) =
      _$SuitabilityScoreImpl.fromJson;

  @override
  int get score; // 0-100
  @override
  String get rating; // Highly Suitable, Suitable, etc.
  @override
  List<String> get reasons;

  /// Create a copy of SuitabilityScore
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SuitabilityScoreImplCopyWith<_$SuitabilityScoreImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
