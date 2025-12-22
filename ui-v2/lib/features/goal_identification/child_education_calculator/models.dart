/// Models for Child Education Calculator based on exact Excel structure
class ChildEducationInputs {
  // Setup Section (C3, C4)
  final String childName;         // Child Name field
  final int childAge;             // C3 - Child's current age
  final double rateOfReturn;      // C4 - Annual portfolio return (%)
  
  // Goal Ages (C7, C8, C9, C10)
  final int age8th10th;           // C7 - Age for 8th-10th Standard
  final int age11th12th;          // C8 - Age for 11th-12th Standard
  final int ageGraduation;        // C9 - Age for Under-Graduation
  final int agePostGrad;          // C10 - Age for Post-Graduation
  
  // Current Costs (hard-coded as per Excel formulas)
  final double currentCost8th10th;    // ₹ 3,00,000
  final double currentCost11th12th;   // ₹ 5,00,000
  final double currentCostGraduation; // ₹ 16,00,000
  final double currentCostPostGrad;   // ₹ 20,00,000

  const ChildEducationInputs({
    required this.childName,
    required this.childAge,
    required this.rateOfReturn,
    required this.age8th10th,
    required this.age11th12th,
    required this.ageGraduation,
    required this.agePostGrad,
    required this.currentCost8th10th,
    required this.currentCost11th12th,
    required this.currentCostGraduation,
    required this.currentCostPostGrad,
  });

  // JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'childName': childName,
      'childAge': childAge,
      'rateOfReturn': rateOfReturn,
      'age8th10th': age8th10th,
      'age11th12th': age11th12th,
      'ageGraduation': ageGraduation,
      'agePostGrad': agePostGrad,
      'currentCost8th10th': currentCost8th10th,
      'currentCost11th12th': currentCost11th12th,
      'currentCostGraduation': currentCostGraduation,
      'currentCostPostGrad': currentCostPostGrad,
    };
  }

  factory ChildEducationInputs.fromJson(Map<String, dynamic> json) {
    return ChildEducationInputs(
      childName: json['childName'] ?? '',
      childAge: json['childAge'] ?? 0,
      rateOfReturn: (json['rateOfReturn'] ?? 0.0).toDouble(),
      age8th10th: json['age8th10th'] ?? 13,
      age11th12th: json['age11th12th'] ?? 16,
      ageGraduation: json['ageGraduation'] ?? 18,
      agePostGrad: json['agePostGrad'] ?? 22,
      currentCost8th10th: (json['currentCost8th10th'] ?? 300000.0).toDouble(),
      currentCost11th12th: (json['currentCost11th12th'] ?? 500000.0).toDouble(),
      currentCostGraduation: (json['currentCostGraduation'] ?? 1600000.0).toDouble(),
      currentCostPostGrad: (json['currentCostPostGrad'] ?? 2000000.0).toDouble(),
    );
  }
}

class EducationStageResult {
  final String stageName;         // Goal name (e.g., "8th -10th STD")
  final int age;                  // Age at which this goal occurs
  final double currentCost;       // Current cost of education
  final double futureCost;        // Future value (FV formula result)
  final double monthlySip;        // Monthly SIP needed (PMT formula result)
  final int remainingYears;       // Years remaining until this goal

  const EducationStageResult({
    required this.stageName,
    required this.age,
    required this.currentCost,
    required this.futureCost,
    required this.monthlySip,
    required this.remainingYears,
  });

  // JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'stageName': stageName,
      'age': age,
      'currentCost': currentCost,
      'futureCost': futureCost,
      'monthlySip': monthlySip,
      'remainingYears': remainingYears,
    };
  }

  factory EducationStageResult.fromJson(Map<String, dynamic> json) {
    return EducationStageResult(
      stageName: json['stageName'] ?? '',
      age: json['age'] ?? 0,
      currentCost: (json['currentCost'] ?? 0.0).toDouble(),
      futureCost: (json['futureCost'] ?? 0.0).toDouble(),
      monthlySip: (json['monthlySip'] ?? 0.0).toDouble(),
      remainingYears: json['remainingYears'] ?? 0,
    );
  }
}

// Dynamic goal model for adding/removing goals
class EducationGoal {
  final String id;
  final String name;
  final int age;
  final double currentCost;
  final bool isEditable;

  const EducationGoal({
    required this.id,
    required this.name,
    required this.age,
    required this.currentCost,
    this.isEditable = true,
  });

  EducationGoal copyWith({
    String? name,
    int? age,
    double? currentCost,
    bool? isEditable,
  }) {
    return EducationGoal(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      currentCost: currentCost ?? this.currentCost,
      isEditable: isEditable ?? this.isEditable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'currentCost': currentCost,
      'isEditable': isEditable,
    };
  }

  factory EducationGoal.fromJson(Map<String, dynamic> json) {
    return EducationGoal(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      age: json['age'] ?? 0,
      currentCost: (json['currentCost'] ?? 0.0).toDouble(),
      isEditable: json['isEditable'] ?? true,
    );
  }
}

class ChildEducationResult {
  // Input parameters
  final String childName;
  final int childAge;
  final double rateOfReturn;
  
  // Results for each education stage
  final EducationStageResult stage8th10th;
  final EducationStageResult stage11th12th;
  final EducationStageResult stageGraduation;
  final EducationStageResult stagePostGrad;
  
  // Total monthly SIP required
  final double totalMonthlySip;

  const ChildEducationResult({
    required this.childName,
    required this.childAge,
    required this.rateOfReturn,
    required this.stage8th10th,
    required this.stage11th12th,
    required this.stageGraduation,
    required this.stagePostGrad,
    required this.totalMonthlySip,
  });

  // JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'childName': childName,
      'childAge': childAge,
      'rateOfReturn': rateOfReturn,
      'stage8th10th': stage8th10th.toJson(),
      'stage11th12th': stage11th12th.toJson(),
      'stageGraduation': stageGraduation.toJson(),
      'stagePostGrad': stagePostGrad.toJson(),
      'totalMonthlySip': totalMonthlySip,
    };
  }

  factory ChildEducationResult.fromJson(Map<String, dynamic> json) {
    return ChildEducationResult(
      childName: json['childName'] ?? '',
      childAge: json['childAge'] ?? 0,
      rateOfReturn: (json['rateOfReturn'] ?? 0.0).toDouble(),
      stage8th10th: EducationStageResult.fromJson(json['stage8th10th'] ?? {}),
      stage11th12th: EducationStageResult.fromJson(json['stage11th12th'] ?? {}),
      stageGraduation: EducationStageResult.fromJson(json['stageGraduation'] ?? {}),
      stagePostGrad: EducationStageResult.fromJson(json['stagePostGrad'] ?? {}),
      totalMonthlySip: (json['totalMonthlySip'] ?? 0.0).toDouble(),
    );
  }
}