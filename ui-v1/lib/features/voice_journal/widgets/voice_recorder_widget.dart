import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Voice Recorder Widget - One-tap recording
class VoiceRecorderWidget extends StatefulWidget {
  final Function(Uint8List bytes, int durationSeconds) onRecordingComplete;

  const VoiceRecorderWidget({
    super.key,
    required this.onRecordingComplete,
  });

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget>
    with SingleTickerProviderStateMixin {
  bool _isRecording = false;
  int _recordingSeconds = 0;
  Timer? _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color recordingRed = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main Record Button
        GestureDetector(
          onTap: _toggleRecording,
          child: AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _isRecording ? _pulseAnimation.value : 1.0,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? recordingRed : primaryBlue,
                    boxShadow: [
                      BoxShadow(
                        color: (_isRecording ? recordingRed : primaryBlue)
                            .withOpacity(0.3),
                        blurRadius: _isRecording ? 20 : 10,
                        spreadRadius: _isRecording ? 5 : 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        
        // Recording indicator
        AnimatedOpacity(
          opacity: _isRecording ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: Column(
            children: [
              // Timer
              Text(
                _formatDuration(_recordingSeconds),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: recordingRed,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 8),
              // Waveform simulation
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(12, (index) {
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 100 + (index * 50)),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 4,
                    height: _isRecording
                        ? (10 + (index % 3) * 8 + (_recordingSeconds % 3) * 4)
                            .toDouble()
                        : 10,
                    decoration: BoxDecoration(
                      color: recordingRed.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        
        // Instruction text
        AnimatedOpacity(
          opacity: _isRecording ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Tap to start recording',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  void _toggleRecording() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  void _startRecording() async {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });
    
    _pulseController.repeat(reverse: true);
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _recordingSeconds++);
    });
    
    // In production, start actual recording using record package
  }

  void _stopRecording() async {
    _timer?.cancel();
    _pulseController.stop();
    _pulseController.reset();
    
    final duration = _recordingSeconds;
    
    setState(() {
      _isRecording = false;
      _recordingSeconds = 0;
    });
    
    // In production, get actual audio bytes
    // For now, create dummy bytes
    final dummyBytes = Uint8List(1000);
    
    widget.onRecordingComplete(dummyBytes, duration);
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}









