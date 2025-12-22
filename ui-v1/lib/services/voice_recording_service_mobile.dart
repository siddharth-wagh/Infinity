import 'dart:typed_data';

/// Mobile-specific implementation (placeholder)
class VoiceRecordingServicePlatform {
  bool _isRecording = false;

  bool get isRecording => _isRecording;

  Future<void> startRecording() async {
    throw UnimplementedError('Voice recording not yet implemented for mobile platforms');
  }

  Future<void> stopRecording() async {
    _isRecording = false;
  }

  Future<Uint8List?> getRecordedAudio() async {
    return null;
  }

  void dispose() {
    _isRecording = false;
  }
}






















