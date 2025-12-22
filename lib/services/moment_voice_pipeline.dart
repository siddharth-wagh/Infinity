import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'voice_recorder_service.dart';
import 'whisper_transcription_service.dart';

/// Unified pipeline for recording voice and transcribing to text
/// Handles recording → silence detection → transcription flow
class MomentVoicePipeline {
  final VoiceRecorderService recorder = VoiceRecorderService();
  final WhisperTranscriptionService whisper = WhisperTranscriptionService();
  
  bool _isInitialized = false;
  Timer? _silenceDetectionTimer;
  DateTime? _lastAudioActivity;
  static const Duration _silenceThreshold = Duration(seconds: 3); // Auto-stop after 3 seconds of silence
  static const Duration _maxRecordingDuration = Duration(minutes: 10); // Max 10 minutes

  StreamController<String>? _transcriptController;
  StreamController<bool>? _recordingController;
  StreamController<String>? _errorController;
  StreamController<void>? _autoStopController;
  StreamController<String>? _statusController;

  void _initControllers() {
    _transcriptController = StreamController<String>.broadcast();
    _recordingController = StreamController<bool>.broadcast();
    _errorController = StreamController<String>.broadcast();
    _autoStopController = StreamController<void>.broadcast();
    _statusController = StreamController<String>.broadcast();
  }

  /// Ensure controllers exist and are not closed
  void ensureControllersAlive() {
    // Initialize if null
    if (_transcriptController == null ||
        _recordingController == null ||
        _errorController == null ||
        _autoStopController == null ||
        _statusController == null) {
      _initControllers();
      return;
    }

    // Recreate any that have been closed
    if (_transcriptController!.isClosed ||
        _recordingController!.isClosed ||
        _errorController!.isClosed ||
        _autoStopController!.isClosed ||
        _statusController!.isClosed) {
      _initControllers();
    }
  }

  // Helper to add to a controller safely
  void _safeAdd<T>(StreamController<T>? controller, T data) {
    if (controller == null || controller.isClosed) {
      ensureControllersAlive();
    }
    controller!.add(data);
  }

  // Getters for streams
  Stream<String> get transcriptStream => _transcriptController!.stream;
  Stream<bool> get recordingStream => _recordingController!.stream;
  Stream<String> get errorStream => _errorController!.stream;
  Stream<void> get autoStopStream => _autoStopController!.stream;
  Stream<String> get statusStream => _statusController!.stream;

  bool get isInitialized => _isInitialized;
  bool get isRecording => recorder.isRecording;

  /// Initialize the pipeline (load Whisper model)
  Future<void> init() async {
    if (_isInitialized) {
      debugPrint('MomentVoicePipeline: Already initialized');
      return;
    }

    try {
      debugPrint('MomentVoicePipeline: Initializing...');
      ensureControllersAlive();
      await whisper.init();
      _isInitialized = true;
      debugPrint('MomentVoicePipeline: ✅ Initialized successfully');
    } catch (e) {
      debugPrint('MomentVoicePipeline: ❌ Initialization failed: $e');
      _safeAdd<String>(_errorController, 'Failed to initialize voice pipeline: $e');
      rethrow;
    }
  }

  /// Start recording with auto-stop on silence
  Future<void> startRecording({bool enableAutoStop = true}) async {
    debugPrint('MomentVoicePipeline: startRecording called with enableAutoStop=$enableAutoStop');
    debugPrint('MomentVoicePipeline: Current state - initialized: $_isInitialized, recording: ${recorder.isRecording}');
    
    if (!_isInitialized) {
      debugPrint('MomentVoicePipeline: Not initialized, initializing...');
      await init();
    }

    if (recorder.isRecording) {
      debugPrint('MomentVoicePipeline: Already recording');
      return;
    }

    try {
      debugPrint('MomentVoicePipeline: Ensuring controllers are alive...');
      ensureControllersAlive();
      
      // Clear any previous transcript when starting a new recording
      // This ensures we don't show old transcripts from previous recordings
      _safeAdd<String>(_transcriptController, '');
      
      _safeAdd<String>(_statusController, 'Starting recording...');
      debugPrint('MomentVoicePipeline: Calling recorder.startRecording()...');
      final filePath = await recorder.startRecording();
      debugPrint('MomentVoicePipeline: Recording started at: $filePath');
      _safeAdd<bool>(_recordingController, true);
      _lastAudioActivity = DateTime.now();

      debugPrint('MomentVoicePipeline: ✅ Recording started: $filePath');

      // Start silence detection if enabled
      if (enableAutoStop) {
        _startSilenceDetection();
      }

      // Safety: Max recording duration
      Timer(_maxRecordingDuration, () {
        if (recorder.isRecording) {
          debugPrint('MomentVoicePipeline: Max duration reached, stopping...');
          stopRecording();
        }
      });
    } catch (e) {
      debugPrint('MomentVoicePipeline: ❌ Error starting recording: $e');
      _safeAdd<String>(_errorController, 'Failed to start recording: $e');
      _safeAdd<bool>(_recordingController, false);
      rethrow;
    }
  }

  /// Start silence detection timer
  void _startSilenceDetection() {
    _silenceDetectionTimer?.cancel();
    _silenceDetectionTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!recorder.isRecording) {
        timer.cancel();
        return;
      }

      final now = DateTime.now();
      final silenceDuration = now.difference(_lastAudioActivity ?? now);

      if (silenceDuration >= _silenceThreshold) {
        debugPrint('MomentVoicePipeline: Silence detected (${silenceDuration.inSeconds}s), auto-stopping...');
        timer.cancel();
        stopRecording();
        _safeAdd<void>(_autoStopController, null);
      }
    });
  }

  /// Update last audio activity (call this when audio is detected)
  void updateAudioActivity() {
    _lastAudioActivity = DateTime.now();
  }

  /// Stop recording and transcribe
  Future<String> stopRecording() async {
    if (!recorder.isRecording) {
      debugPrint('MomentVoicePipeline: Not currently recording');
      return '';
    }

    try {
      _silenceDetectionTimer?.cancel();
      _safeAdd<bool>(_recordingController, false);
      _safeAdd<String>(_statusController, 'Stopping recording...');

      final filePath = await recorder.stopRecording();
      
      if (filePath.isEmpty || !File(filePath).existsSync()) {
        throw Exception('Recording file not found');
      }

      debugPrint('MomentVoicePipeline: Recording stopped. File size: ${File(filePath).lengthSync()} bytes');
      _safeAdd<String>(_statusController, 'Transcribing audio...');

      // Transcribe using Whisper
      final rawTranscript = await whisper.transcribe(filePath);
      
      // Convert to UPPERCASE as per requirements
      final transcript = rawTranscript.toUpperCase().trim();
      
      if (transcript.isNotEmpty) {
        _safeAdd<String>(_transcriptController, transcript);
        debugPrint('MomentVoicePipeline: ✅ Transcription complete (UPPERCASE): "${transcript.substring(0, transcript.length > 50 ? 50 : transcript.length)}..."');
      } else {
        debugPrint('MomentVoicePipeline: ⚠️ Empty transcription result');
      }

      // Clean up temporary file
      try {
        await File(filePath).delete();
        debugPrint('MomentVoicePipeline: Temporary file deleted');
      } catch (e) {
        debugPrint('MomentVoicePipeline: Error deleting temp file: $e');
      }

      _safeAdd<String>(_statusController, 'Complete');
      return transcript;
    } catch (e) {
      debugPrint('MomentVoicePipeline: ❌ Error stopping/transcribing: $e');
      _safeAdd<String>(_errorController, 'Failed to process recording: $e');
      _safeAdd<bool>(_recordingController, false);
      _safeAdd<String>(_statusController, 'Error');
      rethrow;
    }
  }

  /// Cancel recording without transcribing
  Future<void> cancelRecording() async {
    _silenceDetectionTimer?.cancel();
    await recorder.cancelRecording();
    _safeAdd<bool>(_recordingController, false);
    _safeAdd<String>(_statusController, 'Cancelled');
  }

  /// Get recording duration
  int getRecordingDuration() {
    return recorder.getRecordingDuration();
  }

  /// Dispose all resources
  void dispose() {
    _silenceDetectionTimer?.cancel();
    recorder.dispose();
    whisper.dispose();
    if (_transcriptController != null && !_transcriptController!.isClosed) {
      _transcriptController!.close();
    }
    if (_recordingController != null && !_recordingController!.isClosed) {
      _recordingController!.close();
    }
    if (_errorController != null && !_errorController!.isClosed) {
      _errorController!.close();
    }
    if (_autoStopController != null && !_autoStopController!.isClosed) {
      _autoStopController!.close();
    }
    if (_statusController != null && !_statusController!.isClosed) {
      _statusController!.close();
    }

    _transcriptController = null;
    _recordingController = null;
    _errorController = null;
    _autoStopController = null;
    _statusController = null;
  }
}

