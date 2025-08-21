class RetirementInputs {
  final int presentAge;
  final int retireAge;
  final int lifeExpectancy;
  final double monthlyExpenseToday;
  final double inflationPercent;
  final double preRetReturnPercent;
  final double existingAmount;
  final double existingReturnPercent;
  final double postRetReturnPercent;
  final double stepUpPerYear; // absolute ₹ step-up per year (optional)
  final double stepUpPercent; // % step-up per year (optional)

  const RetirementInputs({
    required this.presentAge,
    required this.retireAge,
    required this.lifeExpectancy,
    required this.monthlyExpenseToday,
    required this.inflationPercent,
    required this.preRetReturnPercent,
    required this.existingAmount,
    required this.existingReturnPercent,
    required this.postRetReturnPercent,
    required this.stepUpPerYear,
    required this.stepUpPercent,
  });
}

class RetirementResult {
  final int yearsToRetire;
  final double monthlyExpenseAtRet;
  final double corpusNeeded;
  final double fvExisting;
  final double shortfall;
  final double monthlyRequired;
  final double yearlyRequired;
  final double lumpSumNow;

  const RetirementResult({
    required this.yearsToRetire,
    required this.monthlyExpenseAtRet,
    required this.corpusNeeded,
    required this.fvExisting,
    required this.shortfall,
    required this.monthlyRequired,
    required this.yearlyRequired,
    required this.lumpSumNow,
  });
}


