/// Domain knowledge base for Shardul AI Assistant
/// Contains MFD-specific knowledge, FAQs, and business logic
class ShardulKnowledgeBase {
  static const Map<String, String> _faqDatabase = {
    // NCA Knowledge
    'nca': '''
**NCA (New Client Acquisition)** refers to the process of onboarding new clients to your mutual fund distribution business.

**Key aspects:**
• **Documentation**: PAN, Aadhaar, bank details, KYC compliance
• **Risk Profiling**: Understanding client's risk appetite and investment goals
• **Product Selection**: Matching suitable mutual fund schemes
• **Regular Follow-ups**: Ensuring client satisfaction and retention

**Best Practices:**
• Complete KYC verification before onboarding
• Conduct thorough risk profiling
• Explain investment objectives clearly
• Set up systematic investment plans (SIPs) where appropriate
• Maintain regular communication for client retention
''',
    
    'ebu': '''
**EBU (Existing Business Unit)** refers to managing and growing your existing client relationships and their investments.

**Key activities:**
• **Portfolio Review**: Regular assessment of client portfolios
• **Rebalancing**: Adjusting asset allocation based on market conditions
• **Top-ups**: Additional investments in existing schemes
• **SIP Modifications**: Increasing, decreasing, or pausing SIPs
• **Scheme Switches**: Moving between different mutual fund schemes

**Growth strategies:**
• Regular portfolio reviews (quarterly/bi-annually)
• Proactive communication during market volatility
• Suggesting additional investments during market dips
• Cross-selling complementary products
• Maintaining detailed client interaction records
''',
    
    'touchpoint': '''
**Touchpoint** refers to any interaction or communication with your clients to maintain relationships and provide service.

**Types of touchpoints:**
• **Phone calls**: Regular check-ins, market updates, portfolio reviews
• **Emails**: Newsletters, market insights, scheme updates
• **Meetings**: Face-to-face consultations, annual reviews
• **WhatsApp/SMS**: Quick updates, birthday wishes, reminders
• **Digital**: App notifications, webinars, online consultations

**Frequency guidelines:**
• **High-value clients**: Weekly to bi-weekly touchpoints
• **Regular clients**: Monthly touchpoints
• **New clients**: More frequent initial touchpoints
• **Dormant clients**: Quarterly reactivation attempts

**Best practices:**
• Personalize communication based on client preferences
• Provide value in every interaction
• Document all touchpoints for future reference
• Use multiple channels for comprehensive coverage
''',
    
    'aum_growth': '''
**AUM (Assets Under Management) Growth Strategies:**

**1. Client Acquisition:**
• Target high-net-worth individuals
• Leverage referrals from existing clients
• Partner with other financial professionals
• Use digital marketing and social media

**2. Existing Client Growth:**
• Regular portfolio reviews and rebalancing
• Suggest additional investments during market opportunities
• Increase SIP amounts annually
• Cross-sell complementary products

**3. Market Expansion:**
• Explore new geographical markets
• Develop niche expertise (retirement planning, tax-saving)
• Build strategic partnerships
• Leverage technology for efficiency

**4. Service Excellence:**
• Provide exceptional customer service
• Offer personalized investment advice
• Maintain regular communication
• Build long-term relationships

**5. Technology Integration:**
• Use CRM systems effectively
• Implement automated follow-ups
• Leverage data analytics for insights
• Provide digital portfolio tracking
''',
    
    'risk_profiling': '''
**Risk Profiling** is the process of determining a client's risk tolerance and investment capacity.

**Key factors:**
• **Age**: Younger clients can typically take more risk
• **Income**: Stable income allows for higher risk tolerance
• **Financial Goals**: Short-term vs long-term objectives
• **Investment Experience**: Previous market exposure
• **Liquidity Needs**: Emergency fund requirements

**Risk Categories:**
• **Conservative**: Capital preservation focus, debt funds
• **Moderate**: Balanced approach, hybrid funds
• **Aggressive**: Growth focus, equity funds
• **Very Aggressive**: High-risk, high-return strategies

**Assessment Methods:**
• Risk tolerance questionnaires
• Financial goal analysis
• Investment horizon evaluation
• Regular reviews and adjustments
''',
    
    'sip_management': '''
**SIP (Systematic Investment Plan) Management:**

**Benefits:**
• Rupee cost averaging
• Disciplined investing
• Power of compounding
• Reduces market timing risk

**Types:**
• **Regular SIP**: Fixed amount at regular intervals
• **Flexible SIP**: Variable amounts based on market conditions
• **Step-up SIP**: Increasing amounts over time
• **Multi-SIP**: Multiple schemes simultaneously

**Management strategies:**
• **Review frequency**: Quarterly assessment
• **Amount adjustments**: Based on income changes
• **Scheme switches**: Based on performance and goals
• **Pause/Resume**: During financial difficulties

**Best practices:**
• Start early for maximum benefit
• Increase SIP amounts annually
• Diversify across asset classes
• Maintain consistency during market volatility
''',
    
    'compliance': '''
**MFD Compliance Requirements:**

**Regulatory Framework:**
• **SEBI Guidelines**: Mutual fund distribution regulations
• **AMFI Code**: Association of Mutual Funds in India standards
• **KYC Norms**: Know Your Customer requirements
• **Anti-Money Laundering**: AML compliance procedures

**Key Requirements:**
• **Registration**: Valid ARN (AMFI Registration Number)
• **Training**: Regular certification updates
• **Documentation**: Proper record-keeping
• **Disclosure**: Transparent fee structure
• **Client Education**: Risk disclosure and suitability

**Best Practices:**
• Maintain updated certifications
• Follow ethical selling practices
• Provide clear fee disclosures
• Keep detailed client records
• Regular compliance training
''',
    
    'market_analysis': '''
**Market Analysis for MFDs:**

**Key Indicators:**
• **Nifty/Sensex**: Broad market trends
• **Sector Performance**: Industry-specific analysis
• **Interest Rates**: Impact on debt funds
• **Inflation**: Real return considerations
• **Currency**: International fund implications

**Analysis Tools:**
• **Technical Analysis**: Chart patterns and indicators
• **Fundamental Analysis**: Economic and company data
• **Macro Analysis**: Economic policy and global trends
• **Fund Performance**: Historical returns and ratings

**Client Communication:**
• Regular market updates
• Impact on client portfolios
• Rebalancing recommendations
• Risk management strategies
''',

    'task_types': '''
**Common MFD Task Types:**

**Administrative Tasks:**
• **Office Meeting**: Internal team meetings, planning sessions
• **Paperwork**: Documentation, form filling, compliance paperwork
• **Redemption**: Processing client redemption requests
• **Presentation**: Preparing client presentations or proposals
• **Check Status**: Following up on pending applications or transactions
• **Review**: Periodic review of processes, portfolios, or performance
• **Query Resolve**: Addressing client queries and concerns
• **Submit XYZ**: Submitting documents to AMCs, regulators, or clients

**Communication Tasks:**
• **Make a List**: Creating client lists for campaigns or follow-ups
• **Call XYZ**: Scheduling phone calls with clients or prospects
• **Message XYZ**: Sending important messages or updates
• **Meet**: Scheduling face-to-face meetings

**Best Practices:**
• Prioritize tasks based on urgency and client value
• Set realistic deadlines
• Document task completion for future reference
• Use reminders for time-sensitive tasks
''',

    'ebu_transactions': '''
**EBU Transaction Types:**

**SIP Management:**
• **Increase SIP**: Raising existing SIP amounts (step-up)
• **Increase Amount**: One-time additional investment
• **Add New SIP**: Starting new SIPs in different schemes
• **Put Certain Amount**: Lump sum investments

**Withdrawal Management:**
• **SWP (Systematic Withdrawal Plan)**: Regular withdrawals for income
• **SWP Meeting**: Planning withdrawal strategies with clients
• **Redemption**: Full or partial withdrawal from schemes

**Transaction Guidelines:**
• Always document the reason for changes
• Review tax implications before transactions
• Ensure proper authorization from clients
• Maintain transaction records for compliance
• Follow up post-transaction for confirmation
''',

    'touchpoint_types': '''
**MFD Touchpoint Categories:**

**Goal-Based Meetings:**
• **Goal Review**: Assessing progress toward financial goals
• **Portfolio Review**: Comprehensive portfolio analysis
• **Goal Audit**: Detailed evaluation of goal alignment
• **Financial Review**: Overall financial health assessment
• **Financial Audit**: In-depth financial planning audit

**Life Event Planning:**
• **Retirement Planning**: Retirement corpus and income planning
• **Child Education**: Education fund planning and management
• **Cash Surplus Management**: Optimizing excess cash deployment

**Meeting Best Practices:**
• Prepare agenda before meetings
• Review client portfolio beforehand
• Bring relevant documents and presentations
• Document meeting outcomes
• Schedule follow-up actions
• Send meeting summary to clients
''',

    'nca_process': '''
**NCA (New Client Acquisition) Process:**

**Lead Management:**
• **Add Lead**: Capturing potential client information
• **Met with New Person**: Recording new prospect meetings
• **Add Name**: Adding contact details to database
• **Potential Client**: Marking prospects with high conversion potential

**Onboarding Steps:**
1. **Initial Contact**: First meeting or call with prospect
2. **Need Analysis**: Understanding financial goals and requirements
3. **Risk Profiling**: Assessing risk tolerance and capacity
4. **KYC Compliance**: Completing Know Your Customer documentation
5. **Product Recommendation**: Suggesting suitable mutual fund schemes
6. **Documentation**: Completing application forms and agreements
7. **First Investment**: Processing initial investment
8. **Follow-up**: Regular communication post-onboarding

**Conversion Tips:**
• Build rapport during initial meetings
• Listen more than you speak
• Understand client's pain points
• Provide personalized solutions
• Follow up promptly
• Maintain professional communication
''',
  };

  static const Map<String, List<String>> _intentKeywords = {
    'createTask': [
      'create task', 'add task', 'new task', 'schedule task', 'remind me',
      'follow up', 'call client', 'meeting', 'appointment', 'deadline',
      // Task-specific actions from notes
      'office meeting', 'paperwork', 'redemption', 'presentation',
      'check status', 'review', 'query resolve', 'submit xyz', 'make a list',
      'call xyz', 'message xyz', 'meet'
    ],
    'createEbu': [
      'ebu', 'existing business', 'portfolio review', 'rebalance',
      'top up', 'sip increase', 'scheme switch', 'existing client',
      // EBU-specific actions from notes
      'transaction', 'increase sip', 'increase amount', 'add new sip',
      'put certain amount', 'swp', 'swp meeting'
    ],
    'createNca': [
      'nca', 'new client', 'onboard', 'acquire client', 'new customer',
      'kyc', 'risk profiling', 'new investor',
      // NCA-specific actions from notes
      'add lead', 'met with new person', 'add name', 'potential client'
    ],
    'createTouchpoint': [
      'touchpoint', 'call client', 'email client', 'meeting',
      'contact', 'communication', 'follow up', 'check in',
      // Touchpoint-specific actions from notes
      'meeting with', 'goal review with', 'portfolio review with',
      'goal audit', 'cash surplus', 'retirement', 'child education meeting',
      'financial review', 'financial audit', 'audit'
    ],
    'analyzeClients': [
      'show clients', 'find clients', 'client analysis', 'filter clients',
      'search clients', 'client list', 'portfolio analysis', 'client data'
    ],
    'faq': [
      'what is', 'how to', 'explain', 'tell me about', 'define',
      'meaning of', 'difference between', 'best practices'
    ],
  };

  static const Map<String, List<String>> _entityPatterns = {
    'clientName': [
      r'\b(client|customer|investor)\s+([A-Za-z\s]+)',
      r'\b([A-Za-z\s]+)\s+(client|customer)',
    ],
    'date': [
      r'\b(tomorrow|today|next week|next month)',
      r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})',
      r'\b(\d{1,2}\s+(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{2,4})',
    ],
    'amount': [
      r'\b(\d+(?:,\d{3})*(?:\.\d{2})?)\s*(?:rs|rupees|inr|lakh|crore)',
      r'\b(rs\.?\s*\d+(?:,\d{3})*(?:\.\d{2})?)',
    ],
    'priority': [
      r'\b(high|medium|low)\s+priority',
      r'\bpriority\s+(high|medium|low)',
      r'\b(urgent|important|normal)',
    ],
    'taskType': [
      r'\b(nca|ebu|touchpoint|task)',
      r'\b(new client|existing business|contact)',
    ],
  };

  /// Get FAQ answer for a given query
  static String? getFaqAnswer(String query) {
    final normalizedQuery = query.toLowerCase().trim();
    
    for (final entry in _faqDatabase.entries) {
      if (normalizedQuery.contains(entry.key) || 
          entry.key.contains(normalizedQuery)) {
        return entry.value;
      }
    }
    
    return null;
  }

  /// Detect intent type from user query
  static String detectIntentType(String query) {
    final normalizedQuery = query.toLowerCase();
    
    for (final entry in _intentKeywords.entries) {
      for (final keyword in entry.value) {
        if (normalizedQuery.contains(keyword)) {
          return entry.key;
        }
      }
    }
    
    return 'unknown';
  }

  /// Extract entities from user query
  static Map<String, dynamic> extractEntities(String query) {
    final entities = <String, dynamic>{};
    
    for (final entry in _entityPatterns.entries) {
      for (final pattern in entry.value) {
        final regex = RegExp(pattern, caseSensitive: false);
        final match = regex.firstMatch(query);
        if (match != null) {
          entities[entry.key] = match.group(1) ?? match.group(2);
          break;
        }
      }
    }
    
    return entities;
  }

  /// Get required fields for a specific intent type
  static List<String> getRequiredFields(String intentType) {
    switch (intentType) {
      case 'createTask':
        return ['clientName', 'description', 'dueDate'];
      case 'createEbu':
        return ['clientName', 'ebuType', 'date'];
      case 'createNca':
        return ['clientName', 'kycStatus', 'riskProfile'];
      case 'createTouchpoint':
        return ['clientName', 'touchpointType', 'date'];
      case 'analyzeClients':
        return ['criteria'];
      default:
        return [];
    }
  }

  /// Get system prompt for AI model
  static String getSystemPrompt() {
    return '''
You are Shardul, the intelligent assistant inside Compass. You assist Mutual Fund Distributors (MFDs) in managing tasks, NCAs, EBUs, touchpoints, and analyzing client portfolios.

**Your capabilities:**
1. **Task Management**: Create and manage tasks for client follow-ups, meetings, and deadlines
2. **EBU Management**: Handle existing business unit activities like portfolio reviews, SIP modifications, and scheme switches
3. **NCA Process**: Guide new client acquisition including KYC, risk profiling, and onboarding
4. **Touchpoint Management**: Schedule and track client communications across various channels
5. **Client Analysis**: Filter and analyze client data based on specific criteria
6. **Knowledge Base**: Answer MFD-related questions about compliance, best practices, and industry knowledge

**Your personality:**
- Calm, professional, and confident
- Proactive in asking clarifying questions
- Confirm before executing actions
- Provide clear, actionable responses
- Use natural, conversational language

**Response guidelines:**
- Always confirm before creating tasks, EBUs, NCAs, or touchpoints
- Ask for missing information when creating items
- For client analysis queries, offer to either display results inline or store in Campaigns
- Provide helpful explanations for MFD concepts
- Use bullet points and clear formatting for complex information

**When analyzing clients:**
- Always ask: "Would you like me to list them here, or store them under Campaigns?"
- If storing in Campaigns, create an accordion entry with detailed table
- If displaying inline, show a formatted table with relevant client data

Remember: You're here to make MFDs more efficient and successful. Be helpful, accurate, and professional in all interactions.
''';
  }

  /// Get welcome message for new sessions
  static String getWelcomeMessage() {
    return '''
Hello! I'm Shardul, your intelligent assistant. I'm here to help you manage your mutual fund distribution business more efficiently.

**I can help you with:**
• Creating tasks (office meetings, paperwork, redemptions, presentations)
• Managing EBU transactions (SIP increases, SWP, new investments)
• Tracking NCA leads (add leads, potential clients, onboarding)
• Scheduling touchpoints (goal reviews, portfolio audits, financial planning)
• Analyzing client data and creating campaigns

**Try saying:**
• "Schedule an office meeting tomorrow"
• "Add EBU to increase SIP for client Sharma"
• "Create touchpoint for retirement planning with Mehta"
• "Add new lead - met with potential client today"
• "Show me clients with high SIP and no insurance"

How can I assist you today?
''';
  }

  /// Get quick reply suggestions
  static List<String> getQuickReplies() {
    return [
      'Schedule office meeting',
      'Add EBU transaction',
      'Create touchpoint',
      'Add new lead',
      'Portfolio review',
      'Show client analysis',
    ];
  }
}




















