class InsuranceXIRRInput {
  final PaymentFrequency frequency;
  final double amountPaid;
  final int paymentYears;
  final double incomeInflowPerYear;
  final int incomeYears;
  final double maturityBenefit;
  final double bonus;

  InsuranceXIRRInput({
    required this.frequency,
    required this.amountPaid,
    required this.paymentYears,
    required this.incomeInflowPerYear,
    required this.incomeYears,
    required this.maturityBenefit,
    required this.bonus,
  });
}

enum PaymentFrequency {
  monthly('Monthly', 12),
  quarterly('Quarterly', 4),
  annually('Annually', 1);

  final String label;
  final int periodsPerYear;
  const PaymentFrequency(this.label, this.periodsPerYear);
}

class XIRRResult {
  final double xirrPercentage;
  final List<CashFlow> cashflows;
  final double totalInvested;
  final double totalReceived;

  XIRRResult({
    required this.xirrPercentage,
    required this.cashflows,
    required this.totalInvested,
    required this.totalReceived,
  });
}

class CashFlow {
  final double time;
  final double amount;
  final String description;

  CashFlow({
    required this.time,
    required this.amount,
    required this.description,
  });

  bool get isOutflow => amount < 0;
}

class SIPDelayInput {
  final double sipAmount;
  final double expectedReturn;
  final int investmentPeriod;
  final int delayMonths;

  SIPDelayInput({
    required this.sipAmount,
    required this.expectedReturn,
    required this.investmentPeriod,
    required this.delayMonths,
  });
}

class SIPDelayResult {
  final double wealthNow;
  final double wealthDelayed;
  final double lossDueToDelay;
  final double percentageLoss;

  SIPDelayResult({
    required this.wealthNow,
    required this.wealthDelayed,
    required this.lossDueToDelay,
    required this.percentageLoss,
  });
}

enum CalculatorType {
  xirr,
  sipDelay,
  sip,
  none,
}

class FAQItem {
  final String question;
  final String answer;
  final CalculatorType calculatorType;

  FAQItem({
    required this.question,
    required this.answer,
    required this.calculatorType,
  });
}
