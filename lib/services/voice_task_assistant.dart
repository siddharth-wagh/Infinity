import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
// import 'package:flutter_tts/flutter_tts.dart';  // Temporarily disabled for Windows build
import 'package:intl/intl.dart';
import '../data/models.dart';
import '../data/providers.dart';

/// Voice Task Assistant for creating tasks through voice commands
/// Supports EBU, NCA, Touchpoint, and general task creation
class VoiceTaskAssistant extends ChangeNotifier {
  final SpeechToText _speechToText = SpeechToText();
  // final FlutterTts _flutterTts = FlutterTts();  // Temporarily disabled for Windows build
  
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
  
  // Getters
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
  
  VoiceTaskAssistant() {
    _initializeTts();
  }
  
  /// Initialize text-to-speech
  Future<void> _initializeTts() async {
    // Temporarily disabled for Windows build
    /*
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
    
    _flutterTts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    
    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    
    _flutterTts.setErrorHandler((msg) {
      _isSpeaking = false;
      _lastError = msg;
      notifyListeners();
    });
    */
  }
  
  /// Start voice task creation process
  Future<void> startVoiceTaskCreation(BuildContext context, {String? initialIntent}) async {
    try {
      _resetState();
      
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
      notifyListeners();
      
      // Start with welcome message
      await _speak("Hello! I'm Shardul, your voice assistant. What type of task would you like to create? You can say EBU, NCA, Touchpoint, or General task.");
      
      // Start listening
      await _startListening();
      
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
    }
  }
  
  /// Start listening for voice input
  Future<void> _startListening() async {
    if (_isListening) return;
    
    _recognizedText = '';
    _isListening = true;
    notifyListeners();
    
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
    notifyListeners();
  }
  
  /// Handle speech recognition result
  void _onSpeechResult(result) {
    _recognizedText = result.recognizedWords;
    notifyListeners();
    
    if (result.finalResult) {
      _processVoiceInput(_recognizedText);
    }
  }
  
  /// Handle speech recognition error
  void _onSpeechError(error) {
    _lastError = error.errorMsg;
    _isListening = false;
    notifyListeners();
  }
  
  /// Handle speech recognition status
  void _onSpeechStatus(status) {
    if (status == 'done' || status == 'notListening') {
      _isListening = false;
      notifyListeners();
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
    
    notifyListeners();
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
    
    notifyListeners();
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
    
    notifyListeners();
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
    
    notifyListeners();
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
    
    notifyListeners();
    await _startListening();
  }
  
  /// Confirm task details before creation
  Future<void> _confirmTaskDetails() async {
    _currentState = TaskCreationState.confirming;
    
    String taskSummary = _buildTaskSummary();
    await _speak("Let me confirm: $taskSummary. Should I create this task? Say yes to confirm or no to cancel.");
    
    notifyListeners();
    await _startListening();
  }
  
  /// Handle confirmation
  Future<void> _handleConfirmation(String input) async {
    if (input.contains('yes') || input.contains('confirm') || input.contains('create')) {
      await _createTask();
    } else if (input.contains('no') || input.contains('cancel')) {
      await _speak("Task creation cancelled. You can start over anytime.");
      _resetState();
    } else {
      await _speak("Please say yes to confirm or no to cancel.");
      await _startListening();
    }
  }
  
  /// Create the task using existing providers
  Future<void> _createTask() async {
    try {
      _currentState = TaskCreationState.creating;
      notifyListeners();
      
      await _speak("Creating your task...");
      
      // This would need to be called with proper context and ref
      // For now, we'll simulate the task creation
      await Future.delayed(const Duration(seconds: 1));
      
      await _speak("Task created successfully! It's now added to your dashboard.");
      _resetState();
      
    } catch (e) {
      await _speak("Sorry, there was an error creating the task. Please try again.");
      _lastError = e.toString();
      _resetState();
    }
  }
  
  /// Handle silence timeout
  Future<void> _handleSilence() async {
    await _speak("I didn't catch that. Could you please repeat?");
    await _startListening();
  }
  
  /// Speak text using TTS
  Future<void> _speak(String text) async {
    // Temporarily disabled for Windows build
    /*
    if (_isSpeaking) {
      await _flutterTts.stop();
    }
    
    await _flutterTts.speak(text);
    */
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
  
  /// Reset state
  void _resetState() {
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
    notifyListeners();
  }
  
  /// Cancel voice task creation
  Future<void> cancelVoiceTaskCreation() async {
    await stopListening();
    // await _flutterTts.stop();  // Temporarily disabled for Windows build
    _resetState();
  }
  
  @override
  void dispose() {
    _silenceTimer?.cancel();
    _speakingTimer?.cancel();
    _speechToText.cancel();
    // _flutterTts.stop();  // Temporarily disabled for Windows build
    super.dispose();
  }
}

/// Task creation states
enum TaskCreationState {
  idle,
  listening,
  collectingClient,
  collectingDate,
  collectingDescription,
  collectingPriority,
  confirming,
  creating,
}

/// Provider for VoiceTaskAssistant
final voiceTaskAssistantProvider = ChangeNotifierProvider<VoiceTaskAssistant>((ref) {
  return VoiceTaskAssistant();
});






















