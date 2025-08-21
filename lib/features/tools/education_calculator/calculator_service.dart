import 'dart:math' as math;
import 'models.dart';

class EducationCalculatorService {
  EducationResult compute(EducationInputs i) {
    final int yearsToStart = (i.educationStartAge - i.childAge).clamp(0, 30);
    final int educationDuration = i.educationDurationYears.clamp(1, 10);

    // Calculate annual cost at education start (with inflation)
    final double annualCostAtStart = i.annualCostToday * math.pow(1 + i.inflationPercent / 100.0, yearsToStart);
    
    // Calculate total cost over the education duration
    double totalCost = 0;
    for (int year = 0; year < educationDuration; year++) {
      final costForYear = annualCostAtStart * math.pow(1 + i.inflationPercent / 100.0, year);
      totalCost += costForYear;
    }

    // Calculate future value of existing investments
    final double fvExisting = i.existingAmount * math.pow(1 + i.existingReturnPercent / 100.0, yearsToStart);
    
    // Calculate shortfall
    final double shortfall = (totalCost - fvExisting);

    // Calculate required investments
    final double preEduReturn = i.preEduReturnPercent / 100.0;
    final double lumpSumNow = yearsToStart == 0 ? shortfall : shortfall / math.pow(1 + preEduReturn, yearsToStart);

    final int nYears = yearsToStart;
    final double rYear = preEduReturn;
    final double yearly = nYears == 0 || rYear == 0
        ? (nYears == 0 ? shortfall : shortfall / nYears)
        : shortfall * rYear / (math.pow(1 + rYear, nYears) - 1);

    final double rMonth = preEduReturn / 12.0;
    final int nMonths = yearsToStart * 12;
    final double stepUpAbs = i.stepUpPerYear > 0 ? i.stepUpPerYear : 0;
    final double stepUpPct = i.stepUpPercent > 0 ? i.stepUpPercent / 100.0 : 0;
    final double monthly = (stepUpAbs <= 0 && stepUpPct <= 0)
        ? _annuityPayment(shortfall, rMonth, nMonths)
        : _solveStepUpMonthly(shortfall, rMonth, nMonths, stepUpPerYear: stepUpAbs, stepUpPercent: stepUpPct);

    return EducationResult(
      yearsToStart: yearsToStart,
      annualCostAtStart: annualCostAtStart,
      totalCostOverDuration: totalCost,
      fvExisting: fvExisting,
      shortfall: shortfall,
      monthlyRequired: monthly,
      yearlyRequired: yearly,
      lumpSumNow: lumpSumNow,
    );
  }

  double _annuityPayment(double targetFV, double r, int n) {
    if (n == 0) return targetFV;
    if (r == 0) return targetFV / n;
    return targetFV * r / (math.pow(1 + r, n) - 1);
  }

  double _solveStepUpMonthly(double shortfall, double rMonth, int nMonths, {double stepUpPerYear = 0, double stepUpPercent = 0}) {
    double lo = 0, hi = shortfall / math.max(1, nMonths.toDouble());
    double fvHi = _fvStepUp(hi, rMonth, nMonths, stepUpPerYear: stepUpPerYear, stepUpPercent: stepUpPercent);
    while (fvHi < shortfall) {
      hi *= 2;
      fvHi = _fvStepUp(hi, rMonth, nMonths, stepUpPerYear: stepUpPerYear, stepUpPercent: stepUpPercent);
      if (hi > 1e9) break;
    }
    for (int i = 0; i < 50; i++) {
      final mid = (lo + hi) / 2;
      final fv = _fvStepUp(mid, rMonth, nMonths, stepUpPerYear: stepUpPerYear, stepUpPercent: stepUpPercent);
      if (fv >= shortfall) {
        hi = mid;
      } else {
        lo = mid;
      }
    }
    return hi;
  }

  double _fvStepUp(double baseMonthly, double rMonth, int nMonths, {double stepUpPerYear = 0, double stepUpPercent = 0}) {
    double fv = 0;
    double payment = baseMonthly;
    for (int m = 1; m <= nMonths; m++) {
      fv = (fv + payment) * (1 + rMonth);
      if (m % 12 == 0) {
        payment = payment * (1 + stepUpPercent) + stepUpPerYear / 12.0;
      }
    }
    return fv;
  }
}
