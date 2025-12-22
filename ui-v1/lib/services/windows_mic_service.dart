import 'package:record/record.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Simple and reliable Windows microphone capture service
/// Uses record package with WASAPI for Windows audio capture
class WindowsMicService {
  final Record _recorder = Record();
  bool _isRecording = false;
  String? _currentRecordingPath;

  bool get isRecording => _isRecording;
  String? get currentRecordingPath => _currentRecordingPath;

  /// Start recording to a file
  Future<void> start() async {
    if (_isRecording) {
      debugPrint('WindowsMicService: Already recording');
      return;
    }

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        debugPrint('WindowsMicService: ❌ No microphone permission');
        throw Exception('Microphone permission denied');
      }

      // Generate file path in temp directory
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      _currentRecordingPath = '${tempDir.path}/recording_$timestamp.wav';

      await _recorder.start(
        path: _currentRecordingPath!,
        encoder: AudioEncoder.wav,
        bitRate: 128000,
        samplingRate: 16000, // Best for speech recognition
      );

      _isRecording = true;
      debugPrint('WindowsMicService: 🎤 Recording started: $_currentRecordingPath');
    } catch (e) {
      debugPrint('WindowsMicService: ❌ Error starting recording: $e');
      _isRecording = false;
      rethrow;
    }
  }

  /// Stop recording and return the file path
  Future<String?> stop() async {
    if (!_isRecording) {
      debugPrint('WindowsMicService: Not currently recording');
      return null;
    }

    try {
      final path = await _recorder.stop();
      _isRecording = false;
      
      // Use returned path or fallback to stored path
      final finalPath = path ?? _currentRecordingPath;
      
      if (finalPath != null && File(finalPath).existsSync()) {
        debugPrint('WindowsMicService: 🎙 Recording stopped: $finalPath');
        debugPrint('WindowsMicService: Audio file size: ${File(finalPath).lengthSync() ~/ 1024} KB');
        return finalPath;
      } else {
        debugPrint('WindowsMicService: ⚠️ Recording stopped but file not found');
        return null;
      }
    } catch (e) {
      debugPrint('WindowsMicService: ❌ Error stopping recording: $e');
      _isRecording = false;
      return _currentRecordingPath;
    }
  }

  /// Start streaming audio data (PCM16 format)
  /// Note: Version 4.4.0 doesn't support startStream - use start() to record to file instead
  Stream<Uint8List> startStream() {
    debugPrint('WindowsMicService: ⚠️ startStream not supported in record 4.4.0');
    debugPrint('WindowsMicService: Use start() method to record to file instead');
    return const Stream.empty();
  }

  /// Cancel current recording
  Future<void> cancel() async {
    if (!_isRecording) return;

    try {
      await _recorder.stop();
      _isRecording = false;
      _currentRecordingPath = null;
      debugPrint('WindowsMicService: Recording cancelled');
    } catch (e) {
      debugPrint('WindowsMicService: Error cancelling recording: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    if (_isRecording) {
      _recorder.stop();
    }
    _recorder.dispose();
  }
}

