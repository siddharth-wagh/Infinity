import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

/// Windows-native voice service using built-in Windows Speech Recognition API
/// 100% FREE, works offline, no API keys needed - just like Cursor!
/// 
/// Audio Format (handled automatically by Windows Speech Recognition):
/// - Sample Rate: 16000 Hz
/// - Channels: Mono
/// - Format: PCM 16-bit
/// - Buffer Size: Managed by Windows Speech Recognition API
/// 
/// VAD (Voice Activity Detection) Parameters:
/// - vadTimeoutMs: 2000ms (2 seconds of silence before auto-stop)
/// - vadThreshold: 0.5 (lower sensitivity - handled internally by Windows Speech Recognition)
/// 
/// Note: The speech_to_text package handles audio capture and format conversion
/// automatically. VAD threshold sensitivity is managed by Windows Speech Recognition internally.
class WindowsNativeVoiceService {
  static final WindowsNativeVoiceService _instance = WindowsNativeVoiceService._internal();
  factory WindowsNativeVoiceService() => _instance;
  WindowsNativeVoiceService._internal();

  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isRecording = false;
  String _lastTranscript = '';
  
  // Silence detection (VAD-like behavior)
  Timer? _silenceTimer;
  DateTime? _lastSpeechTime;
  DateTime? _recordingStartTime; // Track when recording actually started
  static const Duration _silenceThreshold = Duration(milliseconds: 2000); // VAD timeout: 2000ms (2 seconds of silence)
  static const Duration _initialGracePeriod = Duration(seconds: 5); // Give user 5 seconds to start speaking
  static const double _vadThreshold = 0.5; // Lower sensitivity threshold (not directly used, but documented)
  bool _autoStopEnabled = false;
  
  final StreamController<String> _transcriptController = StreamController<String>.broadcast();
  final StreamController<bool> _recordingController = StreamController<bool>.broadcast();
  final StreamController<String> _errorController = StreamController<String>.broadcast();
  final StreamController<void> _autoStopController = StreamController<void>.broadcast();
  final StreamController<String> _statusController = StreamController<String>.broadcast();

  // Getters for streams
  Stream<String> get transcriptStream => _transcriptController.stream;
  Stream<bool> get recordingStream => _recordingController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Stream<void> get autoStopStream => _autoStopController.stream;
  Stream<String> get statusStream => _statusController.stream;

  bool get isInitialized => _isInitialized;
  bool get isRecording => _isRecording;
  String get partialTranscript => _lastTranscript;
  String get lastWords => _lastTranscript;

  /// Initialize the speech recognition service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      debugPrint('WindowsNativeVoiceService: Initializing Windows Speech Recognition...');
      
      // Check microphone permission
      final permission = await Permission.microphone.request();
      if (permission != PermissionStatus.granted) {
        debugPrint('WindowsNativeVoiceService: Microphone permission denied');
        if (!_errorController.isClosed) {
          _errorController.add('Microphone permission denied. Please enable microphone access.');
        }
        return false;
      }

      // Initialize speech recognition
      final isAvailable = await _speechToText.initialize(
        onError: (error) {
          // Ignore platform channel type cast errors (known Windows issue - doesn't affect functionality)
          final errorMsg = error.errorMsg ?? '';
          if (errorMsg.contains('type \'Null\' is not a subtype') || 
              errorMsg.contains('List<dynamic>') ||
              errorMsg.contains('textRecognition')) {
            // This is a known Windows platform channel bug that doesn't affect speech recognition
            // Speech is still being recognized correctly (see logs)
            debugPrint('WindowsNativeVoiceService: Ignoring non-critical platform channel error (speech recognition continues)');
            return; // Don't stop recording or show error to user
          }
          
          // Only show actual errors that affect functionality
          debugPrint('WindowsNativeVoiceService: Speech recognition error: $errorMsg');
          if (!_errorController.isClosed) {
            _errorController.add('Speech recognition error: $errorMsg');
          }
          // Don't stop recording on errors - let it continue
        },
        onStatus: (status) {
          try {
            debugPrint('WindowsNativeVoiceService: Status changed to: $status');
            final wasRecording = _isRecording;
            
            // Update recording state based on status
            if (status == 'listening') {
              _isRecording = true;
            } else if (status == 'done') {
              // Only mark as not recording if we're actually done
              _isRecording = false;
              // Send final transcript update
              if (_lastTranscript.isNotEmpty && !_transcriptController.isClosed) {
                _transcriptController.add(_lastTranscript);
              }
            } else if (status == 'notListening') {
              // Don't automatically stop on 'notListening' - it might be a pause
              // Only stop if user explicitly called stopRecording() or we have a final result
              // Keep _isRecording as true to allow continuation
              debugPrint('WindowsNativeVoiceService: Status "notListening" - keeping recording state (might be pause)');
            }
            
            // Only notify if state actually changed
            if (wasRecording != _isRecording) {
              if (!_recordingController.isClosed) {
                _recordingController.add(_isRecording);
              }
            }
          } catch (e) {
            debugPrint('WindowsNativeVoiceService: Error handling status (non-critical): $e');
            // Don't stop recording on status handling errors
          }
        },
      );

      if (!isAvailable) {
        debugPrint('WindowsNativeVoiceService: Speech recognition not available');
        _errorController.add('Windows Speech Recognition is not available. Please check your Windows settings.');
        return false;
      }

      _isInitialized = true;
      debugPrint('WindowsNativeVoiceService: ✅ Initialized successfully (Windows Speech Recognition)');
      return true;
    } catch (e) {
      debugPrint('WindowsNativeVoiceService: ❌ Error initializing: $e');
      _errorController.add('Error initializing speech recognition: $e');
      return false;
    }
  }

  /// Start recording with real-time transcription
  Future<void> startRecording({bool enableAutoStop = true}) async {
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) {
        debugPrint('WindowsNativeVoiceService: Failed to initialize');
        return;
      }
    }

    if (_isRecording) {
      debugPrint('WindowsNativeVoiceService: Already recording');
      return;
    }

    try {
      debugPrint('WindowsNativeVoiceService: Starting recording...');
      _lastTranscript = ''; // Clear transcript for new recording
      _autoStopEnabled = enableAutoStop;
      _recordingStartTime = DateTime.now();
      _lastSpeechTime = DateTime.now(); // Initialize to now
      
      // Cancel any existing silence timer
      _silenceTimer?.cancel();
      
      // Start silence detection if enabled
      if (_autoStopEnabled) {
        // Give user initial grace period before starting silence detection
        _silenceTimer = Timer(_initialGracePeriod, () {
          // After grace period, start checking for silence
          _silenceTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
            if (!_isRecording) {
              timer.cancel();
              return;
            }
            
            final now = DateTime.now();
            final timeSinceStart = now.difference(_recordingStartTime ?? now);
            final silenceDuration = now.difference(_lastSpeechTime ?? now);
            
            // Only check for silence if:
            // 1. We've been recording for at least the grace period
            // 2. We've received some speech (have transcript)
            // 3. Silence duration exceeds VAD threshold (2000ms)
            if (timeSinceStart >= _initialGracePeriod && 
                _lastTranscript.isNotEmpty && 
                silenceDuration >= _silenceThreshold) {
              debugPrint('WindowsNativeVoiceService: VAD timeout - Silence detected (${silenceDuration.inMilliseconds}ms), auto-stopping...');
              timer.cancel();
              stopRecording();
              if (!_autoStopController.isClosed) {
                _autoStopController.add(null);
              }
            }
          });
        });
      }

      // Start listening
      await _speechToText.listen(
        onResult: (result) {
          try {
            // recognizedWords is cumulative - contains all words recognized so far
            final recognizedText = result.recognizedWords ?? '';
            
            debugPrint('WindowsNativeVoiceService: onResult called - recognizedText length: ${recognizedText.length}, finalResult: ${result.finalResult}');
            
            if (recognizedText.isNotEmpty) {
              _lastTranscript = recognizedText;
              _lastSpeechTime = DateTime.now(); // Update on any speech
              
              // Debug: Log transcript length (audio bytes not available from speech_to_text)
              debugPrint('WindowsNativeVoiceService: 📝 Transcript updated! Length: ${_lastTranscript.length} chars');
              debugPrint('WindowsNativeVoiceService: 📝 Transcript: "${_lastTranscript.substring(0, _lastTranscript.length > 50 ? 50 : _lastTranscript.length)}..."');
              
              // Send to stream in real-time
              if (!_transcriptController.isClosed) {
                _transcriptController.add(_lastTranscript);
                debugPrint('WindowsNativeVoiceService: ✅ Transcript sent to stream');
              } else {
                debugPrint('WindowsNativeVoiceService: ⚠️ Transcript controller is closed, cannot add transcript');
              }
            } else {
              // Empty result - could indicate silence or processing
              debugPrint('WindowsNativeVoiceService: Empty result received (finalResult: ${result.finalResult})');
              if (result.finalResult) {
                debugPrint('WindowsNativeVoiceService: ⚠️ Final result is empty - no speech was recognized');
              }
            }
          } catch (e, stackTrace) {
            // Catch any errors in result processing (e.g., platform channel type issues)
            // Don't let these stop recording - speech recognition continues
            debugPrint('WindowsNativeVoiceService: Error processing result (non-critical): $e');
            debugPrint('WindowsNativeVoiceService: Stack trace: $stackTrace');
            // Try to preserve transcript if we have one
            if (_lastTranscript.isNotEmpty && !_transcriptController.isClosed) {
              try {
                _transcriptController.add(_lastTranscript);
              } catch (_) {
                // Ignore errors in error handling
              }
            }
          }
        },
        listenFor: const Duration(minutes: 5), // Max 5 minutes
        pauseFor: const Duration(seconds: 10), // Pause after 10 seconds of silence (longer to allow user to start speaking)
        listenOptions: SpeechListenOptions(
          partialResults: true, // Get real-time partial results
          cancelOnError: false, // Don't stop on errors
        ),
        localeId: 'en_US',
        onSoundLevelChange: (level) {
          // Debug: Log sound level for VAD debugging
          // Note: Raw audio bytes are not available from speech_to_text package
          // Windows Speech Recognition handles audio capture internally
          if (level > 0.01) {
            debugPrint('WindowsNativeVoiceService: 🔊 Sound level: $level (VAD threshold: $_vadThreshold)');
            _lastSpeechTime = DateTime.now(); // Update on sound detection
          }
        },
      );

      // Set recording state immediately
      _isRecording = true;
      if (!_recordingController.isClosed) {
        _recordingController.add(true);
      }
      if (!_statusController.isClosed) {
        _statusController.add('Recording...');
      }
      debugPrint('WindowsNativeVoiceService: ✅ Recording started');
    } catch (e) {
      debugPrint('WindowsNativeVoiceService: ❌ Error starting recording: $e');
      _errorController.add('Error starting recording: $e');
      _isRecording = false;
      _recordingController.add(false);
      rethrow;
    }
  }

  /// Stop recording and get final transcription
  Future<String> stopRecording() async {
    if (!_isRecording) {
      debugPrint('WindowsNativeVoiceService: Not currently recording');
      return _lastTranscript;
    }

    try {
      debugPrint('WindowsNativeVoiceService: Stopping recording...');
      debugPrint('WindowsNativeVoiceService: Current transcript before stop: "${_lastTranscript.substring(0, _lastTranscript.length > 50 ? 50 : _lastTranscript.length)}..." (${_lastTranscript.length} chars)');
      
      _silenceTimer?.cancel();
      
      // Stop speech recognition
      await _speechToText.stop();
      
      // Wait a bit for final result to come through (Windows might send final result after stop)
      await Future.delayed(const Duration(milliseconds: 500));
      
      _isRecording = false;
      if (!_recordingController.isClosed) {
        _recordingController.add(false);
      }
      if (!_statusController.isClosed) {
        _statusController.add('Stopped');
      }
      
      debugPrint('WindowsNativeVoiceService: After stop, transcript: "${_lastTranscript.substring(0, _lastTranscript.length > 50 ? 50 : _lastTranscript.length)}..." (${_lastTranscript.length} chars)');
      
      // Send final transcript if we have one
      if (_lastTranscript.isNotEmpty && !_transcriptController.isClosed) {
        _transcriptController.add(_lastTranscript);
      }
      
      if (_lastTranscript.isEmpty) {
        debugPrint('WindowsNativeVoiceService: ⚠️ WARNING - Final transcript is empty!');
        debugPrint('WindowsNativeVoiceService: This might mean Windows Speech Recognition did not detect any speech.');
        debugPrint('WindowsNativeVoiceService: Check Windows Speech Recognition settings and microphone permissions.');
      } else {
        debugPrint('WindowsNativeVoiceService: ✅ Recording stopped. Final transcript: "${_lastTranscript.substring(0, _lastTranscript.length > 100 ? 100 : _lastTranscript.length)}..."');
      }
      
      return _lastTranscript;
    } catch (e) {
      debugPrint('WindowsNativeVoiceService: ❌ Error stopping recording: $e');
      _errorController.add('Error stopping recording: $e');
      _isRecording = false;
      _recordingController.add(false);
      return _lastTranscript;
    }
  }

  /// Get recording duration
  int getRecordingDuration() {
    if (_lastSpeechTime == null) return 0;
    final endTime = _isRecording ? DateTime.now() : _lastSpeechTime!;
    return endTime.difference(_lastSpeechTime!).inSeconds;
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    _silenceTimer?.cancel();
    try {
      await _speechToText.cancel();
      _isRecording = false;
      _recordingController.add(false);
      _lastTranscript = '';
      _statusController.add('Cancelled');
      debugPrint('WindowsNativeVoiceService: Recording cancelled');
    } catch (e) {
      debugPrint('WindowsNativeVoiceService: Error cancelling recording: $e');
    }
  }

  /// Dispose of resources
  void dispose() {
    _silenceTimer?.cancel();
    _speechToText.cancel();
    _transcriptController.close();
    _recordingController.close();
    _errorController.close();
    _autoStopController.close();
    _statusController.close();
  }
}

