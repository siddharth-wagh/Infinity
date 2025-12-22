import 'dart:math' as math;
import 'models.dart';

class RetirementCalculatorService {
  RetirementResult compute(RetirementInputs i) {
    // ========================================================================
    // RETIREMENT CALCULATOR - NJ E-Wealth Style
    // ========================================================================
    // 
    // CORPUS CALCULATION depends on:
    //   1. Present age
    //   2. Age of retirement
    //   3. Returns on retirement kitty (post-retirement returns)
    //   4. Pre-retirement inflation
    //   5. Post-retirement inflation
    //   6. Current monthly expense
    //   7. Life expectancy
    //
    // SIP CALCULATION depends on:
    //   1. Expected returns (pre-retirement)
    //   2. Step up
    //   3. Existing investment
    // ========================================================================
    
    // STEP 1: Calculate years to retirement
    final int yearsToRetire = (i.retireAge - i.presentAge).clamp(0, 80);
    final int nMonths = yearsToRetire * 12;
    
    // STEP 2: Calculate years in retirement (based on Life Expectancy)
    // Uses: Life expectancy and Age of retirement
    // Formula: Years in retirement = Life Expectancy - Retirement Age
    final int yearsInRetirement = i.lifeExpectancy - i.retireAge;
    final int monthsInRetirement = yearsInRetirement * 12;

    // Validate: Ensure years in retirement is positive
    if (yearsInRetirement <= 0) {
      // Invalid input - life expectancy must be greater than retirement age
      return RetirementResult(
        yearsToRetire: yearsToRetire,
        monthlyExpenseAtRet: 0,
        corpusNeeded: 0,
        fvExisting: 0,
        shortfall: 0,
        monthlyRequired: 0,
        yearlyRequired: 0,
        lumpSumNow: 0,
      );
    }

    // STEP 3: Calculate Future Monthly Expense at Retirement
    // Uses: Current monthly expense, Pre-retirement inflation, Years to retirement
    // Formula: ME_ret = MonthlyExpenseToday * (1 + PreRetirementInflation/100)^(YearsToRetirement)
    final double preRetInflation = i.inflationPercent > 0 ? i.inflationPercent / 100.0 : 0.06;
    final double monthlyExpenseAtRet = i.monthlyExpenseToday * 
        math.pow(1 + preRetInflation, yearsToRetire).toDouble();

    // STEP 4: Calculate Required Retirement Corpus
    // Uses: Monthly expense at retirement, Returns on retirement kitty, Post-retirement inflation, Life expectancy
    // Formula: Present Value of Growing Annuity (monthly compounding)
    final double postRetReturn = i.postRetReturnPercent / 100.0;
    final double postRetInflation = i.postRetInflationPercent > 0 ? i.postRetInflationPercent / 100.0 : 0.06;
    
    double corpusNeeded;
    if (postRetReturn == postRetInflation) {
      // Special case: when return equals inflation, use simple annuity
      corpusNeeded = monthlyExpenseAtRet * monthsInRetirement;
    } else if (postRetReturn <= 0 || postRetInflation < 0) {
      // Fallback: simple calculation if invalid rates
      corpusNeeded = monthlyExpenseAtRet * monthsInRetirement;
    } else {
      // Calculate effective monthly rates: r_month = (1 + annualRate)^(1/12) - 1
      final double rPostMonth = math.pow(1 + postRetReturn, 1.0/12.0).toDouble() - 1;
      final double iPostMonth = math.pow(1 + postRetInflation, 1.0/12.0).toDouble() - 1;
      
      if ((rPostMonth - iPostMonth).abs() < 1e-12) {
        // Numerically stable fallback when rates are nearly equal
        corpusNeeded = monthlyExpenseAtRet * monthsInRetirement / (1 + rPostMonth);
      } else {
        // Present Value of Growing Annuity (monthly form)
        final double ratio = (1 + iPostMonth) / (1 + rPostMonth);
        final double ratioPower = math.pow(ratio, monthsInRetirement).toDouble();
        
        corpusNeeded = monthlyExpenseAtRet * 
            ((1 + rPostMonth) * (1 - ratioPower)) / 
            (rPostMonth - iPostMonth);
      }
    }

    // STEP 5: Calculate Future Value of Existing Investments
    // Uses: Expected returns (pre-retirement) and Existing investment
    final double preRetReturn = i.preRetReturnPercent / 100.0;
    final double existingReturn = i.existingReturnPercent > 0 ? i.existingReturnPercent / 100.0 : preRetReturn;
    
    // Future Value of Existing Lump Sum Investment
    final double fvExisting = i.existingAmount * 
        math.pow(1 + existingReturn, yearsToRetire).toDouble();
    
    // STEP 6: Calculate Shortfall / Surplus
    final double shortfall = corpusNeeded - fvExisting;

    // STEP 7: Calculate Monthly SIP Required
    // Uses: Expected returns (pre-retirement), Step up, and Shortfall
    double monthly;
    if (shortfall <= 0 || nMonths == 0) {
      monthly = 0;
    } else {
      // Calculate effective monthly return rate (pre-retirement)
      final double rMonthPre = math.pow(1 + preRetReturn, 1.0/12.0).toDouble() - 1;
      
      if (rMonthPre == 0) {
        monthly = shortfall / nMonths;
      } else {
        // Check for step-up
        final double stepUpPct = i.stepUpPercent > 0 ? i.stepUpPercent / 100.0 : 0;
        
        if (stepUpPct <= 0) {
          // STEP 7a: Basic SIP (No Step-up)
          // Formula: SIP = Shortfall / (((1 + r)^n - 1) / r * (1 + r))
          final double annuityFactor = (math.pow(1 + rMonthPre, nMonths).toDouble() - 1) / rMonthPre;
          final double fvFactor = annuityFactor * (1 + rMonthPre);
          monthly = shortfall / fvFactor;
        } else {
          // STEP 7b: Step-up SIP (Yearly step-up)
          // Model year-by-year contributions with step-up
          double sumFV = 0;
          final double annualStep = stepUpPct;
          
          for (int yearIndex = 0; yearIndex < yearsToRetire; yearIndex++) {
            // Monthly contribution factor for this year (step-up applied yearly)
            final double monthlyContributionFactor = math.pow(1 + annualStep, yearIndex).toDouble();

            // FV at retirement of 12 monthly contributions for this year
            final int monthsThisYear = 12;
            final double annuityFactorYear = (math.pow(1 + rMonthPre, monthsThisYear).toDouble() - 1) / rMonthPre;
            final double fvBlockEndOfYear = monthlyContributionFactor * annuityFactorYear * (1 + rMonthPre);
            
            // Compound this block to retirement
            final int compoundYears = yearsToRetire - yearIndex - 1;
            final double fvBlockAtRetirement = fvBlockEndOfYear * math.pow(1 + preRetReturn, compoundYears).toDouble();
            
            sumFV += fvBlockAtRetirement;
          }
          
          if (sumFV > 0) {
            monthly = shortfall / sumFV;
          } else {
            // Fallback to level SIP
            final double annuityFactor = (math.pow(1 + rMonthPre, nMonths).toDouble() - 1) / rMonthPre;
            final double fvFactor = annuityFactor * (1 + rMonthPre);
            monthly = shortfall / fvFactor;
          }
        }
      }
    }

    // STEP 8: Calculate One-Time Lump Sum Investment
    final double lumpSumNow = (shortfall <= 0 || yearsToRetire == 0)
        ? 0
        : shortfall / math.pow(1 + preRetReturn, yearsToRetire).toDouble();

    // STEP 9: Calculate Yearly SIP Required
    final double yearly = monthly * 12;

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
}
