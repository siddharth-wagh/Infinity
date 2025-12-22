import 'dart:math' as math;
import '../models/calculator_models.dart';

class XIRRCalculatorService {
  /// Calculate NPV for a given rate and cashflows
  double _xnpv(double rate, List<CashFlow> cashflows) {
    double sum = 0.0;
    for (final cf in cashflows) {
      sum += cf.amount / math.pow(1 + rate, cf.time);
    }
    return sum;
  }

  /// Calculate XIRR using Newton-Raphson method
  double _xirr(List<CashFlow> cashflows, {double guess = 0.1, double tolerance = 1e-7, int maxIterations = 100}) {
    double rate = guess;
    
    for (int iteration = 0; iteration < maxIterations; iteration++) {
      final f = _xnpv(rate, cashflows);
      
      // Calculate derivative using finite difference
      const h = 1e-6;
      final f1 = _xnpv(rate + h, cashflows);
      final derivative = (f1 - f) / h;
      
      if (derivative.abs() < 1e-10) {
        break;
      }
      
      final newRate = rate - f / derivative;
      
      if ((newRate - rate).abs() < tolerance) {
        return newRate;
      }
      
      rate = newRate;
    }
    
    // If didn't converge, try different guess values
    if (guess != 0.0) {
      try {
        return _xirr(cashflows, guess: 0.0, tolerance: tolerance, maxIterations: maxIterations);
      } catch (e) {
        // If still fails, return a reasonable default
        return 0.0;
      }
    }
    
    return rate;
  }

  /// Build cashflow schedule from insurance inputs
  List<CashFlow> _buildCashflows(InsuranceXIRRInput input) {
    final cashflows = <CashFlow>[];
    final periodsPerYear = input.frequency.periodsPerYear;
    
    // Outflows (premium payments)
    for (int period = 0; period < input.paymentYears * periodsPerYear; period++) {
      final time = (period + 1) / periodsPerYear;
      cashflows.add(CashFlow(
        time: time,
        amount: -input.amountPaid,
        description: 'Premium Payment (Year ${time.toStringAsFixed(2)})',
      ));
    }
    
    // Inflows (annual income)
    for (int year = 0; year < input.incomeYears; year++) {
      final time = input.paymentYears + year + 1.0;
      cashflows.add(CashFlow(
        time: time,
        amount: input.incomeInflowPerYear,
        description: 'Annual Inflow (Year ${time.toInt()})',
      ));
    }
    
    // Maturity benefit and bonus
    if (input.maturityBenefit > 0 || input.bonus > 0) {
      final time = input.paymentYears + input.incomeYears + 1.0;
      final totalMaturity = input.maturityBenefit + input.bonus;
      cashflows.add(CashFlow(
        time: time,
        amount: totalMaturity,
        description: 'Maturity + Bonus (Year ${time.toInt()})',
      ));
    }
    
    return cashflows;
  }

  /// Calculate XIRR for insurance plan
  XIRRResult calculateXIRR(InsuranceXIRRInput input) {
    final cashflows = _buildCashflows(input);
    
    // Calculate total invested and received
    double totalInvested = 0.0;
    double totalReceived = 0.0;
    
    for (final cf in cashflows) {
      if (cf.amount < 0) {
        totalInvested += cf.amount.abs();
      } else {
        totalReceived += cf.amount;
      }
    }
    
    // Calculate XIRR
    double xirrRate;
    try {
      xirrRate = _xirr(cashflows);
    } catch (e) {
      xirrRate = 0.0;
    }
    
    return XIRRResult(
      xirrPercentage: xirrRate * 100,
      cashflows: cashflows,
      totalInvested: totalInvested,
      totalReceived: totalReceived,
    );
  }
}















































