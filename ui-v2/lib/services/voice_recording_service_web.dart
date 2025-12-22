import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:async';

/// Web-specific implementation of voice recording
class VoiceRecordingServicePlatform {
  html.MediaRecorder? _mediaRecorder;
  html.MediaStream? _mediaStream;
  bool _isRecording = false;
  Uint8List? _recordedAudioBytes;
  final List<html.Blob> _audioChunks = [];
  Completer<Uint8List>? _stopCompleter;

  bool get isRecording => _isRecording;

  Future<void> startRecording() async {
    try {
      // Request microphone permission
      _mediaStream = await html.window.navigator.mediaDevices!.getUserMedia({
        'audio': true,
      });

      // Create MediaRecorder
      final options = {
        'mimeType': 'audio/webm',
      };

      _mediaRecorder = html.MediaRecorder(_mediaStream!, options);
      _audioChunks.clear();
      _recordedAudioBytes = null;

      // Handle data available event using stream
      _mediaRecorder!.addEventListener('dataavailable', (html.Event event) {
        // Access data property using JS interop
        final data = (event as dynamic).data;
        if (data != null && data is html.Blob) {
          _audioChunks.add(data);
        }
      });

      // Handle stop event - convert blob to bytes
      _mediaRecorder!.addEventListener('stop', (html.Event event) async {
        if (_audioChunks.isEmpty) {
          _stopCompleter?.completeError('No audio recorded');
          return;
        }

        // Combine all chunks into a single blob
        final combinedBlob = html.Blob(_audioChunks);
        
        // Convert blob to bytes using FileReader
        final reader = html.FileReader();
        
        reader.onLoadEnd.listen((_) {
          final result = reader.result;
          // FileReader result when reading as ArrayBuffer
          if (result != null) {
            try {
              // Use dynamic to access the result and convert to Uint8List
              final dynamicResult = result as dynamic;
              // The result should have a buffer property or be directly usable
              Uint8List bytes;
              if (dynamicResult is Uint8List) {
                bytes = dynamicResult;
              } else {
                // Try to get the buffer and create Uint8List from it
                final buffer = dynamicResult.buffer ?? dynamicResult;
                bytes = Uint8List.fromList(List<int>.from(buffer));
              }
              _recordedAudioBytes = bytes;
              _stopCompleter?.complete(bytes);
            } catch (e) {
              _stopCompleter?.completeError('Failed to convert blob to bytes: $e');
            }
          } else {
            _stopCompleter?.completeError('Failed to convert blob to bytes');
          }
        });
        
        reader.onError.listen((_) {
          _stopCompleter?.completeError('FileReader error');
        });
        
        reader.readAsArrayBuffer(combinedBlob);
      });

      // Start recording
      _mediaRecorder!.start(100); // Collect data every 100ms
      _isRecording = true;
    } catch (e) {
      _isRecording = false;
      throw Exception('Failed to start recording: $e');
    }
  }

  Future<void> stopRecording() async {
    if (_mediaRecorder == null || !_isRecording) {
      return;
    }

    try {
      _stopCompleter = Completer<Uint8List>();
      
      // Stop recording
      _mediaRecorder!.stop();
      _isRecording = false;
      
      // Stop all tracks
      _mediaStream?.getTracks().forEach((track) => track.stop());
      
      // Wait for blob conversion
      await _stopCompleter!.future;
    } catch (e) {
      _isRecording = false;
      throw Exception('Failed to stop recording: $e');
    }
  }

  Future<Uint8List?> getRecordedAudio() async {
    return _recordedAudioBytes;
  }

  void dispose() {
    _mediaRecorder?.stop();
    _mediaStream?.getTracks().forEach((track) => track.stop());
    _isRecording = false;
    _recordedAudioBytes = null;
    _audioChunks.clear();
    _stopCompleter = null;
  }
}

