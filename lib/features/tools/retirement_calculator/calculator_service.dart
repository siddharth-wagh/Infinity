import 'dart:math' as math;
import 'models.dart';

class RetirementCalculatorService {
  RetirementResult compute(RetirementInputs i) {
    final int yearsToRetire = (i.retireAge - i.presentAge).clamp(0, 80);
    final int yearsInRetirement = math.max(0, i.lifeExpectancy - i.retireAge);

    final double monthlyExpenseAtRet = i.monthlyExpenseToday * math.pow(1 + i.inflationPercent / 100.0, yearsToRetire);

    final int nMonthsRet = yearsInRetirement * 12;
    final double rPostMonthly = (i.postRetReturnPercent / 100.0) / 12.0;
    final double corpusNeeded = nMonthsRet == 0
        ? 0
        : monthlyExpenseAtRet * ((1 - math.pow(1 + rPostMonthly, -nMonthsRet)) / rPostMonthly);

    final double fvExisting = i.existingAmount * math.pow(1 + i.existingReturnPercent / 100.0, yearsToRetire);
    final double shortfall = (corpusNeeded - fvExisting);

    final double preRetReturn = i.preRetReturnPercent / 100.0;
    final double lumpSumNow = yearsToRetire == 0 ? shortfall : shortfall / math.pow(1 + preRetReturn, yearsToRetire);

    final int nYears = yearsToRetire;
    final double rYear = preRetReturn;
    final double yearly = nYears == 0 || rYear == 0
        ? (nYears == 0 ? shortfall : shortfall / nYears)
        : shortfall * rYear / (math.pow(1 + rYear, nYears) - 1);

    final double rMonth = preRetReturn / 12.0;
    final int nMonths = yearsToRetire * 12;
    final double stepUpAbs = i.stepUpPerYear > 0 ? i.stepUpPerYear : 0;
    final double stepUpPct = i.stepUpPercent > 0 ? i.stepUpPercent / 100.0 : 0;
    final double monthly = (stepUpAbs <= 0 && stepUpPct <= 0)
        ? _annuityPayment(shortfall, rMonth, nMonths)
        : _solveStepUpMonthly(shortfall, rMonth, nMonths, stepUpPerYear: stepUpAbs, stepUpPercent: stepUpPct);

    return RetirementResult(
      yearsToRetire: yearsToRetire,
      monthlyExpenseAtRet: monthlyExpenseAtRet,
      corpusNeeded: corpusNeeded,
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


