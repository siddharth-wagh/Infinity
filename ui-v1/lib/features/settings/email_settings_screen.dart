import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/daily_email_scheduler.dart';
import '../../services/daily_summary_service.dart';
import '../../shared/uppercase_text_formatter.dart';

class EmailSettingsScreen extends ConsumerStatefulWidget {
  const EmailSettingsScreen({super.key});

  @override
  ConsumerState<EmailSettingsScreen> createState() => _EmailSettingsScreenState();
}

class _EmailSettingsScreenState extends ConsumerState<EmailSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _timeController = TextEditingController();
  
  bool _dailyEmailEnabled = true;
  String _timezone = 'Asia/Kolkata';
  bool _isLoading = false;
  bool _isScheduled = false;
  DateTime? _nextScheduledTime;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      
      if (user != null) {
        // Load MFD email settings
        final response = await supabase
            .from('mfds')
            .select('email, daily_email_enabled, daily_email_time')
            .eq('id', user.id)
            .single();
        
        if (response != null) {
          _emailController.text = response['email'] ?? '';
          _dailyEmailEnabled = response['daily_email_enabled'] ?? true;
          _timeController.text = response['daily_email_time'] ?? '21:00';
          _timezone = 'Asia/Kolkata'; // Fixed timezone for simplicity
        }
      }
      
      // Check if daily email is scheduled
      _isScheduled = await DailyEmailScheduler.isDailyEmailScheduled();
      _nextScheduledTime = await DailyEmailScheduler.getNextScheduledTime();
      
    } catch (e) {
      print('Error loading email settings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      
      if (user == null) {
        throw Exception('User not authenticated');
      }
      
      // Update MFD email settings
      await supabase
          .from('mfds')
          .update({
            'email': _emailController.text.trim(),
            'daily_email_enabled': _dailyEmailEnabled,
            'daily_email_time': _timeController.text.trim(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', user.id);
      
      // Update email schedule
      if (_dailyEmailEnabled) {
        final timeParts = _timeController.text.trim().split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        await DailyEmailScheduler.updateScheduleTime(hour, minute);
      } else {
        await DailyEmailScheduler.cancelDailyEmail();
      }
      
      // Reload settings
      await _loadSettings();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email settings saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendTestEmail() async {
    setState(() => _isLoading = true);
    
    try {
      final success = await DailyEmailScheduler.sendEmailNow();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success 
              ? 'Test email sent successfully!' 
              : 'Failed to send test email. Please check your configuration.'),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test email: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Settings'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Email Configuration Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Email Configuration',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Gmail Address',
                                hintText: 'your.email@gmail.com',
                                border: OutlineInputBorder(,
inputFormatters: [UppercaseTextFormatter()],
),
                                prefixIcon: Icon(Icons.email),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your Gmail address';
                                }
                                if (!value.contains('@gmail.com')) {
                                  return 'Please enter a valid Gmail address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Checkbox(
                                  value: _dailyEmailEnabled,
                                  onChanged: (value) {
                                    setState(() => _dailyEmailEnabled = value ?? true);
                                  },
                                ),
                                const Expanded(
                                  child: Text(
                                    'Enable daily email summaries',
                                    style: TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Schedule Configuration Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Schedule Configuration',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
controller: _timeController,
                              decoration: const InputDecoration(
                                labelText: 'Email Time',
                                hintText: '21:00',
                                border: OutlineInputBorder(,
inputFormatters: [UppercaseTextFormatter()],
),
                                prefixIcon: Icon(Icons.access_time),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter email time';
                                }
                                final timeRegex = RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
                                if (!timeRegex.hasMatch(value.trim())) {
                                  return 'Please enter time in HH:MM format';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.language, color: Colors.grey),
                                  const SizedBox(width: 12),
                                  const Text('Timezone: Asia/Kolkata (IST)'),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Status Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Status',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Icon(
                                  _isScheduled ? Icons.check_circle : Icons.cancel,
                                  color: _isScheduled ? Colors.green : Colors.red,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isScheduled ? 'Daily email is scheduled' : 'Daily email is not scheduled',
                                  style: TextStyle(
                                    color: _isScheduled ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            if (_nextScheduledTime != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Next email: ${_nextScheduledTime!.toString().split('.')[0]}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _sendTestEmail,
                            icon: const Icon(Icons.send),
                            label: const Text('Send Test Email'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _saveSettings,
                            icon: const Icon(Icons.save),
                            label: const Text('Save Settings'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Information Card
                    Card(
                      color: Colors.blue.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.info, color: Colors.blue),
                                SizedBox(width: 8),
                                Text(
                                  'Information',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '• Daily email summaries include NCA tasks, EBU tasks, and touchpoints due today\n'
                              '• Emails are sent automatically at the scheduled time\n'
                              '• You can send test emails to verify your configuration\n'
                              '• Make sure your Gmail account has proper API access configured',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
