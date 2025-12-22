import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../services/windows_voice_service.dart';
import '../../services/meeting_summary_service.dart';
import 'package:permission_handler/permission_handler.dart';
import 'mom_diary_edit_screen.dart';

class MeetingsScreen extends ConsumerStatefulWidget {
  final String clientId;

  const MeetingsScreen({super.key, required this.clientId});

  @override
  ConsumerState<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends ConsumerState<MeetingsScreen> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _summaryController = TextEditingController(); // Raw MOM notes/transcript
  final _aiSummaryController = TextEditingController(); // AI-generated summary
  final _notesController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final WindowsVoiceService _voiceService = WindowsVoiceService();
  final MeetingSummaryService _summaryService = MeetingSummaryService();
  bool _isRecording = false;
  String _voiceTranscript = '';
  String _rawTranscript = ''; // Store raw transcript before AI processing
  StreamSubscription<String>? _transcriptSubscription;
  StreamSubscription<bool>? _recordingSubscription;
  StreamSubscription<void>? _autoStopSubscription;
  String _inputMode = 'text'; // 'text' or 'voice'
  bool _hasReceivedTranscript = false; // Track if we've received any transcript
  bool _isProcessing = false; // Track if AI summarization is in progress
  DateTime? _recordingStartTime; // Track recording start time
  bool _startRecordingBusy = false; // Guard against rapid multiple starts
  
  // Animation controllers for visual indicators
  AnimationController? _pulseController;
  AnimationController? _waveformController;
  Animation<double>? _pulseAnimation;
  Animation<double>? _waveformAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializeVoiceService();
    
    // Listen to text changes to update Generate Summary button state
    _summaryController.addListener(() {
      if (mounted) {
        setState(() {
          // Trigger rebuild when text changes
          print('DEBUG: Text changed, length: ${_summaryController.text.length}');
        });
      }
    });
  }

  void _initializeAnimations() {
    // Pulse animation for microphone icon
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController!, curve: Curves.easeInOut),
    );
    
    // Waveform animation for speaking indicator
    _waveformController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _waveformAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveformController!, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeVoiceService() async {
    try {
      final initialized = await _voiceService.initialize();
      if (!initialized) {
        debugPrint('MeetingsScreen: Failed to initialize Windows Speech Recognition');
        return;
      }
      
      // Listen to transcript stream for real-time updates
      _transcriptSubscription = _voiceService.transcriptStream.listen((transcript) {
        if (mounted) {
          setState(() {
            // Always update transcript, even if empty (to clear old transcripts)
            // Ensure it's UPPERCASE (should already be from service, but double-check)
            _voiceTranscript = transcript.toUpperCase().trim();
            _summaryController.text = _voiceTranscript;
            _hasReceivedTranscript = _voiceTranscript.isNotEmpty;
          });
        }
      });
      
      // Listen to recording state
      _recordingSubscription = _voiceService.recordingStream.listen((isRecording) {
        if (mounted) {
          setState(() {
            _isRecording = isRecording;
            if (isRecording) {
              if (_recordingStartTime == null) {
                _recordingStartTime = DateTime.now();
              }
              _pulseController?.repeat(reverse: true);
              _waveformController?.repeat();
            } else {
              _pulseController?.stop();
              _waveformController?.stop();
              _pulseController?.reset();
              _waveformController?.reset();
            }
          });
        }
      });
      
      // Listen for auto-stop events
      _autoStopSubscription = _voiceService.autoStopStream.listen((_) {
        if (mounted) {
          debugPrint('MeetingsScreen: Auto-stop triggered');
          _stopVoiceRecording();
        }
      });
      
      debugPrint('MeetingsScreen: Windows Speech Recognition initialized');
    } catch (e) {
      debugPrint('MeetingsScreen: Error initializing voice service: $e');
    }
  }

  String _processVoiceToSummary(String voiceText) {
    // Process voice input to extract important parts and create a structured summary
    String processed = voiceText.trim();
    
    if (processed.isEmpty) return '';
    
    // Remove common filler words and interjections
    final fillerWords = ['um', 'uh', 'er', 'ah', 'like', 'you know', 'so', 'well', 'actually', 'basically'];
    for (var filler in fillerWords) {
      processed = processed.replaceAll(RegExp('\\b$filler\\b', caseSensitive: false), '');
    }
    
    // Clean up multiple spaces and punctuation
    processed = processed.replaceAll(RegExp(r'\s+'), ' ');
    processed = processed.replaceAll(RegExp(r'[.]{2,}'), '.');
    
    // Split into sentences
    final sentences = processed.split(RegExp(r'[.!?]\s*'));
    
    // Filter and prioritize important sentences (longer sentences, containing key words)
    final importantKeywords = ['discuss', 'decide', 'agree', 'plan', 'need', 'want', 'important', 
                               'action', 'next', 'follow', 'client', 'meeting', 'goal', 'target'];
    
    final importantSentences = sentences.where((sentence) {
      final trimmed = sentence.trim();
      if (trimmed.length < 10) return false; // Skip very short sentences
      
      // Check if sentence contains important keywords
      final lowerSentence = trimmed.toLowerCase();
      return importantKeywords.any((keyword) => lowerSentence.contains(keyword));
    }).toList();
    
    // If we found important sentences, use them; otherwise use all sentences
    final sentencesToUse = importantSentences.isNotEmpty ? importantSentences : sentences;
    
    // Process sentences: capitalize and format
    processed = sentencesToUse.map((sentence) {
      final trimmed = sentence.trim();
      if (trimmed.isEmpty) return '';
      return trimmed[0].toUpperCase() + trimmed.substring(1);
    }).where((s) => s.isNotEmpty).join('. ');
    
    // Ensure it ends with proper punctuation
    if (processed.isNotEmpty && !processed.endsWith('.') && !processed.endsWith('!') && !processed.endsWith('?')) {
      processed += '.';
    }
    
    return processed;
  }

  Future<void> _startVoiceRecording() async {
    try {
      if (_isRecording) {
        // Already recording
        return;
      }
      // Clear previous transcript immediately
      if (mounted) {
        setState(() {
          _inputMode = 'voice';
          _voiceTranscript = '';
          _summaryController.clear();
          _hasReceivedTranscript = false;
          _isRecording = false; // Will be set to true by stream
        });
      }
      
      debugPrint('MeetingsScreen: Starting voice recording...');
      
      // Request permission
      final permission = await Permission.microphone.request();
      if (permission != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission is required for voice recording')),
          );
        }
        return;
      }

      // Start Windows native speech recognition (no Python needed!)
      // Disable auto-stop so user can record continuously until they press stop manually
      await _voiceService.startRecording(enableAutoStop: false);
      
      // State will be updated via stream subscription
      if (mounted) {
        setState(() {
          _hasReceivedTranscript = false;
        });
      }
    } catch (e) {
      debugPrint('Error starting voice recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error starting recording: $e')),
        );
      }
    }
  }

  Future<void> _startRecordingSafe() async {
    if (_startRecordingBusy || _isRecording) return;
    _startRecordingBusy = true;
    try {
      await _startVoiceRecording();
    } finally {
      _startRecordingBusy = false;
    }
  }

  void _showWindowsSpeechRecognitionHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.mic_off, color: Colors.red),
            SizedBox(width: 8),
            Text('Windows Speech Recognition Required'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Voice recording requires Windows Speech Recognition to be enabled and configured.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('To enable Windows Speech Recognition:'),
              const SizedBox(height: 8),
              _buildStep('1', 'Open Windows Settings (Win + I)'),
              _buildStep('2', 'Go to "Time & Language" → "Speech"'),
              _buildStep('3', 'Enable "Online speech recognition"'),
              _buildStep('4', 'Set up your microphone and train Windows to recognize your voice'),
              const SizedBox(height: 16),
              const Text(
                'Or search for "Windows Speech Recognition" in the Start menu and follow the setup wizard.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _stopVoiceRecording() async {
    try {
      // Stop Windows native speech recognition
      final finalTranscript = await _voiceService.stopRecording();
      
      // Stop animations
      _pulseController?.stop();
      _waveformController?.stop();
      _pulseController?.reset();
      _waveformController?.reset();
      
      if (mounted && finalTranscript.isNotEmpty) {
        // Ensure transcript is UPPERCASE
        final uppercaseTranscript = finalTranscript.toUpperCase().trim();
        setState(() {
          _voiceTranscript = uppercaseTranscript;
          _summaryController.text = uppercaseTranscript;
          _hasReceivedTranscript = true;
          _isProcessing = true; // Show loading state
        });
        
        // AUTO-GENERATE SUMMARY after transcription completes
        await _processWithAI();
        
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    } catch (e) {
      debugPrint('MeetingsScreen: Error stopping voice recording: $e');
      if (mounted) {
        setState(() {
          _isRecording = false;
        });
      }
    }
  }
  
  int? _getRecordingDuration() {
    if (_recordingStartTime == null) return null;
    final endTime = DateTime.now();
    return endTime.difference(_recordingStartTime!).inSeconds;
  }

  @override
  void dispose() {
    _summaryController.dispose();
    _aiSummaryController.dispose();
    _notesController.dispose();
    _transcriptSubscription?.cancel();
    _recordingSubscription?.cancel();
    _autoStopSubscription?.cancel();
    _pulseController?.dispose();
    _waveformController?.dispose();
    if (_isRecording) {
      _voiceService.stopRecording();
    }
    super.dispose();
  }
  
  /// 🎯 AUTOMATICALLY EXTRACT AND CREATE TOUCHPOINTS & BUSINESS OPPORTUNITIES FROM MEETING TEXT
  Future<void> _extractAndCreateFromMeeting(String transcript, String aiSummary) async {
    try {
      // Combine transcript and AI summary for better extraction
      final combinedText = '$transcript\n\n$aiSummary';
      final today = DateFormat('yyyy-MM-DD').format(DateTime.now());
      
      debugPrint('🎯 Extracting Touchpoints and Business Opportunities from Minutes of Meeting...');
      
      final response = await http.post(
        Uri.parse('http://localhost:8000/extract_minutes_of_meeting'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'client_id': widget.clientId,
          'moments_of_meeting_text': combinedText,
          'today_date': today,
        }),
      );
      
      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final touchpointsCount = (result['touchpoints_to_create'] as List).length;
        final ebusCount = (result['ebus_to_create'] as List).length;
        
        debugPrint('✅ Auto-created $touchpointsCount touchpoints and $ebusCount business opportunities!');
        
        if (mounted && (touchpointsCount > 0 || ebusCount > 0)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✨ Auto-created $touchpointsCount meeting(s) and $ebusCount business opportunity!'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } else {
        debugPrint('⚠️ Extraction endpoint returned ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('⚠️ Could not auto-extract: $e');
      // Silent fail - don't interrupt user experience
    }
  }
  
  Future<void> _processWithAI() async {
    if (_isProcessing || _voiceTranscript.isEmpty) return;
    
    setState(() {
      _isProcessing = true;
      _rawTranscript = _voiceTranscript; // Store raw transcript
      // Keep the raw transcript in the summary field (the input field)
      _summaryController.text = _voiceTranscript;
    });
    
    try {
      debugPrint('MeetingsScreen: Starting AI summarization...');
      final aiSummary = await _summaryService.generateSummary(_voiceTranscript);
      
      if (mounted) {
        setState(() {
          _isProcessing = false;
          // Put AI summary in the AI summary field
          _aiSummaryController.text = aiSummary.isNotEmpty ? aiSummary : _voiceTranscript;
        });
      }
    } catch (e) {
      debugPrint('MeetingsScreen: Error in AI summarization: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
          // Fallback to processed summary
          final processedSummary = _processVoiceToSummary(_voiceTranscript);
          _aiSummaryController.text = processedSummary.isNotEmpty 
              ? processedSummary 
              : _voiceTranscript;
        });
      }
    }
  }

  void _showModeSelectionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Title
            const Text(
              'Select Input Mode',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            // Text Mode Option
            InkWell(
              onTap: () {
                Navigator.pop(context);
                _selectedDate = DateTime.now();
                _selectedTime = TimeOfDay.now();
                _inputMode = 'text';
                _summaryController.clear();
                _notesController.clear();
                _voiceTranscript = '';
                _showAddMeetingDialog();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3), width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B35).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.edit_note,
                        color: Color(0xFFFF6B35),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Text Mode',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Type your meeting summary',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Voice Mode Option
            InkWell(
              onTap: () {
                Navigator.pop(context);
                _selectedDate = DateTime.now();
                _selectedTime = TimeOfDay.now();
                _inputMode = 'voice';
                _summaryController.clear();
                _notesController.clear();
                _voiceTranscript = '';
                _isRecording = false;
                
                _showAddMeetingDialog();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3748).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2D3748).withOpacity(0.3), width: 1.5),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D3748).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.mic,
                        color: Color(0xFF2D3748),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Voice Mode',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Speak your meeting summary',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showAddMeetingDialog() {
    showDialog(
      context: context,
      builder: (context) => _buildMeetingDialog(),
    );
  }

  void _showEditMeetingDialog(Meeting meeting) async {
    // Navigate to beautiful diary-style edit screen
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MomDiaryEditScreen(
          meeting: meeting,
          clientId: widget.clientId,
        ),
      ),
    );
    
    // Refresh the list if meeting was saved
    if (result == true) {
      ref.invalidate(clientMeetingsProvider(widget.clientId));
    }
  }

  Widget _buildMeetingDialog({Meeting? meeting}) {
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text(meeting == null ? 'Add Moment of Meeting' : 'Edit Moment of Meeting'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date picker
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => _selectedDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _selectedDate != null
                            ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                            : 'Select date',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Time picker
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime ?? TimeOfDay.now(),
                        builder: (BuildContext context, Widget? child) {
                          return MediaQuery(
                            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setDialogState(() => _selectedTime = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      child: Text(
                        _selectedTime != null
                            ? _selectedTime!.format(context)
                            : 'Select time',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Mode indicator (read-only, shows current mode)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _inputMode == 'voice' 
                          ? const Color(0xFF2D3748).withOpacity(0.1)
                          : const Color(0xFFFFF8F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _inputMode == 'voice' 
                            ? const Color(0xFF2D3748).withOpacity(0.3)
                            : const Color(0xFFFF6B35).withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _inputMode == 'voice' ? Icons.mic : Icons.edit_note,
                          color: _inputMode == 'voice' 
                              ? const Color(0xFF2D3748)
                              : const Color(0xFFFF6B35),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            meeting == null
                                ? (_inputMode == 'voice' ? 'Voice Mode - Speak now' : 'Text Mode - Type your meeting notes')
                                : (_inputMode == 'voice' ? 'Voice Mode - Editing transcript' : 'Text Mode - Editing meeting notes'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _inputMode == 'voice' 
                                  ? const Color(0xFF2D3748)
                                  : const Color(0xFFFF6B35),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Summary field
                  if (_inputMode == 'voice' && meeting == null) ...[
                    // Voice mode (new entry) - show record button and transcript container
                    if (!_isRecording) ...[
                      // Record button to start recording
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            // Start recording immediately
                            setDialogState(() {
                              // Clear and prepare
                              _voiceTranscript = '';
                              _summaryController.clear();
                            });
                            
                            // Start recording (this will update state via streams)
                            await _startRecordingSafe();
                            
                            // Force UI update
                            setDialogState(() {});
                          },
                          icon: const Icon(Icons.mic, color: Colors.white),
                          label: const Text(
                            'Start Recording',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2D3748),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    // Live Visual Indicator and Transcript Container
                    Container(
                      constraints: const BoxConstraints(minHeight: 180, maxHeight: 250),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isRecording ? Colors.red.withOpacity(0.5) : Colors.grey[300]!,
                          width: _isRecording ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header with live indicator
                          Row(
                            children: [
                              // Animated pulsing microphone icon
                              _pulseAnimation != null
                                  ? AnimatedBuilder(
                                      animation: _pulseAnimation!,
                                      builder: (context, child) {
                                        return Transform.scale(
                                          scale: _isRecording ? _pulseAnimation!.value : 1.0,
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: _isRecording 
                                                  ? Colors.red.withOpacity(0.2)
                                                  : Colors.grey[200],
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              _isRecording ? Icons.mic : Icons.mic_none,
                                              color: _isRecording ? Colors.red : Colors.grey[600],
                                              size: 24,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _isRecording 
                                            ? Colors.red.withOpacity(0.2)
                                            : Colors.grey[200],
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        _isRecording ? Icons.mic : Icons.mic_none,
                                        color: _isRecording ? Colors.red : Colors.grey[600],
                                        size: 24,
                                      ),
                                    ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isRecording 
                                          ? '🔴 LIVE - Recording...' 
                                          : 'Voice transcript',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: _isRecording ? Colors.red : Colors.grey[700],
                                      ),
                                    ),
                                    if (_isRecording) ...[
                                      const SizedBox(height: 4),
                                      // Waveform visual indicator
                                      _waveformAnimation != null
                                          ? AnimatedBuilder(
                                              animation: _waveformAnimation!,
                                              builder: (context, child) {
                                                return Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: List.generate(5, (index) {
                                                    final delay = (index * 0.2);
                                                    final offset = (_waveformAnimation!.value + delay) % 1.0;
                                                    final height = 4 + (8 * (0.5 + 0.5 * (offset < 0.5 ? offset * 2 : 2 - offset * 2)));
                                                    return Container(
                                                      margin: const EdgeInsets.only(right: 3),
                                                      width: 3,
                                                      height: height,
                                                      decoration: BoxDecoration(
                                                        color: Colors.red.withOpacity(0.7),
                                                        borderRadius: BorderRadius.circular(2),
                                                      ),
                                                    );
                                                  }),
                                                );
                                              },
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: List.generate(5, (index) {
                                                return Container(
                                                  margin: const EdgeInsets.only(right: 3),
                                                  width: 3,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: Colors.red.withOpacity(0.7),
                                                    borderRadius: BorderRadius.circular(2),
                                                  ),
                                                );
                                              }),
                                            ),
                                    ],
                                  ],
                                ),
                              ),
                              if (_isRecording)
                                IconButton(
                                  icon: const Icon(Icons.stop_circle, color: Colors.red, size: 28),
                                  onPressed: () {
                                    _stopVoiceRecording();
                                    setDialogState(() {});
                                  },
                                  tooltip: 'Stop recording',
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Real-time transcript display
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: _isProcessing
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 40,
                                            height: 40,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            '🤖 Processing... Generating AI summary',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700],
                                              fontStyle: FontStyle.italic,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : _summaryController.text.isNotEmpty
                                      ? SingleChildScrollView(
                                          reverse: false,
                                          child: Text(
                                            _summaryController.text,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              height: 1.5,
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        )
                                      : _isRecording
                                          ? Center(
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: 40,
                                                    height: 40,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 3,
                                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Text(
                                                    '🎤 Listening... Speak now',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey[600],
                                                      fontStyle: FontStyle.italic,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : Center(
                                              child: Text(
                                                'Tap "Start Recording" to begin',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[500],
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isRecording) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Microphone is active. Speak clearly - your words are being transcribed in real-time. Important parts will be extracted as summary.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ] else ...[
                    // Text mode - editable text field (for both new and edit)
                    // First field: Raw MOM input/transcript
                    TextFormField(
                      controller: _summaryController,
                      decoration: InputDecoration(
                        labelText: meeting != null && _inputMode == 'voice' 
                            ? 'Your Meeting Transcript *'
                            : 'Your Meeting Notes *',
                        border: const OutlineInputBorder(),
                        hintText: meeting != null && _inputMode == 'voice'
                            ? 'Edit your voice transcript'
                            : 'Type your meeting notes here',
                        prefixIcon: Icon(
                          _inputMode == 'voice' ? Icons.mic : Icons.edit_note,
                          color: _inputMode == 'voice' 
                              ? const Color(0xFF2D3748)
                              : const Color(0xFFFF6B35),
                        ),
                      ),
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your MOM notes';
                        }
                        return null;
                      },
                      inputFormatters: _inputMode == 'text' ? [UppercaseTextFormatter()] : null,
                    ),
                    const SizedBox(height: 20),
                    // Second field: AI-generated summary (read-only)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_awesome, color: Colors.orange, size: 20),
                                const SizedBox(width: 8),
                                const Text(
                                  'AI Generated Summary',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                            // Generate Summary button (ALWAYS VISIBLE, changes color based on text)
                            ElevatedButton.icon(
                              onPressed: (_isProcessing || _summaryController.text.trim().isEmpty) 
                                  ? null 
                                  : () async {
                                print('DEBUG: Generate Summary clicked, text length: ${_summaryController.text.length}');
                                if (_summaryController.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Please enter some text first to generate summary.')),
                                  );
                                  return;
                                }
                                
                                setState(() {
                                  _isProcessing = true;
                                });
                                
                                try {
                                  // Use uppercase transcript for summary generation
                                  final transcript = _summaryController.text.trim().toUpperCase();
                                  final aiSummary = await _summaryService.generateSummary(transcript);
                                  if (mounted) {
                                    setState(() {
                                      _isProcessing = false;
                                      _aiSummaryController.text = aiSummary.isNotEmpty 
                                          ? aiSummary 
                                          : transcript;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('✨ Summary generated successfully!'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    setState(() {
                                      _isProcessing = false;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error generating summary: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: _isProcessing 
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Icon(Icons.auto_awesome, size: 16),
                              label: Text(_isProcessing ? 'Generating...' : 'Generate Summary'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: (_summaryController.text.trim().isEmpty || _isRecording) 
                                    ? Colors.grey[400]
                                    : Colors.orange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 100),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.05),
                            border: Border.all(color: Colors.orange.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _isProcessing
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const CircularProgressIndicator(color: Colors.orange),
                                      const SizedBox(height: 8),
                                      Text(
                                        '🤖 Generating AI summary...',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : _aiSummaryController.text.isEmpty
                                  ? Text(
                                      _inputMode == 'text'
                                          ? 'Type your meeting notes above, then click "Generate Summary" to create a perfect AI summary'
                                          : 'Speak your meeting notes, then click "Generate Summary" to create a perfect AI summary',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      child: Text(
                                        _aiSummaryController.text,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          height: 1.5,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Additional Notes',
                      border: OutlineInputBorder(),
                      hintText: 'Any additional notes (optional)',
                    ),
                    maxLines: 3,
                    inputFormatters: [
                      UppercaseTextFormatter(),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  if (_selectedDate == null || _selectedTime == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select both date and time')),
                    );
                    return;
                  }

                  final dateTime = DateTime(
                    _selectedDate!.year,
                    _selectedDate!.month,
                    _selectedDate!.day,
                    _selectedTime!.hour,
                    _selectedTime!.minute,
                  );

                  try {
                    // Stop voice recording if active
                    if (_isRecording) {
                      await _stopVoiceRecording();
                    }

                    // Process summary based on mode
                    // ALL TEXT MUST BE UPPERCASE per requirements
                    String finalSummary = _summaryController.text.trim().toUpperCase();
                    String? rawTranscript;
                    int? recordingDuration;
                    
                    if (_inputMode == 'voice') {
                      // Stop recording if still active
                      if (_isRecording) {
                        await _stopVoiceRecording();
                      }
                      
                      // Store raw transcript (already uppercase from service) and duration
                      rawTranscript = _rawTranscript.isNotEmpty 
                          ? _rawTranscript.toUpperCase().trim()
                          : (_voiceTranscript.isNotEmpty ? _voiceTranscript.toUpperCase().trim() : null);
                      recordingDuration = _getRecordingDuration();
                      
                      // Use transcript as summary if available (already uppercase)
                      finalSummary = _summaryController.text.isNotEmpty 
                          ? _summaryController.text.trim().toUpperCase()
                          : (rawTranscript ?? '');
                    } else {
                      // Process text input - convert to UPPERCASE
                      finalSummary = _summaryController.text.trim().toUpperCase();
                    }
                    
                    if (finalSummary.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a MOM summary')),
                      );
                      return;
                    }
                    
                    if (meeting == null) {
                      await ref.read(addMeetingProvider(
                        Meeting(
                          id: '', // Will be generated by backend
                          clientId: widget.clientId,
                          summary: finalSummary,
                          date: dateTime,
                          createdAt: DateTime.now(),
                          notes: _notesController.text.trim().isEmpty
                              ? null
                              : _notesController.text.trim(),
                          sourceType: _inputMode,
                          rawTranscript: rawTranscript,
                          recordingDuration: recordingDuration,
                          updatedAt: DateTime.now(),
                        ),
                      ).future);
                    } else {
                      // When editing, preserve the original sourceType
                      await ref.read(updateMeetingProvider(
                        meeting.copyWith(
                          summary: finalSummary,
                          date: dateTime,
                          notes: _notesController.text.trim().isEmpty
                              ? null
                              : _notesController.text.trim(),
                          sourceType: meeting.sourceType, // Preserve original source type
                          rawTranscript: rawTranscript ?? meeting.rawTranscript,
                          recordingDuration: recordingDuration ?? meeting.recordingDuration,
                          updatedAt: DateTime.now(),
                        ),
                      ).future);
                    }
                    
                    // Invalidate to refresh the list
                    ref.invalidate(clientMeetingsProvider(widget.clientId));

                    // 🎯 AUTOMATICALLY EXTRACT AND CREATE TOUCHPOINTS & BUSINESS OPPORTUNITIES
                    _extractAndCreateFromMeeting(finalSummary, _aiSummaryController.text);

                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(meeting == null
                              ? 'Moment of Meeting added successfully! 🎉'
                              : 'Moment of Meeting updated successfully!'),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                }
              },
              child: Text(meeting == null ? 'Add' : 'Update'),
            ),
          ],
        );
      },
    );
  }

  String _formatDateHeader(DateTime date) {
    final day = date.day;
    final month = DateFormat('MMMM').format(date);
    final suffix = _getDaySuffix(day);
    return '$day$suffix of $month';
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  void _showDeleteConfirmation(BuildContext context, Meeting meeting) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text('Delete MOM'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete this MOM?\n\n'
          'It will be moved to the Recycle Bin and can be restored later.',
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteMeeting(meeting);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMeeting(Meeting meeting) async {
    try {
      await ref.read(deleteMeetingProvider((
        clientId: widget.clientId,
        meetingId: meeting.id,
      )).future);

      // Invalidate to refresh the list
      ref.invalidate(clientMeetingsProvider(widget.clientId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('MOM moved to Recycle Bin'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting MOM: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meetingsAsync = ref.watch(clientMeetingsProvider(widget.clientId));

    return Scaffold(
      backgroundColor: Colors.grey[50], // Light grey background for better contrast
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MOMENTS OF MEETING HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B35),
                  const Color(0xFFFF8C42),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF6B35).withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event_note,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Minutes of Meeting',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Voice notes & meeting summaries',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // MEETINGS LIST
          Expanded(
            child: meetingsAsync.when(
              data: (meetings) {
                if (meetings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.meeting_room, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No Minutes of Meeting recorded yet',
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your first meeting moment to start tracking',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  );
                }

                // Group meetings by date
                final groupedMeetings = <String, List<Meeting>>{};
                for (final meeting in meetings) {
                  final dateKey = DateFormat('yyyy-MM-dd').format(meeting.date);
                  groupedMeetings.putIfAbsent(dateKey, () => []).add(meeting);
                }

                // Sort dates in descending order (newest first)
                final sortedDates = groupedMeetings.keys.toList()
                  ..sort((a, b) => b.compareTo(a));

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final dateKey = sortedDates[index];
                    final dateMeetings = groupedMeetings[dateKey]!;
                    final date = DateTime.parse(dateKey);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date header
                        Padding(
                          padding: EdgeInsets.only(bottom: 12, top: index > 0 ? 24 : 0),
                          child: Text(
                            _formatDateHeader(date),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFF6B35),
                            ),
                          ),
                        ),
                        // Horizontal scrollable cards for this date
                        SizedBox(
                          height: 70, // Compact - only date/time
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: dateMeetings.length,
                            itemBuilder: (context, cardIndex) {
                              final meeting = dateMeetings[cardIndex];
                              final isVoice = meeting.sourceType == 'voice';
                              // Better color distinction for cards
                              final cardColor = isVoice 
                                  ? const Color(0xFF2D3748) // Dark gray/blue for voice
                                  : const Color(0xFFFFF8F5); // Light peach/orange tint for text
                              final textColor = isVoice ? Colors.white : Colors.black87;
                              final accentColor = isVoice 
                                  ? const Color(0xFF4A5568) // Lighter dark for accents
                                  : const Color(0xFFFF6B35);
                              
                              return Container(
                                width: 160, // Compact width
                                margin: const EdgeInsets.only(right: 12),
                                child: Card(
                                  elevation: isVoice ? 4 : 2,
                                  color: cardColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                      color: isVoice 
                                          ? Colors.grey[800]!.withOpacity(0.3)
                                          : Colors.grey[300]!,
                                      width: 1.5,
                                    ),
                                  ),
                                  shadowColor: Colors.black.withOpacity(0.15),
                                  child: InkWell(
                                    onTap: () => _showEditMeetingDialog(meeting),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Left: Voice icon + Date
                                          Expanded(
                                            child: Row(
                                              children: [
                                                if (isVoice) ...[
                                                  Icon(Icons.mic, size: 16, color: Colors.white70),
                                                  const SizedBox(width: 6),
                                                ] else ...[
                                                  Icon(Icons.edit_note, size: 16, color: accentColor),
                                                  const SizedBox(width: 6),
                                                ],
                                                Flexible(
                                                  child: Text(
                                                    DateFormat('dd MMM').format(meeting.date),
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w600,
                                                      color: textColor,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          // Right: Time
                                          Text(
                                            DateFormat('hh:mm a').format(meeting.date),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                              color: isVoice ? Colors.white60 : Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Error loading MOM: $error'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showModeSelectionSheet,
        backgroundColor: const Color(0xFFFF6B35),
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Add Moment of Meeting',
      ),
    );
  }
}
