import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/shardul_intent.dart';
import '../data/shardul_knowledge_base.dart';

/// Core service for Shardul AI Assistant
/// Handles intent parsing, AI orchestration, and provider integrations
class ShardulService {
  static final ShardulService _instance = ShardulService._internal();
  factory ShardulService() => _instance;
  ShardulService._internal();

  final String _baseUrl = ShardulConfig.shardulBaseUrl;
  final int _port = ShardulConfig.shardulPort;

  /// Detect intent from user input using keyword matching
  ShardulIntent detectIntent(String input) {
    final lowerInput = input.toLowerCase();
    
    if (lowerInput.contains('task') || lowerInput.contains('कार्य')) {
      return ShardulIntent.task;
    } else if (lowerInput.contains('nca') || lowerInput.contains('नया ग्राहक')) {
      return ShardulIntent.nca;
    } else if (lowerInput.contains('ebu') || lowerInput.contains('मौजूदा व्यवसाय')) {
      return ShardulIntent.ebu;
    } else if (lowerInput.contains('touchpoint') || lowerInput.contains('संपर्क')) {
      return ShardulIntent.touchpoint;
    } else if (lowerInput.contains('client') || lowerInput.contains('ग्राहक')) {
      return ShardulIntent.clientProfile;
    } else if (lowerInput.contains('sip') || lowerInput.contains('एसआईपी')) {
      return ShardulIntent.filterClientsBySip;
    } else if (lowerInput.contains('aum') || lowerInput.contains('एयूएम')) {
      return ShardulIntent.filterClientsByAum;
    } else if (lowerInput.contains('daily') || lowerInput.contains('दैनिक')) {
      return ShardulIntent.dailyPlannerSummary;
    } else if (lowerInput.contains('upsell') || lowerInput.contains('क्रॉस सेल')) {
      return ShardulIntent.upsellCrosssellSummary;
    } else if (lowerInput.contains('incomplete') || lowerInput.contains('अधूरा')) {
      return ShardulIntent.incompleteTasks;
    } else {
      return ShardulIntent.unknown;
    }
  }

  /// Detect language from input
  String detectLanguage(String input) {
    // Simple language detection based on Devanagari script
    if (RegExp(r'[\u0900-\u097F]').hasMatch(input)) {
      return 'hi';
    }
    return 'en';
  }

  /// Create a message object
  ShardulMessage createMessage(String text, MessageSender sender) {
    return ShardulMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      sender: sender,
      timestamp: DateTime.now(),
    );
  }

  /// Create a typing indicator message
  ShardulMessage createTypingMessage() {
    return ShardulMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: '...',
      sender: MessageSender.shardul,
      timestamp: DateTime.now(),
      isTyping: true,
    );
  }

  /// Get welcome message for the assistant
  String getWelcomeMessage({String language = 'en'}) {
    switch (language) {
      case 'hi':
        return 'नमस्ते! मैं आपका AI सहायक हूं। मैं आपको कार्य बनाने, ग्राहकों का विश्लेषण करने और आपके व्यवसाय को बढ़ाने में मदद कर सकता हूं।';
      case 'en':
      default:
        return '''👋 Hello! I'm **Shardul**, your intelligent AI assistant for financial advisors.

**🎯 What I Can Do:**

📊 **Client Database Queries**
• Find clients by any criteria (SIP amount, AUM, age, dependants, etc.)
• Multi-pronged queries: "List all clients with SIP >5000, age 30, 3 dependants, no term insurance"
• Export results to campaigns as tables

📝 **Smart Form Completion (The Big 4)**
• Create **Tasks**: "Schedule a call with John tomorrow at 3pm"
• Create **EBUs** (Existing Business Updates): "EBU for Sarah with amount 50000 on SIP"
• Create **NCAs** (New Client Acquisitions): "NCA for prospect Mike, age 35, interested in term insurance"
• Create **Touchpoints**: "Set touchpoint with client Robert for portfolio review"

✨ **Intelligent Features:**
• Accept multiple form fields at once - I don't forget anything!
• List remaining fields until all required info is gathered
• Remembers conversation context
• Suggests campaigns when you find 5+ matching clients

**How can I assist you today?** 🚀

Try asking me:
• "Find all clients with AUM above 50000 and age 30"
• "Create a task for tomorrow to call John about his portfolio"
• "Show me clients with SIP > 3000, 2 dependants, no term insurance"''';
    }
  }

  /// Get form fields for a specific intent
  List<ShardulFormField> getFormFields(ShardulIntent intent) {
    switch (intent) {
      case ShardulIntent.task:
        return [
          const ShardulFormField(
            key: 'title',
            label: 'Task Title',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'description',
            label: 'Description',
            fieldType: 'textarea',
            required: true,
          ),
          const ShardulFormField(
            key: 'dueDate',
            label: 'Due Date',
            fieldType: 'date',
            required: true,
          ),
          const ShardulFormField(
            key: 'priority',
            label: 'Priority',
            fieldType: 'dropdown',
            required: true,
            options: ['High', 'Medium', 'Low'],
          ),
        ];

      case ShardulIntent.nca:
        return [
          const ShardulFormField(
            key: 'prospectName',
            label: 'Prospect Name',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'contact',
            label: 'Contact Number',
            fieldType: 'phone',
            required: true,
          ),
          const ShardulFormField(
            key: 'ageGroup',
            label: 'Age Group',
            fieldType: 'dropdown',
            required: true,
            options: ['18-25', '26-35', '36-45', '46-55', '55+'],
          ),
          const ShardulFormField(
            key: 'gender',
            label: 'Gender',
            fieldType: 'dropdown',
            required: true,
            options: ['Male', 'Female', 'Other'],
          ),
          const ShardulFormField(
            key: 'maritalStatus',
            label: 'Marital Status',
            fieldType: 'dropdown',
            required: true,
            options: ['Single', 'Married', 'Divorced', 'Widowed'],
          ),
          const ShardulFormField(
            key: 'occupation',
            label: 'Occupation',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'incomeGroup',
            label: 'Income Group',
            fieldType: 'dropdown',
            required: true,
            options: ['< 5L', '5L-10L', '10L-20L', '20L-50L', '> 50L'],
          ),
          const ShardulFormField(
            key: 'area',
            label: 'Area',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'source',
            label: 'Source',
            fieldType: 'dropdown',
            required: true,
            options: ['Referral', 'Cold Call', 'Social Media', 'Website', 'Other'],
          ),
          const ShardulFormField(
            key: 'sourceDescription',
            label: 'Source Description',
            fieldType: 'textarea',
            required: false,
          ),
          const ShardulFormField(
            key: 'taskMedium',
            label: 'Task Medium',
            fieldType: 'dropdown',
            required: true,
            options: ['Phone', 'Email', 'WhatsApp', 'In Person', 'Video Call'],
          ),
          const ShardulFormField(
            key: 'taskDescription',
            label: 'Task Description',
            fieldType: 'textarea',
            required: true,
          ),
          const ShardulFormField(
            key: 'toolsUsed',
            label: 'Tools Used',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'dueDate',
            label: 'Due Date',
            fieldType: 'date',
            required: true,
          ),
          const ShardulFormField(
            key: 'remark',
            label: 'Remark',
            fieldType: 'textarea',
            required: false,
          ),
          const ShardulFormField(
            key: 'notes',
            label: 'Notes',
            fieldType: 'textarea',
            required: false,
          ),
        ];

      case ShardulIntent.ebu:
        return [
          const ShardulFormField(
            key: 'clientId',
            label: 'Client',
            fieldType: 'client_dropdown',
            required: true,
          ),
          const ShardulFormField(
            key: 'amount',
            label: 'Amount',
            fieldType: 'number',
            required: false,
          ),
          const ShardulFormField(
            key: 'process',
            label: 'Process',
            fieldType: 'dropdown',
            required: true,
            options: ['New Investment', 'Redemption', 'Switch', 'SIP Modification', 'Other'],
          ),
          const ShardulFormField(
            key: 'taskType',
            label: 'Task Type',
            fieldType: 'dropdown',
            required: true,
            options: ['Follow Up', 'Documentation', 'Processing', 'Completion', 'Other'],
          ),
          const ShardulFormField(
            key: 'taskMedium',
            label: 'Task Medium',
            fieldType: 'dropdown',
            required: true,
            options: ['Phone', 'Email', 'WhatsApp', 'In Person', 'Video Call'],
          ),
          const ShardulFormField(
            key: 'taskSubType',
            label: 'Task Sub Type',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'taskDescription',
            label: 'Task Description',
            fieldType: 'textarea',
            required: true,
          ),
          const ShardulFormField(
            key: 'product',
            label: 'Product',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'toolsUsed',
            label: 'Tools Used',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'remark',
            label: 'Remark',
            fieldType: 'textarea',
            required: false,
          ),
          const ShardulFormField(
            key: 'dueDate',
            label: 'Due Date',
            fieldType: 'date',
            required: true,
          ),
          const ShardulFormField(
            key: 'closingDate',
            label: 'Closing Date',
            fieldType: 'date',
            required: false,
          ),
          const ShardulFormField(
            key: 'businessOpportunityOpened',
            label: 'Business Opportunity Opened',
            fieldType: 'checkbox',
            required: false,
          ),
          const ShardulFormField(
            key: 'businessOpportunityType',
            label: 'Business Opportunity Type',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'status',
            label: 'Status',
            fieldType: 'dropdown',
            required: true,
            options: ['Pending', 'In Progress', 'Completed', 'Cancelled'],
          ),
          const ShardulFormField(
            key: 'notes',
            label: 'Notes',
            fieldType: 'textarea',
            required: false,
          ),
        ];

      case ShardulIntent.touchpoint:
        return [
          const ShardulFormField(
            key: 'clientId',
            label: 'Client',
            fieldType: 'client_dropdown',
            required: true,
          ),
          const ShardulFormField(
            key: 'title',
            label: 'Title',
            fieldType: 'text',
            required: true,
          ),
          const ShardulFormField(
            key: 'type',
            label: 'Type',
            fieldType: 'dropdown',
            required: true,
            options: ['Call', 'Email', 'Meeting', 'WhatsApp', 'Other'],
          ),
          const ShardulFormField(
            key: 'date',
            label: 'Date',
            fieldType: 'date',
            required: true,
          ),
          const ShardulFormField(
            key: 'status',
            label: 'Status',
            fieldType: 'dropdown',
            required: true,
            options: ['Scheduled', 'Completed', 'Cancelled', 'Rescheduled'],
          ),
          const ShardulFormField(
            key: 'notes',
            label: 'Notes',
            fieldType: 'textarea',
            required: false,
          ),
        ];

      default:
        return [];
    }
  }

  /// Get client selection prompt
  String getClientSelectionPrompt() {
    return 'Please select a client from the dropdown below:';
  }

  /// Get intent confirmation message
  String getIntentConfirmationMessage(ShardulIntent intent, {String language = 'en'}) {
    switch (intent) {
      case ShardulIntent.task:
        return language == 'hi' 
            ? 'मैं आपके लिए एक नया कार्य बनाऊंगा। कृपया नीचे दिए गए फॉर्म को भरें।'
            : 'I\'ll create a new task for you. Please fill out the form below.';
      case ShardulIntent.nca:
        return language == 'hi'
            ? 'मैं आपके लिए एक नया ग्राहक अधिग्रहण (NCA) बनाऊंगा। कृपया नीचे दिए गए फॉर्म को भरें।'
            : 'I\'ll create a new client acquisition (NCA) for you. Please fill out the form below.';
      case ShardulIntent.ebu:
        return language == 'hi'
            ? 'मैं आपके लिए एक मौजूदा व्यवसाय अपडेट (EBU) बनाऊंगा। कृपया नीचे दिए गए फॉर्म को भरें।'
            : 'I\'ll create an existing business update (EBU) for you. Please fill out the form below.';
      case ShardulIntent.touchpoint:
        return language == 'hi'
            ? 'मैं आपके लिए एक नया टचपॉइंट बनाऊंगा। कृपया नीचे दिए गए फॉर्म को भरें।'
            : 'I\'ll create a new touchpoint for you. Please fill out the form below.';
      default:
        return language == 'hi'
            ? 'मैं आपकी मदद करूंगा।'
            : 'I\'ll help you with that.';
    }
  }

  /// Get unknown intent message
  String getUnknownIntentMessage({String language = 'en'}) {
    return language == 'hi'
        ? 'मुझे समझ नहीं आया। कृपया अपनी बात स्पष्ट करें।'
        : 'I didn\'t understand that. Please clarify what you need.';
  }

  /// Get completion message
  String getCompletionMessage(ShardulIntent intent, String clientName, {String language = 'en'}) {
    switch (intent) {
      case ShardulIntent.task:
        return language == 'hi'
            ? 'कार्य सफलतापूर्वक बनाया गया!'
            : 'Task created successfully!';
      case ShardulIntent.nca:
        return language == 'hi'
            ? 'नया ग्राहक अधिग्रहण सफलतापूर्वक बनाया गया!'
            : 'New client acquisition created successfully!';
      case ShardulIntent.ebu:
        return language == 'hi'
            ? 'मौजूदा व्यवसाय अपडेट सफलतापूर्वक बनाया गया!'
            : 'Existing business update created successfully!';
      case ShardulIntent.touchpoint:
        return language == 'hi'
            ? 'टचपॉइंट सफलतापूर्वक बनाया गया!'
            : 'Touchpoint created successfully!';
      default:
        return language == 'hi'
            ? 'कार्य पूरा हो गया!'
            : 'Task completed!';
    }
  }

  /// Fetch clients (mock implementation)
  Future<List<ShardulClient>> fetchClients() async {
    // Mock client data
    return [
      const ShardulClient(id: '1', name: 'John Doe', phone: '+91 9876543210'),
      const ShardulClient(id: '2', name: 'Jane Smith', phone: '+91 9876543211'),
      const ShardulClient(id: '3', name: 'Bob Johnson', phone: '+91 9876543212'),
    ];
  }

  /// Extract client name from text (mock implementation)
  String? extractClientName(String text) {
    // Simple extraction logic
    final words = text.split(' ');
    for (int i = 0; i < words.length - 1; i++) {
      if (words[i].toLowerCase() == 'client' && i + 1 < words.length) {
        return words[i + 1];
      }
    }
    return null;
  }

  /// Create task (mock implementation)
  Future<bool> createTask(TaskFormData taskData, String mfdId) async {
    // Mock task creation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  /// Create NCA (mock implementation)
  Future<bool> createNca(NcaFormData ncaData, String mfdId) async {
    // Mock NCA creation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  /// Create EBU (mock implementation)
  Future<bool> createEbu(EbuFormData ebuData, String mfdId) async {
    // Mock EBU creation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  /// Create touchpoint (mock implementation)
  Future<bool> createTouchpoint(TouchpointFormData touchpointData, String mfdId) async {
    // Mock touchpoint creation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  /// Format field name for display
  String formatFieldName(String fieldName) {
    return fieldName
        .split(RegExp(r'(?=[A-Z])'))
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : word)
        .join(' ');
  }

  /// Generate a campaign title from a query
  String generateCampaignTitle(String query) {
    // Extract key terms from query
    final lowerQuery = query.toLowerCase();
    
    if (lowerQuery.contains('sip') && lowerQuery.contains('insurance')) {
      return 'High SIP Clients - No Term Insurance';
    } else if (lowerQuery.contains('sip')) {
      return 'High SIP Clients';
    } else if (lowerQuery.contains('aum')) {
      return 'High AUM Clients';
    } else if (lowerQuery.contains('insurance')) {
      return 'Clients Without Insurance';
    } else if (lowerQuery.contains('married')) {
      return 'Married Clients';
    } else if (lowerQuery.contains('male') || lowerQuery.contains('female')) {
      return 'Gender-Based Client Segment';
    } else {
      return 'Custom Client Segment';
    }
  }

  /// Generate a campaign description from a query
  String generateCampaignDescription(String query) {
    return 'Generated from Shardul query: "$query"';
  }
}





















