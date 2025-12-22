import 'dart:math' as math;
import '../models/calculator_models.dart';

class SIPDelayCalculatorService {
  /// Calculate future value of SIP
  double _sipFutureValue(double monthlyInvestment, double annualRate, double years) {
    final monthlyRate = annualRate / 12 / 100;
    final months = years * 12;
    
    if (monthlyRate == 0) {
      return monthlyInvestment * months;
    }
    
    // FV = P × [(1 + r)^n - 1] / r × (1 + r)
    final fv = monthlyInvestment * 
        ((math.pow(1 + monthlyRate, months) - 1) / monthlyRate) * 
        (1 + monthlyRate);
    
    return fv;
  }

  /// Calculate loss due to SIP delay
  SIPDelayResult calculateSIPDelay(SIPDelayInput input) {
    // Calculate wealth if started now
    final wealthNow = _sipFutureValue(
      input.sipAmount,
      input.expectedReturn,
      input.investmentPeriod.toDouble(),
    );
    
    // Calculate wealth if delayed
    final delayYears = input.delayMonths / 12;
    final wealthDelayed = _sipFutureValue(
      input.sipAmount,
      input.expectedReturn,
      input.investmentPeriod - delayYears,
    );
    
    // Calculate loss
    final loss = wealthNow - wealthDelayed;
    final percentageLoss = (loss / wealthNow) * 100;
    
    return SIPDelayResult(
      wealthNow: wealthNow,
      wealthDelayed: wealthDelayed,
      lossDueToDelay: loss,
      percentageLoss: percentageLoss,
    );
  }

  /// Calculate month-wise projection for visualization
  List<Map<String, dynamic>> calculateMonthlyProjection(SIPDelayInput input) {
    final projections = <Map<String, dynamic>>[];
    final monthlyRate = input.expectedReturn / 12 / 100;
    
    double balanceNow = 0;
    double balanceDelayed = 0;
    
    final totalMonths = input.investmentPeriod * 12;
    
    for (int month = 1; month <= totalMonths; month++) {
      // Calculate for immediate start
      balanceNow = balanceNow * (1 + monthlyRate) + input.sipAmount;
      
      // Calculate for delayed start
      if (month > input.delayMonths) {
        balanceDelayed = balanceDelayed * (1 + monthlyRate) + input.sipAmount;
      } else {
        balanceDelayed = balanceDelayed * (1 + monthlyRate);
      }
      
      projections.add({
        'month': month,
        'balanceNow': balanceNow,
        'balanceDelayed': balanceDelayed,
        'difference': balanceNow - balanceDelayed,
      });
    }
    
    return projections;
  }
}















































