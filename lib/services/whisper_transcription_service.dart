import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Offline Whisper transcription service using local Whisper API
/// Uses the existing Python backend with Whisper (works offline if model is downloaded)
class WhisperTranscriptionService {
  bool _isInitialized = false;
  final String _baseUrl;

  WhisperTranscriptionService({String? baseUrl}) 
      : _baseUrl = baseUrl ?? 'http://localhost:8000';

  bool get isInitialized => _isInitialized;

  /// Initialize the transcription service
  /// Note: This uses the local backend which should have Whisper model loaded
  Future<void> init() async {
    if (_isInitialized) {
      debugPrint('WhisperTranscriptionService: Already initialized');
      return;
    }

    try {
      debugPrint('WhisperTranscriptionService: Initializing (using local backend)...');
      debugPrint('WhisperTranscriptionService: Backend URL: $_baseUrl');
      
      // Test connection to local backend
      try {
        debugPrint('WhisperTranscriptionService: Testing backend connection...');
        final response = await http.get(
          Uri.parse('$_baseUrl/health'),
        ).timeout(const Duration(seconds: 5));
        
        if (response.statusCode == 200) {
          debugPrint('WhisperTranscriptionService: ✅ Local backend is running (status: ${response.statusCode})');
          debugPrint('WhisperTranscriptionService: Backend response: ${response.body}');
        } else {
          debugPrint('WhisperTranscriptionService: ⚠️ Backend returned status: ${response.statusCode}');
        }
      } catch (e) {
        debugPrint('WhisperTranscriptionService: ⚠️ Local backend not available: $e');
        debugPrint('WhisperTranscriptionService: Make sure the Python backend is running (python main.py)');
        debugPrint('WhisperTranscriptionService: Will still try to use /transcribe_audio endpoint');
      }

      _isInitialized = true;
      debugPrint('WhisperTranscriptionService: ✅ Initialized successfully');
    } catch (e) {
      debugPrint('WhisperTranscriptionService: ❌ Error initializing: $e');
      _isInitialized = false;
      // Don't throw - allow fallback to existing backend
    }
  }

  /// Transcribe audio file to text using local Whisper backend
  Future<String> transcribe(String filePath) async {
    try {
      debugPrint('WhisperTranscriptionService: transcribe() called with filePath: $filePath');
      
      final audioFile = File(filePath);
      if (!await audioFile.exists()) {
        debugPrint('WhisperTranscriptionService: ❌ Audio file not found: $filePath');
        throw Exception('Audio file not found: $filePath');
      }

      // Read audio file
      final audioBytes = await audioFile.readAsBytes();
      debugPrint('WhisperTranscriptionService: Audio file size: ${audioBytes.length} bytes (${audioBytes.length ~/ 1024} KB)');
      
      if (audioBytes.isEmpty) {
        debugPrint('WhisperTranscriptionService: ⚠️ Audio file is empty!');
        return '';
      }

      // Send to local backend for transcription
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/transcribe_audio'),
      );

      request.files.add(http.MultipartFile.fromBytes(
        'audio',
        audioBytes,
        filename: 'audio.wav',
      ));

      final response = await request.send().timeout(const Duration(seconds: 60));
      
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final json = jsonDecode(responseBody) as Map<String, dynamic>;
        final transcript = json['transcript'] as String? ?? '';
        
        debugPrint('WhisperTranscriptionService: ✅ Transcription complete: "${transcript.substring(0, transcript.length > 100 ? 100 : transcript.length)}..."');
        return transcript.trim();
      } else {
        final errorBody = await response.stream.bytesToString();
        debugPrint('WhisperTranscriptionService: ❌ Transcription failed: ${response.statusCode} - $errorBody');
        
        // Try to parse error message from response
        String errorMessage = 'Transcription failed: ${response.statusCode}';
        try {
          final errorJson = jsonDecode(errorBody) as Map<String, dynamic>;
          final errorDetail = errorJson['error'] as String? ?? errorJson['detail'] as String?;
          if (errorDetail != null) {
            errorMessage = 'Transcription error: $errorDetail';
          }
        } catch (_) {
          // If error body isn't JSON, use the raw body
          if (errorBody.isNotEmpty && errorBody.length < 200) {
            errorMessage = 'Transcription error: $errorBody';
          }
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('WhisperTranscriptionService: ❌ Error transcribing: $e');
      
      // Provide user-friendly error message
      final errorMsg = e.toString();
      if (errorMsg.contains('refused') || errorMsg.contains('Connection refused') || errorMsg.contains('SocketException')) {
        throw Exception('Python backend is not running. Please start it with: python main.py (or uvicorn main:app --reload)');
      } else if (errorMsg.contains('timeout') || errorMsg.contains('TimeoutException')) {
        throw Exception('Transcription timeout. The backend may be slow or unresponsive.');
      } else if (errorMsg.contains('500') || errorMsg.contains('Transcription failed: 500')) {
        // Extract the actual error message from the exception
        if (errorMsg.contains('Transcription error:')) {
          rethrow; // Already has detailed message
        } else {
          throw Exception('Backend error (500). Check backend logs. Possible issues: OpenAI API key not configured, API error, or file format issue.');
        }
      } else {
        rethrow;
      }
    }
  }

  /// Dispose resources
  void dispose() {
    _isInitialized = false;
  }
}

