import 'dart:async';
import 'package:flutter/material.dart';
import '../services/voice_recording_service.dart';
import '../shared/universal_text_formatters.dart';

/// Voice-enabled task input widget for Daily Planner
class VoiceTaskInput extends StatefulWidget {
  final Function(String taskText) onTaskAdded;
  final VoidCallback? onAddTask;
  
  const VoiceTaskInput({
    super.key,
    required this.onTaskAdded,
    this.onAddTask,
  });

  @override
  State<VoiceTaskInput> createState() => _VoiceTaskInputState();
}

class _VoiceTaskInputState extends State<VoiceTaskInput>
    with SingleTickerProviderStateMixin {
  final TextEditingController _taskController = TextEditingController();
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
    _taskController.dispose();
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
          _taskController.text = transcript;
        });
        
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

  void _handleMicTap() {
    if (_isRecording) {
      _stopRecording();
    } else {
      _startRecording();
    }
  }

  void _addTask() {
    final taskText = _taskController.text.trim();
    if (taskText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task description'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    widget.onTaskAdded(taskText);
    _taskController.clear();
    
    if (widget.onAddTask != null) {
      widget.onAddTask!();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isRecording ? Colors.red.withOpacity(0.5) : Colors.grey.withOpacity(0.3),
          width: _isRecording ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task input field with mic button
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    inputFormatters: UniversalTextFormatters.getGeneralTextFormatters(),
                    decoration: InputDecoration(
                      hintText: 'Enter task description or record voice note',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      suffixIcon: _isTranscribing
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            )
                          : null,
                    ),
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(width: 8),
                // Microphone button
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return GestureDetector(
                      onTap: _handleMicTap,
                      child: Container(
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
                        child: Icon(
                          Icons.mic,
                          color: _isRecording ? Colors.red : const Color(0xFF7C3AED),
                          size: 24,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          
          // Recording indicator
          if (_isRecording || _isTranscribing)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isRecording
                    ? Colors.red.withOpacity(0.1)
                    : Colors.blue.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  if (_isRecording) ...[
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    _isRecording
                        ? 'Recording... Tap mic again to stop'
                        : 'Transcribing...',
                    style: TextStyle(
                      color: _isRecording ? Colors.red : Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          
          // Add Task button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isTranscribing ? null : _addTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Add Task',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}






















