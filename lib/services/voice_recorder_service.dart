import 'dart:io';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

/// Windows-compatible audio recording service using record package
class VoiceRecorderService {
  final _recorder = Record();
  String? _filePath;
  bool _isRecording = false;
  DateTime? _recordingStartTime;

  bool get isRecording => _isRecording;
  String? get currentFilePath => _filePath;
  DateTime? get recordingStartTime => _recordingStartTime;

  /// Start recording audio
  Future<String> startRecording() async {
    debugPrint('VoiceRecorderService: startRecording() called');
    
    if (_isRecording) {
      debugPrint('VoiceRecorderService: Already recording');
      return _filePath!;
    }

    try {
      // Check if recording is available
      final hasPermission = await _recorder.hasPermission();
      debugPrint('VoiceRecorderService: Has microphone permission: $hasPermission');
      
      if (!hasPermission) {
        debugPrint('VoiceRecorderService: ❌ No microphone permission!');
        throw Exception('Microphone permission denied');
      }
      
      final dir = await getTemporaryDirectory();
      debugPrint('VoiceRecorderService: Temp directory: ${dir.path}');
      
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _filePath = '${dir.path}/meeting_note_$timestamp.wav';

      debugPrint('VoiceRecorderService: Starting recording to: $_filePath');
      debugPrint('VoiceRecorderService: Audio settings: WAV, 16kHz, Mono');

      await _recorder.start(
        path: _filePath!,
        encoder: AudioEncoder.wav,
        samplingRate: 16000,
        numChannels: 1,
      );

      _isRecording = true;
      _recordingStartTime = DateTime.now();
      debugPrint('VoiceRecorderService: ✅ Recording started successfully');
      debugPrint('VoiceRecorderService: Recording state: $_isRecording');
      return _filePath!;
    } catch (e, stackTrace) {
      debugPrint('VoiceRecorderService: ❌ Error starting recording: $e');
      debugPrint('VoiceRecorderService: Stack trace: $stackTrace');
      _isRecording = false;
      rethrow;
    }
  }

  /// Stop recording and return the file path
  Future<String> stopRecording() async {
    debugPrint('VoiceRecorderService: stopRecording() called');
    
    if (!_isRecording) {
      debugPrint('VoiceRecorderService: Not currently recording');
      return _filePath ?? '';
    }

    try {
      debugPrint('VoiceRecorderService: Stopping recording...');
      final path = await _recorder.stop();
      _isRecording = false;
      
      debugPrint('VoiceRecorderService: Recorder returned path: $path');
      debugPrint('VoiceRecorderService: Stored path: $_filePath');
      
      // Use returned path or fallback to stored path
      final finalPath = path ?? _filePath;
      
      if (finalPath != null) {
        final file = File(finalPath);
        if (await file.exists()) {
          final fileSize = await file.length();
          debugPrint('VoiceRecorderService: ✅ Recording stopped. File exists: $finalPath');
          debugPrint('VoiceRecorderService: File size: $fileSize bytes (${fileSize ~/ 1024} KB)');
          
          if (fileSize == 0) {
            debugPrint('VoiceRecorderService: ⚠️ WARNING: Audio file is empty!');
          }
          
          return finalPath;
        } else {
          debugPrint('VoiceRecorderService: ❌ Recording stopped but file not found at: $finalPath');
          return '';
        }
      } else {
        debugPrint('VoiceRecorderService: ❌ No file path available');
        return '';
      }
    } catch (e, stackTrace) {
      debugPrint('VoiceRecorderService: ❌ Error stopping recording: $e');
      debugPrint('VoiceRecorderService: Stack trace: $stackTrace');
      _isRecording = false;
      rethrow;
    }
  }

  /// Cancel recording without saving
  Future<void> cancelRecording() async {
    if (!_isRecording) return;

    try {
      await _recorder.stop();
      _isRecording = false;
      
      // Clean up file if it exists
      if (_filePath != null && File(_filePath!).existsSync()) {
        await File(_filePath!).delete();
        debugPrint('VoiceRecorderService: Recording cancelled and file deleted');
      }
      _filePath = null;
      _recordingStartTime = null;
    } catch (e) {
      debugPrint('VoiceRecorderService: Error cancelling recording: $e');
    }
  }

  /// Get recording duration in seconds
  int getRecordingDuration() {
    if (_recordingStartTime == null) return 0;
    final endTime = _isRecording ? DateTime.now() : _recordingStartTime!;
    return endTime.difference(_recordingStartTime!).inSeconds;
  }

  /// Dispose resources
  void dispose() {
    if (_isRecording) {
      _recorder.stop();
    }
  }
}

