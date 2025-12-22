import 'dart:async';
import 'package:flutter/material.dart';
import '../services/voice_recording_service.dart';

/// Simple voice record button widget - just the mic icon
class VoiceRecordButton extends StatefulWidget {
  final Function(String taskText) onTaskAdded;
  
  const VoiceRecordButton({
    super.key,
    required this.onTaskAdded,
  });

  @override
  State<VoiceRecordButton> createState() => _VoiceRecordButtonState();
}

class _VoiceRecordButtonState extends State<VoiceRecordButton>
    with SingleTickerProviderStateMixin {
  final VoiceRecordingService _voiceService = VoiceRecordingService();
  bool _isRecording = false;
  bool _isTranscribing = false;
  Timer? _recordingTimer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _recordingTimer?.cancel();
    _voiceService.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      await _voiceService.startRecording();
      setState(() {
        _isRecording = true;
      });
      
      // Start a timer to update UI periodically
      _recordingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
        if (mounted) {
          setState(() {});
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start recording: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    try {
      await _voiceService.stopRecording();
      _recordingTimer?.cancel();
      
      setState(() {
        _isRecording = false;
        _isTranscribing = true;
      });

      // Get recorded audio
      final audioBytes = _voiceService.getRecordedAudio();
      if (audioBytes == null || audioBytes.isEmpty) {
        throw Exception('No audio recorded');
      }

      // Transcribe audio
      final transcript = await _voiceService.transcribeAudio(audioBytes);
      
      if (mounted) {
        setState(() {
          _isTranscribing = false;
        });
        
        // Show transcript in dialog for confirmation
        _showTranscriptDialog(transcript);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Transcription complete'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isTranscribing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Transcription failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showTranscriptDialog(String transcript) {
    final textController = TextEditingController(text: transcript);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Review Task'),
        content: TextField(
          controller: textController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Task description',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final taskText = textController.text.trim();
              if (taskText.isNotEmpty) {
                widget.onTaskAdded(taskText);
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
            ),
            child: const Text('Add Task'),
          ),
        ],
      ),
    );
  }

  void _handleMicTap() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _isRecording
                ? Colors.red.withOpacity(_pulseAnimation.value * 0.3)
                : const Color(0xFF7C3AED).withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: _isRecording
                  ? Colors.red
                  : const Color(0xFF7C3AED),
              width: _isRecording ? 2 : 1.5,
            ),
            boxShadow: _isRecording
                ? [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.4),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFF7C3AED).withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: _isTranscribing
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                )
              : IconButton(
                  onPressed: _handleMicTap,
                  icon: Icon(
                    Icons.mic,
                    color: _isRecording ? Colors.red : const Color(0xFF7C3AED),
                    size: 24,
                  ),
                  tooltip: _isRecording 
                      ? 'Recording... Tap to stop' 
                      : 'Record Task via Voice Note',
                ),
        );
      },
    );
  }
}






















