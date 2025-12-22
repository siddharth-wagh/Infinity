import 'models.dart';

// Sample clients with birthdays for testing
List<Client> getSampleBirthdayClients() {
  final now = DateTime.now();
  
  return [
    // Today's birthday
    Client(
      id: 'client_1',
      name: 'Rajesh Kumar',
      age: 35,
      riskProfile: 'Moderate',
      phone: '+91 98765 43210',
      email: 'rajesh.kumar@email.com',
      dateOfBirth: DateTime(now.year, now.month, now.day), // Today
      netWorthHistory: [
        NetWorthPoint(date: '2024-01-01', value: 2500000),
        NetWorthPoint(date: '2024-06-01', value: 2800000),
      ],
      events: [],
      tasks: [],
      goals: [
        Goal(
          id: 'goal_1',
          name: 'Retirement',
          targetAmount: 50000000,
          currentAmount: 2800000,
          targetDate: DateTime(now.year + 25, 12, 31),
          category: 'Retirement',
        ),
      ],
    ),
    
    // Tomorrow's birthday
    Client(
      id: 'client_2',
      name: 'Priya Sharma',
      age: 28,
      riskProfile: 'Aggressive',
      phone: '+91 87654 32109',
      email: 'priya.sharma@email.com',
      dateOfBirth: DateTime(now.year, now.month, now.day + 1), // Tomorrow
      netWorthHistory: [
        NetWorthPoint(date: '2024-01-01', value: 800000),
        NetWorthPoint(date: '2024-06-01', value: 1200000),
      ],
      events: [],
      tasks: [],
      goals: [
        Goal(
          id: 'goal_2',
          name: 'House Purchase',
          targetAmount: 15000000,
          currentAmount: 1200000,
          targetDate: DateTime(now.year + 8, 12, 31),
          category: 'Property',
        ),
      ],
    ),
    
    // Birthday in 3 days
    Client(
      id: 'client_3',
      name: 'Amit Patel',
      age: 42,
      riskProfile: 'Conservative',
      phone: '+91 76543 21098',
      email: 'amit.patel@email.com',
      dateOfBirth: DateTime(now.year, now.month, now.day + 3), // In 3 days
      netWorthHistory: [
        NetWorthPoint(date: '2024-01-01', value: 4500000),
        NetWorthPoint(date: '2024-06-01', value: 5200000),
      ],
      events: [],
      tasks: [],
      goals: [
        Goal(
          id: 'goal_3',
          name: 'Children Education',
          targetAmount: 25000000,
          currentAmount: 5200000,
          targetDate: DateTime(now.year + 15, 12, 31),
          category: 'Education',
        ),
      ],
    ),
    
    // Birthday in 7 days
    Client(
      id: 'client_4',
      name: 'Neha Singh',
      age: 31,
      riskProfile: 'Moderate',
      phone: '+91 65432 10987',
      email: 'neha.singh@email.com',
      dateOfBirth: DateTime(now.year, now.month, now.day + 7), // In 7 days
      netWorthHistory: [
        NetWorthPoint(date: '2024-01-01', value: 1800000),
        NetWorthPoint(date: '2024-06-01', value: 2200000),
      ],
      events: [],
      tasks: [],
      goals: [
        Goal(
          id: 'goal_4',
          name: 'Vacation Fund',
          targetAmount: 5000000,
          currentAmount: 2200000,
          targetDate: DateTime(now.year + 5, 12, 31),
          category: 'Travel',
        ),
      ],
    ),
    
    // Birthday in 15 days
    Client(
      id: 'client_5',
      name: 'Vikram Mehta',
      age: 38,
      riskProfile: 'Moderate',
      phone: '+91 54321 09876',
      email: 'vikram.mehta@email.com',
      dateOfBirth: DateTime(now.year, now.month, now.day + 15), // In 15 days
      netWorthHistory: [
        NetWorthPoint(date: '2024-01-01', value: 3200000),
        NetWorthPoint(date: '2024-06-01', value: 3800000),
      ],
      events: [],
      tasks: [],
      goals: [
        Goal(
          id: 'goal_5',
          name: 'Car Purchase',
          targetAmount: 8000000,
          currentAmount: 3800000,
          targetDate: DateTime(now.year + 3, 12, 31),
          category: 'Vehicle',
        ),
      ],
    ),
  ];
}

// Sample birthday messages for different age groups
List<String> getSampleBirthdayMessages() {
  return [
    "🎉 Happy Birthday! 🎂 Wishing you a year filled with joy, success, and wonderful surprises. May all your financial goals come true! 💰✨",
    "🎈 Happy Birthday! 🎁 Another year of amazing achievements ahead! Here's to growing your wealth and reaching new heights! 🚀💎",
    "🎊 Happy Birthday! 🌟 May your special day be as bright and promising as your investment portfolio! Wishing you prosperity and happiness! 💫💵",
    "🎂 Happy Birthday! 🎉 Another year wiser, another year wealthier! May your financial dreams take flight and your success soar! 🦅💰",
    "🎁 Happy Birthday! ✨ Wishing you a year of abundance, good health, and financial prosperity! May all your investment decisions be golden! 🥇💎",
    "🎈 Happy Birthday! 🎊 Here's to another year of smart financial choices and growing wealth! May your birthday be as special as you are! 🌟💫",
    "🎉 Happy Birthday! 🎂 Wishing you health, wealth, and wisdom in abundance! May your financial journey be smooth and profitable! 🚀💰",
    "🎊 Happy Birthday! 🌟 Another year of opportunities to build your legacy! May your investments multiply and your dreams flourish! 💎✨",
  ];
}

// Sample birthday automation settings
Map<String, dynamic> getSampleBirthdaySettings() {
  return {
    'checkTime': '09:00', // Daily check at 9:00 AM
    'advanceNotice': 7, // Notify 7 days in advance
    'defaultChannels': ['whatsapp', 'email'], // Default channels
    'autoSend': false, // Don't auto-send, require manual approval
    'messageTemplates': getSampleBirthdayMessages(),
    'reminderFrequency': 'daily', // Check daily
    'timezone': 'Asia/Kolkata', // IST timezone
  };
}


















































