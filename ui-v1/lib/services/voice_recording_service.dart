import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config.dart';

// Conditional import for web
import 'voice_recording_service_web.dart' if (dart.library.io) 'voice_recording_service_mobile.dart' as platform;

/// Service for handling voice recording and transcription
class VoiceRecordingService {
  static final VoiceRecordingService _instance = VoiceRecordingService._internal();
  factory VoiceRecordingService() => _instance;
  VoiceRecordingService._internal();

  final platform.VoiceRecordingServicePlatform _platform = platform.VoiceRecordingServicePlatform();
  List<int>? _recordedAudioBytes;

  /// Check if recording is supported
  bool get isSupported => kIsWeb;

  /// Check if currently recording
  bool get isRecording => _platform.isRecording;

  /// Start recording audio
  Future<void> startRecording() async {
    if (!isSupported) {
      throw Exception('Voice recording is only supported on web');
    }

    await _platform.startRecording();
  }

  /// Stop recording audio
  Future<void> stopRecording() async {
    await _platform.stopRecording();
    final audioData = await _platform.getRecordedAudio();
    _recordedAudioBytes = audioData?.toList();
  }

  /// Get recorded audio bytes
  List<int>? getRecordedAudio() {
    return _recordedAudioBytes;
  }

  /// Upload audio to Supabase and get transcription
  Future<String> transcribeAudio(List<int> audioBytes) async {
    try {
      // Get current user
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Generate filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = '${userId}_$timestamp.wav';

      // Upload to Supabase storage
      final fileBytes = Uint8List.fromList(audioBytes);
      final storagePath = 'voice_tasks/$filename';
      
      await supabase.storage.from('voice_tasks').uploadBinary(
        storagePath,
        fileBytes,
        fileOptions: const FileOptions(
          contentType: 'audio/wav',
          upsert: false,
        ),
      );

      // Get public URL
      final publicUrl = supabase.storage.from('voice_tasks').getPublicUrl(storagePath);

      // Call transcription API - use Supabase functions URL pattern
      final apiUrl = '${AppConfig.supabaseUrl}/functions/v1/voice/transcribe_task';
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${supabase.auth.currentSession?.accessToken}',
        },
        body: jsonEncode({
          'audio_url': publicUrl,
          'filename': filename,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return data['transcript'] as String;
        } else {
          throw Exception(data['error'] ?? 'Transcription failed');
        }
      } else {
        throw Exception('API request failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to transcribe audio: $e');
    }
  }

  /// Clean up resources
  void dispose() {
    _platform.dispose();
    _recordedAudioBytes = null;
  }
}

