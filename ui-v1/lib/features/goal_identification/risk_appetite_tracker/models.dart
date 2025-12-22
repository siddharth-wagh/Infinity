/// Models for Risk Appetite Tracker
class RiskAnswer {
  final int qId;
  final String choice;
  final int points;

  const RiskAnswer({
    required this.qId,
    required this.choice,
    required this.points,
  });

  Map<String, dynamic> toJson() {
    return {
      'qId': qId,
      'choice': choice,
      'points': points,
    };
  }

  factory RiskAnswer.fromJson(Map<String, dynamic> json) {
    return RiskAnswer(
      qId: json['qId'] ?? 0,
      choice: json['choice'] ?? '',
      points: json['points'] ?? 0,
    );
  }
}

class RiskResult {
  final int totalScore;
  final String category;
  final String clientName;
  final DateTime assessmentDate;

  const RiskResult({
    required this.totalScore,
    required this.category,
    required this.clientName,
    required this.assessmentDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'totalScore': totalScore,
      'category': category,
      'clientName': clientName,
      'assessmentDate': assessmentDate.toIso8601String(),
    };
  }

  factory RiskResult.fromJson(Map<String, dynamic> json) {
    return RiskResult(
      totalScore: json['totalScore'] ?? 0,
      category: json['category'] ?? '',
      clientName: json['clientName'] ?? '',
      assessmentDate: DateTime.parse(json['assessmentDate'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class RiskQuestion {
  final int id;
  final String text;
  final Map<String, String> choices;

  const RiskQuestion({
    required this.id,
    required this.text,
    required this.choices,
  });
}

class RiskCategory {
  final String name;
  final String description;
  final String color;
  final String icon;

  const RiskCategory({
    required this.name,
    required this.description,
    required this.color,
    required this.icon,
  });
}

/// Risk Appetite Tracker Constants
class RiskTrackerConstants {
  static const List<RiskQuestion> questions = [
    RiskQuestion(
      id: 1,
      text: "How many years are left for you to retire?",
      choices: {
        "A": "Already Retired",
        "B": "Less than 10",
        "C": "10–20",
        "D": "20–30",
        "E": "More than 31"
      },
    ),
    RiskQuestion(
      id: 2,
      text: "Your dependents include…",
      choices: {
        "A": "Parents, Siblings, Spouse & Children",
        "B": "Parents, Spouse & Children",
        "C": "Spouse & Children",
        "D": "Only Spouse",
        "E": "No dependents"
      },
    ),
    RiskQuestion(
      id: 3,
      text: "How many times have you borrowed or rolled over credit card bills in past 1–2 years?",
      choices: {
        "A": "All the time",
        "B": "6–7 times",
        "C": "3–4 times",
        "D": "Once or Twice",
        "E": "Never"
      },
    ),
    RiskQuestion(
      id: 4,
      text: "How much of your income are you able to save?",
      choices: {
        "A": "Less than 5%",
        "B": "5% to 10%",
        "C": "10% to 20%",
        "D": "20% to 30%",
        "E": "Over 30%"
      },
    ),
    RiskQuestion(
      id: 5,
      text: "Given your current financial status, can you achieve your financial goals?",
      choices: {
        "A": "Some may be missed",
        "B": "Will be a bit struggle",
        "C": "On track to reach all goals",
        "D": "Planning for goals already done",
        "E": "All goals achieved"
      },
    ),
    RiskQuestion(
      id: 6,
      text: "Your loan repayment accounts for…",
      choices: {
        "A": "Over 50% of income",
        "B": "30% to 50%",
        "C": "10% to 30%",
        "D": "Less than 10%",
        "E": "No loans"
      },
    ),
    RiskQuestion(
      id: 7,
      text: "How soon do you need money…",
      choices: {
        "A": "Within 6–12 months",
        "B": "1–3 years",
        "C": "3–6 years",
        "D": "8–10 years",
        "E": "More than 10 years"
      },
    ),
    RiskQuestion(
      id: 8,
      text: "How stable is your job/business/profession?",
      choices: {
        "A": "Not sure if it will last",
        "B": "May need to change soon",
        "C": "Don't foresee any changes",
        "D": "Doing well & expect to rise",
        "E": "Excellent chances of growth"
      },
    ),
    RiskQuestion(
      id: 9,
      text: "Which of these best describes your financial situation?",
      choices: {
        "A": "Very unstable",
        "B": "Needs improvement",
        "C": "Average",
        "D": "Reasonably sound",
        "E": "On solid footing"
      },
    ),
    RiskQuestion(
      id: 10,
      text: "Your total income comes from",
      choices: {
        "A": "Only business / salary",
        "B": "Business / salary & rent",
        "C": "Business / salary, rent & interest",
        "D": "Business / salary, rent, interest & dividend",
        "E": "Business / salary, rent, interest & dividend of self & spouse"
      },
    ),
  ];

  static const Map<String, int> scoreMapping = {
    "A": 1,
    "B": 2,
    "C": 3,
    "D": 4,
    "E": 5,
  };

  static const List<Map<String, dynamic>> scoreBands = [
    {"min": 0, "max": 12, "category": "Conservative"},
    {"min": 13, "max": 20, "category": "Moderately Conservative"},
    {"min": 21, "max": 28, "category": "Moderate"},
    {"min": 29, "max": 36, "category": "Moderately Aggressive"},
    {"min": 37, "max": 100, "category": "Aggressive"},
  ];

  static const Map<String, RiskCategory> categories = {
    "Conservative": RiskCategory(
      name: "Conservative",
      description: "You prefer low-risk investments with stable returns. Focus on capital preservation.",
      color: "0xFF4CAF50",
      icon: "🛡️",
    ),
    "Moderately Conservative": RiskCategory(
      name: "Moderately Conservative",
      description: "You prefer a balanced approach with some growth potential while maintaining stability.",
      color: "0xFF8BC34A",
      icon: "⚖️",
    ),
    "Moderate": RiskCategory(
      name: "Moderate",
      description: "You're comfortable with moderate risk for balanced growth and income generation.",
      color: "0xFFFF9800",
      icon: "📊",
    ),
    "Moderately Aggressive": RiskCategory(
      name: "Moderately Aggressive",
      description: "You're willing to take higher risks for potentially higher returns over the long term.",
      color: "0xFFFF5722",
      icon: "🚀",
    ),
    "Aggressive": RiskCategory(
      name: "Aggressive",
      description: "You're comfortable with high-risk, high-reward investments for maximum growth potential.",
      color: "0xFFE91E63",
      icon: "⚡",
    ),
  };
}
