import 'dart:math' as math;
import 'models.dart';

class SurplusCalculatorService {
  SurplusResult compute(SurplusInputs i) {
    // Calculate monthly surplus
    final double totalMonthlyExpenses = i.monthlyExpenses + i.existingEMIs + (i.taxPayments / 12) + (i.otherExpenses / 12);
    final double monthlySurplus = i.monthlyIncome - totalMonthlyExpenses;
    final double annualSurplus = monthlySurplus * 12;
    
    // Calculate savings ratio
    final double savingsRatio = i.monthlyIncome > 0 ? monthlySurplus / i.monthlyIncome : 0;
    
    // Project yearly cash flows
    final List<YearlyProjection> projections = [];
    double cumulativeSavings = i.existingInvestments;
    double currentIncome = i.monthlyIncome * 12;
    double currentExpenses = totalMonthlyExpenses * 12;
    
    for (int year = 1; year <= i.projectionYears; year++) {
      // Apply inflation to expenses
      currentExpenses *= (1 + i.inflationPercent / 100);
      
      // Assume income grows with inflation
      currentIncome *= (1 + i.inflationPercent / 100);
      
      // Calculate surplus for the year
      final double yearlySurplus = currentIncome - currentExpenses;
      
      // Add surplus to cumulative savings and apply investment return
      cumulativeSavings = (cumulativeSavings + yearlySurplus) * (1 + i.investmentReturnPercent / 100);
      
      // Add to projections
      projections.add(YearlyProjection(
        year: year,
        income: currentIncome,
        expenses: currentExpenses,
        surplus: yearlySurplus,
        cumulativeSavings: cumulativeSavings,
      ));
    }
    
    // Final projected savings after the projection period
    final double projectedSavings = cumulativeSavings;
    
    return SurplusResult(
      monthlySurplus: monthlySurplus,
      annualSurplus: annualSurplus,
      projectedSavings: projectedSavings,
      totalExpenses: totalMonthlyExpenses,
      savingsRatio: savingsRatio,
      yearlyProjections: projections,
    );
  }
}
