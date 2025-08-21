class SurplusInputs {
  final double monthlyIncome;
  final double monthlyExpenses;
  final double existingEMIs;
  final double existingInvestments;
  final double taxPayments;
  final double otherExpenses;
  final double inflationPercent;
  final int projectionYears;
  final double investmentReturnPercent;

  const SurplusInputs({
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.existingEMIs,
    required this.existingInvestments,
    required this.taxPayments,
    required this.otherExpenses,
    required this.inflationPercent,
    required this.projectionYears,
    required this.investmentReturnPercent,
  });
}

class SurplusResult {
  final double monthlySurplus;
  final double annualSurplus;
  final double projectedSavings;
  final double totalExpenses;
  final double savingsRatio;
  final List<YearlyProjection> yearlyProjections;

  const SurplusResult({
    required this.monthlySurplus,
    required this.annualSurplus,
    required this.projectedSavings,
    required this.totalExpenses,
    required this.savingsRatio,
    required this.yearlyProjections,
  });
}

class YearlyProjection {
  final int year;
  final double income;
  final double expenses;
  final double surplus;
  final double cumulativeSavings;

  const YearlyProjection({
    required this.year,
    required this.income,
    required this.expenses,
    required this.surplus,
    required this.cumulativeSavings,
  });
}
