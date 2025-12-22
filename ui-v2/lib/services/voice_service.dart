import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;
  String _lastWords = '';
  
  // Silence detection
  Timer? _silenceTimer;
  DateTime? _lastSpeechTime;
  static const Duration _silenceThreshold = Duration(seconds: 2); // Auto-stop after 2 seconds of silence
  bool _autoStopEnabled = false;
  
  final StreamController<String> _transcriptController = StreamController<String>.broadcast();
  final StreamController<bool> _listeningController = StreamController<bool>.broadcast();
  final StreamController<String> _errorController = StreamController<String>.broadcast();
  final StreamController<String> _localeController = StreamController<String>.broadcast();
  final StreamController<void> _autoStopController = StreamController<void>.broadcast();
  
  String _currentLocale = 'en_US';

  // Getters for streams
  Stream<String> get transcriptStream => _transcriptController.stream;
  Stream<bool> get listeningStream => _listeningController.stream;
  Stream<String> get errorStream => _errorController.stream;
  Stream<String> get localeStream => _localeController.stream;
  Stream<void> get autoStopStream => _autoStopController.stream;

  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get lastWords => _lastWords;
  String get currentLocale => _currentLocale;

  /// Initialize the speech recognition service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      debugPrint('VoiceService: Starting initialization...');
      
      // Check if speech recognition is available
      final isAvailable = await _speechToText.initialize(
        onError: (error) {
          // Ignore platform channel type cast errors that don't affect functionality
          final errorMsg = error.errorMsg ?? '';
          if (errorMsg.contains('type \'Null\' is not a subtype') || 
              errorMsg.contains('List<dynamic>')) {
            // This is a known Windows platform channel issue that doesn't affect functionality
            debugPrint('VoiceService: Ignoring platform channel type cast error (non-critical)');
            return;
          }
          
          debugPrint('VoiceService: Speech recognition error: $errorMsg');
          _errorController.add('Speech recognition error: $errorMsg');
          _isListening = false;
          _listeningController.add(false);
        },
        onStatus: (status) {
          debugPrint('VoiceService: Status changed to: $status');
          // Only consider "listening" as truly listening, everything else is not listening
          final wasListening = _isListening;
          _isListening = status == 'listening';
          
          // Update listening state if it changed
          if (wasListening != _isListening) {
            _listeningController.add(_isListening);
          }
          
          // If status is "done", it means speech recognition has completely finished
          // This is more reliable than "notListening" which can fire prematurely
          if (status == 'done') {
            debugPrint('VoiceService: Speech recognition done, final text: $_lastWords');
            // Send final transcript update
            if (_lastWords.isNotEmpty && !_transcriptController.isClosed) {
              _transcriptController.add(_lastWords);
            }
          }
        },
      );

      if (!isAvailable) {
        _errorController.add('Speech recognition not available on this device');
        debugPrint('VoiceService: Speech recognition not available');
        return false;
      }

      // Request microphone permission
      debugPrint('VoiceService: Requesting microphone permission...');
      final permission = await Permission.microphone.request();
      debugPrint('VoiceService: Microphone permission status: $permission');
      
      if (permission != PermissionStatus.granted) {
        _errorController.add('Microphone permission denied. Please enable microphone access in your browser settings.');
        debugPrint('VoiceService: Microphone permission denied');
        return false;
      }

      _isInitialized = true;
      debugPrint('VoiceService: Speech recognition initialized successfully');
      return true;
    } catch (e) {
      debugPrint('VoiceService: Error initializing voice service: $e');
      _errorController.add('Error initializing voice service: $e');
      return false;
    }
  }

  /// Start listening for voice input
  /// [enableAutoStop] - If true, automatically stops recording after 2 seconds of silence
  Future<void> startListening({String? preferredLocale, bool enableAutoStop = false}) async {
    debugPrint('VoiceService: Starting to listen... (autoStop: $enableAutoStop)');
    
    // Reset transcript when starting fresh
    _lastWords = '';
    _autoStopEnabled = enableAutoStop;
    _lastSpeechTime = DateTime.now(); // Initialize to now so silence detection starts immediately
    
    // Cancel any existing silence timer
    _silenceTimer?.cancel();
    _silenceTimer = null;
    
    // Start silence detection timer immediately if auto-stop is enabled
    // Give more time initially (5 seconds) to allow user to start speaking
    if (_autoStopEnabled) {
      debugPrint('VoiceService: Starting initial silence timer (5 seconds grace period)');
      _silenceTimer = Timer(const Duration(seconds: 5), () {
        if (_isListening && _lastWords.isEmpty) {
          debugPrint('VoiceService: No speech detected in initial 5 seconds, auto-stopping...');
          _errorController.add('No speech detected. Please check your microphone and Windows Speech Recognition settings.');
          _autoStopController.add(null);
          stopListening();
        }
      });
    }
    
    // Update current locale if provided
    if (preferredLocale != null) {
      _currentLocale = preferredLocale;
      _localeController.add(_currentLocale);
    }
    
    if (!_isInitialized) {
      debugPrint('VoiceService: Not initialized, initializing now...');
      final initialized = await initialize();
      if (!initialized) {
        debugPrint('VoiceService: Failed to initialize, cannot start listening');
        return;
      }
    }

    if (_isListening) {
      debugPrint('VoiceService: Already listening, ignoring request');
      return;
    }

    try {
      debugPrint('VoiceService: Starting speech recognition...');
      debugPrint('VoiceService: Locale: $_currentLocale, Partial Results: true');
      await _speechToText.listen(
        onResult: (result) {
          try {
            // recognizedWords is ALREADY CUMULATIVE - it contains all words recognized so far
            // On Windows with partialResults: true, it updates in real-time with cumulative text
            final recognizedText = result.recognizedWords;
            debugPrint('VoiceService: onResult called - recognizedWords: "$recognizedText", finalResult: ${result.finalResult}');
            
            // Update immediately - recognizedWords is cumulative, so we can use it directly
            // ALWAYS update transcript stream for ANY result (partial or final)
            if (recognizedText != null && recognizedText.isNotEmpty) {
              _lastWords = recognizedText;
              _lastSpeechTime = DateTime.now(); // Update last speech time
              
              debugPrint('VoiceService: ✅ Speech captured - Text: "$recognizedText" (${recognizedText.length} chars), Final: ${result.finalResult}');
              
              // Update transcript stream IMMEDIATELY for real-time display
              // recognizedWords is cumulative, so it already has all words
              if (!_transcriptController.isClosed) {
                _transcriptController.add(_lastWords);
                debugPrint('VoiceService: ✅ Transcript sent to stream: "$_lastWords"');
              }
              
              // Reset silence timer if auto-stop is enabled
              // Cancel existing timer and start a new one
              if (_autoStopEnabled) {
                _silenceTimer?.cancel();
                _silenceTimer = Timer(_silenceThreshold, () {
                  // Timer fires after silence threshold - check if we're still listening
                  if (_isListening && _lastSpeechTime != null) {
                    final now = DateTime.now();
                    final silenceDuration = now.difference(_lastSpeechTime!);
                    debugPrint('VoiceService: Silence timer fired. Duration: ${silenceDuration.inMilliseconds}ms');
                    if (silenceDuration >= _silenceThreshold) {
                      debugPrint('VoiceService: Silence detected (${silenceDuration.inMilliseconds}ms), auto-stopping...');
                      _autoStopController.add(null);
                      stopListening();
                    }
                  }
                });
              }
            } else if (result.finalResult && _lastWords.isNotEmpty) {
              // Final result with empty text but we have previous words - send update
              if (!_transcriptController.isClosed) {
                _transcriptController.add(_lastWords);
              }
            }
          } catch (e, stackTrace) {
            // Catch any errors in result processing (e.g., platform channel type issues)
            debugPrint('VoiceService: Error processing speech result: $e');
            debugPrint('VoiceService: Stack trace: $stackTrace');
            // Try to preserve any text we have
            if (_lastWords.isNotEmpty && !_transcriptController.isClosed) {
              try {
                scheduleMicrotask(() {
                  if (!_transcriptController.isClosed) {
                    _transcriptController.add(_lastWords);
                  }
                });
              } catch (_) {
                // Ignore errors in error handling
              }
            }
          }
        },
        listenFor: const Duration(minutes: 5), // Extended for longer MOM recordings
        pauseFor: const Duration(seconds: 2), // Shorter pause for better real-time detection with auto-stop
        partialResults: true, // CRITICAL: Enable partial results for real-time word-by-word display
        localeId: _currentLocale,
        cancelOnError: false, // Don't cancel on errors
        onSoundLevelChange: (level) {
          debugPrint('VoiceService: 🔊 Sound level: $level');
          // Update last speech time on sound level changes (indicates active speech)
          if (_autoStopEnabled && level > 0.01 && _isListening) {
            _lastSpeechTime = DateTime.now();
            debugPrint('VoiceService: Sound detected, resetting silence timer');
            // Reset silence timer
            _silenceTimer?.cancel();
            _silenceTimer = Timer(_silenceThreshold, () {
              if (_isListening && _lastSpeechTime != null) {
                final silenceDuration = DateTime.now().difference(_lastSpeechTime!);
                if (silenceDuration >= _silenceThreshold) {
                  debugPrint('VoiceService: Silence detected via sound level (${silenceDuration.inMilliseconds}ms), auto-stopping...');
                  _autoStopController.add(null);
                  stopListening();
                }
              }
            });
          }
        },
      );
      debugPrint('VoiceService: Successfully started listening');
    } catch (e) {
      debugPrint('VoiceService: Error starting voice recognition: $e');
      _errorController.add('Error starting voice recognition: $e');
    }
  }

  /// Stop listening for voice input
  Future<void> stopListening() async {
    debugPrint('VoiceService: 🛑 Stopping listening... Current transcript in memory: "$_lastWords"');
    
    // Cancel silence timer
    _silenceTimer?.cancel();
    _silenceTimer = null;
    _autoStopEnabled = false;
    
    if (!_isListening) {
      debugPrint('VoiceService: Not currently listening, ignoring stop request');
      return;
    }

    try {
      // Capture the transcript BEFORE stopping (in case stop() clears it)
      final transcriptBeforeStop = _lastWords;
      debugPrint('VoiceService: 📝 Transcript captured before stop: "$transcriptBeforeStop"');
      
      await _speechToText.stop();
      
      // Restore transcript if it was cleared
      if (transcriptBeforeStop.isNotEmpty && _lastWords.isEmpty) {
        _lastWords = transcriptBeforeStop;
        debugPrint('VoiceService: ✅ Transcript restored after stop');
      }
      
      // Send final transcript update if we have any text
      if (_lastWords.isNotEmpty && !_transcriptController.isClosed) {
        _transcriptController.add(_lastWords);
        debugPrint('VoiceService: ✅ Final transcript sent to stream: "$_lastWords"');
      } else {
        debugPrint('VoiceService: ⚠️ No transcript to send (lastWords is empty)');
      }
      
      _isListening = false;
      _listeningController.add(false);
      debugPrint('VoiceService: Successfully stopped listening. Final transcript length: ${_lastWords.length} chars');
    } catch (e) {
      debugPrint('VoiceService: Error stopping voice recognition: $e');
      _errorController.add('Error stopping voice recognition: $e');
    }
  }

  /// Cancel current listening session
  Future<void> cancelListening() async {
    try {
      await _speechToText.cancel();
      _isListening = false;
      _listeningController.add(false);
      _lastWords = '';
    } catch (e) {
      _errorController.add('Error canceling voice recognition: $e');
    }
  }

  /// Check if speech recognition is available on the device
  Future<bool> isAvailable() async {
    if (!_isInitialized) {
      await initialize();
    }
    final available = _speechToText.isAvailable;
    debugPrint('VoiceService: Speech recognition available: $available');
    return available;
  }

  /// Check microphone permission status
  Future<bool> hasMicrophonePermission() async {
    final permission = await Permission.microphone.status;
    debugPrint('VoiceService: Microphone permission status: $permission');
    return permission == PermissionStatus.granted;
  }

  /// Get detailed status information
  Future<Map<String, dynamic>> getStatus() async {
    return {
      'isInitialized': _isInitialized,
      'isListening': _isListening,
      'isAvailable': await isAvailable(),
      'hasPermission': await hasMicrophonePermission(),
      'lastWords': _lastWords,
    };
  }

  /// Get available locales for speech recognition
  Future<List<LocaleName>> getAvailableLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _speechToText.locales();
  }

  /// Switch language for speech recognition
  Future<void> switchLanguage(String newLocale) async {
    debugPrint('VoiceService: Switching language to: $newLocale');
    _currentLocale = newLocale;
    _localeController.add(_currentLocale);
    
    // If currently listening, restart with new locale
    if (_isListening) {
      await stopListening();
      await Future.delayed(const Duration(milliseconds: 100));
      await startListening(preferredLocale: newLocale);
    }
  }

  /// Detect language from text input
  String detectLanguageFromText(String text) {
    // Simple language detection based on character patterns
    final hindiPattern = RegExp(r'[\u0900-\u097F]');
    final englishPattern = RegExp(r'[a-zA-Z]');
    
    final hindiMatches = hindiPattern.allMatches(text).length;
    final englishMatches = englishPattern.allMatches(text).length;
    
    if (hindiMatches > englishMatches) {
      return 'hi_IN';
    } else {
      return 'en_US';
    }
  }

  /// Get supported locales
  List<String> getSupportedLocales() {
    return ['en_US', 'hi_IN'];
  }

  /// Check if locale is supported
  bool isLocaleSupported(String locale) {
    return getSupportedLocales().contains(locale);
  }

  /// Dispose of resources
  void dispose() {
    _silenceTimer?.cancel();
    _transcriptController.close();
    _listeningController.close();
    _errorController.close();
    _localeController.close();
    _autoStopController.close();
  }
}

class VoiceLocale {
  final String localeId;
  final String name;
  
  VoiceLocale({required this.localeId, required this.name});
}
