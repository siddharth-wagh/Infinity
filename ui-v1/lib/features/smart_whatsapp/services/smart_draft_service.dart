import 'package:flutter/material.dart';
import '../models/whatsapp_models.dart';

/// Service for generating smart WhatsApp drafts
class SmartDraftService {
  /// Generate a contextual draft
  String generateDraft({
    required DraftContext context,
    String? clientId,
    String? clientName,
  }) {
    final name = clientName ?? 'there';
    
    switch (context) {
      case DraftContext.general:
        return "Hi $name! 👋\n\nI hope you're doing well. Just wanted to check in and see if you have any questions about your investments.\n\nFeel free to reach out anytime!\n\nBest regards";
        
      case DraftContext.birthday:
        return "🎂 Happy Birthday! 🎉\n\nWishing you a wonderful year ahead filled with health, happiness, and prosperity!\n\nMay all your financial goals come true this year. 🌟\n\nWarm wishes!";
        
      case DraftContext.sipReminder:
        return "Hi $name,\n\n💰 Quick reminder: Your SIP is due in 3 days.\n\nPlease ensure sufficient balance in your bank account for auto-debit.\n\n📈 Your SIP has already grown by 12% since inception - great progress towards your goals!\n\nAny questions? I'm here to help.";
        
      case DraftContext.marketUpdate:
        return "📊 Market Update\n\nHi $name,\n\nQuick snapshot:\n• NIFTY: 22,456 (+0.8%)\n• Sensex: 73,800 (+0.7%)\n\n💡 Key insight: Markets continue positive momentum. Your portfolio is well-positioned.\n\nWant to discuss any adjustments? Let me know!";
        
      case DraftContext.goalReview:
        return "🎯 Goal Progress Update\n\nHi $name,\n\nGreat news! Here's your goal progress:\n\n✅ Retirement: 65% achieved\n✅ Child Education: 48% achieved\n✅ House Purchase: 32% achieved\n\nYou're on track! Would you like to review and potentially accelerate any goals?";
        
      case DraftContext.renewal:
        return "🔄 Renewal Reminder\n\nHi $name,\n\nYour SIP of ₹10,000 is due for annual renewal next week.\n\n📈 This SIP has generated 14.5% returns!\n\n💡 Tip: Consider a 10% step-up to beat inflation.\n\nShall I prepare the renewal documents?";
        
      case DraftContext.thankYou:
        return "🙏 Thank You!\n\nHi $name,\n\nJust wanted to express my gratitude for your continued trust in me as your financial advisor.\n\nYour investment journey inspires me to serve you better!\n\nLooking forward to helping you achieve all your goals.\n\nWarm regards!";
        
      case DraftContext.followUp:
        return "Hi $name,\n\n📞 Following up on our last conversation.\n\nI wanted to check if you had a chance to review the proposal I shared.\n\nHappy to clarify any questions or discuss alternatives that might suit you better.\n\nWhen would be a good time to connect?";
    }
  }

  /// Generate investment proposal
  String generateProposal(String type) {
    switch (type) {
      case 'SIP Start Proposal':
        return "📊 *SIP Investment Proposal*\n\n"
            "Hi,\n\n"
            "Based on our discussion about your goals, here's my recommendation:\n\n"
            "💰 *Suggested SIP:* ₹15,000/month\n"
            "📅 *Duration:* 10 years\n"
            "🎯 *Target Corpus:* ₹32 Lakhs\n\n"
            "*Why SIP?*\n"
            "✅ Rupee cost averaging\n"
            "✅ Power of compounding\n"
            "✅ Disciplined investing\n\n"
            "Ready to start your wealth creation journey?\n\n"
            "Let me know, and I'll share the simple steps to begin!";
            
      case 'Top-up Recommendation':
        return "📈 *Top-up Recommendation*\n\n"
            "Hi,\n\n"
            "Your portfolio review shows excellent progress! 🌟\n\n"
            "Current Value: ₹8.5 Lakhs (+18% XIRR)\n\n"
            "*Recommendation:*\n"
            "Consider a one-time top-up of ₹50,000\n\n"
            "*Benefits:*\n"
            "• Markets at attractive levels\n"
            "• Accelerate goal achievement by 8 months\n"
            "• Potential extra ₹12,000 returns (projected)\n\n"
            "Interested? I'll prepare the paperwork!";
            
      default:
        return "📋 *Investment Proposal*\n\nCustom proposal content here...";
    }
  }

  /// Get quick templates
  List<QuickTemplate> getQuickTemplates() {
    return [
      const QuickTemplate(
        id: '1',
        title: 'Good Morning',
        emoji: '🌅',
        preview: 'Start the day with positivity...',
        content: "Good morning! 🌅\n\nWishing you a productive day ahead.\n\nMarkets are looking positive today. If you have any questions about your investments, I'm here to help!\n\n💰 Stay invested, stay patient.",
        context: DraftContext.general,
      ),
      const QuickTemplate(
        id: '2',
        title: 'SIP Success Story',
        emoji: '📈',
        preview: 'Share SIP benefits...',
        content: "📈 *SIP Success Story*\n\nDid you know?\n\nA ₹10,000 monthly SIP started 10 years ago is now worth ₹24+ Lakhs!\n\nThat's the power of:\n✅ Discipline\n✅ Patience\n✅ Compounding\n\nWant to start your success story? Let's talk! 🚀",
        context: DraftContext.general,
      ),
      const QuickTemplate(
        id: '3',
        title: 'Market Dip Opportunity',
        emoji: '💡',
        preview: 'When markets fall...',
        content: "💡 *Market Insight*\n\nMarkets are down today, but here's the truth:\n\n📊 Every dip in history has been followed by new highs.\n\n🛒 Think of it as a sale - same quality funds, lower prices!\n\n*Action:*\nContinue your SIPs. This is when wealth is built.\n\nQuestions? I'm just a message away!",
        context: DraftContext.marketUpdate,
      ),
      const QuickTemplate(
        id: '4',
        title: 'Year-End Review',
        emoji: '📊',
        preview: 'Annual portfolio summary...',
        content: "📊 *Your Year-End Portfolio Review*\n\nCongratulations! Here's your 2024 summary:\n\n💰 Total Invested: ₹3,60,000\n📈 Current Value: ₹4,12,000\n✨ Returns: +14.4%\n\n🎯 You're 45% closer to your retirement goal!\n\nShall we plan for an even better 2025?",
        context: DraftContext.goalReview,
      ),
    ];
  }

  /// Get SOP templates
  List<SOPTemplate> getSOPTemplates() {
    return [
      SOPTemplate(
        id: '1',
        title: 'New SIP Registration',
        icon: Icons.add_circle,
        color: Colors.green,
        steps: [
          'Fill the SIP registration form (I can share the link)',
          'Attach cancelled cheque copy',
          'Complete e-KYC if not done',
          'Sign with OTP or wet signature',
          'SIP starts from next month 5th',
        ],
        fullContent: "📋 *SIP Registration Process*\n\n"
            "Step 1️⃣: Fill the SIP registration form\n"
            "Step 2️⃣: Attach cancelled cheque copy\n"
            "Step 3️⃣: Complete e-KYC if not done\n"
            "Step 4️⃣: Sign with OTP or wet signature\n"
            "Step 5️⃣: SIP starts from next month 5th\n\n"
            "Need help? Just reply to this message!",
      ),
      SOPTemplate(
        id: '2',
        title: 'Redemption Process',
        icon: Icons.money_off,
        color: Colors.orange,
        steps: [
          'Login to your folio or send me request',
          'Select units/amount to redeem',
          'Verify with OTP',
          'Amount credited in 2-3 business days',
          'TDS applicable if short-term gains',
        ],
        fullContent: "📋 *Redemption Process*\n\n"
            "Step 1️⃣: Login to your folio (or send me request)\n"
            "Step 2️⃣: Select units/amount to redeem\n"
            "Step 3️⃣: Verify with OTP\n"
            "Step 4️⃣: Amount credited in 2-3 business days\n"
            "Step 5️⃣: TDS applicable if short-term gains\n\n"
            "Want me to initiate for you?",
      ),
      SOPTemplate(
        id: '3',
        title: 'NACH Mandate Setup',
        icon: Icons.account_balance,
        color: Colors.blue,
        steps: [
          'Share cancelled cheque image',
          'Fill mandate form with bank details',
          'Sign and send photo/scan',
          'Bank verification takes 7-10 days',
          'SIP auto-debit activated',
        ],
        fullContent: "📋 *NACH Mandate Setup*\n\n"
            "Step 1️⃣: Share cancelled cheque image\n"
            "Step 2️⃣: Fill mandate form with bank details\n"
            "Step 3️⃣: Sign and send photo/scan\n"
            "Step 4️⃣: Bank verification takes 7-10 days\n"
            "Step 5️⃣: SIP auto-debit activated\n\n"
            "Ready to start? Send your cheque copy!",
      ),
      SOPTemplate(
        id: '4',
        title: 'Nomination Update',
        icon: Icons.people,
        color: Colors.purple,
        steps: [
          'Download nomination form or use online',
          'Fill nominee details with Aadhaar',
          'Mention percentage allocation',
          'Sign and submit',
          'Confirmation in 3-5 days',
        ],
        fullContent: "📋 *Nomination Update Process*\n\n"
            "Step 1️⃣: Download nomination form (or use online)\n"
            "Step 2️⃣: Fill nominee details with Aadhaar\n"
            "Step 3️⃣: Mention percentage allocation\n"
            "Step 4️⃣: Sign and submit\n"
            "Step 5️⃣: Confirmation in 3-5 days\n\n"
            "Important for your family's security! 🛡️",
      ),
    ];
  }
}









