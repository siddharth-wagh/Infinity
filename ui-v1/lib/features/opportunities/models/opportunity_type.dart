enum OpportunityType {
  noTouchpoints('No Touchpoints This Year', 'Portfolio Review', OpportunityUrgency.critical),
  noRetirement('Age 30+ Without Retirement Plan', 'Retirement Planning', OpportunityUrgency.critical),
  noChildEducation('Age 30+ Without Child Education Plan', 'Education SIP', OpportunityUrgency.medium),
  noTermInsurance('Married Without Term Insurance', 'Term Insurance', OpportunityUrgency.critical),
  goalShortfall('Goal Investment Shortfall', 'Additional Investments', OpportunityUrgency.variable),
  noMedicalInsurance('No Medical Insurance', 'Health Insurance', OpportunityUrgency.critical);

  final String title;
  final String action;
  final OpportunityUrgency urgency;

  const OpportunityType(this.title, this.action, this.urgency);
}

enum OpportunityUrgency {
  critical('Critical', 0xFFDC2626), // Red
  medium('Medium', 0xFFF59E0B),    // Yellow
  variable('Variable', 0xFF10B981); // Green

  final String label;
  final int colorValue;

  const OpportunityUrgency(this.label, this.colorValue);
}

class OpportunityClient {
  final String id;
  final String name;
  final String phone;
  final OpportunityType type;
  final String? additionalInfo;
  bool callMade;

  OpportunityClient({
    required this.id,
    required this.name,
    required this.phone,
    required this.type,
    this.additionalInfo,
    this.callMade = false,
  });

  OpportunityClient copyWith({
    String? id,
    String? name,
    String? phone,
    OpportunityType? type,
    String? additionalInfo,
    bool? callMade,
  }) {
    return OpportunityClient(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      callMade: callMade ?? this.callMade,
    );
  }
}






























