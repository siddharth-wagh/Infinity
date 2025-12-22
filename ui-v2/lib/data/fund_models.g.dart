// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fund_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FundMasterImpl _$$FundMasterImplFromJson(Map<String, dynamic> json) =>
    _$FundMasterImpl(
      schemeCode: json['scheme_code'] as String,
      schemeName: json['scheme_name'] as String,
      amcName: json['amc_name'] as String,
      category: json['category'] as String?,
      subCategory: json['sub_category'] as String?,
      fundType: json['fund_type'] as String?,
      launchDate: json['launch_date'] == null
          ? null
          : DateTime.parse(json['launch_date'] as String),
      isin: json['isin'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      closureDate: json['closure_date'] == null
          ? null
          : DateTime.parse(json['closure_date'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$FundMasterImplToJson(_$FundMasterImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'scheme_name': instance.schemeName,
      'amc_name': instance.amcName,
      'category': instance.category,
      'sub_category': instance.subCategory,
      'fund_type': instance.fundType,
      'launch_date': instance.launchDate?.toIso8601String(),
      'isin': instance.isin,
      'is_active': instance.isActive,
      'closure_date': instance.closureDate?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$NavHistoryImpl _$$NavHistoryImplFromJson(Map<String, dynamic> json) =>
    _$NavHistoryImpl(
      id: (json['id'] as num).toInt(),
      schemeCode: json['scheme_code'] as String,
      navDate: DateTime.parse(json['nav_date'] as String),
      navValue: (json['nav_value'] as num).toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$NavHistoryImplToJson(_$NavHistoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheme_code': instance.schemeCode,
      'nav_date': instance.navDate.toIso8601String(),
      'nav_value': instance.navValue,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$FundPerformanceImpl _$$FundPerformanceImplFromJson(
        Map<String, dynamic> json) =>
    _$FundPerformanceImpl(
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      return1m: (json['return_1m'] as num?)?.toDouble(),
      return3m: (json['return_3m'] as num?)?.toDouble(),
      return6m: (json['return_6m'] as num?)?.toDouble(),
      return1y: (json['return_1y'] as num?)?.toDouble(),
      return3y: (json['return_3y'] as num?)?.toDouble(),
      return5y: (json['return_5y'] as num?)?.toDouble(),
      return10y: (json['return_10y'] as num?)?.toDouble(),
      returnSinceInception:
          (json['return_since_inception'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$FundPerformanceImplToJson(
        _$FundPerformanceImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'return_1m': instance.return1m,
      'return_3m': instance.return3m,
      'return_6m': instance.return6m,
      'return_1y': instance.return1y,
      'return_3y': instance.return3y,
      'return_5y': instance.return5y,
      'return_10y': instance.return10y,
      'return_since_inception': instance.returnSinceInception,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$FundMetricsImpl _$$FundMetricsImplFromJson(Map<String, dynamic> json) =>
    _$FundMetricsImpl(
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      aum: (json['aum'] as num?)?.toDouble(),
      expenseRatio: (json['expense_ratio'] as num?)?.toDouble(),
      exitLoad: json['exit_load'] as String?,
      minimumInvestment: (json['minimum_investment'] as num?)?.toDouble(),
      minimumSip: (json['minimum_sip'] as num?)?.toDouble(),
      sharpeRatio: (json['sharpe_ratio'] as num?)?.toDouble(),
      sortinoRatio: (json['sortino_ratio'] as num?)?.toDouble(),
      standardDeviation: (json['standard_deviation'] as num?)?.toDouble(),
      beta: (json['beta'] as num?)?.toDouble(),
      alpha: (json['alpha'] as num?)?.toDouble(),
      rSquared: (json['r_squared'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$FundMetricsImplToJson(_$FundMetricsImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'aum': instance.aum,
      'expense_ratio': instance.expenseRatio,
      'exit_load': instance.exitLoad,
      'minimum_investment': instance.minimumInvestment,
      'minimum_sip': instance.minimumSip,
      'sharpe_ratio': instance.sharpeRatio,
      'sortino_ratio': instance.sortinoRatio,
      'standard_deviation': instance.standardDeviation,
      'beta': instance.beta,
      'alpha': instance.alpha,
      'r_squared': instance.rSquared,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$PortfolioHoldingImpl _$$PortfolioHoldingImplFromJson(
        Map<String, dynamic> json) =>
    _$PortfolioHoldingImpl(
      id: (json['id'] as num).toInt(),
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      holdingType: json['holding_type'] as String?,
      securityName: json['security_name'] as String,
      isin: json['isin'] as String?,
      sector: json['sector'] as String?,
      percentage: (json['percentage'] as num).toDouble(),
      marketValue: (json['market_value'] as num?)?.toDouble(),
      quantity: (json['quantity'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$PortfolioHoldingImplToJson(
        _$PortfolioHoldingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'holding_type': instance.holdingType,
      'security_name': instance.securityName,
      'isin': instance.isin,
      'sector': instance.sector,
      'percentage': instance.percentage,
      'market_value': instance.marketValue,
      'quantity': instance.quantity,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$AssetAllocationImpl _$$AssetAllocationImplFromJson(
        Map<String, dynamic> json) =>
    _$AssetAllocationImpl(
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      assetType: json['asset_type'] as String,
      subType: json['sub_type'] as String?,
      percentage: (json['percentage'] as num).toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$AssetAllocationImplToJson(
        _$AssetAllocationImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'asset_type': instance.assetType,
      'sub_type': instance.subType,
      'percentage': instance.percentage,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$SectorAllocationImpl _$$SectorAllocationImplFromJson(
        Map<String, dynamic> json) =>
    _$SectorAllocationImpl(
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      sectorName: json['sector_name'] as String,
      percentage: (json['percentage'] as num).toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$SectorAllocationImplToJson(
        _$SectorAllocationImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'sector_name': instance.sectorName,
      'percentage': instance.percentage,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$RiskProfileImpl _$$RiskProfileImplFromJson(Map<String, dynamic> json) =>
    _$RiskProfileImpl(
      schemeCode: json['scheme_code'] as String,
      asOfDate: DateTime.parse(json['as_of_date'] as String),
      riskOMeter: json['risk_o_meter'] as String?,
      volatility3y: (json['volatility_3y'] as num?)?.toDouble(),
      maxDrawdown: (json['max_drawdown'] as num?)?.toDouble(),
      valueAtRisk: (json['value_at_risk'] as num?)?.toDouble(),
      downsideCapture: (json['downside_capture'] as num?)?.toDouble(),
      upsideCapture: (json['upside_capture'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$RiskProfileImplToJson(_$RiskProfileImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'as_of_date': instance.asOfDate.toIso8601String(),
      'risk_o_meter': instance.riskOMeter,
      'volatility_3y': instance.volatility3y,
      'max_drawdown': instance.maxDrawdown,
      'value_at_risk': instance.valueAtRisk,
      'downside_capture': instance.downsideCapture,
      'upside_capture': instance.upsideCapture,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$FundManagerImpl _$$FundManagerImplFromJson(Map<String, dynamic> json) =>
    _$FundManagerImpl(
      managerId: (json['manager_id'] as num).toInt(),
      managerName: json['manager_name'] as String,
      qualification: json['qualification'] as String?,
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      bio: json['bio'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$FundManagerImplToJson(_$FundManagerImpl instance) =>
    <String, dynamic>{
      'manager_id': instance.managerId,
      'manager_name': instance.managerName,
      'qualification': instance.qualification,
      'experience_years': instance.experienceYears,
      'bio': instance.bio,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$SchemeManagerImpl _$$SchemeManagerImplFromJson(Map<String, dynamic> json) =>
    _$SchemeManagerImpl(
      schemeCode: json['scheme_code'] as String,
      managerId: (json['manager_id'] as num).toInt(),
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      isCurrent: json['is_current'] as bool? ?? true,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$SchemeManagerImplToJson(
        _$SchemeManagerImpl instance) =>
    <String, dynamic>{
      'scheme_code': instance.schemeCode,
      'manager_id': instance.managerId,
      'start_date': instance.startDate.toIso8601String(),
      'end_date': instance.endDate?.toIso8601String(),
      'is_current': instance.isCurrent,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$BenchmarkImpl _$$BenchmarkImplFromJson(Map<String, dynamic> json) =>
    _$BenchmarkImpl(
      benchmarkId: (json['benchmark_id'] as num).toInt(),
      benchmarkName: json['benchmark_name'] as String,
      indexType: json['index_type'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$BenchmarkImplToJson(_$BenchmarkImpl instance) =>
    <String, dynamic>{
      'benchmark_id': instance.benchmarkId,
      'benchmark_name': instance.benchmarkName,
      'index_type': instance.indexType,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$FundAlertImpl _$$FundAlertImplFromJson(Map<String, dynamic> json) =>
    _$FundAlertImpl(
      id: (json['id'] as num).toInt(),
      schemeCode: json['scheme_code'] as String,
      alertType: json['alert_type'] as String,
      alertMessage: json['alert_message'] as String,
      oldValue: json['old_value'] as String?,
      newValue: json['new_value'] as String?,
      alertDate: DateTime.parse(json['alert_date'] as String),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$FundAlertImplToJson(_$FundAlertImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'scheme_code': instance.schemeCode,
      'alert_type': instance.alertType,
      'alert_message': instance.alertMessage,
      'old_value': instance.oldValue,
      'new_value': instance.newValue,
      'alert_date': instance.alertDate.toIso8601String(),
      'is_read': instance.isRead,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$ClientFundHoldingImpl _$$ClientFundHoldingImplFromJson(
        Map<String, dynamic> json) =>
    _$ClientFundHoldingImpl(
      id: (json['id'] as num).toInt(),
      clientId: json['client_id'] as String,
      schemeCode: json['scheme_code'] as String,
      purchaseDate: DateTime.parse(json['purchase_date'] as String),
      purchaseNav: (json['purchase_nav'] as num).toDouble(),
      units: (json['units'] as num).toDouble(),
      investmentAmount: (json['investment_amount'] as num).toDouble(),
      isSip: json['is_sip'] as bool? ?? false,
      sipFrequency: json['sip_frequency'] as String?,
      sipAmount: (json['sip_amount'] as num?)?.toDouble(),
      isActive: json['is_active'] as bool? ?? true,
      redemptionDate: json['redemption_date'] == null
          ? null
          : DateTime.parse(json['redemption_date'] as String),
      redemptionNav: (json['redemption_nav'] as num?)?.toDouble(),
      redemptionAmount: (json['redemption_amount'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$$ClientFundHoldingImplToJson(
        _$ClientFundHoldingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'client_id': instance.clientId,
      'scheme_code': instance.schemeCode,
      'purchase_date': instance.purchaseDate.toIso8601String(),
      'purchase_nav': instance.purchaseNav,
      'units': instance.units,
      'investment_amount': instance.investmentAmount,
      'is_sip': instance.isSip,
      'sip_frequency': instance.sipFrequency,
      'sip_amount': instance.sipAmount,
      'is_active': instance.isActive,
      'redemption_date': instance.redemptionDate?.toIso8601String(),
      'redemption_nav': instance.redemptionNav,
      'redemption_amount': instance.redemptionAmount,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };

_$FundDetailImpl _$$FundDetailImplFromJson(Map<String, dynamic> json) =>
    _$FundDetailImpl(
      fund: FundMaster.fromJson(json['fund'] as Map<String, dynamic>),
      performance: json['performance'] == null
          ? null
          : FundPerformance.fromJson(
              json['performance'] as Map<String, dynamic>),
      metrics: json['metrics'] == null
          ? null
          : FundMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
      riskProfile: json['risk_profile'] == null
          ? null
          : RiskProfile.fromJson(
              json['risk_profile'] as Map<String, dynamic>),
      topHoldings: (json['top_holdings'] as List<dynamic>?)
          ?.map((e) => PortfolioHolding.fromJson(e as Map<String, dynamic>))
          .toList(),
      assetAllocation: (json['asset_allocation'] as List<dynamic>?)
          ?.map((e) => AssetAllocation.fromJson(e as Map<String, dynamic>))
          .toList(),
      sectorAllocation: (json['sector_allocation'] as List<dynamic>?)
          ?.map((e) => SectorAllocation.fromJson(e as Map<String, dynamic>))
          .toList(),
      managers: (json['managers'] as List<dynamic>?)
          ?.map((e) => FundManager.fromJson(e as Map<String, dynamic>))
          .toList(),
      primaryBenchmark: json['primary_benchmark'] == null
          ? null
          : Benchmark.fromJson(
              json['primary_benchmark'] as Map<String, dynamic>),
      latestNav: json['latest_nav'] == null
          ? null
          : NavHistory.fromJson(
              json['latest_nav'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$$FundDetailImplToJson(_$FundDetailImpl instance) =>
    <String, dynamic>{
      'fund': instance.fund,
      'performance': instance.performance,
      'metrics': instance.metrics,
      'risk_profile': instance.riskProfile,
      'top_holdings': instance.topHoldings,
      'asset_allocation': instance.assetAllocation,
      'sector_allocation': instance.sectorAllocation,
      'managers': instance.managers,
      'primary_benchmark': instance.primaryBenchmark,
      'latest_nav': instance.latestNav,
    };

_$FundCategoryImpl _$$FundCategoryImplFromJson(Map<String, dynamic> json) =>
    _$FundCategoryImpl(
      categoryId: (json['category_id'] as num).toInt(),
      fundType: json['fund_type'] as String,
      category: json['category'] as String,
      subCategory: json['sub_category'] as String?,
      description: json['description'] as String?,
      typicalRisk: json['typical_risk'] as String?,
      idealHorizon: json['ideal_horizon'] as String?,
      bestFor: json['best_for'] as String?,
      notSuitableFor: json['not_suitable_for'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$$FundCategoryImplToJson(_$FundCategoryImpl instance) =>
    <String, dynamic>{
      'category_id': instance.categoryId,
      'fund_type': instance.fundType,
      'category': instance.category,
      'sub_category': instance.subCategory,
      'description': instance.description,
      'typical_risk': instance.typicalRisk,
      'ideal_horizon': instance.idealHorizon,
      'best_for': instance.bestFor,
      'not_suitable_for': instance.notSuitableFor,
      'created_at': instance.createdAt?.toIso8601String(),
    };

_$PortfolioOverlapImpl _$$PortfolioOverlapImplFromJson(
        Map<String, dynamic> json) =>
    _$PortfolioOverlapImpl(
      overlapPercentage: (json['overlap_percentage'] as num).toDouble(),
      commonSecurities: (json['common_securities'] as num).toInt(),
      commonHoldings: (json['common_holdings'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      details: (json['details'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$$PortfolioOverlapImplToJson(
        _$PortfolioOverlapImpl instance) =>
    <String, dynamic>{
      'overlap_percentage': instance.overlapPercentage,
      'common_securities': instance.commonSecurities,
      'common_holdings': instance.commonHoldings,
      'details': instance.details,
    };

_$SipCalculationResultImpl _$$SipCalculationResultImplFromJson(
        Map<String, dynamic> json) =>
    _$SipCalculationResultImpl(
      totalInvested: (json['total_invested'] as num).toDouble(),
      currentValue: (json['current_value'] as num).toDouble(),
      totalUnits: (json['total_units'] as num).toDouble(),
      absoluteReturn: (json['absolute_return'] as num).toDouble(),
      xirr: (json['xirr'] as num?)?.toDouble(),
      gain: (json['gain'] as num).toDouble(),
      numberOfInstallments: (json['number_of_installments'] as num).toInt(),
    );

Map<String, dynamic> _$$SipCalculationResultImplToJson(
        _$SipCalculationResultImpl instance) =>
    <String, dynamic>{
      'total_invested': instance.totalInvested,
      'current_value': instance.currentValue,
      'total_units': instance.totalUnits,
      'absolute_return': instance.absoluteReturn,
      'xirr': instance.xirr,
      'gain': instance.gain,
      'number_of_installments': instance.numberOfInstallments,
    };

_$SuitabilityScoreImpl _$$SuitabilityScoreImplFromJson(
        Map<String, dynamic> json) =>
    _$SuitabilityScoreImpl(
      score: (json['score'] as num).toInt(),
      rating: json['rating'] as String,
      reasons: (json['reasons'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$$SuitabilityScoreImplToJson(
        _$SuitabilityScoreImpl instance) =>
    <String, dynamic>{
      'score': instance.score,
      'rating': instance.rating,
      'reasons': instance.reasons,
    };

