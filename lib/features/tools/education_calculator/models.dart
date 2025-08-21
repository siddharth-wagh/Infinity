class EducationInputs {
  final int childAge;
  final int educationStartAge;
  final double annualCostToday;
  final double inflationPercent;
  final double existingAmount;
  final double existingReturnPercent;
  final double preEduReturnPercent;
  final int educationDurationYears;
  final double stepUpPerYear; // absolute ₹ step-up per year (optional)
  final double stepUpPercent; // % step-up per year (optional)

  const EducationInputs({
    required this.childAge,
    required this.educationStartAge,
    required this.annualCostToday,
    required this.inflationPercent,
    required this.existingAmount,
    required this.existingReturnPercent,
    required this.preEduReturnPercent,
    required this.educationDurationYears,
    required this.stepUpPerYear,
    required this.stepUpPercent,
  });
}

class EducationResult {
  final int yearsToStart;
  final double annualCostAtStart;
  final double totalCostOverDuration;
  final double fvExisting;
  final double shortfall;
  final double monthlyRequired;
  final double yearlyRequired;
  final double lumpSumNow;

  const EducationResult({
    required this.yearsToStart,
    required this.annualCostAtStart,
    required this.totalCostOverDuration,
    required this.fvExisting,
    required this.shortfall,
    required this.monthlyRequired,
    required this.yearlyRequired,
    required this.lumpSumNow,
  });
}
