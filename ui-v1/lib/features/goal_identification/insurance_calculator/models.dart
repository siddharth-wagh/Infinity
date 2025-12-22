class InsuranceInputs {
  final double annualIncome;
  final int yearsToRetirement;
  final double totalLoans;
  final double existingInvestments;
  final int dependents;
  final double? existingLifeCover;
  final double? existingMedicalCover;
  
  // Field modes (monthly/yearly for each field)
  final Map<String, String> fieldModes;

  const InsuranceInputs({
    required this.annualIncome,
    required this.yearsToRetirement,
    required this.totalLoans,
    required this.existingInvestments,
    required this.dependents,
    this.existingLifeCover,
    this.existingMedicalCover,
    required this.fieldModes,
  });

  Map<String, dynamic> toJson() => {
        'annualIncome': annualIncome,
        'yearsToRetirement': yearsToRetirement,
        'totalLoans': totalLoans,
        'existingInvestments': existingInvestments,
        'dependents': dependents,
        'existingLifeCover': existingLifeCover,
        'existingMedicalCover': existingMedicalCover,
        'fieldModes': fieldModes,
      };

  factory InsuranceInputs.fromJson(Map<String, dynamic> json) => InsuranceInputs(
        annualIncome: (json['annualIncome'] as num?)?.toDouble() ?? 0,
        yearsToRetirement: json['yearsToRetirement'] as int? ?? 0,
        totalLoans: (json['totalLoans'] as num?)?.toDouble() ?? 0,
        existingInvestments: (json['existingInvestments'] as num?)?.toDouble() ?? 0,
        dependents: json['dependents'] as int? ?? 0,
        existingLifeCover: (json['existingLifeCover'] as num?)?.toDouble(),
        existingMedicalCover: (json['existingMedicalCover'] as num?)?.toDouble(),
        fieldModes: Map<String, String>.from(json['fieldModes'] ?? {}),
      );
}

class InsuranceResult {
  final double recommendedLifeCover;
  final double recommendedMedicalCover;
  final double lifeCoverGap;
  final double medicalCoverGap;
  final String lifeCoverStatus;
  final String medicalCoverStatus;
  final double financialWellnessScore;

  const InsuranceResult({
    required this.recommendedLifeCover,
    required this.recommendedMedicalCover,
    required this.lifeCoverGap,
    required this.medicalCoverGap,
    required this.lifeCoverStatus,
    required this.medicalCoverStatus,
    required this.financialWellnessScore,
  });

  InsuranceResult copyWith({
    double? recommendedLifeCover,
    double? recommendedMedicalCover,
    double? lifeCoverGap,
    double? medicalCoverGap,
    String? lifeCoverStatus,
    String? medicalCoverStatus,
    double? financialWellnessScore,
  }) {
    return InsuranceResult(
      recommendedLifeCover: recommendedLifeCover ?? this.recommendedLifeCover,
      recommendedMedicalCover: recommendedMedicalCover ?? this.recommendedMedicalCover,
      lifeCoverGap: lifeCoverGap ?? this.lifeCoverGap,
      medicalCoverGap: medicalCoverGap ?? this.medicalCoverGap,
      lifeCoverStatus: lifeCoverStatus ?? this.lifeCoverStatus,
      medicalCoverStatus: medicalCoverStatus ?? this.medicalCoverStatus,
      financialWellnessScore: financialWellnessScore ?? this.financialWellnessScore,
    );
  }

  Map<String, dynamic> toJson() => {
        'recommendedLifeCover': recommendedLifeCover,
        'recommendedMedicalCover': recommendedMedicalCover,
        'lifeCoverGap': lifeCoverGap,
        'medicalCoverGap': medicalCoverGap,
        'lifeCoverStatus': lifeCoverStatus,
        'medicalCoverStatus': medicalCoverStatus,
        'financialWellnessScore': financialWellnessScore,
      };

  factory InsuranceResult.fromJson(Map<String, dynamic> json) => InsuranceResult(
        recommendedLifeCover: (json['recommendedLifeCover'] as num?)?.toDouble() ?? 0,
        recommendedMedicalCover: (json['recommendedMedicalCover'] as num?)?.toDouble() ?? 0,
        lifeCoverGap: (json['lifeCoverGap'] as num?)?.toDouble() ?? 0,
        medicalCoverGap: (json['medicalCoverGap'] as num?)?.toDouble() ?? 0,
        lifeCoverStatus: json['lifeCoverStatus'] as String? ?? 'unknown',
        medicalCoverStatus: json['medicalCoverStatus'] as String? ?? 'unknown',
        financialWellnessScore: (json['financialWellnessScore'] as num?)?.toDouble() ?? 0,
      );
}

enum CoverageStatus {
  adequate,
  moderate,
  critical,
}

extension CoverageStatusExtension on CoverageStatus {
  String get label {
    switch (this) {
      case CoverageStatus.adequate:
        return 'Adequate';
      case CoverageStatus.moderate:
        return 'Moderate Gap';
      case CoverageStatus.critical:
        return 'Critical Gap';
    }
  }

  String get description {
    switch (this) {
      case CoverageStatus.adequate:
        return 'Your coverage meets the recommended levels';
      case CoverageStatus.moderate:
        return 'Consider increasing your coverage for better protection';
      case CoverageStatus.critical:
        return 'Immediate action required - significant coverage gap detected';
    }
  }
}

