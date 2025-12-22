import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund_models.freezed.dart';
part 'fund_models.g.dart';

// Fund Master Model
@freezed
class FundMaster with _$FundMaster {
  const factory FundMaster({
    required String schemeCode,
    required String schemeName,
    required String amcName,
    String? category,
    String? subCategory,
    @JsonKey(name: 'fund_type') String? fundType,
    @JsonKey(name: 'launch_date') DateTime? launchDate,
    String? isin,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'closure_date') DateTime? closureDate,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _FundMaster;

  factory FundMaster.fromJson(Map<String, dynamic> json) => _$FundMasterFromJson(json);
}

// NAV History Model
@freezed
class NavHistory with _$NavHistory {
  const factory NavHistory({
    required int id,
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'nav_date') required DateTime navDate,
    @JsonKey(name: 'nav_value') required double navValue,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _NavHistory;

  factory NavHistory.fromJson(Map<String, dynamic> json) => _$NavHistoryFromJson(json);
}

// Fund Performance Model
@freezed
class FundPerformance with _$FundPerformance {
  const factory FundPerformance({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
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
  }) = _FundPerformance;

  factory FundPerformance.fromJson(Map<String, dynamic> json) => _$FundPerformanceFromJson(json);
}

// Fund Metrics Model
@freezed
class FundMetrics with _$FundMetrics {
  const factory FundMetrics({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
    double? aum, // in Crores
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
  }) = _FundMetrics;

  factory FundMetrics.fromJson(Map<String, dynamic> json) => _$FundMetricsFromJson(json);
}

// Portfolio Holdings Model
@freezed
class PortfolioHolding with _$PortfolioHolding {
  const factory PortfolioHolding({
    required int id,
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
    @JsonKey(name: 'holding_type') String? holdingType,
    @JsonKey(name: 'security_name') required String securityName,
    String? isin,
    String? sector,
    required double percentage,
    @JsonKey(name: 'market_value') double? marketValue,
    double? quantity,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _PortfolioHolding;

  factory PortfolioHolding.fromJson(Map<String, dynamic> json) => _$PortfolioHoldingFromJson(json);
}

// Asset Allocation Model
@freezed
class AssetAllocation with _$AssetAllocation {
  const factory AssetAllocation({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
    @JsonKey(name: 'asset_type') required String assetType,
    @JsonKey(name: 'sub_type') String? subType,
    required double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _AssetAllocation;

  factory AssetAllocation.fromJson(Map<String, dynamic> json) => _$AssetAllocationFromJson(json);
}

// Sector Allocation Model
@freezed
class SectorAllocation with _$SectorAllocation {
  const factory SectorAllocation({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
    @JsonKey(name: 'sector_name') required String sectorName,
    required double percentage,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _SectorAllocation;

  factory SectorAllocation.fromJson(Map<String, dynamic> json) => _$SectorAllocationFromJson(json);
}

// Risk Profile Model
@freezed
class RiskProfile with _$RiskProfile {
  const factory RiskProfile({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'as_of_date') required DateTime asOfDate,
    @JsonKey(name: 'risk_o_meter') String? riskOMeter,
    @JsonKey(name: 'volatility_3y') double? volatility3y,
    @JsonKey(name: 'max_drawdown') double? maxDrawdown,
    @JsonKey(name: 'value_at_risk') double? valueAtRisk,
    @JsonKey(name: 'downside_capture') double? downsideCapture,
    @JsonKey(name: 'upside_capture') double? upsideCapture,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _RiskProfile;

  factory RiskProfile.fromJson(Map<String, dynamic> json) => _$RiskProfileFromJson(json);
}

// Fund Manager Model
@freezed
class FundManager with _$FundManager {
  const factory FundManager({
    @JsonKey(name: 'manager_id') required int managerId,
    @JsonKey(name: 'manager_name') required String managerName,
    String? qualification,
    @JsonKey(name: 'experience_years') int? experienceYears,
    String? bio,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _FundManager;

  factory FundManager.fromJson(Map<String, dynamic> json) => _$FundManagerFromJson(json);
}

// Scheme Manager Model
@freezed
class SchemeManager with _$SchemeManager {
  const factory SchemeManager({
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'manager_id') required int managerId,
    @JsonKey(name: 'start_date') required DateTime startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    @JsonKey(name: 'is_current') @Default(true) bool isCurrent,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _SchemeManager;

  factory SchemeManager.fromJson(Map<String, dynamic> json) => _$SchemeManagerFromJson(json);
}

// Benchmark Model
@freezed
class Benchmark with _$Benchmark {
  const factory Benchmark({
    @JsonKey(name: 'benchmark_id') required int benchmarkId,
    @JsonKey(name: 'benchmark_name') required String benchmarkName,
    @JsonKey(name: 'index_type') String? indexType,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Benchmark;

  factory Benchmark.fromJson(Map<String, dynamic> json) => _$BenchmarkFromJson(json);
}

// Fund Alert Model
@freezed
class FundAlert with _$FundAlert {
  const factory FundAlert({
    required int id,
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'alert_type') required String alertType,
    @JsonKey(name: 'alert_message') required String alertMessage,
    @JsonKey(name: 'old_value') String? oldValue,
    @JsonKey(name: 'new_value') String? newValue,
    @JsonKey(name: 'alert_date') required DateTime alertDate,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _FundAlert;

  factory FundAlert.fromJson(Map<String, dynamic> json) => _$FundAlertFromJson(json);
}

// Client Fund Holding Model
@freezed
class ClientFundHolding with _$ClientFundHolding {
  const factory ClientFundHolding({
    required int id,
    @JsonKey(name: 'client_id') required String clientId,
    @JsonKey(name: 'scheme_code') required String schemeCode,
    @JsonKey(name: 'purchase_date') required DateTime purchaseDate,
    @JsonKey(name: 'purchase_nav') required double purchaseNav,
    required double units,
    @JsonKey(name: 'investment_amount') required double investmentAmount,
    @JsonKey(name: 'is_sip') @Default(false) bool isSip,
    @JsonKey(name: 'sip_frequency') String? sipFrequency,
    @JsonKey(name: 'sip_amount') double? sipAmount,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'redemption_date') DateTime? redemptionDate,
    @JsonKey(name: 'redemption_nav') double? redemptionNav,
    @JsonKey(name: 'redemption_amount') double? redemptionAmount,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _ClientFundHolding;

  factory ClientFundHolding.fromJson(Map<String, dynamic> json) => _$ClientFundHoldingFromJson(json);
}

// Comprehensive Fund Detail Model (combines all related data)
@freezed
class FundDetail with _$FundDetail {
  const factory FundDetail({
    required FundMaster fund,
    FundPerformance? performance,
    FundMetrics? metrics,
    RiskProfile? riskProfile,
    List<PortfolioHolding>? topHoldings,
    List<AssetAllocation>? assetAllocation,
    List<SectorAllocation>? sectorAllocation,
    List<FundManager>? managers,
    Benchmark? primaryBenchmark,
    NavHistory? latestNav,
  }) = _FundDetail;

  factory FundDetail.fromJson(Map<String, dynamic> json) => _$FundDetailFromJson(json);
}

// Fund Category Model
@freezed
class FundCategory with _$FundCategory {
  const factory FundCategory({
    @JsonKey(name: 'category_id') required int categoryId,
    @JsonKey(name: 'fund_type') required String fundType,
    required String category,
    @JsonKey(name: 'sub_category') String? subCategory,
    String? description,
    @JsonKey(name: 'typical_risk') String? typicalRisk,
    @JsonKey(name: 'ideal_horizon') String? idealHorizon,
    @JsonKey(name: 'best_for') String? bestFor,
    @JsonKey(name: 'not_suitable_for') String? notSuitableFor,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _FundCategory;

  factory FundCategory.fromJson(Map<String, dynamic> json) => _$FundCategoryFromJson(json);
}

// Portfolio Overlap Result
@freezed
class PortfolioOverlap with _$PortfolioOverlap {
  const factory PortfolioOverlap({
    required double overlapPercentage,
    @JsonKey(name: 'common_securities') required int commonSecurities,
    @JsonKey(name: 'common_holdings') required List<String> commonHoldings,
    required List<Map<String, dynamic>> details,
  }) = _PortfolioOverlap;

  factory PortfolioOverlap.fromJson(Map<String, dynamic> json) => _$PortfolioOverlapFromJson(json);
}

// SIP Calculation Result
@freezed
class SipCalculationResult with _$SipCalculationResult {
  const factory SipCalculationResult({
    @JsonKey(name: 'total_invested') required double totalInvested,
    @JsonKey(name: 'current_value') required double currentValue,
    @JsonKey(name: 'total_units') required double totalUnits,
    @JsonKey(name: 'absolute_return') required double absoluteReturn,
    double? xirr,
    required double gain,
    @JsonKey(name: 'number_of_installments') required int numberOfInstallments,
  }) = _SipCalculationResult;

  factory SipCalculationResult.fromJson(Map<String, dynamic> json) => _$SipCalculationResultFromJson(json);
}

// Suitability Score Result
@freezed
class SuitabilityScore with _$SuitabilityScore {
  const factory SuitabilityScore({
    required int score, // 0-100
    required String rating, // Highly Suitable, Suitable, etc.
    required List<String> reasons,
  }) = _SuitabilityScore;

  factory SuitabilityScore.fromJson(Map<String, dynamic> json) => _$SuitabilityScoreFromJson(json);
}









