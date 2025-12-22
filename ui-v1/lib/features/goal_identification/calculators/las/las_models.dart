/// Models for LAS (Loan Against Securities) Calculator
class LasInputs {
  final double portfolioCurrent;
  final double equityPct;
  final double amountRequired;
  final int tenureMonths;
  final double loanRateAnnual;
  final double returnRateAnnual;
  final double currentSip;
  final SipAction sipAction;
  final double sipReducePct;
  final double allCostsMisc;
  final bool includeTax;
  final bool includeDividends;

  const LasInputs({
    required this.portfolioCurrent,
    required this.equityPct,
    required this.amountRequired,
    required this.tenureMonths,
    required this.loanRateAnnual,
    required this.returnRateAnnual,
    required this.currentSip,
    required this.sipAction,
    required this.sipReducePct,
    required this.allCostsMisc,
    this.includeTax = false,
    this.includeDividends = false,
  });

  double get debtPct => 100 - equityPct;

  Map<String, dynamic> toJson() {
    return {
      'portfolio_current': portfolioCurrent,
      'equity_pct': equityPct,
      'amount_required': amountRequired,
      'tenure_months': tenureMonths,
      'loan_rate_annual': loanRateAnnual,
      'return_rate_annual': returnRateAnnual,
      'current_sip': currentSip,
      'sip_action': sipAction.name,
      'sip_reduce_pct': sipReducePct,
      'all_costs_misc': allCostsMisc,
      'include_tax': includeTax,
      'include_dividends': includeDividends,
    };
  }

  factory LasInputs.fromJson(Map<String, dynamic> json) {
    return LasInputs(
      portfolioCurrent: (json['portfolio_current'] ?? 0.0).toDouble(),
      equityPct: (json['equity_pct'] ?? 0.0).toDouble(),
      amountRequired: (json['amount_required'] ?? 0.0).toDouble(),
      tenureMonths: json['tenure_months'] ?? 12,
      loanRateAnnual: (json['loan_rate_annual'] ?? 12.0).toDouble(),
      returnRateAnnual: (json['return_rate_annual'] ?? 12.0).toDouble(),
      currentSip: (json['current_sip'] ?? 0.0).toDouble(),
      sipAction: SipAction.values.firstWhere(
        (e) => e.name == json['sip_action'],
        orElse: () => SipAction.remainSame,
      ),
      sipReducePct: (json['sip_reduce_pct'] ?? 0.0).toDouble(),
      allCostsMisc: (json['all_costs_misc'] ?? 0.0).toDouble(),
      includeTax: json['include_tax'] ?? false,
      includeDividends: json['include_dividends'] ?? false,
    );
  }
}

enum SipAction {
  remainSame,
  reduceBy,
  stop,
}

class AmortizationRow {
  final int month;
  final double emi;
  final double interest;
  final double principal;
  final double outstanding;

  const AmortizationRow({
    required this.month,
    required this.emi,
    required this.interest,
    required this.principal,
    required this.outstanding,
  });
}

class LasResult {
  // LTV calculations
  final double equityValue;
  final double debtValue;
  final double maxDraw;
  final double loanPrincipal;
  final double shortfall;

  // Loan calculations
  final double emi;
  final double totalInterestPaid;
  final double totalCashOutEmis;

  // Portfolio growth
  final double futurePortfolioNoRedeem;
  final double futurePortfolioRedeem;
  final double opportunityCost;

  // Effective SIP
  final double effectiveSip;

  // Comparison KPIs
  final double netCostLoan;
  final double netCostRedeem;
  final double monthlyCashflowImpact;
  final Recommendation recommendation;

  // Amortization schedule
  final List<AmortizationRow> amortizationSchedule;

  const LasResult({
    required this.equityValue,
    required this.debtValue,
    required this.maxDraw,
    required this.loanPrincipal,
    required this.shortfall,
    required this.emi,
    required this.totalInterestPaid,
    required this.totalCashOutEmis,
    required this.futurePortfolioNoRedeem,
    required this.futurePortfolioRedeem,
    required this.opportunityCost,
    required this.effectiveSip,
    required this.netCostLoan,
    required this.netCostRedeem,
    required this.monthlyCashflowImpact,
    required this.recommendation,
    required this.amortizationSchedule,
  });

  Map<String, dynamic> toJson() {
    return {
      'equity_value': equityValue,
      'debt_value': debtValue,
      'max_draw': maxDraw,
      'loan_principal': loanPrincipal,
      'shortfall': shortfall,
      'emi': emi,
      'total_interest_paid': totalInterestPaid,
      'total_cash_out_emis': totalCashOutEmis,
      'future_portfolio_no_redeem': futurePortfolioNoRedeem,
      'future_portfolio_redeem': futurePortfolioRedeem,
      'opportunity_cost': opportunityCost,
      'effective_sip': effectiveSip,
      'net_cost_loan': netCostLoan,
      'net_cost_redeem': netCostRedeem,
      'monthly_cashflow_impact': monthlyCashflowImpact,
      'recommendation': recommendation.name,
      'amortization_schedule': amortizationSchedule.map((r) => {
            'month': r.month,
            'emi': r.emi,
            'interest': r.interest,
            'principal': r.principal,
            'outstanding': r.outstanding,
          }).toList(),
    };
  }
}

enum Recommendation {
  loan,
  redeem,
  tie,
}



















