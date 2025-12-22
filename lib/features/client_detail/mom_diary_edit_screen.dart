import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../services/meeting_summary_service.dart';
import '../../shared/uppercase_text_formatter.dart';

/// MOM Edit Screen - App Style
/// Clean, modern UI matching the app's color scheme
class MomDiaryEditScreen extends ConsumerStatefulWidget {
  final Meeting meeting;
  final String clientId;

  const MomDiaryEditScreen({
    super.key,
    required this.meeting,
    required this.clientId,
  });

  @override
  ConsumerState<MomDiaryEditScreen> createState() => _MomDiaryEditScreenState();
}

class _MomDiaryEditScreenState extends ConsumerState<MomDiaryEditScreen> with SingleTickerProviderStateMixin {
  late TextEditingController _titleController;
  late TextEditingController _mainSummaryController;
  late TextEditingController _generatedSummaryController;
  
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isGeneratingSummary = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  // TTS for reading generated summary
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.meeting.title ?? '');
    _mainSummaryController = TextEditingController(text: widget.meeting.summary);
    _generatedSummaryController = TextEditingController(
      text: widget.meeting.notes ?? '',
    );
    _selectedDate = widget.meeting.date;
    _selectedTime = TimeOfDay.fromDateTime(widget.meeting.date);
    
    // Smooth fade-in animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
    
    // Initialize TTS
    _initializeTts();
  }
  
  Future<void> _initializeTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5); // Normal speed
    await _tts.setPitch(1.0);
    
    _tts.setStartHandler(() {
      setState(() => _isSpeaking = true);
    });
    
    _tts.setCompletionHandler(() {
      setState(() => _isSpeaking = false);
    });
    
    _tts.setErrorHandler((msg) {
      setState(() => _isSpeaking = false);
      debugPrint('TTS Error: $msg');
    });
  }
  
  Future<void> _toggleSpeakSummary() async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      final text = _generatedSummaryController.text.trim();
      if (text.isEmpty) {
        _showSnackBar('No generated summary to read', Colors.orange);
        return;
      }
      await _tts.speak(text);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _mainSummaryController.dispose();
    _generatedSummaryController.dispose();
    _animationController.dispose();
    _tts.stop();
    super.dispose();
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-- -- ----';
    return DateFormat('dd-MM-yyyy').format(date);
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.orange,
              onPrimary: Colors.white,
              surface: Colors.grey[100]!,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: Theme(
            data: ThemeData.light().copyWith(
              colorScheme: ColorScheme.light(
                primary: Colors.orange,
                onPrimary: Colors.white,
                surface: Colors.grey[100]!,
              ),
            ),
            child: child!,
          ),
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _generateSummary() async {
    final transcript = _mainSummaryController.text.trim().toUpperCase();
    if (transcript.isEmpty) {
      _showSnackBar('No transcript available to summarize.', Colors.orange);
      return;
    }

    setState(() {
      _isGeneratingSummary = true;
    });

    try {
      final summaryService = MeetingSummaryService();
      final summary = await summaryService.generateSummary(transcript);
      if (mounted) {
        setState(() {
          _isGeneratingSummary = false;
          _generatedSummaryController.text = summary.isNotEmpty ? summary : transcript;
        });
        _showSnackBar('Summary generated successfully!', const Color(0xFF8B6B2C));
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGeneratingSummary = false;
        });
        _showSnackBar('Error generating summary: $e', Colors.red);
      }
    }
  }

  Future<void> _saveMeeting() async {
    if (_selectedDate == null || _selectedTime == null) {
      _showSnackBar('Please select both date and time', Colors.orange);
      return;
    }

    if (_mainSummaryController.text.trim().isEmpty) {
      _showSnackBar('Please enter a main summary', Colors.orange);
      return;
    }

    final dateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    try {
      final mainSummary = _mainSummaryController.text.trim().toUpperCase();
      final generatedSummary = _generatedSummaryController.text.trim();

      await ref.read(updateMeetingProvider(
        widget.meeting.copyWith(
          title: _titleController.text.trim().toUpperCase(),
          summary: mainSummary,
          date: dateTime,
          notes: generatedSummary.isNotEmpty ? generatedSummary : null,
          updatedAt: DateTime.now(),
        ),
      ));

      ref.invalidate(clientMeetingsProvider(widget.clientId));

      if (mounted) {
        Navigator.of(context).pop(true);
        _showSnackBar('Minutes of Meeting updated successfully ✓', Colors.green);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error saving meeting: $e', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Edit Minutes of Meeting',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: Title + Date/Time
                _buildHeader(),
                
                const SizedBox(height: 16), // Reduced from 48
                
                // Generated Summary Section (HUGE)
                _buildGeneratedSummarySection(),
                
                const SizedBox(height: 16),
                
                // Transcribed Text Section (bigger now)
                _buildTranscribedTextSection(),
                
                const SizedBox(height: 20),
                
                // Action buttons
                _buildActionButtons(),
                
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Title field - compact horizontal box
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'MEETING TITLE',
                hintStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              inputFormatters: [UppercaseTextFormatter()],
              maxLines: 1,
            ),
          ),
        ),
        
        const SizedBox(width: 12),
        
        // Date/Time section - compact horizontal box
        _buildDateTimeSection(),
      ],
    );
  }

  Widget _buildDateTimeSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Date
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _selectDate,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(_selectedDate),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 6),
          Container(
            width: 1,
            height: 18,
            color: Colors.orange.withOpacity(0.3),
          ),
          const SizedBox(width: 6),
          
          // Time
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _selectTime,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatTime(_selectedTime),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneratedSummarySection() {
    return Container(
      height: 450, // HUGE - fixed big height!
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with TTS button
          Row(
            children: [
              const Text(
                '✨ GENERATED SUMMARY',
                style: TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              // TTS Speaker Button
              Material(
                color: _isSpeaking ? Colors.red : Colors.orange,
                borderRadius: BorderRadius.circular(20),
                elevation: 2,
                child: InkWell(
                  onTap: _toggleSpeakSummary,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isSpeaking ? Icons.stop : Icons.volume_up,
                          size: 16,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isSpeaking ? 'STOP' : 'LISTEN',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Stack(
              children: [
                // Main text field - HUGE area
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: _generatedSummaryController,
                    maxLines: null,
                    expands: true,
                    readOnly: false,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Generated AI summary will appear here...\n\n✨ Click "Generate" button below to create the summary from your transcribed text.',
                      hintStyle: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        height: 1.6,
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.7,
                      color: Colors.black87,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
                
                // Small Generate button - bottom right corner
                if (_mainSummaryController.text.trim().isNotEmpty)
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: _buildGenerateSummaryButton(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTranscribedTextSection() {
    return Container(
      height: 150, // Bigger than before (was 100)
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TRANSCRIBED TEXT',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: SingleChildScrollView(
                child: TextFormField(
                  controller: _mainSummaryController,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Raw transcribed text...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: const TextStyle(
                    fontSize: 13, // Bigger font (was 11)
                    height: 1.5,
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                  inputFormatters: [UppercaseTextFormatter()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateSummaryButton() {
    return Material(
      color: Colors.orange,
      borderRadius: BorderRadius.circular(20),
      elevation: 3,
      shadowColor: Colors.orange.withOpacity(0.4),
      child: InkWell(
        onTap: _isGeneratingSummary ? null : _generateSummary,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isGeneratingSummary)
                const SizedBox(
                  width: 13,
                  height: 13,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              else
                const Icon(
                  Icons.auto_fix_high,
                  size: 13,
                  color: Colors.white,
                ),
              const SizedBox(width: 6),
              Text(
                _isGeneratingSummary ? 'GENERATING...' : 'GENERATE',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Cancel button
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.grey[400]!,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.black54,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'CANCEL',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        
        // Save button - app orange color
        Material(
          color: Colors.orange,
          borderRadius: BorderRadius.circular(24),
          elevation: 4,
          shadowColor: Colors.orange.withOpacity(0.3),
          child: InkWell(
            onTap: _saveMeeting,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: Colors.white,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'SAVE MEETING',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
