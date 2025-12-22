/// Models for Cash Surplus Calculator based on Excel structure
class CashSurplusInputs {
  // Insurance Section (J10, L10, N10)
  final double lifeInsurance;      // J10
  final double healthInsurance;    // L10
  final double generalInsurance;   // N10
  
  // Investments Section (J12, L12, N12, P12)
  final double sip;               // J12
  final double rd;                // L12
  final double pf;                // N12
  final double otherInvestments;  // P12
  
  // Loans & EMIs Section (J14, L14, N14)
  final double homeEmi;           // J14
  final double vehicleEmi;        // L14
  final double otherLoan;         // N14
  
  // Others Section - Essentials
  final double ration;            // Essentials
  final double lpg;              // Essentials
  final double travellingEssentials; // Essentials
  final double petrol;           // Essentials
  
  // Others Section - Education
  final double schoolFees;       // Education
  final double classesFees;      // Education
  final double foodEducation;    // Education
  final double travelEducation;  // Education
  
  // Others Section - Leisure
  final double foodLeisure;      // Leisure
  final double shopping;         // Leisure
  final double moviesOtt;        // Leisure
  final double entertainment;    // Leisure
  
  // Others Section - Vacation
  final double travelVacation;   // Vacation
  final double othersVacation;   // Vacation
  
  // Investment Summary Section (K43, L43, M43, N43)
  final double mutualFunds;       // K43
  final double stocks;            // L43
  final double ppf;               // M43
  final double fd;                // N43
  
  // Monthly Income (for surplus calculation)
  final double monthlyIncome;     // Monthly income
  
  // Field modes (monthly/yearly for each field)
  final Map<String, String> fieldModes; // Maps field names to 'monthly' or 'yearly'

  const CashSurplusInputs({
    // Insurance
    required this.lifeInsurance,
    required this.healthInsurance,
    required this.generalInsurance,
    
    // Investments
    required this.sip,
    required this.rd,
    required this.pf,
    required this.otherInvestments,
    
    // Loans & EMIs
    required this.homeEmi,
    required this.vehicleEmi,
    required this.otherLoan,
    
    // Others Section - Essentials
    required this.ration,
    required this.lpg,
    required this.travellingEssentials,
    required this.petrol,
    
    // Others Section - Education
    required this.schoolFees,
    required this.classesFees,
    required this.foodEducation,
    required this.travelEducation,
    
    // Others Section - Leisure
    required this.foodLeisure,
    required this.shopping,
    required this.moviesOtt,
    required this.entertainment,
    
    // Others Section - Vacation
    required this.travelVacation,
    required this.othersVacation,
    
    // Investment Summary
    required this.mutualFunds,
    required this.stocks,
    required this.ppf,
    required this.fd,
    
    // Monthly Income
    required this.monthlyIncome,
    
    // Field modes
    required this.fieldModes,
  });

  // JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'lifeInsurance': lifeInsurance,
      'healthInsurance': healthInsurance,
      'generalInsurance': generalInsurance,
      'sip': sip,
      'rd': rd,
      'pf': pf,
      'otherInvestments': otherInvestments,
      'homeEmi': homeEmi,
      'vehicleEmi': vehicleEmi,
      'otherLoan': otherLoan,
      'ration': ration,
      'lpg': lpg,
      'travellingEssentials': travellingEssentials,
      'petrol': petrol,
      'schoolFees': schoolFees,
      'classesFees': classesFees,
      'foodEducation': foodEducation,
      'travelEducation': travelEducation,
      'foodLeisure': foodLeisure,
      'shopping': shopping,
      'moviesOtt': moviesOtt,
      'entertainment': entertainment,
      'travelVacation': travelVacation,
      'othersVacation': othersVacation,
      'mutualFunds': mutualFunds,
      'stocks': stocks,
      'ppf': ppf,
      'fd': fd,
      'monthlyIncome': monthlyIncome,
      'fieldModes': fieldModes,
    };
  }

  factory CashSurplusInputs.fromJson(Map<String, dynamic> json) {
    return CashSurplusInputs(
      lifeInsurance: (json['lifeInsurance'] ?? 0.0).toDouble(),
      healthInsurance: (json['healthInsurance'] ?? 0.0).toDouble(),
      generalInsurance: (json['generalInsurance'] ?? 0.0).toDouble(),
      sip: (json['sip'] ?? 0.0).toDouble(),
      rd: (json['rd'] ?? 0.0).toDouble(),
      pf: (json['pf'] ?? 0.0).toDouble(),
      otherInvestments: (json['otherInvestments'] ?? 0.0).toDouble(),
      homeEmi: (json['homeEmi'] ?? 0.0).toDouble(),
      vehicleEmi: (json['vehicleEmi'] ?? 0.0).toDouble(),
      otherLoan: (json['otherLoan'] ?? 0.0).toDouble(),
      ration: (json['ration'] ?? 0.0).toDouble(),
      lpg: (json['lpg'] ?? 0.0).toDouble(),
      travellingEssentials: (json['travellingEssentials'] ?? 0.0).toDouble(),
      petrol: (json['petrol'] ?? 0.0).toDouble(),
      schoolFees: (json['schoolFees'] ?? 0.0).toDouble(),
      classesFees: (json['classesFees'] ?? 0.0).toDouble(),
      foodEducation: (json['foodEducation'] ?? 0.0).toDouble(),
      travelEducation: (json['travelEducation'] ?? 0.0).toDouble(),
      foodLeisure: (json['foodLeisure'] ?? 0.0).toDouble(),
      shopping: (json['shopping'] ?? 0.0).toDouble(),
      moviesOtt: (json['moviesOtt'] ?? 0.0).toDouble(),
      entertainment: (json['entertainment'] ?? 0.0).toDouble(),
      travelVacation: (json['travelVacation'] ?? 0.0).toDouble(),
      othersVacation: (json['othersVacation'] ?? 0.0).toDouble(),
      mutualFunds: (json['mutualFunds'] ?? 0.0).toDouble(),
      stocks: (json['stocks'] ?? 0.0).toDouble(),
      ppf: (json['ppf'] ?? 0.0).toDouble(),
      fd: (json['fd'] ?? 0.0).toDouble(),
      monthlyIncome: (json['monthlyIncome'] ?? 0.0).toDouble(),
      fieldModes: Map<String, String>.from(json['fieldModes'] ?? {}),
    );
  }
}

class CashSurplusResult {
  // Calculated totals (using Excel formulas)
  final double totalInsurance;        // J10 + L10 + N10
  final double totalInvestments;      // J12 + L12 + N12 + P12
  final double totalLoansEmi;         // J14 + L14 + N14
  final double totalOthers;           // Sum of all others expenses
  
  // Lifestyle Expenses Calculation
  final double essentialsTotal;       // Ration + LPG + Travelling + Petrol
  final double educationTotal;        // School + Classes + Food + Travel
  final double leisureTotal;          // Food + Shopping + Movies/OTT + Entertainment
  final double vacationTotal;         // Travel + Others
  final double lifestyleExpenses;     // Essentials + Leisure + Vacation
  
  // Investment Summary Section (K43, L43, M43, N43)
  final double totalInvestmentSummary; // K43 + L43 + M43 + N43
  
  // Analysis results
  final double monthlyOutflow;        // Total of all outflows
  final double monthlyInvestmentAllocation; // Total investments per month
  final double expenseToInvestmentRatio; // Ratio of expenses to investments
  final double totalMonthlyCommitment; // All fixed commitments
  
  // Surplus calculations
  final double monthlySurplus;        // Monthly income - monthly outflow
  final double yearlySurplus;         // Monthly surplus * 12
  final double yearlyOutflow;         // Monthly outflow * 12
  final double yearlyInvestmentAllocation; // Monthly investments * 12
  
  // Breakdown by categories
  final Map<String, double> categoryBreakdown;
  final Map<String, double> yearlyCategoryBreakdown;
  
  const CashSurplusResult({
    required this.totalInsurance,
    required this.totalInvestments,
    required this.totalLoansEmi,
    required this.totalOthers,
    required this.essentialsTotal,
    required this.educationTotal,
    required this.leisureTotal,
    required this.vacationTotal,
    required this.lifestyleExpenses,
    required this.totalInvestmentSummary,
    required this.monthlyOutflow,
    required this.monthlyInvestmentAllocation,
    required this.expenseToInvestmentRatio,
    required this.totalMonthlyCommitment,
    required this.monthlySurplus,
    required this.yearlySurplus,
    required this.yearlyOutflow,
    required this.yearlyInvestmentAllocation,
    required this.categoryBreakdown,
    required this.yearlyCategoryBreakdown,
  });

  // JSON serialization methods
  Map<String, dynamic> toJson() {
    return {
      'totalInsurance': totalInsurance,
      'totalInvestments': totalInvestments,
      'totalLoansEmi': totalLoansEmi,
      'totalOthers': totalOthers,
      'essentialsTotal': essentialsTotal,
      'educationTotal': educationTotal,
      'leisureTotal': leisureTotal,
      'vacationTotal': vacationTotal,
      'lifestyleExpenses': lifestyleExpenses,
      'totalInvestmentSummary': totalInvestmentSummary,
      'monthlyOutflow': monthlyOutflow,
      'monthlyInvestmentAllocation': monthlyInvestmentAllocation,
      'expenseToInvestmentRatio': expenseToInvestmentRatio,
      'totalMonthlyCommitment': totalMonthlyCommitment,
      'monthlySurplus': monthlySurplus,
      'yearlySurplus': yearlySurplus,
      'yearlyOutflow': yearlyOutflow,
      'yearlyInvestmentAllocation': yearlyInvestmentAllocation,
      'categoryBreakdown': categoryBreakdown,
      'yearlyCategoryBreakdown': yearlyCategoryBreakdown,
    };
  }

  factory CashSurplusResult.fromJson(Map<String, dynamic> json) {
    return CashSurplusResult(
      totalInsurance: (json['totalInsurance'] ?? 0.0).toDouble(),
      totalInvestments: (json['totalInvestments'] ?? 0.0).toDouble(),
      totalLoansEmi: (json['totalLoansEmi'] ?? 0.0).toDouble(),
      totalOthers: (json['totalOthers'] ?? 0.0).toDouble(),
      essentialsTotal: (json['essentialsTotal'] ?? 0.0).toDouble(),
      educationTotal: (json['educationTotal'] ?? 0.0).toDouble(),
      leisureTotal: (json['leisureTotal'] ?? 0.0).toDouble(),
      vacationTotal: (json['vacationTotal'] ?? 0.0).toDouble(),
      lifestyleExpenses: (json['lifestyleExpenses'] ?? 0.0).toDouble(),
      totalInvestmentSummary: (json['totalInvestmentSummary'] ?? 0.0).toDouble(),
      monthlyOutflow: (json['monthlyOutflow'] ?? 0.0).toDouble(),
      monthlyInvestmentAllocation: (json['monthlyInvestmentAllocation'] ?? 0.0).toDouble(),
      expenseToInvestmentRatio: (json['expenseToInvestmentRatio'] ?? 0.0).toDouble(),
      totalMonthlyCommitment: (json['totalMonthlyCommitment'] ?? 0.0).toDouble(),
      monthlySurplus: (json['monthlySurplus'] ?? 0.0).toDouble(),
      yearlySurplus: (json['yearlySurplus'] ?? 0.0).toDouble(),
      yearlyOutflow: (json['yearlyOutflow'] ?? 0.0).toDouble(),
      yearlyInvestmentAllocation: (json['yearlyInvestmentAllocation'] ?? 0.0).toDouble(),
      categoryBreakdown: Map<String, double>.from(json['categoryBreakdown'] ?? {}),
      yearlyCategoryBreakdown: Map<String, double>.from(json['yearlyCategoryBreakdown'] ?? {}),
    );
  }
}

