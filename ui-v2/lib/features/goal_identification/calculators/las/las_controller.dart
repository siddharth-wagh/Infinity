import 'dart:math' as math;
import 'las_models.dart';

class LasController {
  // Constants
  static const double ltvEquity = 0.50;
  static const double ltvDebt = 0.75;
  static const int compounding = 12; // monthly

  /// Calculate LAS results
  LasResult calculate(LasInputs inputs) {
    // Derived values
    final equityValue = inputs.portfolioCurrent * inputs.equityPct / 100;
    final debtValue = inputs.portfolioCurrent - equityValue;
    final maxDraw = equityValue * ltvEquity + debtValue * ltvDebt;
    final loanPrincipal = math.min(inputs.amountRequired, maxDraw);
    final shortfall = inputs.amountRequired > maxDraw
        ? inputs.amountRequired - maxDraw
        : 0.0;

    // Monthly rates
    final rLoanMonthly = inputs.loanRateAnnual / 12 / 100;
    final rReturnMonthly = inputs.returnRateAnnual / 12 / 100;

    // Calculate EMI (reducing balance)
    final emi = _calculateEmi(loanPrincipal, rLoanMonthly, inputs.tenureMonths);

    // Calculate amortization schedule
    final amortizationSchedule = _calculateAmortization(
      loanPrincipal,
      emi,
      rLoanMonthly,
      inputs.tenureMonths,
    );

    // Total interest paid
    final totalInterestPaid = amortizationSchedule
            .map((r) => r.interest)
            .fold(0.0, (a, b) => a + b) +
        inputs.allCostsMisc;

    // Total cash out (EMIs + costs)
    final totalCashOutEmis = emi * inputs.tenureMonths + inputs.allCostsMisc;

    // Effective SIP based on action
    final effectiveSip = _calculateEffectiveSip(
      inputs.currentSip,
      inputs.sipAction,
      inputs.sipReducePct,
    );

    // Portfolio growth scenarios
    final futurePortfolioNoRedeem = _calculateFutureValue(
      inputs.portfolioCurrent,
      rReturnMonthly,
      inputs.tenureMonths,
      effectiveSip,
    );

    final portfolioAfterRedeemStart = inputs.portfolioCurrent - inputs.amountRequired;
    final futurePortfolioRedeem = _calculateFutureValue(
      portfolioAfterRedeemStart,
      rReturnMonthly,
      inputs.tenureMonths,
      effectiveSip,
    );

    final opportunityCost = futurePortfolioNoRedeem - futurePortfolioRedeem;

    // Comparison KPIs
    final netCostLoan = totalInterestPaid;
    final netCostRedeem = opportunityCost;
    final monthlyCashflowImpact = emi - (inputs.currentSip - effectiveSip);

    // Recommendation
    final recommendation = _getRecommendation(netCostLoan, netCostRedeem);

    return LasResult(
      equityValue: equityValue,
      debtValue: debtValue,
      maxDraw: maxDraw,
      loanPrincipal: loanPrincipal,
      shortfall: shortfall,
      emi: emi,
      totalInterestPaid: totalInterestPaid,
      totalCashOutEmis: totalCashOutEmis,
      futurePortfolioNoRedeem: futurePortfolioNoRedeem,
      futurePortfolioRedeem: futurePortfolioRedeem,
      opportunityCost: opportunityCost,
      effectiveSip: effectiveSip,
      netCostLoan: netCostLoan,
      netCostRedeem: netCostRedeem,
      monthlyCashflowImpact: monthlyCashflowImpact,
      recommendation: recommendation,
      amortizationSchedule: amortizationSchedule,
    );
  }

  /// Calculate EMI using reducing balance formula
  /// EMI = P * r * (1+r)^n / ((1+r)^n - 1)
  double _calculateEmi(double principal, double rate, int tenureMonths) {
    if (rate == 0) {
      return principal / tenureMonths;
    }

    final onePlusRate = 1 + rate;
    final onePlusRatePowerN = math.pow(onePlusRate, tenureMonths).toDouble();
    final numerator = principal * rate * onePlusRatePowerN;
    final denominator = onePlusRatePowerN - 1;

    return numerator / denominator;
  }

  /// Calculate amortization schedule
  List<AmortizationRow> _calculateAmortization(
    double principal,
    double emi,
    double rate,
    int tenureMonths,
  ) {
    final schedule = <AmortizationRow>[];
    double outstanding = principal;

    for (int month = 1; month <= tenureMonths; month++) {
      final interest = outstanding * rate;
      final principalPayment = emi - interest;
      outstanding = math.max(0, outstanding - principalPayment);

      schedule.add(AmortizationRow(
        month: month,
        emi: emi,
        interest: interest,
        principal: principalPayment,
        outstanding: outstanding,
      ));
    }

    return schedule;
  }

  /// Calculate effective SIP based on action
  double _calculateEffectiveSip(
    double currentSip,
    SipAction action,
    double reducePct,
  ) {
    switch (action) {
      case SipAction.remainSame:
        return currentSip;
      case SipAction.reduceBy:
        return currentSip * (1 - reducePct / 100);
      case SipAction.stop:
        return 0.0;
    }
  }

  /// Calculate future value of portfolio with SIP
  /// FV(P, r, n) = P*(1+r)^n + (effective_sip) * [((1+r)^n - 1)/r]
  double _calculateFutureValue(
    double presentValue,
    double monthlyRate,
    int months,
    double monthlySip,
  ) {
    // Future value of present value
    final fvPresent = presentValue * math.pow(1 + monthlyRate, months).toDouble();

    // Future value of SIP stream
    double fvSip = 0;
    if (monthlyRate == 0) {
      fvSip = monthlySip * months;
    } else {
      final onePlusRatePowerN = math.pow(1 + monthlyRate, months).toDouble();
      fvSip = monthlySip * (onePlusRatePowerN - 1) / monthlyRate;
    }

    return fvPresent + fvSip;
  }

  /// Get recommendation based on costs
  Recommendation _getRecommendation(double netCostLoan, double netCostRedeem) {
    final diff = netCostLoan - netCostRedeem;
    if (diff.abs() < 1000) {
      // Within ₹1000, consider it a tie
      return Recommendation.tie;
    } else if (netCostLoan < netCostRedeem) {
      return Recommendation.loan;
    } else {
      return Recommendation.redeem;
    }
  }

  /// Validate inputs
  String? validateInputs(LasInputs inputs) {
    if (inputs.portfolioCurrent <= 0) {
      return 'Portfolio current amount must be greater than 0';
    }
    if (inputs.equityPct < 0 || inputs.equityPct > 100) {
      return 'Equity % must be between 0 and 100';
    }
    if (inputs.amountRequired <= 0) {
      return 'Amount required must be greater than 0';
    }
    if (inputs.loanRateAnnual < 0 || inputs.loanRateAnnual > 30) {
      return 'Loan rate must be between 0% and 30%';
    }
    if (inputs.returnRateAnnual < 0 || inputs.returnRateAnnual > 30) {
      return 'Return rate must be between 0% and 30%';
    }
    if (inputs.currentSip < 0) {
      return 'Current SIP cannot be negative';
    }
    if (inputs.sipAction == SipAction.reduceBy &&
        (inputs.sipReducePct < 0 || inputs.sipReducePct > 100)) {
      return 'SIP reduce % must be between 0 and 100';
    }

    // LTV validation
    final equityValue = inputs.portfolioCurrent * inputs.equityPct / 100;
    final debtValue = inputs.portfolioCurrent - equityValue;
    final maxDraw = equityValue * ltvEquity + debtValue * ltvDebt;

    if (inputs.amountRequired > maxDraw) {
      return 'Amount required exceeds maximum drawable amount of ₹${maxDraw.toStringAsFixed(0)}';
    }

    return null;
  }
}

