import '../data/fund_models.dart';
import '../services/fund_service.dart';

/// Service for calculating fund suitability scores
class FundSuitabilityService {
  final _fundService = FundService();
  
  /// Calculate suitability score for a fund based on investor profile
  Future<SuitabilityScore> calculateSuitability({
    required String schemeCode,
    required String riskAppetite, // 'conservative', 'moderate', 'aggressive', 'very_aggressive'
    required String horizon, // '<1Y', '1-3Y', '3-5Y', '5Y+', '7Y+'
    int? age,
    String? goal, // 'wealth_creation', 'income', 'tax_saving', 'liquidity'
  }) async {
    final fundDetail = await _fundService.getFundDetail(schemeCode);
    if (fundDetail == null) {
      return SuitabilityScore(
        score: 0,
        rating: 'Not Suitable',
        reasons: ['Fund not found'],
      );
    }
    
    int score = 100;
    final reasons = <String>[];
    
    final fund = fundDetail.fund;
    final riskProfile = fundDetail.riskProfile;
    final metrics = fundDetail.metrics;
    final performance = fundDetail.performance;
    
    // Risk Alignment (0-30 points penalty)
    final riskMapping = {
      'conservative': ['Low', 'Low to Moderate'],
      'moderate': ['Low to Moderate', 'Moderate', 'Moderately High'],
      'aggressive': ['Moderately High', 'High', 'Very High'],
      'very_aggressive': ['High', 'Very High'],
    };
    
    final riskOMeter = riskProfile?.riskOMeter ?? '';
    final allowedRisks = riskMapping[riskAppetite] ?? [];
    
    if (riskOMeter.isNotEmpty && !allowedRisks.contains(riskOMeter)) {
      score -= 25;
      reasons.add("Risk level ($riskOMeter) doesn't match your profile");
    }
    
    // Horizon Alignment (0-30 points penalty)
    final horizonMapping = {
      'Liquid': '<1Y',
      'Ultra Short Duration': '<1Y',
      'Low Duration': '1-3Y',
      'Short Duration': '1-3Y',
      'Medium Duration': '3-5Y',
      'Large Cap': '5Y+',
      'Mid Cap': '7Y+',
      'Small Cap': '7Y+',
      'Sectoral/Thematic': '7Y+',
    };
    
    final requiredHorizon = horizonMapping[fund.category] ?? '3-5Y';
    
    if (horizon == '<1Y' && requiredHorizon.contains('7Y+')) {
      score -= 30;
      reasons.add("Fund requires $requiredHorizon but your horizon is $horizon");
    } else if (horizon == '1-3Y' && requiredHorizon.contains('7Y+')) {
      score -= 25;
      reasons.add("Fund requires $requiredHorizon but your horizon is $horizon");
    } else if (horizon == '3-5Y' && requiredHorizon.contains('7Y+')) {
      score -= 15;
      reasons.add("Fund requires $requiredHorizon but your horizon is $horizon");
    }
    
    // Age Penalty (0-10 points)
    if (fund.launchDate != null) {
      final fundAge = DateTime.now().difference(fund.launchDate!).inDays / 365.25;
      if (fundAge < 3) {
        score -= 10;
        reasons.add("Fund is less than 3 years old (limited track record)");
      }
    }
    
    // Expense Ratio (0-10 points)
    final categoryAvgExpense = {
      'Equity': 1.5,
      'Debt': 0.8,
      'Hybrid': 1.2,
    };
    
    final avgExpense = categoryAvgExpense[fund.fundType] ?? 1.5;
    if (metrics?.expenseRatio != null && metrics!.expenseRatio! > avgExpense * 1.2) {
      score -= 10;
      reasons.add("Expense ratio (${metrics.expenseRatio}%) is high for category");
    }
    
    // Performance vs Category (0-15 points penalty)
    if (performance?.return3y != null) {
      // Note: Category average would need to be calculated separately
      // For now, we'll use a simple threshold
      if (performance!.return3y! < 8) {
        score -= 15;
        reasons.add("3Y returns below expectations");
      }
    }
    
    // AUM concerns (0-5 points)
    if (metrics?.aum != null) {
      if (metrics!.aum! < 100) {
        score -= 5;
        reasons.add("Small AUM (may have liquidity concerns)");
      } else if (metrics.aum! > 50000 && 
                 (fund.category == 'Small Cap' || fund.category == 'Mid Cap')) {
        score -= 5;
        reasons.add("Very large AUM for this category (may impact alpha generation)");
      }
    }
    
    // Positive scoring for good attributes
    if (metrics?.sharpeRatio != null && metrics!.sharpeRatio! > 1.5) {
      score += 5;
      reasons.add("Excellent risk-adjusted returns");
    }
    
    // Cap score between 0-100
    final finalScore = score.clamp(0, 100);
    
    // Rating
    String rating;
    if (finalScore >= 80) {
      rating = "Highly Suitable";
    } else if (finalScore >= 60) {
      rating = "Suitable";
    } else if (finalScore >= 40) {
      rating = "Moderately Suitable";
    } else {
      rating = "Not Suitable";
    }
    
    return SuitabilityScore(
      score: finalScore,
      rating: rating,
      reasons: reasons,
    );
  }
}









