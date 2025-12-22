import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'moment_voice_pipeline.dart';

/// Windows-compatible voice service using offline Whisper (whisper.cpp)
/// 100% FREE, works offline, no API costs
class WindowsVoiceService {
  static final WindowsVoiceService _instance = WindowsVoiceService._internal();
  factory WindowsVoiceService() => _instance;
  WindowsVoiceService._internal();

  final MomentVoicePipeline _pipeline = MomentVoicePipeline();
  bool _isInitialized = false;
  String _lastTranscript = '';
  StreamSubscription<String>? _transcriptSubscription;
  StreamSubscription<String>? _statusSubscription;

  // Getters for streams (delegate to pipeline)
  Stream<String> get transcriptStream => _pipeline.transcriptStream;
  Stream<bool> get recordingStream => _pipeline.recordingStream;
  Stream<String> get errorStream => _pipeline.errorStream;
  Stream<void> get autoStopStream => _pipeline.autoStopStream;
  Stream<String> get statusStream => _pipeline.statusStream;

  bool get isInitialized => _isInitialized;
  bool get isRecording => _pipeline.isRecording;
  String get partialTranscript => _lastTranscript;
  String get lastWords => _lastTranscript;

  /// Initialize the recording service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      debugPrint('WindowsVoiceService: Initializing offline Whisper pipeline...');
      
      // Check microphone permission
      final permission = await Permission.microphone.request();
      if (permission != PermissionStatus.granted) {
        debugPrint('WindowsVoiceService: Microphone permission denied');
        return false;
      }

      // Initialize the pipeline (loads Whisper model)
      await _pipeline.init();

      // Listen to transcript updates
      _transcriptSubscription?.cancel();
      _transcriptSubscription = _pipeline.transcriptStream.listen((transcript) {
        // Ensure transcript is always UPPERCASE
        _lastTranscript = transcript.toUpperCase().trim();
        debugPrint('WindowsVoiceService: Transcript updated (UPPERCASE): "${_lastTranscript.substring(0, _lastTranscript.length > 50 ? 50 : _lastTranscript.length)}..."');
      });

      // Listen to status updates
      _statusSubscription?.cancel();
      _statusSubscription = _pipeline.statusStream.listen((status) {
        debugPrint('WindowsVoiceService: Status: $status');
      });

      _isInitialized = true;
      debugPrint('WindowsVoiceService: ✅ Initialized successfully (offline mode)');
      return true;
    } catch (e) {
      debugPrint('WindowsVoiceService: ❌ Error initializing: $e');
      return false;
    }
  }

  /// Start recording with auto-stop on silence
  Future<void> startRecording({bool enableAutoStop = true}) async {
    debugPrint('WindowsVoiceService: startRecording called with enableAutoStop=$enableAutoStop');
    debugPrint('WindowsVoiceService: Current state - initialized: $_isInitialized, recording: ${_pipeline.isRecording}');
    
    if (!_isInitialized) {
      debugPrint('WindowsVoiceService: Not initialized, attempting to initialize...');
      final initialized = await initialize();
      if (!initialized) {
        debugPrint('WindowsVoiceService: ❌ Failed to initialize');
        return;
      }
    }

    if (_pipeline.isRecording) {
      debugPrint('WindowsVoiceService: Already recording');
      return;
    }

    try {
      // Ensure internal streams are ready after any previous dispose
      _pipeline.ensureControllersAlive();
      debugPrint('WindowsVoiceService: Starting recording (offline Whisper)...');
      debugPrint('WindowsVoiceService: Pipeline state - initialized: ${_pipeline.isInitialized}, recording: ${_pipeline.isRecording}');
      _lastTranscript = '';
      await _pipeline.startRecording(enableAutoStop: enableAutoStop);
      debugPrint('WindowsVoiceService: ✅ Recording started');
      debugPrint('WindowsVoiceService: Pipeline recording state after start: ${_pipeline.isRecording}');
    } catch (e, stackTrace) {
      debugPrint('WindowsVoiceService: ❌ Error starting recording: $e');
      debugPrint('WindowsVoiceService: Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Stop recording and get final transcription
  Future<String> stopRecording() async {
    if (!_pipeline.isRecording) {
      debugPrint('WindowsVoiceService: Not currently recording');
      return ''; // Return empty string instead of old transcript
    }

    try {
      debugPrint('WindowsVoiceService: Stopping recording and transcribing...');
      // Clear old transcript before getting new one
      _lastTranscript = '';
      final rawTranscript = await _pipeline.stopRecording();
      
      // Convert to UPPERCASE as per requirements
      final transcript = rawTranscript.toUpperCase().trim();
      
      if (transcript.isNotEmpty) {
        _lastTranscript = transcript;
        debugPrint('WindowsVoiceService: ✅ Final transcript (UPPERCASE): "${transcript.substring(0, transcript.length > 100 ? 100 : transcript.length)}..."');
      } else {
        debugPrint('WindowsVoiceService: ⚠️ Empty transcript');
        _lastTranscript = ''; // Ensure it's cleared
      }

      return transcript;
    } catch (e) {
      debugPrint('WindowsVoiceService: ❌ Error stopping recording: $e');
      _lastTranscript = ''; // Clear on error to prevent showing old transcript
      return ''; // Return empty string instead of old transcript
    }
  }

  /// Get recording duration
  int getRecordingDuration() {
    return _pipeline.getRecordingDuration();
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    try {
      await _pipeline.cancelRecording();
      _lastTranscript = '';
      debugPrint('WindowsVoiceService: Recording cancelled');
    } catch (e) {
      debugPrint('WindowsVoiceService: Error cancelling recording: $e');
    }
  }

  /// Dispose of resources
  void dispose() {
    _transcriptSubscription?.cancel();
    _statusSubscription?.cancel();
    _pipeline.dispose();
  }
}
