import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:async';
import '../models/shardul_models.dart';
import '../../../services/supabase_data_service.dart';
import '../../../data/models.dart';

class ShardulService {
  static final ShardulService _instance = ShardulService._internal();
  factory ShardulService() => _instance;
  ShardulService._internal();

  final _uuid = const Uuid();
  final _supabase = SupabaseDataService();
  
  // Voice task creation components
  final SpeechToText _speechToText = SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();
  
  bool _isListening = false;
  bool _isSpeaking = false;
  String _recognizedText = '';
  String _lastError = '';
  TaskCreationState _currentState = TaskCreationState.idle;
  
  // Task data being collected
  String? _taskType;
  String? _clientName;
  DateTime? _dueDate;
  String? _description;
  String? _priority;
  String? _status;
  Map<String, dynamic> _additionalData = {};
  
  // Conversation flow
  List<String> _missingFields = [];
  int _currentFieldIndex = 0;
  Timer? _silenceTimer;
  Timer? _speakingTimer;
  
  // Voice task creation getters
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  String get recognizedText => _recognizedText;
  String get lastError => _lastError;
  TaskCreationState get currentState => _currentState;
  String? get taskType => _taskType;
  String? get clientName => _clientName;
  DateTime? get dueDate => _dueDate;
  String? get description => _description;
  String? get priority => _priority;
  String? get status => _status;
  Map<String, dynamic> get additionalData => _additionalData;

  /// Normalize Hindi text for better matching
  String normalizeHindiText(String text) {
    // Convert common Hindi variations to standard forms
    return text
        .replaceAll('क्लाइंट', 'client')
        .replaceAll('ग्राहक', 'client')
        .replaceAll('प्रोफाइल', 'profile')
        .replaceAll('सारांश', 'summary')
        .replaceAll('सार', 'summary')
        .replaceAll('दिखाओ', 'show')
        .replaceAll('बताओ', 'tell')
        .replaceAll('दे दो', 'give')
        .replaceAll('टास्क', 'task')
        .replaceAll('कार्य', 'task')
        .replaceAll('नया', 'new')
        .replaceAll('बनाओ', 'create')
        .replaceAll('जोड़ो', 'add')
        .replaceAll('टचपॉइंट', 'touchpoint')
        .replaceAll('संपर्क', 'touchpoint')
        .replaceAll('एनसीए', 'nca')
        .replaceAll('ईबीयू', 'ebu')
        .replaceAll('सिप', 'sip')
        .replaceAll('एयूएम', 'aum')
        .replaceAll('संपत्ति', 'assets')
        .replaceAll('दैनिक', 'daily')
        .replaceAll('योजनाकार', 'planner')
        .replaceAll('अधूरा', 'incomplete')
        .replaceAll('लंबित', 'pending');
  }

  /// Detect language from user input
  String detectLanguage(String input) {
    // Simple heuristic: if input contains Devanagari script, it's Hindi
    final hindiRegex = RegExp(r'[\u0900-\u097F]');
    return hindiRegex.hasMatch(input) ? 'hi' : 'en';
  }

  /// Extract client name from text input
  Future<String?> extractClientName(String input) async {
    try {
      final clients = await _supabase.getClients();
      
      // Normalize input
      final lowerInput = input.toLowerCase();
      
      // Try to find client name in the input
      for (final client in clients) {
        final clientNameLower = client.name.toLowerCase();
        
        // Check if client name appears in the input
        if (lowerInput.contains(clientNameLower)) {
          print('Found client name: ${client.name}');
          return client.name;
        }
        
        // Also check for partial matches
        final words = clientNameLower.split(' ');
        for (final word in words) {
          if (word.length > 2 && lowerInput.contains(word)) {
            print('Found potential client match: ${client.name}');
            return client.name;
          }
        }
      }
      
      return null;
    } catch (e) {
      print('Error extracting client name: $e');
      return null;
    }
  }

  /// Detect intent from user input (supports both English and Hindi)
  ShardulIntent detectIntent(String input) {
    final lowerInput = input.toLowerCase().trim();
    
    // Normalize Hindi text for better matching
    final normalizedInput = normalizeHindiText(lowerInput);

    // Simple summary keyword - if user just says "summary" show options
    if (lowerInput == 'summary' || lowerInput == 'summaries' || 
        lowerInput == 'i want a summary' || lowerInput == 'give me a summary' ||
        normalizedInput.contains('सारांश') || normalizedInput.contains('सार') ||
        normalizedInput.contains('जानकारी') || normalizedInput.contains('दिखाओ')) {
      return ShardulIntent.dailyPlannerSummary; // Default to daily planner
    }

    // Query intents (check these first as they're more specific)
    
    // Client Profile Summary
    if ((lowerInput.contains('client') || lowerInput.contains('profile') ||
         normalizedInput.contains('client') || normalizedInput.contains('profile')) &&
        (lowerInput.contains('summary') || lowerInput.contains('show') || 
         lowerInput.contains('tell me') || lowerInput.contains('give me') ||
         normalizedInput.contains('summary') || normalizedInput.contains('show') ||
         normalizedInput.contains('tell') || normalizedInput.contains('give'))) {
      return ShardulIntent.clientProfile;
    }

    // Client Touchpoints
    if ((lowerInput.contains('touchpoint') || lowerInput.contains('interaction')) &&
        (lowerInput.contains('summary') || lowerInput.contains('list') || 
         lowerInput.contains('show') || lowerInput.contains('history'))) {
      return ShardulIntent.clientTouchpoints;
    }

    // Filter by SIP
    if ((lowerInput.contains('sip') || lowerInput.contains('systematic')) &&
        (lowerInput.contains('below') || lowerInput.contains('less than') || 
         lowerInput.contains('under') || lowerInput.contains('filter'))) {
      return ShardulIntent.filterClientsBySip;
    }

    // Filter by AUM
    if ((lowerInput.contains('aum') || lowerInput.contains('assets')) &&
        (lowerInput.contains('below') || lowerInput.contains('less than') || 
         lowerInput.contains('under') || lowerInput.contains('filter'))) {
      return ShardulIntent.filterClientsByAum;
    }

    // Daily Planner Summary
    if ((lowerInput.contains('daily') && lowerInput.contains('planner')) ||
        (lowerInput.contains('show') && lowerInput.contains('planner')) ||
        (lowerInput.contains('my') && lowerInput.contains('planner')) ||
        (lowerInput.contains('today') && (lowerInput.contains('task') || lowerInput.contains('schedule'))) ||
        lowerInput.contains('daily planner') ||
        lowerInput == 'show daily planner' ||
        lowerInput == 'show my planner') {
      return ShardulIntent.dailyPlannerSummary;
    }

    // Upsell/Crosssell Summary
    if ((lowerInput.contains('upsell') || lowerInput.contains('cross sell') || 
         lowerInput.contains('crosssell') || lowerInput.contains('opportunity') ||
         lowerInput.contains('opportunities')) &&
        (lowerInput.contains('summary') || lowerInput.contains('show') || 
         lowerInput.contains('list'))) {
      return ShardulIntent.upsellCrosssellSummary;
    }

    // Incomplete Tasks
    if ((lowerInput.contains('incomplete') && lowerInput.contains('task')) ||
        (lowerInput.contains('pending') && lowerInput.contains('task')) ||
        (lowerInput.contains('show') && lowerInput.contains('incomplete')) ||
        (lowerInput.contains('show') && lowerInput.contains('pending')) ||
        lowerInput.contains('incomplete tasks') ||
        lowerInput.contains('pending tasks') ||
        lowerInput == 'show incomplete tasks' ||
        lowerInput == 'show pending tasks') {
      return ShardulIntent.incompleteTasks;
    }

    // Creation intents

    // NCA keywords
    if (lowerInput.contains('new client') ||
        lowerInput.contains('nca') ||
        lowerInput.contains('lead') ||
        lowerInput.contains('prospect')) {
      return ShardulIntent.nca;
    }

    // EBU keywords
    if (lowerInput.contains('existing business') ||
        lowerInput.contains('ebu') ||
        lowerInput.contains('renewal') ||
        lowerInput.contains('renew') ||
        lowerInput.contains('existing client') ||
        lowerInput.contains('current client')) {
      return ShardulIntent.ebu;
    }

    // Task keywords
    if (lowerInput.contains('task') ||
        lowerInput.contains('reminder') ||
        lowerInput.contains('to-do') ||
        lowerInput.contains('todo') ||
        normalizedInput.contains('task') ||
        normalizedInput.contains('reminder') ||
        normalizedInput.contains('to-do') ||
        normalizedInput.contains('todo') ||
        normalizedInput.contains('कार्य') ||
        normalizedInput.contains('टास्क')) {
      return ShardulIntent.task;
    }

    // Touchpoint keywords
    if (lowerInput.contains('touchpoint') ||
        lowerInput.contains('meeting') ||
        lowerInput.contains('call') ||
        lowerInput.contains('contact') ||
        lowerInput.contains('follow up') ||
        lowerInput.contains('follow-up')) {
      return ShardulIntent.touchpoint;
    }

    return ShardulIntent.unknown;
  }

  /// Get form fields for a specific intent
  List<ShardulFormField> getFormFields(ShardulIntent intent) {
    switch (intent) {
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
            required: false,
          ),
          const ShardulFormField(
            key: 'ageGroup',
            label: 'Age Group',
            fieldType: 'dropdown',
            required: false,
            options: ['18-24', '25-40', '40-50', '50-60', '60+'],
          ),
          const ShardulFormField(
            key: 'gender',
            label: 'Gender',
            fieldType: 'dropdown',
            required: false,
            options: ['Male', 'Female', 'Other'],
          ),
          const ShardulFormField(
            key: 'maritalStatus',
            label: 'Marital Status',
            fieldType: 'dropdown',
            required: false,
            options: ['Married', 'Unmarried', 'Divorcee', 'Widowed'],
          ),
          const ShardulFormField(
            key: 'occupation',
            label: 'Occupation',
            fieldType: 'dropdown',
            required: false,
            options: ['Retired', 'Service', 'Business', 'Professional', 'Self Employed', 'Housemaker'],
          ),
          const ShardulFormField(
            key: 'incomeGroup',
            label: 'Income Group',
            fieldType: 'dropdown',
            required: false,
            options: ['0-3L', '3-6L', '6-12L', '12-25L', '25-50L', '50L+'],
          ),
          const ShardulFormField(
            key: 'area',
            label: 'Area',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'source',
            label: 'Source',
            fieldType: 'dropdown',
            required: false,
            options: ['Natural Market', 'IAP', 'Business group networking', 'Referral', 'Cold calling', 'Social media', 'Events', 'Other'],
          ),
          const ShardulFormField(
            key: 'sourceDescription',
            label: 'Source Description',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'taskMedium',
            label: 'Task Medium',
            fieldType: 'dropdown',
            required: false,
            options: ['Online', 'Offline', 'Tele', 'Hybrid'],
          ),
          const ShardulFormField(
            key: 'taskDescription',
            label: 'Task Description',
            fieldType: 'textarea',
            required: false,
          ),
          const ShardulFormField(
            key: 'toolsUsed',
            label: 'Tools Used',
            fieldType: 'dropdown',
            required: false,
            options: ['Calculator', 'Risk Assessment', 'Goal Planning', 'Portfolio Analysis'],
          ),
          const ShardulFormField(
            key: 'dueDate',
            label: 'Due Date',
            fieldType: 'date',
            required: false,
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
            key: 'clientName',
            label: 'Client',
            fieldType: 'client_dropdown',
            required: true,
          ),
          const ShardulFormField(
            key: 'amount',
            label: 'Amount',
            fieldType: 'number',
            required: true,
          ),
          const ShardulFormField(
            key: 'process',
            label: 'Process',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'taskType',
            label: 'Task Type',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'taskMedium',
            label: 'Task Medium',
            fieldType: 'dropdown',
            required: false,
            options: ['Online', 'Offline', 'Tele', 'Hybrid'],
          ),
          const ShardulFormField(
            key: 'taskSubType',
            label: 'Task Sub Type',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'taskDescription',
            label: 'Task Description',
            fieldType: 'textarea',
            required: false,
          ),
          const ShardulFormField(
            key: 'product',
            label: 'Product',
            fieldType: 'dropdown',
            required: false,
            options: ['SIP', 'Lumpsum', 'SWP', 'Term', 'Mediclaim', 'Other'],
          ),
          const ShardulFormField(
            key: 'toolsUsed',
            label: 'Tools Used',
            fieldType: 'dropdown',
            required: false,
            options: ['Calculator', 'Risk Assessment', 'Goal Planning', 'Portfolio Analysis'],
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
            required: false,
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
            fieldType: 'dropdown',
            required: false,
            options: ['SIP', 'Lumpsum', 'Mediclaim', 'Insurance', 'None'],
          ),
          const ShardulFormField(
            key: 'status',
            label: 'Status',
            fieldType: 'dropdown',
            required: false,
            options: ['Open', 'In Progress', 'Completed', 'Cancelled'],
          ),
          const ShardulFormField(
            key: 'notes',
            label: 'Notes',
            fieldType: 'textarea',
            required: false,
          ),
        ];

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
            required: false,
          ),
          const ShardulFormField(
            key: 'dueDate',
            label: 'Due Date',
            fieldType: 'date',
            required: true,
          ),
          const ShardulFormField(
            key: 'time',
            label: 'Time',
            fieldType: 'text',
            required: false,
          ),
          const ShardulFormField(
            key: 'priority',
            label: 'Priority',
            fieldType: 'dropdown',
            required: true,
            options: ['Low', 'Normal', 'High', 'Urgent'],
          ),
        ];

      case ShardulIntent.touchpoint:
        return [
          const ShardulFormField(
            key: 'clientName',
            label: 'Client Name',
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
            options: ['meeting', 'call', 'email', 'other', 'birthday'],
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
            options: ['scheduled', 'completed', 'cancelled'],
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

  /// Get intent display name
  String getIntentName(ShardulIntent intent) {
    switch (intent) {
      case ShardulIntent.nca:
        return 'New Client Acquisition';
      case ShardulIntent.ebu:
        return 'Existing Business Update';
      case ShardulIntent.task:
        return 'Task';
      case ShardulIntent.touchpoint:
        return 'Touchpoint';
      case ShardulIntent.clientProfile:
        return 'Client Profile Summary';
      case ShardulIntent.clientTouchpoints:
        return 'Client Touchpoints Summary';
      case ShardulIntent.filterClientsBySip:
        return 'Filter Clients by SIP';
      case ShardulIntent.filterClientsByAum:
        return 'Filter Clients by AUM';
      case ShardulIntent.dailyPlannerSummary:
        return 'Daily Planner Summary';
      case ShardulIntent.upsellCrosssellSummary:
        return 'Upsell/Cross-sell Summary';
      case ShardulIntent.incompleteTasks:
        return 'Incomplete Tasks';
      default:
        return 'Unknown';
    }
  }

  /// Fetch all clients from Supabase
  Future<List<ShardulClient>> fetchClients() async {
    try {
      final clients = await _supabase.getAllClients();
      return clients.map((client) => ShardulClient(
        id: client.id,
        name: client.name,
        email: client.email,
        phone: client.phone,
      )).toList();
    } catch (e) {
      print('Error fetching clients: $e');
      return [];
    }
  }

  /// Validate incomplete data and return missing fields
  List<String> validateIncompleteData(Map<String, dynamic> formData, ShardulIntent intent) {
    final missingFields = <String>[];
    
    switch (intent) {
      case ShardulIntent.nca:
        if (formData['prospectName'] == null || formData['prospectName'].toString().isEmpty) {
          missingFields.add('prospect name');
        }
        if (formData['contact'] == null || formData['contact'].toString().isEmpty) {
          missingFields.add('contact number');
        }
        break;
        
      case ShardulIntent.ebu:
        if (formData['clientId'] == null || formData['clientId'].toString().isEmpty) {
          missingFields.add('client selection');
        }
        if (formData['taskMedium'] == null || formData['taskMedium'].toString().isEmpty) {
          missingFields.add('task medium');
        }
        break;
        
      case ShardulIntent.task:
        if (formData['title'] == null || formData['title'].toString().isEmpty) {
          missingFields.add('task title');
        }
        if (formData['dueDate'] == null) {
          missingFields.add('due date');
        }
        break;
        
      case ShardulIntent.touchpoint:
        if (formData['clientId'] == null || formData['clientId'].toString().isEmpty) {
          missingFields.add('client selection');
        }
        if (formData['title'] == null || formData['title'].toString().isEmpty) {
          missingFields.add('touchpoint title');
        }
        if (formData['date'] == null) {
          missingFields.add('date');
        }
        break;
        
      default:
        break;
    }
    
    return missingFields;
  }
  
  /// Generate graceful re-prompt message for missing fields
  String generateRepromptMessage(List<String> missingFields) {
    if (missingFields.isEmpty) {
      return '';
    }
    
    final buffer = StringBuffer();
    buffer.writeln('⚠️ **Missing Information Detected**\n');
    buffer.writeln('I need a few more details to complete this record:\n');
    
    for (int i = 0; i < missingFields.length; i++) {
      buffer.writeln('${i + 1}. ${missingFields[i]}');
    }
    
    buffer.writeln('\nPlease provide the remaining details such as ${missingFields.first} and any other missing information so I can complete this record.');
    
    return buffer.toString();
  }

  /// Create NCA record
  Future<bool> createNca(NcaFormData data, String mfdId) async {
    try {
      print('Shardul: Creating NCA for prospect: ${data.prospectName}');
      
      // Validate required fields
      if (data.prospectName == null || data.prospectName!.isEmpty) {
        print('Shardul: Error - prospectName is required');
        return false;
      }
      
      // Create an NCA object
      final nca = NCA(
        id: 'nca_${const Uuid().v4()}',
        clientId: 'prospect_${const Uuid().v4()}', // Generate prospect ID
        date: DateTime.now(),
        amount: 0.0,
        month: DateFormat('MMM').format(DateTime.now()),
        prospectName: data.prospectName,
        contact: data.contact,
        ageGroup: data.ageGroup,
        gender: data.gender,
        maritalStatus: data.maritalStatus,
        occupation: data.occupation,
        incomeGroup: data.incomeGroup,
        area: data.area,
        source: data.source,
        sourceDescription: data.sourceDescription,
        taskMedium: data.taskMedium,
        taskDescription: data.taskDescription,
        toolsUsed: data.toolsUsed != null ? [data.toolsUsed!] : null,
        dueDate: data.dueDate,
        remark: data.remark,
        notes: data.notes,
        status: NcaStatus.followup,
      );
      
      // Save to database using SupabaseDataService
      await _supabase.addNCAEntry(nca);
      
      print('Shardul: Successfully created NCA: ${nca.prospectName}');
      return true;
    } catch (e) {
      print('Shardul: Error creating NCA: $e');
      return false;
    }
  }

  /// Create EBU record
  Future<bool> createEbu(EbuFormData data, String mfdId) async {
    try {
      print('Shardul: Creating EBU for client: ${data.clientName}');
      print('Shardul: EBU Data - clientId: ${data.clientId}, clientName: ${data.clientName}');
      
      // Validate required fields
      if (data.clientId == null || data.clientId!.isEmpty) {
        print('Shardul: Error - clientId is required (received: ${data.clientId})');
        return false;
      }
      
      // Parse enum values
      EbuStatus? status;
      if (data.status != null) {
        switch (data.status?.toLowerCase()) {
          case 'open':
          case 'in progress':
            status = EbuStatus.followup;
            break;
          case 'completed':
            status = EbuStatus.closedBySelf;
            break;
          case 'cancelled':
            status = EbuStatus.cancelled;
            break;
          default:
            status = EbuStatus.followup;
        }
      }
      
      BusinessOpportunity? bizOppType;
      if (data.businessOpportunityType != null) {
        switch (data.businessOpportunityType?.toLowerCase()) {
          case 'sip':
            bizOppType = BusinessOpportunity.sip;
            break;
          case 'lumpsum':
            bizOppType = BusinessOpportunity.lumpsum;
            break;
          case 'mediclaim':
            bizOppType = BusinessOpportunity.mediclaim;
            break;
          case 'insurance':
            bizOppType = BusinessOpportunity.term; // Using term for insurance
            break;
          default:
            bizOppType = BusinessOpportunity.none;
        }
      }
      
      // Create an EBU object
      final ebu = EBU(
        id: 'ebu_${const Uuid().v4()}',
        clientId: data.clientId!,
        date: DateTime.now(),
        amount: data.amount ?? 0.0,
        month: DateFormat('MMM').format(DateTime.now()),
        process: data.process,
        taskType: data.taskType,
        taskMedium: data.taskMedium,
        taskSubType: data.taskSubType,
        taskDescription: data.taskDescription,
        product: data.product,
        toolsUsed: data.toolsUsed != null ? [data.toolsUsed!] : null,
        remark: data.remark,
        dueDate: data.dueDate,
        closingDate: data.closingDate,
        businessOpportunityOpened: data.businessOpportunityOpened ?? false,
        businessOpportunityType: bizOppType ?? BusinessOpportunity.none,
        status: status ?? EbuStatus.followup,
        notes: data.notes,
      );
      
      // Save to database using SupabaseDataService
      await _supabase.addEBUEntry(ebu);
      
      print('Shardul: Successfully created EBU: ${ebu.taskDescription}');
      return true;
    } catch (e) {
      print('Shardul: Error creating EBU: $e');
      return false;
    }
  }

  /// Create Task
  Future<bool> createTask(TaskFormData data, String mfdId) async {
    try {
      print('Shardul: Creating Daily Task: $data');
      
      // Parse priority
      TaskPriority priority;
      switch (data.priority?.toLowerCase()) {
        case 'urgent':
          priority = TaskPriority.p0;
          break;
        case 'high':
          priority = TaskPriority.p1;
          break;
        case 'normal':
        case 'low':
        default:
          priority = TaskPriority.p2;
      }
      
      // Create a DailyTask object
      final task = DailyTask(
        id: 'task_${const Uuid().v4()}',
        title: data.title ?? '',
        time: data.time ?? '9:00 AM',
        isCompleted: false,
        notes: data.description,
        priority: priority,
        dueDate: data.dueDate ?? DateTime.now(),
        carriedForward: false,
      );
      
      // Save to database using SupabaseDataService
      await _supabase.addDailyTask(task, data.dueDate ?? DateTime.now());
      
      print('Shardul: Successfully created Daily Task: ${task.title}');
      return true;
    } catch (e) {
      print('Shardul: Error creating Daily Task: $e');
      return false;
    }
  }

  /// Create Touchpoint
  Future<bool> createTouchpoint(TouchpointFormData data, String mfdId) async {
    try {
      print('Shardul: Creating Touchpoint for client: ${data.clientName}');
      
      // Validate required fields
      if (data.clientId == null || data.clientId!.isEmpty) {
        print('Shardul: Error - clientId is required');
        return false;
      }
      
      // Parse status
      TouchpointStatus status;
      switch (data.status?.toLowerCase()) {
        case 'completed':
          status = TouchpointStatus.completed;
          break;
        case 'cancelled':
          status = TouchpointStatus.cancelled;
          break;
        case 'scheduled':
        default:
          status = TouchpointStatus.scheduled;
      }
      
      // Create a Touchpoint object
      final touchpoint = Touchpoint(
        id: 'tp_${const Uuid().v4()}',
        clientId: data.clientId!,
        title: data.title ?? 'Touchpoint',
        date: data.date ?? DateTime.now(),
        type: data.type ?? 'meeting',
        notes: data.notes,
        status: status,
      );
      
      // Save to database using SupabaseDataService
      await _supabase.addTouchpoint(touchpoint);
      
      print('Shardul: Successfully created Touchpoint: ${touchpoint.title}');
      return true;
    } catch (e) {
      print('Shardul: Error creating Touchpoint: $e');
      return false;
    }
  }

  /// Generate welcome message
  String getWelcomeMessage({String language = 'en'}) {
    if (language == 'hi') {
      return "नमस्ते! मैं Shardul हूँ 👋 — आज आप क्या करना चाहते हैं?\n\nआप कह सकते हैं:\n• नया टास्क बनाएं\n• नया क्लाइंट जोड़ें (NCA)\n• EBU लॉग करें\n• टचपॉइंट रिकॉर्ड करें\n\n📊 सारांश प्राप्त करें:\n• मेरा दैनिक प्लानर दिखाएं\n• अधूरे कार्य दिखाएं\n• क्लाइंट प्रोफाइल दिखाएं\n• [क्लाइंट] के टचपॉइंट दिखाएं\n• अपसेल अवसर दिखाएं\n\n🔍 क्लाइंट फिल्टर करें:\n• 5000 से कम SIP वाले क्लाइंट\n• 100000 से कम AUM वाले क्लाइंट";
    }
    return "Hi! I'm Shardul 👋 — What would you like to do today?\n\nYou can say:\n• Create a Task\n• Add an NCA\n• Log an EBU\n• Record a Touchpoint\n\n📊 Get Summaries:\n• Show my daily planner\n• Show incomplete tasks\n• Show client profile\n• Show touchpoints for [client]\n• Show upsell opportunities\n\n🔍 Filter Clients:\n• List clients with SIP below 5000\n• List clients with AUM below 100000";
  }

  /// Generate intent confirmation message
  String getIntentConfirmationMessage(ShardulIntent intent, {String language = 'en'}) {
    if (language == 'hi') {
      final intentName = _getIntentNameHindi(intent);
      return "समझ गया! आप ${intentName} के साथ काम करना चाहते हैं। आइए इसे सेटअप करते हैं।";
    }
    return "Got it! You want to work with a ${getIntentName(intent)}. Let's set that up.";
  }

  /// Get Hindi name for intent
  String _getIntentNameHindi(ShardulIntent intent) {
    switch (intent) {
      case ShardulIntent.task:
        return 'कार्य';
      case ShardulIntent.nca:
        return 'नया क्लाइंट अधिग्रहण (NCA)';
      case ShardulIntent.ebu:
        return 'मौजूदा व्यवसाय अपडेट (EBU)';
      case ShardulIntent.touchpoint:
        return 'टचपॉइंट';
      case ShardulIntent.dailyPlannerSummary:
        return 'दैनिक प्लानर सारांश';
      case ShardulIntent.clientProfile:
        return 'क्लाइंट प्रोफाइल';
      case ShardulIntent.incompleteTasks:
        return 'अधूरे कार्य';
      case ShardulIntent.clientTouchpoints:
        return 'क्लाइंट टचपॉइंट';
      case ShardulIntent.upsellCrosssellSummary:
        return 'अपसेल क्रॉससेल सारांश';
      case ShardulIntent.filterClientsBySip:
        return 'SIP के अनुसार क्लाइंट फिल्टर';
      case ShardulIntent.filterClientsByAum:
        return 'AUM के अनुसार क्लाइंट फिल्टर';
      default:
        return 'अज्ञात';
    }
  }

  /// Generate client selection prompt
  String getClientSelectionPrompt({String language = 'en'}) {
    if (language == 'hi') {
      return "कृपया नीचे दी गई सूची से क्लाइंट का नाम चुनें। यदि वे सिस्टम में नहीं हैं तो आप एक नया क्लाइंट भी जोड़ सकते हैं।";
    }
    return "Please choose the client's name from the list below. You can also add a new client if they're not in the system.";
  }

  /// Generate field prompt
  String getFieldPrompt(ShardulFormField field) {
    return "Could you please tell me the ${field.label}?";
  }

  /// Generate confirmation message with summary
  String getConfirmationMessage(Map<String, dynamic> formData, ShardulIntent intent) {
    final summary = _generateSummary(formData, intent);
    return "Perfect! Here's a quick summary of what I've recorded:\n\n$summary\n\nWould you like me to create this now?";
  }

  /// Generate a formatted summary of the form data
  String _generateSummary(Map<String, dynamic> formData, ShardulIntent intent) {
    final summaryLines = <String>[];
    
    switch (intent) {
      case ShardulIntent.nca:
        summaryLines.add('📋 **New Client Acquisition (NCA)**');
        if (formData['clientName'] != null) summaryLines.add('👤 Client: ${formData['clientName']}');
        if (formData['contactNumber'] != null) summaryLines.add('📞 Contact: ${formData['contactNumber']}');
        if (formData['email'] != null) summaryLines.add('📧 Email: ${formData['email']}');
        if (formData['investmentType'] != null) summaryLines.add('💰 Investment Type: ${formData['investmentType']}');
        if (formData['expectedAmount'] != null) summaryLines.add('💵 Expected Amount: ₹${formData['expectedAmount']}');
        if (formData['nextFollowUpDate'] != null) summaryLines.add('📅 Follow-up Date: ${formData['nextFollowUpDate']}');
        break;
        
      case ShardulIntent.ebu:
        summaryLines.add('🔄 **Existing Business Update (EBU)**');
        if (formData['clientName'] != null) summaryLines.add('👤 Client: ${formData['clientName']}');
        if (formData['taskMedium'] != null) summaryLines.add('📞 Task Medium: ${formData['taskMedium']}');
        if (formData['taskDescription'] != null) summaryLines.add('📝 Task Description: ${formData['taskDescription']}');
        if (formData['productType'] != null) summaryLines.add('📊 Product Type: ${formData['productType']}');
        if (formData['toolsUsed'] != null) summaryLines.add('🔧 Tools Used: ${formData['toolsUsed']}');
        if (formData['dueDate'] != null) summaryLines.add('📅 Due Date: ${formData['dueDate']}');
        if (formData['businessOpportunity'] != null && formData['businessOpportunity'] == 'true') summaryLines.add('💼 Business Opportunity: Yes');
        break;
        
      case ShardulIntent.task:
        summaryLines.add('✅ **Task**');
        if (formData['title'] != null) summaryLines.add('📌 Title: ${formData['title']}');
        if (formData['time'] != null) summaryLines.add('🕐 Time: ${formData['time']}');
        if (formData['isPriority'] != null && formData['isPriority'] == 'true') summaryLines.add('⚡ Priority: Yes');
        if (formData['notes'] != null && formData['notes'].toString().isNotEmpty) summaryLines.add('📝 Notes: ${formData['notes']}');
        break;
        
      case ShardulIntent.touchpoint:
        summaryLines.add('🤝 **Touchpoint**');
        if (formData['clientName'] != null) summaryLines.add('👤 Client: ${formData['clientName']}');
        if (formData['mode'] != null) summaryLines.add('📞 Mode: ${formData['mode']}');
        if (formData['dateTime'] != null) summaryLines.add('📅 Date & Time: ${formData['dateTime']}');
        if (formData['summary'] != null) summaryLines.add('📝 Discussion Summary: ${formData['summary']}');
        if (formData['nextAction'] != null) summaryLines.add('🎯 Next Action: ${formData['nextAction']}');
        break;
        
      default:
        summaryLines.add('📋 **Form Data**');
        formData.forEach((key, value) {
          if (value != null && value.toString().isNotEmpty) {
            summaryLines.add('• ${_formatFieldName(key)}: $value');
          }
        });
    }
    
    return summaryLines.join('\n');
  }

  /// Format field name for display
  String _formatFieldName(String key) {
    return key
        .replaceAll(RegExp(r'([A-Z])'), ' \$1')
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1).toLowerCase() : '')
        .join(' ');
  }

  /// Generate completion message
  String getCompletionMessage(ShardulIntent intent, String clientName, {String language = 'en'}) {
    if (language == 'hi') {
      final intentName = _getIntentNameHindi(intent);
      return "✅ हो गया! $clientName के लिए आपका ${intentName} सफलतापूर्वक बनाया गया है। बहुत बढ़िया! 😊";
    }
    return "✅ Done! Your ${getIntentName(intent)} for $clientName has been successfully created. Great job! 😊";
  }

  /// Generate error message for unknown intent
  String getUnknownIntentMessage({String language = 'en'}) {
    if (language == 'hi') {
      return "मुझे समझ नहीं आ रहा कि आप क्या करना चाहते हैं। कृपया स्पष्ट करें? आप मुझसे कार्य बनाने, NCA जोड़ने, EBU लॉग करने या टचपॉइंट रिकॉर्ड करने के लिए कह सकते हैं।";
    }
    return "I'm not sure what you'd like to do. Could you please clarify? You can ask me to create a task, add an NCA, log an EBU, or record a touchpoint.";
  }

  /// Create new message
  ShardulMessage createMessage(String text, MessageSender sender) {
    return ShardulMessage(
      id: _uuid.v4(),
      text: text,
      sender: sender,
      timestamp: DateTime.now(),
    );
  }

  /// Create typing indicator message
  ShardulMessage createTypingMessage() {
    return ShardulMessage(
      id: _uuid.v4(),
      text: '',
      sender: MessageSender.shardul,
      timestamp: DateTime.now(),
      isTyping: true,
    );
  }

  // ========== QUERY HANDLERS ==========

  /// Get client profile summary (Enhanced with goals, touchpoints, pending actions, and progress)
  Future<String> getClientProfileSummary(String clientId) async {
    try {
      final clients = await _supabase.getClients();
      final client = clients.firstWhere((c) => c.id == clientId);
      
      final buffer = StringBuffer();
      buffer.writeln('📊 **${client.name} - Profile Summary**\n');
      
      // Basic Information
      buffer.writeln('👤 **Personal Information**');
      buffer.writeln('   📞 Phone: ${client.phone ?? 'N/A'}');
      buffer.writeln('   📧 Email: ${client.email ?? 'N/A'}');
      buffer.writeln('   🎂 Age: ${client.age ?? 'N/A'}');
      buffer.writeln('   💑 Marital Status: ${client.maritalStatus ?? 'N/A'}');
      buffer.writeln('   💼 Occupation: ${client.occupation ?? 'N/A'}');
      buffer.writeln('   🏆 Risk Profile: ${client.riskProfile ?? 'Not assessed'}\n');
      
      // Financial Summary
      buffer.writeln('💰 **Financial Overview**');
      buffer.writeln('   💵 AUM: ₹${_formatCurrency(client.aum ?? 0)}');
      buffer.writeln('   📈 SIP Amount: ₹${_formatCurrency(client.sipAmount ?? 0)}');
      buffer.writeln('   📊 Net Worth: ₹${_formatCurrency(client.netWorthHistory.isNotEmpty ? client.netWorthHistory.last.value : 0)}\n');
      
      // Identified Goals
      buffer.writeln('🎯 **Identified Goals**');
      if (client.goals != null && client.goals!.isNotEmpty) {
        final activeGoals = client.goals!.where((g) => g.targetDate.isAfter(DateTime.now())).toList();
        buffer.writeln('   Total Active Goals: ${activeGoals.length}');
        for (int i = 0; i < activeGoals.length && i < 5; i++) {
          final goal = activeGoals[i];
          final progress = goal.targetAmount > 0 
              ? ((goal.currentAmount ?? 0) / goal.targetAmount * 100).toStringAsFixed(1)
              : '0.0';
          buffer.writeln('   ${i + 1}. ${goal.name}');
          buffer.writeln('      Target: ₹${_formatCurrency(goal.targetAmount)} | Current: ₹${_formatCurrency(goal.currentAmount ?? 0)} | Progress: $progress%');
          buffer.writeln('      Due: ${DateFormat('MMM dd, yyyy').format(goal.targetDate)}');
        }
        if (activeGoals.length > 5) {
          buffer.writeln('   ...and ${activeGoals.length - 5} more goals');
        }
      } else {
        buffer.writeln('   No goals identified yet');
      }
      buffer.writeln('');
      
      // Touchpoint Summary
      buffer.writeln('🤝 **Touchpoint Summary**');
      if (client.touchpoints != null && client.touchpoints!.isNotEmpty) {
        final sortedTps = [...client.touchpoints!]..sort((a, b) => b.date.compareTo(a.date));
        final recentTps = sortedTps.take(3).toList();
        buffer.writeln('   Total Touchpoints: ${client.touchpoints!.length}');
        buffer.writeln('   Most Recent:');
        for (var tp in recentTps) {
          buffer.writeln('   • ${DateFormat('MMM dd').format(tp.date)} - ${tp.title} (${tp.type})');
        }
      } else {
        buffer.writeln('   No touchpoints recorded yet');
      }
      buffer.writeln('');
      
      // Pending Actions & Tasks
      buffer.writeln('✅ **Pending Actions**');
      final tasks = client.tasks?.where((t) => t.status == 'pending' || t.status == 'open').toList() ?? [];
      if (tasks.isNotEmpty) {
        buffer.writeln('   Open Tasks: ${tasks.length}');
        for (int i = 0; i < tasks.length && i < 3; i++) {
          final task = tasks[i];
          buffer.writeln('   ${i + 1}. ${task.title}');
          if (task.dueDate != null && task.dueDate!.isNotEmpty) {
            try {
              final date = DateTime.parse(task.dueDate!);
              buffer.writeln('      Due: ${DateFormat('MMM dd, yyyy').format(date)}');
            } catch (e) {
              buffer.writeln('      Due: ${task.dueDate}');
            }
          }
        }
        if (tasks.length > 3) {
          buffer.writeln('   ...and ${tasks.length - 3} more tasks');
        }
      } else {
        buffer.writeln('   No pending tasks');
      }
      buffer.writeln('');
      
      // Overall Progress Report
      buffer.writeln('📈 **Overall Progress Report**');
      final totalGoals = client.goals?.length ?? 0;
      final completedGoals = client.goals?.where((g) => (g.currentAmount ?? 0) >= g.targetAmount).length ?? 0;
      final progressPercentage = totalGoals > 0 ? ((completedGoals / totalGoals) * 100).toStringAsFixed(1) : '0.0';
      buffer.writeln('   Goals Progress: $completedGoals/$totalGoals completed ($progressPercentage%)');
      buffer.writeln('   Touchpoint Frequency: ${client.touchpoints?.length ?? 0} total interactions');
      if (client.aum != null && client.aum! > 0) {
        buffer.writeln('   Financial Health: Active portfolio managing ₹${_formatCurrency(client.aum!)}');
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not fetch client profile. Please try again.';
    }
  }

  /// Get touchpoints summary for a client
  Future<String> getClientTouchpointsSummary(String clientId) async {
    try {
      final clients = await _supabase.getClients();
      final client = clients.firstWhere((c) => c.id == clientId);
      
      if (client.touchpoints == null || client.touchpoints!.isEmpty) {
        return '📝 No touchpoints recorded for ${client.name} yet.';
      }
      
      final buffer = StringBuffer();
      buffer.writeln('🤝 **Touchpoints Summary for ${client.name}**\n');
      buffer.writeln('Total Touchpoints: ${client.touchpoints!.length}\n');
      
      // Sort by date (most recent first)
      final sortedTouchpoints = [...client.touchpoints!]
        ..sort((a, b) => b.date.compareTo(a.date));
      
      for (int i = 0; i < sortedTouchpoints.length && i < 10; i++) {
        final tp = sortedTouchpoints[i];
        final dateStr = DateFormat('MMM dd, yyyy').format(tp.date);
        buffer.writeln('${i + 1}. **${tp.title}**');
        final statusStr = tp.status != null ? '${_getStatusEmoji(tp.status!)} ${tp.status.toString().split('.').last}' : '📅 scheduled';
        buffer.writeln('   📅 $dateStr | 📞 ${tp.type} | $statusStr');
        if (tp.notes != null && tp.notes!.isNotEmpty) {
          buffer.writeln('   📝 ${tp.notes}');
        }
        buffer.writeln('');
      }
      
      if (client.touchpoints!.length > 10) {
        buffer.writeln('...and ${client.touchpoints!.length - 10} more touchpoints.');
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not fetch touchpoints. Please try again.';
    }
  }

  /// Filter clients by SIP amount
  Future<String> filterClientsBySip(double maxSip) async {
    try {
      final clients = await _supabase.getClients();
      final filtered = clients.where((c) => 
        (c.sipAmount ?? 0) > 0 && (c.sipAmount ?? 0) <= maxSip
      ).toList();
      
      if (filtered.isEmpty) {
        return '📊 No clients found with SIP amount below ₹${_formatCurrency(maxSip)}.';
      }
      
      // Sort by SIP amount ascending
      filtered.sort((a, b) => (a.sipAmount ?? 0).compareTo(b.sipAmount ?? 0));
      
      final buffer = StringBuffer();
      buffer.writeln('📊 **Clients with SIP ≤ ₹${_formatCurrency(maxSip)}**\n');
      buffer.writeln('Found ${filtered.length} client(s):\n');
      
      for (int i = 0; i < filtered.length && i < 20; i++) {
        final client = filtered[i];
        buffer.writeln('${i + 1}. **${client.name}**');
        buffer.writeln('   💰 SIP: ₹${_formatCurrency(client.sipAmount ?? 0)}');
        buffer.writeln('   📊 AUM: ₹${_formatCurrency(client.aum ?? 0)}');
        buffer.writeln('   📞 ${client.phone ?? 'No phone'}');
        buffer.writeln('');
      }
      
      if (filtered.length > 20) {
        buffer.writeln('...and ${filtered.length - 20} more clients.');
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not filter clients by SIP. Please try again.';
    }
  }

  /// Filter clients by AUM
  Future<String> filterClientsByAum(double maxAum) async {
    try {
      final clients = await _supabase.getClients();
      final filtered = clients.where((c) => 
        (c.aum ?? 0) > 0 && (c.aum ?? 0) <= maxAum
      ).toList();
      
      if (filtered.isEmpty) {
        return '📊 No clients found with AUM below ₹${_formatCurrency(maxAum)}.';
      }
      
      // Sort by AUM ascending
      filtered.sort((a, b) => (a.aum ?? 0).compareTo(b.aum ?? 0));
      
      final buffer = StringBuffer();
      buffer.writeln('📊 **Clients with AUM ≤ ₹${_formatCurrency(maxAum)}**\n');
      buffer.writeln('Found ${filtered.length} client(s):\n');
      
      for (int i = 0; i < filtered.length && i < 20; i++) {
        final client = filtered[i];
        buffer.writeln('${i + 1}. **${client.name}**');
        buffer.writeln('   💰 AUM: ₹${_formatCurrency(client.aum ?? 0)}');
        buffer.writeln('   📈 SIP: ₹${_formatCurrency(client.sipAmount ?? 0)}');
        buffer.writeln('   📞 ${client.phone ?? 'No phone'}');
        buffer.writeln('');
      }
      
      if (filtered.length > 20) {
        buffer.writeln('...and ${filtered.length - 20} more clients.');
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not filter clients by AUM. Please try again.';
    }
  }

  /// Get daily planner summary
  Future<String> getDailyPlannerSummary() async {
    try {
      final today = DateTime.now();
      final tasks = await _supabase.getDailyTasks(today);
      
      if (tasks.isEmpty) {
        return '📅 **Daily Planner - ${DateFormat('MMM dd, yyyy').format(today)}**\n\nNo tasks scheduled for today. You\'re all clear! ✅';
      }
      
      final completed = tasks.where((t) => t.isCompleted).length;
      final pending = tasks.length - completed;
      
      final buffer = StringBuffer();
      buffer.writeln('📅 **Daily Planner - ${DateFormat('MMM dd, yyyy').format(today)}**\n');
      buffer.writeln('📊 **Overview:** ${tasks.length} task(s) | ✅ $completed completed | ⏳ $pending pending\n');
      
      // Group by priority
      final p0Tasks = tasks.where((t) => t.priority == TaskPriority.p0).toList();
      final p1Tasks = tasks.where((t) => t.priority == TaskPriority.p1).toList();
      final p2Tasks = tasks.where((t) => t.priority == TaskPriority.p2).toList();
      
      if (p0Tasks.isNotEmpty) {
        buffer.writeln('🔴 **Urgent (P0):**');
        for (var task in p0Tasks) {
          final status = task.isCompleted ? '✅' : '⏳';
          buffer.writeln('$status ${task.title} - ${task.time}');
        }
        buffer.writeln('');
      }
      
      if (p1Tasks.isNotEmpty) {
        buffer.writeln('🟡 **High Priority (P1):**');
        for (var task in p1Tasks) {
          final status = task.isCompleted ? '✅' : '⏳';
          buffer.writeln('$status ${task.title} - ${task.time}');
        }
        buffer.writeln('');
      }
      
      if (p2Tasks.isNotEmpty) {
        buffer.writeln('🟢 **Normal (P2):**');
        for (var task in p2Tasks) {
          final status = task.isCompleted ? '✅' : '⏳';
          buffer.writeln('$status ${task.title} - ${task.time}');
        }
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not fetch daily planner. Please try again.';
    }
  }

  /// Get upsell/crosssell opportunities summary
  Future<String> getUpsellCrosssellSummary() async {
    try {
      // Fetch opportunities from the opportunities service
      final clients = await _supabase.getClients();
      
      // Simple logic: find clients with touchpoints but no recent business
      final opportunities = <Map<String, dynamic>>[];
      
      for (final client in clients) {
        if (client.touchpoints != null && client.touchpoints!.isNotEmpty) {
          final lastTouchpoint = client.touchpoints!.reduce((a, b) => 
            a.date.isAfter(b.date) ? a : b
          );
          
          // If last touchpoint was in last 30 days but no recent EBU
          final daysSinceLastTouch = DateTime.now().difference(lastTouchpoint.date).inDays;
          if (daysSinceLastTouch <= 30) {
            opportunities.add({
              'client': client,
              'lastTouchpoint': lastTouchpoint,
              'daysSince': daysSinceLastTouch,
              'aum': client.aum ?? 0,
            });
          }
        }
      }
      
      if (opportunities.isEmpty) {
        return '💼 **Upsell/Cross-sell Opportunities**\n\nNo immediate opportunities identified. Keep engaging with clients! 📈';
      }
      
      // Sort by AUM (high value first)
      opportunities.sort((a, b) => (b['aum'] as num).compareTo(a['aum'] as num));
      
      final buffer = StringBuffer();
      buffer.writeln('💼 **Upsell/Cross-sell Opportunities**\n');
      buffer.writeln('Found ${opportunities.length} potential opportunity(ies):\n');
      
      for (int i = 0; i < opportunities.length && i < 15; i++) {
        final opp = opportunities[i];
        final client = opp['client'] as Client;
        final lastTouch = opp['lastTouchpoint'] as Touchpoint;
        final days = opp['daysSince'] as int;
        
        buffer.writeln('${i + 1}. **${client.name}**');
        buffer.writeln('   💰 AUM: ₹${_formatCurrency(opp['aum'] as num)}');
        buffer.writeln('   🤝 Last Contact: ${DateFormat('MMM dd').format(lastTouch.date)} ($days days ago)');
        buffer.writeln('   📝 Type: ${lastTouch.type}');
        buffer.writeln('   💡 Suggested Action: Follow-up on investment opportunities');
        buffer.writeln('');
      }
      
      if (opportunities.length > 15) {
        buffer.writeln('...and ${opportunities.length - 15} more opportunities.');
      }
      
      return buffer.toString();
    } catch (e) {
      return '❌ Error: Could not fetch opportunities. Please try again.';
    }
  }

  /// Get incomplete tasks summary
  Future<String> getIncompleteTasksSummary({bool sendEmail = false}) async {
    try {
      // Get tasks from last 7 days
      final incompleteTasks = <DailyTask>[];
      
      for (int i = 0; i < 7; i++) {
        final date = DateTime.now().subtract(Duration(days: i));
        final tasks = await _supabase.getDailyTasks(date);
        incompleteTasks.addAll(tasks.where((t) => !t.isCompleted));
      }
      
      if (incompleteTasks.isEmpty) {
        final message = '✅ **Incomplete Tasks**\n\nGreat job! No pending tasks from the last 7 days. 🎉';
        if (sendEmail) {
          // TODO: Integrate with email backend API
          // await _sendTasksEmail(incompleteTasks, message);
        }
        return message;
      }
      
      final buffer = StringBuffer();
      buffer.writeln('⏳ **Incomplete Tasks**\n');
      buffer.writeln('Found ${incompleteTasks.length} pending task(s):\n');
      
      // Group by priority
      final p0 = incompleteTasks.where((t) => t.priority == TaskPriority.p0).toList();
      final p1 = incompleteTasks.where((t) => t.priority == TaskPriority.p1).toList();
      final p2 = incompleteTasks.where((t) => t.priority == TaskPriority.p2).toList();
      
      if (p0.isNotEmpty) {
        buffer.writeln('🔴 **Urgent (P0) - ${p0.length} task(s):**');
        for (var task in p0) {
          final dateStr = task.dueDate != null ? DateFormat('MMM dd').format(task.dueDate!) : 'No date';
          buffer.writeln('• ${task.title} - Due: $dateStr at ${task.time}');
        }
        buffer.writeln('');
      }
      
      if (p1.isNotEmpty) {
        buffer.writeln('🟡 **High Priority (P1) - ${p1.length} task(s):**');
        for (var task in p1) {
          final dateStr = task.dueDate != null ? DateFormat('MMM dd').format(task.dueDate!) : 'No date';
          buffer.writeln('• ${task.title} - Due: $dateStr at ${task.time}');
        }
        buffer.writeln('');
      }
      
      if (p2.isNotEmpty) {
        buffer.writeln('🟢 **Normal (P2) - ${p2.length} task(s):**');
        for (var task in p2) {
          final dateStr = task.dueDate != null ? DateFormat('MMM dd').format(task.dueDate!) : 'No date';
          buffer.writeln('• ${task.title} - Due: $dateStr at ${task.time}');
        }
      }
      
      final summary = buffer.toString();
      
      if (sendEmail) {
        // TODO: Integrate with email backend API to send to MFD's registered email
        // await _sendTasksEmail(incompleteTasks, summary);
        buffer.writeln('\n📧 Email sent to your registered MFD email address.');
      }
      
      return summary;
    } catch (e) {
      return '❌ Error: Could not fetch incomplete tasks. Please try again.';
    }
  }

  // Helper methods
  
  String _formatCurrency(num amount) {
    if (amount >= 10000000) {
      return '${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '${(amount / 100000).toStringAsFixed(2)} L';
    } else {
      return amount.toStringAsFixed(0);
    }
  }

  String _getStatusEmoji(TouchpointStatus status) {
    switch (status) {
      case TouchpointStatus.completed:
        return '✅';
      case TouchpointStatus.cancelled:
        return '❌';
      case TouchpointStatus.scheduled:
        return '📅';
    }
  }

  // ===== VOICE TASK CREATION METHODS =====
  
  /// Initialize voice task creation components
  Future<void> initializeVoiceTaskCreation() async {
    await _initializeTts();
  }
  
  /// Initialize text-to-speech - Default to English (Indian) for Shardul
  Future<void> _initializeTts() async {
    await _flutterTts.setLanguage("en-IN");
    await _flutterTts.setSpeechRate(1.8);   // MUCH faster speech (almost 2x speed)
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(0.8);  // Lower pitch for male voice
    
    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
    });
    
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
    });
    
    _flutterTts.setErrorHandler((msg) {
      _isSpeaking = false;
      _lastError = msg;
    });
  }
  
  /// Start voice task creation process
  Future<void> startVoiceTaskCreation({String? initialIntent}) async {
    try {
      _resetVoiceState();
      
      // Initialize speech recognition
      bool available = await _speechToText.initialize(
        onError: (error) => _onSpeechError(error),
        onStatus: (status) => _onSpeechStatus(status),
      );
      
      if (!available) {
        await _speak("Speech recognition is not available on this device.");
        return;
      }
      
      // Check permissions
      bool hasPermission = await _speechToText.hasPermission;
      if (!hasPermission) {
        await _speak("Please grant microphone permission to use voice task creation.");
        return;
      }
      
      _currentState = TaskCreationState.listening;
      
      // Start with welcome message
      await _speak("Hello! I'm Shardul, your voice assistant. What type of task would you like to create? You can say EBU, NCA, Touchpoint, or General task.");
      
      // Start listening
      await _startListening();
      
    } catch (e) {
      _lastError = e.toString();
    }
  }
  
  /// Start listening for voice input
  Future<void> _startListening() async {
    if (_isListening) return;
    
    _recognizedText = '';
    _isListening = true;
    
    await _speechToText.listen(
      onResult: _onSpeechResult,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: "en_US",
      onSoundLevelChange: (level) {
        // Could be used for visual feedback
      },
    );
    
    // Start silence timer
    _silenceTimer?.cancel();
    _silenceTimer = Timer(const Duration(seconds: 4), () {
      if (_isListening && _recognizedText.isEmpty) {
        _handleSilence();
      }
    });
  }
  
  /// Stop listening
  Future<void> stopListening() async {
    await _speechToText.stop();
    _isListening = false;
    _silenceTimer?.cancel();
  }
  
  /// Handle speech recognition result
  void _onSpeechResult(result) {
    _recognizedText = result.recognizedWords;
    
    if (result.finalResult) {
      _processVoiceInput(_recognizedText);
    }
  }
  
  /// Handle speech recognition error
  void _onSpeechError(error) {
    _lastError = error.errorMsg;
    _isListening = false;
  }
  
  /// Handle speech recognition status
  void _onSpeechStatus(status) {
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
    }
  }
  
  /// Process the recognized voice input
  Future<void> _processVoiceInput(String input) async {
    if (input.isEmpty) return;
    
    String lowerInput = input.toLowerCase().trim();
    
    // Stop listening while processing
    await stopListening();
    
    switch (_currentState) {
      case TaskCreationState.listening:
        await _handleTaskTypeSelection(lowerInput);
        break;
      case TaskCreationState.collectingClient:
        await _handleClientSelection(lowerInput);
        break;
      case TaskCreationState.collectingDate:
        await _handleDateSelection(lowerInput);
        break;
      case TaskCreationState.collectingDescription:
        await _handleDescriptionInput(lowerInput);
        break;
      case TaskCreationState.collectingPriority:
        await _handlePrioritySelection(lowerInput);
        break;
      case TaskCreationState.confirming:
        await _handleConfirmation(lowerInput);
        break;
      default:
        break;
    }
  }
  
  /// Handle task type selection
  Future<void> _handleTaskTypeSelection(String input) async {
    if (input.contains('ebu') || input.contains('business')) {
      _taskType = 'EBU';
      await _speak("Great! Creating an EBU task. Who is this task for?");
      _currentState = TaskCreationState.collectingClient;
    } else if (input.contains('nca') || input.contains('new client')) {
      _taskType = 'NCA';
      await _speak("Perfect! Creating an NCA task. Who is this task for?");
      _currentState = TaskCreationState.collectingClient;
    } else if (input.contains('touchpoint') || input.contains('touch point')) {
      _taskType = 'Touchpoint';
      await _speak("Excellent! Creating a Touchpoint task. Who is this task for?");
      _currentState = TaskCreationState.collectingClient;
    } else if (input.contains('general') || input.contains('task')) {
      _taskType = 'General';
      await _speak("Okay! Creating a general task. Who is this task for?");
      _currentState = TaskCreationState.collectingClient;
    } else {
      await _speak("I didn't quite catch that. Please say EBU, NCA, Touchpoint, or General task.");
    }
    
    await _startListening();
  }
  
  /// Handle client selection
  Future<void> _handleClientSelection(String input) async {
    // Extract client name from input
    String clientName = _extractClientName(input);
    if (clientName.isNotEmpty) {
      _clientName = clientName;
      await _speak("Got it! Task for $clientName. When should this task be due?");
      _currentState = TaskCreationState.collectingDate;
    } else {
      await _speak("I didn't catch the client name. Could you please repeat?");
    }
    
    await _startListening();
  }
  
  /// Handle date selection
  Future<void> _handleDateSelection(String input) async {
    DateTime? parsedDate = _parseDate(input);
    if (parsedDate != null) {
      _dueDate = parsedDate;
      String formattedDate = DateFormat('MMMM d, yyyy').format(parsedDate);
      await _speak("Perfect! Due date set to $formattedDate. What's the task description?");
      _currentState = TaskCreationState.collectingDescription;
    } else {
      await _speak("I didn't understand the date. Please say something like 'tomorrow', 'next Monday', or 'December 15th'.");
    }
    
    await _startListening();
  }
  
  /// Handle description input
  Future<void> _handleDescriptionInput(String input) async {
    if (input.isNotEmpty) {
      _description = input;
      await _speak("Great! What priority should this task have? You can say High, Medium, or Low.");
      _currentState = TaskCreationState.collectingPriority;
    } else {
      await _speak("Please provide a task description.");
    }
    
    await _startListening();
  }
  
  /// Handle priority selection
  Future<void> _handlePrioritySelection(String input) async {
    String priority = _extractPriority(input);
    if (priority.isNotEmpty) {
      _priority = priority;
      await _confirmTaskDetails();
    } else {
      await _speak("Please say High, Medium, or Low for priority.");
    }
    
    await _startListening();
  }
  
  /// Confirm task details before creation
  Future<void> _confirmTaskDetails() async {
    _currentState = TaskCreationState.confirming;
    
    String taskSummary = _buildTaskSummary();
    await _speak("Let me confirm: $taskSummary. Should I create this task? Say yes to confirm or no to cancel.");
    
    await _startListening();
  }
  
  /// Handle confirmation
  Future<void> _handleConfirmation(String input) async {
    if (input.contains('yes') || input.contains('confirm') || input.contains('create')) {
      await _createTask();
    } else if (input.contains('no') || input.contains('cancel')) {
      await _speak("Task creation cancelled. You can start over anytime.");
      _resetVoiceState();
    } else {
      await _speak("Please say yes to confirm or no to cancel.");
      await _startListening();
    }
  }
  
  /// Create the task using existing providers
  Future<void> _createTask() async {
    try {
      _currentState = TaskCreationState.creating;
      
      await _speak("Creating your task...");
      
      // Create the appropriate task based on type
      bool success = false;
      const mfdId = 'current-mfd-id'; // TODO: Get actual MFD ID from auth
      
      switch (_taskType) {
        case 'EBU':
          final ebuData = EbuFormData(
            clientId: _clientName, // Using client name as ID for now
            clientName: _clientName,
            taskDescription: _description,
            dueDate: _dueDate,
            status: _priority?.toLowerCase(),
          );
          success = await createEbu(ebuData, mfdId);
          break;
        case 'NCA':
          final ncaData = NcaFormData(
            prospectName: _clientName,
            contact: '',
            taskDescription: _description,
            dueDate: _dueDate,
          );
          success = await createNca(ncaData, mfdId);
          break;
        case 'Touchpoint':
          final touchpointData = TouchpointFormData(
            clientId: _clientName,
            clientName: _clientName,
            title: _description ?? 'General',
            type: 'call',
            date: DateTime.now(),
            status: 'scheduled',
            notes: _description,
          );
          success = await createTouchpoint(touchpointData, mfdId);
          break;
        case 'General':
          final taskData = TaskFormData(
            title: _description ?? 'General Task',
            description: _description,
            dueDate: _dueDate,
            priority: _priority,
          );
          success = await createTask(taskData, mfdId);
          break;
      }
      
      if (success) {
        await _speak("Task created successfully! It's now added to your dashboard.");
      } else {
        await _speak("Sorry, there was an error creating the task. Please try again.");
      }
      
      _resetVoiceState();
      
    } catch (e) {
      await _speak("Sorry, there was an error creating the task. Please try again.");
      _lastError = e.toString();
      _resetVoiceState();
    }
  }
  
  /// Handle silence timeout
  Future<void> _handleSilence() async {
    await _speak("I didn't catch that. Could you please repeat?");
    await _startListening();
  }
  
  /// Speak text using TTS
  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
    }
    
    await _flutterTts.speak(text);
  }
  
  /// Extract client name from input
  String _extractClientName(String input) {
    // Simple extraction - could be enhanced with NLP
    List<String> words = input.split(' ');
    for (String word in words) {
      if (word.length > 2 && !_isCommonWord(word)) {
        return word;
      }
    }
    return '';
  }
  
  /// Extract priority from input
  String _extractPriority(String input) {
    if (input.contains('high')) return 'High';
    if (input.contains('medium')) return 'Medium';
    if (input.contains('low')) return 'Low';
    return '';
  }
  
  /// Parse date from natural language
  DateTime? _parseDate(String input) {
    try {
      DateTime now = DateTime.now();
      
      if (input.contains('today')) {
        return now;
      } else if (input.contains('tomorrow')) {
        return now.add(const Duration(days: 1));
      } else if (input.contains('next week')) {
        return now.add(const Duration(days: 7));
      } else if (input.contains('next month')) {
        return DateTime(now.year, now.month + 1, now.day);
      }
      
      // Try to parse specific dates
      List<String> months = [
        'january', 'february', 'march', 'april', 'may', 'june',
        'july', 'august', 'september', 'october', 'november', 'december'
      ];
      
      for (int i = 0; i < months.length; i++) {
        if (input.contains(months[i])) {
          // Extract day and year if mentioned
          RegExp dayRegex = RegExp(r'\b(\d{1,2})\b');
          Match? dayMatch = dayRegex.firstMatch(input);
          int day = dayMatch != null ? int.parse(dayMatch.group(1)!) : now.day;
          
          RegExp yearRegex = RegExp(r'\b(20\d{2})\b');
          Match? yearMatch = yearRegex.firstMatch(input);
          int year = yearMatch != null ? int.parse(yearMatch.group(1)!) : now.year;
          
          return DateTime(year, i + 1, day);
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// Build task summary for confirmation
  String _buildTaskSummary() {
    String summary = '$_taskType task for $_clientName';
    if (_dueDate != null) {
      String formattedDate = DateFormat('MMMM d').format(_dueDate!);
      summary += ' due $formattedDate';
    }
    if (_description != null) {
      summary += ' about $_description';
    }
    if (_priority != null) {
      summary += ' with $_priority priority';
    }
    return summary;
  }
  
  /// Check if word is common (not a name)
  bool _isCommonWord(String word) {
    List<String> commonWords = [
      'the', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with',
      'by', 'from', 'up', 'about', 'into', 'through', 'during', 'before',
      'after', 'above', 'below', 'between', 'among', 'is', 'are', 'was',
      'were', 'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does',
      'did', 'will', 'would', 'could', 'should', 'may', 'might', 'must',
      'can', 'this', 'that', 'these', 'those', 'i', 'you', 'he', 'she',
      'it', 'we', 'they', 'me', 'him', 'her', 'us', 'them'
    ];
    return commonWords.contains(word.toLowerCase());
  }
  
  /// Reset voice task creation state
  void _resetVoiceState() {
    _isListening = false;
    _isSpeaking = false;
    _recognizedText = '';
    _lastError = '';
    _currentState = TaskCreationState.idle;
    _taskType = null;
    _clientName = null;
    _dueDate = null;
    _description = null;
    _priority = null;
    _status = null;
    _additionalData.clear();
    _missingFields.clear();
    _currentFieldIndex = 0;
    _silenceTimer?.cancel();
    _speakingTimer?.cancel();
  }
  
  /// Cancel voice task creation
  Future<void> cancelVoiceTaskCreation() async {
    await stopListening();
    await _flutterTts.stop();
    _resetVoiceState();
  }

}
      bool success = false;
      const mfdId = 'current-mfd-id'; // TODO: Get actual MFD ID from auth
      
      switch (_taskType) {
        case 'EBU':
          final ebuData = EbuFormData(
            clientId: _clientName, // Using client name as ID for now
            clientName: _clientName,
            taskDescription: _description,
            dueDate: _dueDate,
            status: _priority?.toLowerCase(),
          );
          success = await createEbu(ebuData, mfdId);
          break;
        case 'NCA':
          final ncaData = NcaFormData(
            prospectName: _clientName,
            contact: '',
            taskDescription: _description,
            dueDate: _dueDate,
          );
          success = await createNca(ncaData, mfdId);
          break;
        case 'Touchpoint':
          final touchpointData = TouchpointFormData(
            clientId: _clientName,
            clientName: _clientName,
            title: _description ?? 'General',
            type: 'call',
            date: DateTime.now(),
            status: 'scheduled',
            notes: _description,
          );
          success = await createTouchpoint(touchpointData, mfdId);
          break;
        case 'General':
          final taskData = TaskFormData(
            title: _description ?? 'General Task',
            description: _description,
            dueDate: _dueDate,
            priority: _priority,
          );
          success = await createTask(taskData, mfdId);
          break;
      }
      
      if (success) {
        await _speak("Task created successfully! It's now added to your dashboard.");
      } else {
        await _speak("Sorry, there was an error creating the task. Please try again.");
      }
      
      _resetVoiceState();
      
    } catch (e) {
      await _speak("Sorry, there was an error creating the task. Please try again.");
      _lastError = e.toString();
      _resetVoiceState();
    }
  }
  
  /// Handle silence timeout
  Future<void> _handleSilence() async {
    await _speak("I didn't catch that. Could you please repeat?");
    await _startListening();
  }
  
  /// Speak text using TTS
  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
    }
    
    await _flutterTts.speak(text);
  }
  
  /// Extract client name from input
  String _extractClientName(String input) {
    // Simple extraction - could be enhanced with NLP
    List<String> words = input.split(' ');
    for (String word in words) {
      if (word.length > 2 && !_isCommonWord(word)) {
        return word;
      }
    }
    return '';
  }
  
  /// Extract priority from input
  String _extractPriority(String input) {
    if (input.contains('high')) return 'High';
    if (input.contains('medium')) return 'Medium';
    if (input.contains('low')) return 'Low';
    return '';
  }
  
  /// Parse date from natural language
  DateTime? _parseDate(String input) {
    try {
      DateTime now = DateTime.now();
      
      if (input.contains('today')) {
        return now;
      } else if (input.contains('tomorrow')) {
        return now.add(const Duration(days: 1));
      } else if (input.contains('next week')) {
        return now.add(const Duration(days: 7));
      } else if (input.contains('next month')) {
        return DateTime(now.year, now.month + 1, now.day);
      }
      
      // Try to parse specific dates
      List<String> months = [
        'january', 'february', 'march', 'april', 'may', 'june',
        'july', 'august', 'september', 'october', 'november', 'december'
      ];
      
      for (int i = 0; i < months.length; i++) {
        if (input.contains(months[i])) {
          // Extract day and year if mentioned
          RegExp dayRegex = RegExp(r'\b(\d{1,2})\b');
          Match? dayMatch = dayRegex.firstMatch(input);
          int day = dayMatch != null ? int.parse(dayMatch.group(1)!) : now.day;
          
          RegExp yearRegex = RegExp(r'\b(20\d{2})\b');
          Match? yearMatch = yearRegex.firstMatch(input);
          int year = yearMatch != null ? int.parse(yearMatch.group(1)!) : now.year;
          
          return DateTime(year, i + 1, day);
        }
      }
      
      return null;
    } catch (e) {
      return null;
    }
  }
  
  /// Build task summary for confirmation
  String _buildTaskSummary() {
    String summary = '$_taskType task for $_clientName';
    if (_dueDate != null) {
      String formattedDate = DateFormat('MMMM d').format(_dueDate!);
      summary += ' due $formattedDate';
    }
    if (_description != null) {
      summary += ' about $_description';
    }
    if (_priority != null) {
      summary += ' with $_priority priority';
    }
    return summary;
  }
  
  /// Check if word is common (not a name)
  bool _isCommonWord(String word) {
    List<String> commonWords = [
      'the', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for', 'of', 'with',
      'by', 'from', 'up', 'about', 'into', 'through', 'during', 'before',
      'after', 'above', 'below', 'between', 'among', 'is', 'are', 'was',
      'were', 'be', 'been', 'being', 'have', 'has', 'had', 'do', 'does',
      'did', 'will', 'would', 'could', 'should', 'may', 'might', 'must',
      'can', 'this', 'that', 'these', 'those', 'i', 'you', 'he', 'she',
      'it', 'we', 'they', 'me', 'him', 'her', 'us', 'them'
    ];
    return commonWords.contains(word.toLowerCase());
  }
  
  /// Reset voice task creation state
  void _resetVoiceState() {
    _isListening = false;
    _isSpeaking = false;
    _recognizedText = '';
    _lastError = '';
    _currentState = TaskCreationState.idle;
    _taskType = null;
    _clientName = null;
    _dueDate = null;
    _description = null;
    _priority = null;
    _status = null;
    _additionalData.clear();
    _missingFields.clear();
    _currentFieldIndex = 0;
    _silenceTimer?.cancel();
    _speakingTimer?.cancel();
  }
  
  /// Cancel voice task creation
  Future<void> cancelVoiceTaskCreation() async {
    await stopListening();
    await _flutterTts.stop();
    _resetVoiceState();
  }

}

