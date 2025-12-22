import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/amc_meeting_service.dart';

/// Screen to create a new AMC meeting with optional recording
class CreateMeetingScreen extends StatefulWidget {
  const CreateMeetingScreen({super.key});

  @override
  State<CreateMeetingScreen> createState() => _CreateMeetingScreenState();
}

class _CreateMeetingScreenState extends State<CreateMeetingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _fundManagerController = TextEditingController();
  final _fundManagerDesignationController = TextEditingController();
  final _fundsController = TextEditingController();
  final _transcriptController = TextEditingController();

  List<Amc> _amcs = [];
  String? _selectedAmcId;
  String _selectedMeetingType = 'general';
  DateTime _meetingDate = DateTime.now();
  String _location = 'virtual';
  
  bool _isLoading = false;
  bool _isSaving = false;
  
  // Recording state
  final _audioRecorder = Record();
  bool _isRecording = false;
  bool _hasRecording = false;
  String? _recordingPath;
  Duration _recordingDuration = Duration.zero;

  final _meetingTypes = [
    {'id': 'general', 'label': 'General Meeting', 'icon': Icons.chat},
    {'id': 'nfo', 'label': 'NFO Launch', 'icon': Icons.new_releases},
    {'id': 'review', 'label': 'Fund Review', 'icon': Icons.analytics},
    {'id': 'training', 'label': 'Training', 'icon': Icons.school},
    {'id': 'webinar', 'label': 'Webinar', 'icon': Icons.videocam},
    {'id': 'one_on_one', 'label': '1-on-1 Meeting', 'icon': Icons.person},
  ];

  final _locations = [
    {'id': 'virtual', 'label': 'Virtual / Online'},
    {'id': 'amc_office', 'label': 'AMC Office'},
    {'id': 'my_office', 'label': 'My Office'},
    {'id': 'other', 'label': 'Other Location'},
  ];

  @override
  void initState() {
    super.initState();
    _loadAmcs();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _fundManagerController.dispose();
    _fundManagerDesignationController.dispose();
    _fundsController.dispose();
    _transcriptController.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _loadAmcs() async {
    setState(() => _isLoading = true);
    final amcs = await AmcMeetingService.getAmcList();
    setState(() {
      _amcs = amcs;
      _isLoading = false;
    });
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _meetingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00D9A5),
            surface: Color(0xFF1F2940),
          ),
        ),
        child: child!,
      ),
    );
    if (date != null) {
      setState(() => _meetingDate = date);
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      // Stop recording
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _hasRecording = path != null;
        _recordingPath = path;
      });
    } else {
      // Start recording
      if (await _audioRecorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/amc_meeting_${DateTime.now().millisecondsSinceEpoch}.m4a';
        
        await _audioRecorder.start(
          path: path,
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
        );
        
        setState(() {
          _isRecording = true;
          _recordingPath = path;
          _recordingDuration = Duration.zero;
        });
        
        // Update duration periodically
        _updateRecordingDuration();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission required')),
        );
      }
    }
  }

  void _updateRecordingDuration() async {
    while (_isRecording) {
      await Future.delayed(const Duration(seconds: 1));
      if (_isRecording) {
        setState(() {
          _recordingDuration += const Duration(seconds: 1);
        });
      }
    }
  }

  Future<void> _saveMeeting() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      // Create meeting
      final meeting = await AmcMeetingService.createMeeting(
        title: _titleController.text.trim(),
        amcId: _selectedAmcId,
        amcName: _selectedAmcId != null 
          ? _amcs.firstWhere((a) => a.id == _selectedAmcId).name 
          : null,
        fundManagerName: _fundManagerController.text.trim().isNotEmpty 
          ? _fundManagerController.text.trim() 
          : null,
        fundManagerDesignation: _fundManagerDesignationController.text.trim().isNotEmpty
          ? _fundManagerDesignationController.text.trim()
          : null,
        meetingType: _selectedMeetingType,
        meetingDate: _meetingDate,
        location: _location,
        fundsDiscussed: _fundsController.text.trim().isNotEmpty
          ? _fundsController.text.split(',').map((f) => f.trim()).toList()
          : null,
      );
      
      if (meeting == null) {
        throw Exception('Failed to create meeting');
      }
      
      // Upload recording if exists
      if (_hasRecording && _recordingPath != null) {
        final file = File(_recordingPath!);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Processing recording...')),
          );
          
          await AmcMeetingService.uploadRecording(
            meetingId: meeting.id,
            audioBytes: bytes,
            filename: 'recording.m4a',
          );
        }
      }
      
      // Add manual transcript if provided
      if (_transcriptController.text.trim().isNotEmpty) {
        await AmcMeetingService.addTranscript(
          meetingId: meeting.id,
          transcript: _transcriptController.text.trim(),
        );
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Meeting saved successfully!')),
        );
        context.go('/amc-meetings/${meeting.id}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving meeting: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => context.go('/amc-meetings'),
        ),
        title: const Text('New AMC Meeting', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveMeeting,
            icon: _isSaving 
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.check, color: Color(0xFF00D9A5)),
            label: Text(
              _isSaving ? 'Saving...' : 'Save',
              style: const TextStyle(color: Color(0xFF00D9A5), fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF00D9A5)))
        : Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Recording Section
                _buildRecordingSection(),
                const SizedBox(height: 24),
                
                // Basic Info
                _buildSectionTitle('Meeting Details'),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _titleController,
                  label: 'Meeting Title',
                  hint: 'e.g., HDFC MF Q4 Review with Fund Manager',
                  required: true,
                ),
                const SizedBox(height: 16),
                
                // AMC Dropdown
                _buildDropdown(
                  label: 'Asset Management Company',
                  value: _selectedAmcId,
                  items: _amcs.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                  onChanged: (v) => setState(() => _selectedAmcId = v),
                ),
                const SizedBox(height: 16),
                
                // Meeting Type
                _buildMeetingTypeSelector(),
                const SizedBox(height: 16),
                
                // Date & Location Row
                Row(
                  children: [
                    Expanded(
                      child: _buildDateSelector(),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildDropdown(
                        label: 'Location',
                        value: _location,
                        items: _locations.map((l) => DropdownMenuItem(value: l['id'] as String, child: Text(l['label'] as String))).toList(),
                        onChanged: (v) => setState(() => _location = v ?? 'virtual'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Fund Manager Info
                _buildSectionTitle('Fund Manager (Optional)'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _buildTextField(
                        controller: _fundManagerController,
                        label: 'Name',
                        hint: 'e.g., Prashant Jain',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        controller: _fundManagerDesignationController,
                        label: 'Designation',
                        hint: 'e.g., CIO',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Funds Discussed
                _buildSectionTitle('Funds Discussed (Optional)'),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _fundsController,
                  label: 'Fund Names',
                  hint: 'e.g., Flexi Cap, Mid Cap, Small Cap (comma separated)',
                ),
                const SizedBox(height: 24),
                
                // Manual Transcript
                _buildSectionTitle('Manual Transcript (Optional)'),
                const SizedBox(height: 8),
                const Text(
                  'If you have notes or a transcript, paste them here for AI analysis',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _transcriptController,
                  label: 'Transcript / Notes',
                  hint: 'Paste meeting notes or transcript here...',
                  maxLines: 6,
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
    );
  }

  Widget _buildRecordingSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _isRecording 
              ? Colors.red.withOpacity(0.3) 
              : const Color(0xFF00D9A5).withOpacity(0.2),
            const Color(0xFF1F2940),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isRecording ? Colors.red : const Color(0xFF00D9A5).withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            _isRecording 
              ? 'Recording...'
              : _hasRecording 
                ? 'Recording Saved' 
                : 'Record Meeting Audio',
            style: TextStyle(
              color: _isRecording ? Colors.red : Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _isRecording 
              ? _formatDuration(_recordingDuration)
              : _hasRecording 
                ? 'Audio will be transcribed and summarized'
                : 'Tap to start recording the meeting',
            style: TextStyle(
              color: _isRecording ? Colors.red.shade200 : Colors.white54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Record/Stop button
              GestureDetector(
                onTap: _toggleRecording,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isRecording ? Colors.red : const Color(0xFF00D9A5),
                    boxShadow: [
                      BoxShadow(
                        color: (_isRecording ? Colors.red : const Color(0xFF00D9A5)).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isRecording ? Icons.stop : Icons.mic,
                    color: _isRecording ? Colors.white : Colors.black,
                    size: 36,
                  ),
                ),
              ),
              if (_hasRecording) ...[
                const SizedBox(width: 24),
                // Discard button
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _hasRecording = false;
                      _recordingPath = null;
                      _recordingDuration = Duration.zero;
                    });
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.1),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white54),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return d.inHours > 0 ? '$hours:$minutes:$seconds' : '$minutes:$seconds';
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF00D9A5),
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool required = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        filled: true,
        fillColor: const Color(0xFF1F2940),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF00D9A5)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
      validator: required
        ? (v) => v == null || v.trim().isEmpty ? 'Required' : null
        : null,
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      dropdownColor: const Color(0xFF1F2940),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: const Color(0xFF1F2940),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildMeetingTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Meeting Type', style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _meetingTypes.map((type) {
            final isSelected = type['id'] == _selectedMeetingType;
            return GestureDetector(
              onTap: () => setState(() => _selectedMeetingType = type['id'] as String),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected 
                    ? const Color(0xFF00D9A5).withOpacity(0.2) 
                    : const Color(0xFF1F2940),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF00D9A5) : Colors.white24,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      type['icon'] as IconData,
                      size: 16,
                      color: isSelected ? const Color(0xFF00D9A5) : Colors.white54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      type['label'] as String,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF00D9A5) : Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: _selectDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2940),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Colors.white54, size: 18),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date', style: TextStyle(color: Colors.white54, fontSize: 11)),
                Text(
                  DateFormat('MMM dd, yyyy').format(_meetingDate),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


