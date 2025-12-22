import 'dart:math' as math;
import 'models.dart';

class CashSurplusCalculatorService {
  CashSurplusResult compute(CashSurplusInputs inputs) {
    // Excel Formula: Total Insurance = J10 + L10 + N10
    final double totalInsurance = inputs.lifeInsurance + inputs.healthInsurance + inputs.generalInsurance;
    
    // Excel Formula: Total Investments = J12 + L12 + N12 + P12
    final double totalInvestments = inputs.sip + inputs.rd + inputs.pf + inputs.otherInvestments;
    
    // Excel Formula: Total Loans & EMI = J14 + L14 + N14
    final double totalLoansEmi = inputs.homeEmi + inputs.vehicleEmi + inputs.otherLoan;
    
    // Lifestyle Expenses Calculation
    // Essentials: Ration + LPG + Travelling + Petrol
    final double essentialsTotal = inputs.ration + inputs.lpg + inputs.travellingEssentials + inputs.petrol;
    
    // Education: School + Classes + Food + Travel
    final double educationTotal = inputs.schoolFees + inputs.classesFees + inputs.foodEducation + inputs.travelEducation;
    
    // Leisure: Food + Shopping + Movies/OTT + Entertainment
    final double leisureTotal = inputs.foodLeisure + inputs.shopping + inputs.moviesOtt + inputs.entertainment;
    
    // Vacation: Travel + Others
    final double vacationTotal = inputs.travelVacation + inputs.othersVacation;
    
    // Lifestyle Expenses = Essentials + Leisure + Vacation (Education excluded as per formula)
    final double lifestyleExpenses = essentialsTotal + leisureTotal + vacationTotal;
    
    // Total Others = All Others expenses
    final double totalOthers = essentialsTotal + educationTotal + leisureTotal + vacationTotal;
    
    // Excel Formula: Total Investment Summary = K43 + L43 + M43 + N43
    final double totalInvestmentSummary = inputs.mutualFunds + inputs.stocks + inputs.ppf + inputs.fd;
    
    // Calculate monthly outflow (all expenses + EMIs + insurance)
    final double monthlyOutflow = totalInsurance + totalLoansEmi + totalOthers;
    
    // Calculate monthly investment allocation
    final double monthlyInvestmentAllocation = totalInvestments;
    
    // Calculate expense to investment ratio
    final double expenseToInvestmentRatio = totalInvestments > 0 
        ? totalOthers / totalInvestments 
        : 0;
    
    // Total monthly commitment (outflow + investments)
    final double totalMonthlyCommitment = monthlyOutflow + monthlyInvestmentAllocation;
    
    // Calculate surplus
    final double monthlySurplus = inputs.monthlyIncome - monthlyOutflow;
    final double yearlySurplus = monthlySurplus * 12;
    final double yearlyOutflow = monthlyOutflow * 12;
    final double yearlyInvestmentAllocation = monthlyInvestmentAllocation * 12;
    
    // Category breakdown for detailed analysis
    final Map<String, double> categoryBreakdown = {
      'Insurance': totalInsurance,
      'Investments': totalInvestments,
      'Loans & EMI': totalLoansEmi,
      'Essentials': essentialsTotal,
      'Education': educationTotal,
      'Leisure': leisureTotal,
      'Vacation': vacationTotal,
      'Lifestyle Expenses': lifestyleExpenses,
      'Total Others': totalOthers,
      'Investment Summary': totalInvestmentSummary,
    };
    
    // Yearly category breakdown
    final Map<String, double> yearlyCategoryBreakdown = {
      'Insurance': totalInsurance * 12,
      'Investments': totalInvestments * 12,
      'Loans & EMI': totalLoansEmi * 12,
      'Essentials': essentialsTotal * 12,
      'Education': educationTotal * 12,
      'Leisure': leisureTotal * 12,
      'Vacation': vacationTotal * 12,
      'Lifestyle Expenses': lifestyleExpenses * 12,
      'Total Others': totalOthers * 12,
      'Investment Summary': totalInvestmentSummary * 12,
    };
    
    return CashSurplusResult(
      totalInsurance: totalInsurance,
      totalInvestments: totalInvestments,
      totalLoansEmi: totalLoansEmi,
      totalOthers: totalOthers,
      essentialsTotal: essentialsTotal,
      educationTotal: educationTotal,
      leisureTotal: leisureTotal,
      vacationTotal: vacationTotal,
      lifestyleExpenses: lifestyleExpenses,
      totalInvestmentSummary: totalInvestmentSummary,
      monthlyOutflow: monthlyOutflow,
      monthlyInvestmentAllocation: monthlyInvestmentAllocation,
      expenseToInvestmentRatio: expenseToInvestmentRatio,
      totalMonthlyCommitment: totalMonthlyCommitment,
      monthlySurplus: monthlySurplus,
      yearlySurplus: yearlySurplus,
      yearlyOutflow: yearlyOutflow,
      yearlyInvestmentAllocation: yearlyInvestmentAllocation,
      categoryBreakdown: categoryBreakdown,
      yearlyCategoryBreakdown: yearlyCategoryBreakdown,
    );
  }
}



