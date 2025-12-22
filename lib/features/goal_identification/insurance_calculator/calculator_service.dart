import 'models.dart';

class InsuranceCalculatorService {
  /// Calculate Human Life Value (HLV) - Recommended Life Insurance Cover
  /// Formula: Annual_Income × Years_Left_To_Retire + Total_Loans - Existing_Investments
  double calculateHLV(InsuranceInputs inputs) {
    final hlv = (inputs.annualIncome * inputs.yearsToRetirement) +
        inputs.totalLoans -
        inputs.existingInvestments;
    return hlv > 0 ? hlv : 0;
  }

  /// Calculate MediClaim - Recommended Medical Insurance Cover
  /// Formula: Annual_Income + (50% of Annual_Income × No_of_Dependents)
  double calculateMediClaim(InsuranceInputs inputs) {
    final mediClaim = inputs.annualIncome +
        (0.5 * inputs.annualIncome * inputs.dependents);
    return mediClaim;
  }

  /// Calculate coverage gaps
  double calculateLifeCoverGap(double recommended, double? existing) {
    final gap = recommended - (existing ?? 0);
    return gap > 0 ? gap : 0;
  }

  double calculateMedicalCoverGap(double recommended, double? existing) {
    final gap = recommended - (existing ?? 0);
    return gap > 0 ? gap : 0;
  }

  /// Determine coverage status based on gap percentage
  String determineCoverageStatus(double recommended, double? existing) {
    if (existing == null || existing == 0) return 'critical';
    
    final coveragePercentage = (existing / recommended) * 100;
    
    if (coveragePercentage >= 80) return 'adequate';
    if (coveragePercentage >= 50) return 'moderate';
    return 'critical';
  }

  /// Calculate overall financial wellness score (0-100)
  double calculateFinancialWellnessScore(InsuranceInputs inputs, InsuranceResult result) {
    double score = 0;

    // Life cover score (40 points)
    if (inputs.existingLifeCover != null && inputs.existingLifeCover! > 0) {
      final lifeCoverPercentage = (inputs.existingLifeCover! / result.recommendedLifeCover).clamp(0.0, 1.0);
      score += lifeCoverPercentage * 40;
    }

    // Medical cover score (30 points)
    if (inputs.existingMedicalCover != null && inputs.existingMedicalCover! > 0) {
      final medicalCoverPercentage = (inputs.existingMedicalCover! / result.recommendedMedicalCover).clamp(0.0, 1.0);
      score += medicalCoverPercentage * 30;
    }

    // Investment score (20 points)
    final investmentScore = (inputs.existingInvestments / (inputs.annualIncome * 3)).clamp(0.0, 1.0);
    score += investmentScore * 20;

    // Loan score (10 points - lower is better)
    final loanRatio = inputs.totalLoans / inputs.annualIncome;
    if (loanRatio <= 2) {
      score += 10;
    } else if (loanRatio <= 4) {
      score += 5;
    }

    return score.clamp(0.0, 100.0);
  }

  /// Main computation method
  InsuranceResult compute(InsuranceInputs inputs) {
    final recommendedLifeCover = calculateHLV(inputs);
    final recommendedMedicalCover = calculateMediClaim(inputs);
    
    final lifeCoverGap = calculateLifeCoverGap(recommendedLifeCover, inputs.existingLifeCover);
    final medicalCoverGap = calculateMedicalCoverGap(recommendedMedicalCover, inputs.existingMedicalCover);
    
    final lifeCoverStatus = determineCoverageStatus(recommendedLifeCover, inputs.existingLifeCover);
    final medicalCoverStatus = determineCoverageStatus(recommendedMedicalCover, inputs.existingMedicalCover);
    
    final result = InsuranceResult(
      recommendedLifeCover: recommendedLifeCover,
      recommendedMedicalCover: recommendedMedicalCover,
      lifeCoverGap: lifeCoverGap,
      medicalCoverGap: medicalCoverGap,
      lifeCoverStatus: lifeCoverStatus,
      medicalCoverStatus: medicalCoverStatus,
      financialWellnessScore: 0, // Will be calculated below
    );
    
    final wellnessScore = calculateFinancialWellnessScore(inputs, result);
    
    return result.copyWith(financialWellnessScore: wellnessScore);
  }
}















































