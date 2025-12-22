import 'models.dart';

class RiskScoringService {
  /// Calculate total score from answers
  static int calculateTotalScore(List<RiskAnswer> answers) {
    return answers.fold(0, (sum, answer) => sum + answer.points);
  }

  /// Determine risk category based on total score
  static String determineCategory(int totalScore) {
    for (final band in RiskTrackerConstants.scoreBands) {
      if (totalScore >= band['min'] && totalScore <= band['max']) {
        return band['category'] as String;
      }
    }
    return "Conservative"; // Default fallback
  }

  /// Get points for a choice
  static int getPointsForChoice(String choice) {
    return RiskTrackerConstants.scoreMapping[choice] ?? 1;
  }

  /// Create a risk result
  static RiskResult createResult({
    required List<RiskAnswer> answers,
    required String clientName,
  }) {
    final totalScore = calculateTotalScore(answers);
    final category = determineCategory(totalScore);
    
    return RiskResult(
      totalScore: totalScore,
      category: category,
      clientName: clientName,
      assessmentDate: DateTime.now(),
    );
  }

  /// Get category details
  static RiskCategory getCategoryDetails(String categoryName) {
    return RiskTrackerConstants.categories[categoryName] ?? 
           RiskTrackerConstants.categories["Conservative"]!;
  }

  /// Validate if all questions are answered
  static bool isComplete(List<RiskAnswer?> answers) {
    return answers.every((answer) => answer != null);
  }

  /// Get progress percentage
  static double getProgress(List<RiskAnswer?> answers) {
    final answeredCount = answers.where((answer) => answer != null).length;
    return answeredCount / RiskTrackerConstants.questions.length;
  }

  /// Map risk appetite category to risk profile value for database storage
  static String mapToRiskProfile(String riskAppetiteCategory) {
    switch (riskAppetiteCategory) {
      case 'Conservative':
        return 'conservative';
      case 'Moderately Conservative':
        return 'moderately conservative';
      case 'Moderate':
        return 'moderate';
      case 'Moderately Aggressive':
        return 'moderately aggressive';
      case 'Aggressive':
        return 'aggressive';
      default:
        return 'moderate'; // Default fallback
    }
  }
}
