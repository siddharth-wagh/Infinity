import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers.dart';
import '../../widgets/time_picker_clock.dart';
import '../../services/google_sheets_auto_sync_service.dart';
import '../../shared/indian_currency_utils.dart';

// Color constants
const Color primaryGold = Color(0xFFD4AF37);
const Color deepBlue = Color(0xFF1E3A8A);
const Color softWhite = Color(0xFFF8FAFC);
const Color subtleGrey = Color(0xFF64748B);
const Color profilePurple = Color(0xFF7C3AED);

class MfdProfilePage extends ConsumerStatefulWidget {
  const MfdProfilePage({super.key});

  @override
  ConsumerState<MfdProfilePage> createState() => _MfdProfilePageState();
}

class _MfdProfilePageState extends ConsumerState<MfdProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _arnController = TextEditingController();
  final _branchController = TextEditingController();
  
  XFile? _profileImage;
  String? _profileImageUrl;
  bool _isEditing = false;
  bool _isSaving = false;
  String? _selectedGender;
  DateTime? _selectedDateOfBirth;

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _arnController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    try {
      final profileAsync = await ref.read(mfdProfileProvider.future);
      if (profileAsync != null) {
        setState(() {
          _nameController.text = profileAsync['name'] as String? ?? '';
          _emailController.text = profileAsync['email'] as String? ?? '';
          _phoneController.text = profileAsync['phone'] as String? ?? '';
          _arnController.text = profileAsync['arn_number'] as String? ?? '';
          _branchController.text = profileAsync['branch'] as String? ?? '';
          _selectedGender = profileAsync['gender'] as String?;
          _profileImageUrl = profileAsync['profile_picture_url'] as String?;
          
          if (profileAsync['date_of_birth'] != null) {
            final dobStr = profileAsync['date_of_birth'] as String;
            _selectedDateOfBirth = DateTime.tryParse(dobStr);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profileImage = image;
          _profileImageUrl = null; // Clear URL when new image is picked
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      String? profileImageUrl = _profileImageUrl;

      // Upload new profile image if selected
      if (_profileImage != null) {
        profileImageUrl = await supabaseService.uploadProfileImage(_profileImage!);
      }

      // Update MFD profile
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final updateData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'arn_number': _arnController.text.trim(),
        'branch': _branchController.text.trim(),
        'gender': _selectedGender,
        'date_of_birth': _selectedDateOfBirth?.toIso8601String(),
        if (profileImageUrl != null) 'profile_picture_url': profileImageUrl,
      };

      await supabaseClient.from('mfds').update(updateData).eq('user_id', currentUser.id);

      ref.invalidate(mfdProfileProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        setState(() => _isEditing = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(mfdProfileProvider);
    final timingsAsync = ref.watch(mfdTimingsProvider);

    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () {
            try {
              // Check if we can pop, otherwise navigate to dashboard
              if (context.canPop()) {
                context.pop();
              } else {
                // Navigate to dashboard if there's nothing to pop
                context.go('/dashboard');
              }
            } catch (e) {
              // If pop fails for any reason, navigate to dashboard
              debugPrint('Error popping route: $e');
              context.go('/dashboard');
            }
          },
        ),
        title: const Text(
          'MFD Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: deepBlue,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit, color: profilePurple),
              onPressed: () => setState(() => _isEditing = true),
              tooltip: 'Edit Profile',
            ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) => _buildProfileContent(profile, timingsAsync),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading profile: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(mfdProfileProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(Map<String, dynamic>? profile, AsyncValue<Map<String, dynamic>?> timingsAsync) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Two-column responsive layout
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 1200;
              
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          _buildPersonalInfoCard(profile),
                          const SizedBox(height: 24),
                          _buildBusinessInfoCard(profile),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Right Column
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          _buildOfficeTimingsCard(timingsAsync),
                          const SizedBox(height: 24),
                          _buildGoogleSheetsSyncCard(),
                        ],
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildPersonalInfoCard(profile),
                    const SizedBox(height: 24),
                    _buildBusinessInfoCard(profile),
                    const SizedBox(height: 24),
                    _buildOfficeTimingsCard(timingsAsync),
                    const SizedBox(height: 24),
                    _buildGoogleSheetsSyncCard(),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoCard(Map<String, dynamic>? profile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.person, color: profilePurple, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                  ],
                ),
                if (_isEditing)
                  IconButton(
                    icon: const Icon(Icons.check, color: Color(0xFF10B981)),
                    onPressed: _isSaving ? null : _saveProfile,
                    tooltip: 'Save',
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // Profile Photo
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: profilePurple.withOpacity(0.1),
                    backgroundImage: _getProfileImageProvider(),
                    child: _getProfileImageProvider() == null
                        ? Text(
                            _nameController.text.isNotEmpty
                                ? _nameController.text[0].toUpperCase()
                                : 'M',
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: profilePurple,
                            ),
                          )
                        : null,
                  ),
                  if (_isEditing)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: profilePurple,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          onPressed: _pickImage,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Form Fields
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'MFD Name',
                    icon: Icons.person_outline,
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email ID',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Contact Number',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),
                  _buildDropdownField(
                    label: 'Gender',
                    icon: Icons.people_outline,
                    value: _selectedGender,
                    items: _genderOptions,
                    enabled: _isEditing,
                    onChanged: (value) => setState(() => _selectedGender = value),
                  ),
                  const SizedBox(height: 16),
                  _buildDateField(
                    label: 'Date of Birth',
                    icon: Icons.calendar_today_outlined,
                    value: _selectedDateOfBirth,
                    enabled: _isEditing,
                    onChanged: (date) => setState(() => _selectedDateOfBirth = date),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessInfoCard(Map<String, dynamic>? profile) {
    // Get actual client data to calculate statistics
    final clientsAsync = ref.watch(clientsProvider);
    
    return clientsAsync.when(
      data: (clients) {
        // Calculate business statistics from actual client data
        final totalAUM = clients.fold<double>(0.0, (sum, client) => sum + (client.aum ?? 0.0));
        final clientCount = clients.length;
        final highestSip = clients.isEmpty 
            ? 0.0 
            : clients.map((c) => c.sipAmount ?? 0.0).reduce((a, b) => a > b ? a : b);
        final partneredAMCs = profile?['partnered_amcs'] as String? ?? 'N/A';
        final registeredSince = profile?['registered_since'] as String? ?? 'N/A';
        
        return _buildBusinessInfoContent(
          profile: profile,
          totalAUM: totalAUM,
          clientCount: clientCount,
          highestSip: highestSip,
          partneredAMCs: partneredAMCs,
          registeredSince: registeredSince,
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => _buildBusinessInfoContent(
        profile: profile,
        totalAUM: profile?['total_aum'] as double? ?? 0.0,
        clientCount: profile?['client_count'] as int? ?? 0,
        highestSip: profile?['highest_sip'] as double? ?? 0.0,
        partneredAMCs: profile?['partnered_amcs'] as String? ?? 'N/A',
        registeredSince: profile?['registered_since'] as String? ?? 'N/A',
      ),
    );
  }

  Widget _buildBusinessInfoContent({
    Map<String, dynamic>? profile,
    required double totalAUM,
    required int clientCount,
    required double highestSip,
    required String partneredAMCs,
    required String registeredSince,
  }) {

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.business_outlined, color: profilePurple, size: 24),
                    SizedBox(width: 12),
                    Text(
                      'Business Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: deepBlue,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    // Navigate to analytics
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Analytics feature coming soon')),
                    );
                  },
                  icon: const Icon(Icons.analytics_outlined, size: 18),
                  label: const Text('View Analytics'),
                  style: TextButton.styleFrom(
                    foregroundColor: profilePurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildBusinessDetailRow(
              icon: Icons.badge_outlined,
              label: 'ARN Number',
              value: _arnController.text.isNotEmpty ? _arnController.text : 'Not set',
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.calendar_today_outlined,
              label: 'Registered Since',
              value: registeredSince,
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.location_on_outlined,
              label: 'Branch / Location',
              value: _branchController.text.isNotEmpty ? _branchController.text : 'Not set',
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Total AUM',
              value: _formatCurrency(totalAUM),
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.people_outlined,
              label: 'No. of Clients Managed',
              value: clientCount.toString(),
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.trending_up_outlined,
              label: 'Highest SIP Value',
              value: _formatCurrency(highestSip),
            ),
            const SizedBox(height: 16),
            _buildBusinessDetailRow(
              icon: Icons.corporate_fare_outlined,
              label: 'Partnered AMCs',
              value: partneredAMCs,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOfficeTimingsCard(AsyncValue<Map<String, dynamic>?> timingsAsync) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: timingsAsync.when(
          data: (timings) => _OfficeTimingsFormWidget(
            initialTimings: timings,
            onSave: () {
              ref.invalidate(mfdTimingsProvider);
            },
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => _OfficeTimingsFormWidget(
            initialTimings: null,
            onSave: () {
              ref.invalidate(mfdTimingsProvider);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: profilePurple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: profilePurple, width: 2),
        ),
        filled: true,
        fillColor: enabled ? Colors.white : softWhite,
      ),
      validator: (value) {
        if (label == 'MFD Name' && (value == null || value.isEmpty)) {
          return 'Please enter MFD name';
        }
        if (label == 'Email ID' && (value == null || value.isEmpty)) {
          return 'Please enter email';
        }
        return null;
      },
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String? value,
    required List<String> items,
    required bool enabled,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: profilePurple),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: profilePurple, width: 2),
        ),
        filled: true,
        fillColor: enabled ? Colors.white : softWhite,
      ),
      items: items.map((item) => DropdownMenuItem(
        value: item,
        child: Text(item),
      )).toList(),
      onChanged: enabled ? onChanged : null,
    );
  }

  Widget _buildDateField({
    required String label,
    required IconData icon,
    required DateTime? value,
    required bool enabled,
    required Function(DateTime?) onChanged,
  }) {
    return InkWell(
      onTap: enabled
          ? () async {
              final date = await showDatePicker(
                context: context,
                initialDate: value ?? DateTime.now(),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                onChanged(date);
              }
            }
          : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: profilePurple),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: subtleGrey.withOpacity(0.3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: profilePurple, width: 2),
          ),
          filled: true,
          fillColor: enabled ? Colors.white : softWhite,
          suffixIcon: const Icon(Icons.calendar_today, size: 20),
        ),
        child: Text(
          value != null ? DateFormat('dd MMM yyyy').format(value) : 'Select date',
          style: TextStyle(
            color: value != null ? Colors.black : subtleGrey,
          ),
        ),
      ),
    );
  }

  Widget _buildBusinessDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: profilePurple, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: subtleGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    if (amount >= 10000000) {
      return '₹${(amount / 10000000).toStringAsFixed(2)} Cr';
    } else if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(2)} L';
    } else if (amount >= 1000) {
      // Use Indian comma system (no K suffix)
      return IndianCurrencyUtils.formatCurrencyFull(amount);
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  ImageProvider? _getProfileImageProvider() {
    if (_profileImage != null) {
      if (kIsWeb) {
        // For web, use MemoryImage if we have bytes, otherwise NetworkImage for URLs
        return NetworkImage(_profileImage!.path);
      } else {
        return FileImage(File(_profileImage!.path));
      }
    } else if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      return NetworkImage(_profileImageUrl!);
    }
    return null;
  }

  Widget _buildGoogleSheetsSyncCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: _GoogleSheetsSyncWidget(),
      ),
    );
  }
}

// Office Timings Form Widget (reused from admin dashboard)
class _OfficeTimingsFormWidget extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialTimings;
  final VoidCallback onSave;

  const _OfficeTimingsFormWidget({
    required this.initialTimings,
    required this.onSave,
  });

  @override
  ConsumerState<_OfficeTimingsFormWidget> createState() => _OfficeTimingsFormWidgetState();
}

class _OfficeTimingsFormWidgetState extends ConsumerState<_OfficeTimingsFormWidget> {
  static const Color _profilePurple = Color(0xFF7C3AED);
  TimeOfDay? _openingTime;
  TimeOfDay? _closingTime;
  TimeOfDay? _breakStart;
  TimeOfDay? _breakEnd;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialTimings();
  }

  void _loadInitialTimings() {
    if (widget.initialTimings != null) {
      final timings = widget.initialTimings!;
      _openingTime = _parseTimeString(timings['opening_time'] as String?);
      _closingTime = _parseTimeString(timings['closing_time'] as String?);
      _breakStart = _parseTimeString(timings['break_start'] as String?);
      _breakEnd = _parseTimeString(timings['break_end'] as String?);
    }
  }

  TimeOfDay? _parseTimeString(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      debugPrint('Error parsing time string: $timeStr - $e');
    }
    return null;
  }

  String? _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveTimings() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.saveMfdTimings(
        openingTime: _formatTimeOfDay(_openingTime),
        closingTime: _formatTimeOfDay(_closingTime),
        breakStart: _formatTimeOfDay(_breakStart),
        breakEnd: _formatTimeOfDay(_breakEnd),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Office timings saved successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        widget.onSave();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving timings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.access_time, color: _profilePurple, size: 24),
            SizedBox(width: 12),
            Text(
              'Office Timings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Set Office Hours',
          style: TextStyle(
            fontSize: 14,
            color: subtleGrey,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: TimePickerClock(
                label: 'Opening Time',
                initialTime: _openingTime,
                isAllDay: false,
                onTimeChanged: (time) {
                  setState(() => _openingTime = time);
                },
                onAllDayChanged: (_) {},
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TimePickerClock(
                label: 'Closing Time',
                initialTime: _closingTime,
                isAllDay: false,
                onTimeChanged: (time) {
                  setState(() => _closingTime = time);
                },
                onAllDayChanged: (_) {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TimePickerClock(
                label: 'Break Start',
                initialTime: _breakStart,
                isAllDay: false,
                onTimeChanged: (time) {
                  setState(() => _breakStart = time);
                },
                onAllDayChanged: (_) {},
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TimePickerClock(
                label: 'Break End',
                initialTime: _breakEnd,
                isAllDay: false,
                onTimeChanged: (time) {
                  setState(() => _breakEnd = time);
                },
                onAllDayChanged: (_) {},
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Blocks the entire day and disables time selection.',
          style: TextStyle(
            fontSize: 12,
            color: subtleGrey,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _saveTimings,
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(_isSaving ? 'Saving...' : 'Save Timings'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: _profilePurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Google Sheets Sync Widget
class _GoogleSheetsSyncWidget extends ConsumerStatefulWidget {
  @override
  ConsumerState<_GoogleSheetsSyncWidget> createState() => _GoogleSheetsSyncWidgetState();
}

class _GoogleSheetsSyncWidgetState extends ConsumerState<_GoogleSheetsSyncWidget> {
  final _sheetUrlController = TextEditingController();
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isSyncingFromSheets = false;
  bool _isRestoring = false;
  String? _secretToken;
  String? _sheetId;
  DateTime? _lastSyncedAt;
  bool _autoSyncEnabled = true;
  
  @override
  void initState() {
    super.initState();
    _loadSheetRegistry();
    _loadAutoSyncStatus();
  }
  
  Future<void> _loadAutoSyncStatus() async {
    final enabled = await GoogleSheetsAutoSyncService().isAutoSyncEnabled();
    final lastSync = GoogleSheetsAutoSyncService().getLastSyncTime();
    setState(() {
      _autoSyncEnabled = enabled;
      if (lastSync != null) {
        _lastSyncedAt = lastSync;
      }
    });
  }
  
  Future<void> _toggleAutoSync(bool value) async {
    setState(() {
      _autoSyncEnabled = value;
    });
    
    if (value) {
      await GoogleSheetsAutoSyncService().startAutoSync();
    } else {
      await GoogleSheetsAutoSyncService().stopAutoSync();
    }
  }

  @override
  void dispose() {
    _sheetUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSheetRegistry() async {
    try {
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) return;

      // Get MFD ID
      final mfdProfileResponse = await supabaseClient
          .from('mfds')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final mfdProfile = mfdProfileResponse as Map<String, dynamic>?;
      if (mfdProfile == null) return;

      // Get sheet registry
      final registryResponse = await supabaseClient
          .from('sheets_registry')
          .select('sheet_id, secret_token, last_synced_at')
          .eq('mfd_id', mfdProfile['id'])
          .eq('is_active', true)
          .maybeSingle();

      if (registryResponse != null) {
        final registry = registryResponse as Map<String, dynamic>;
        setState(() {
          _sheetId = registry['sheet_id'] as String?;
          _secretToken = registry['secret_token'] as String?;
          if (registry['last_synced_at'] != null) {
            _lastSyncedAt = DateTime.tryParse(registry['last_synced_at'] as String);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading sheet registry: $e');
    }
  }

  Future<void> _registerSheet() async {
    if (_sheetUrlController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a Google Sheets URL')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final supabaseClient = Supabase.instance.client;
      
      // Check if user is authenticated
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('Please log in to register a Google Sheet');
      }

      // Ensure we have a valid session before proceeding
      var session = supabaseClient.auth.currentSession;
      if (session == null || session.accessToken.isEmpty) {
        // Try to refresh the session
        try {
          print('🔄 Session expired or missing, refreshing...');
          final refreshedSession = await supabaseClient.auth.refreshSession();
          session = refreshedSession.session;
          if (session == null || session.accessToken.isEmpty) {
            print('❌ Session refresh failed');
            throw Exception('Session expired. Please log in again.');
          }
          print('✅ Session refreshed successfully');
          // Small delay to ensure session is properly set
          await Future.delayed(const Duration(milliseconds: 100));
        } catch (e) {
          print('❌ Error refreshing session: $e');
          throw Exception('Session expired. Please log in again.');
        }
      }
      
      // Double-check we have a valid session
      final finalSession = supabaseClient.auth.currentSession;
      if (finalSession == null || finalSession.accessToken.isEmpty) {
        throw Exception('Invalid session. Please log in again.');
      }
      
      print('✅ Valid session confirmed, proceeding with sheet registration...');

      String sheetUrl = _sheetUrlController.text.trim();
      
      // Auto-fix incomplete URLs (if user pasted just the ID part)
      if (!sheetUrl.startsWith('http')) {
        // If it looks like a sheet ID, prepend the base URL
        if (sheetUrl.contains('/')) {
          // Might be a partial URL
          sheetUrl = 'https://docs.google.com/spreadsheets/d/$sheetUrl';
        } else {
          // Just the ID
          sheetUrl = 'https://docs.google.com/spreadsheets/d/$sheetUrl/edit';
        }
      }
      
      // Validate URL format
      if (!sheetUrl.contains('docs.google.com/spreadsheets/d/')) {
        throw Exception('Invalid Google Sheets URL. Please use the full URL from your browser.');
      }

      final response = await supabaseClient.functions.invoke(
        'register_sheet',
        body: {'sheet_url': sheetUrl},
      );

      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _secretToken = data['secret_token'] as String?;
          _sheetId = data['sheet_id'] as String?;
        });

        await _loadSheetRegistry();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sheet registered successfully!'),
                const SizedBox(height: 8),
                Text(
                  'Secret Token: ${_secretToken ?? 'N/A'}',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Copy this token and paste it into your Google Sheets Apps Script',
                  style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            duration: const Duration(seconds: 10),
            backgroundColor: Colors.green,
          ),
        );
        
        // Automatically sync all existing data when sheet is registered
        Future.delayed(const Duration(seconds: 2), () {
          GoogleSheetsAutoSyncService().syncAllNCAToSheets(silent: true);
          GoogleSheetsAutoSyncService().syncClientProfileToSheets(silent: true);
        });
      } else {
        throw Exception(response.data?['error'] ?? 'Failed to register sheet');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error registering sheet: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _syncToSheets() async {
    setState(() => _isSyncing = true);

    try {
      final supabaseClient = Supabase.instance.client;
      
      // Check if user is authenticated
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('Please log in to sync to Google Sheets');
      }

      // Ensure we have a valid session
      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        // Try to refresh the session
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          throw Exception('Session expired. Please log in again.');
        }
      }

      // Sync clients, NCA, and Client Profile independently (don't let one failure stop the other)
      bool clientsSuccess = false;
      bool ncaSuccess = false;
      bool clientProfileSuccess = false;
      int clientsCount = 0;
      int ncaCount = 0;
      int clientProfileCount = 0;
      String? clientsError;
      String? ncaError;
      String? clientProfileError;
      
      // Sync clients
      try {
        final clientsResponse = await supabaseClient.functions.invoke(
          'sync_to_sheets',
          body: <String, dynamic>{}, // Empty body for clients (default)
        );
        
        if (clientsResponse.status == 200) {
          final clientsData = clientsResponse.data as Map<String, dynamic>;
          clientsCount = clientsData['clients_count'] ?? 0;
          clientsSuccess = true;
          print('✅ Clients sync successful: $clientsCount clients');
        } else {
          clientsError = clientsResponse.data?['error']?.toString() ?? 'Unknown error';
          print('❌ Clients sync failed: $clientsError');
        }
      } catch (e) {
        clientsError = e.toString();
        print('❌ Clients sync error: $clientsError');
      }
      
      // Sync NCA independently
      try {
        final ncaResponse = await supabaseClient.functions.invoke(
          'sync_to_sheets',
          body: <String, dynamic>{'module': 'nca'}, // Sync NCA
        );
        
        if (ncaResponse.status == 200) {
          final ncaData = ncaResponse.data as Map<String, dynamic>;
          ncaCount = ncaData['nca_count'] ?? 0;
          ncaSuccess = true;
          print('✅ NCA sync successful: $ncaCount entries');
        } else {
          ncaError = ncaResponse.data?['error']?.toString() ?? 'Unknown error';
          print('❌ NCA sync failed: $ncaError');
        }
      } catch (e) {
        ncaError = e.toString();
        print('❌ NCA sync error: $ncaError');
      }
      
      // Sync Client Profile independently
      try {
        final clientProfileResponse = await supabaseClient.functions.invoke(
          'sync_to_sheets',
          body: <String, dynamic>{'module': 'client_profile'}, // Sync Client Profile
        );
        
        if (clientProfileResponse.status == 200) {
          final clientProfileData = clientProfileResponse.data as Map<String, dynamic>;
          clientProfileCount = clientProfileData['client_profile_count'] ?? 0;
          clientProfileSuccess = true;
          print('✅ Client Profile sync successful: $clientProfileCount entries');
        } else {
          clientProfileError = clientProfileResponse.data?['error']?.toString() ?? 'Unknown error';
          print('❌ Client Profile sync failed: $clientProfileError');
        }
      } catch (e) {
        clientProfileError = e.toString();
        print('❌ Client Profile sync error: $clientProfileError');
      }
      
      await _loadSheetRegistry();
      _loadAutoSyncStatus();
      
      // Show appropriate message based on results
      final successCount = [clientsSuccess, ncaSuccess, clientProfileSuccess].where((s) => s).length;
      final totalCount = 3;
      
      if (successCount == totalCount) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Successfully synced:\n• $clientsCount clients\n• $ncaCount NCA entries\n• $clientProfileCount Client Profile entries',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      } else if (successCount > 0) {
        final messages = <String>[];
        if (clientsSuccess) messages.add('$clientsCount clients');
        if (ncaSuccess) messages.add('$ncaCount NCA entries');
        if (clientProfileSuccess) messages.add('$clientProfileCount Client Profile entries');
        
        final errors = <String>[];
        if (!clientsSuccess) errors.add('Clients: ${clientsError ?? "Unknown"}');
        if (!ncaSuccess) errors.add('NCA: ${ncaError ?? "Unknown"}');
        if (!clientProfileSuccess) errors.add('Client Profile: ${clientProfileError ?? "Unknown"}');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✅ Synced: ${messages.join(", ")}\n⚠️ Failed: ${errors.join(", ")}',
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 6),
          ),
        );
      } else {
        throw Exception('All syncs failed. Clients: ${clientsError ?? "Unknown"}, NCA: ${ncaError ?? "Unknown"}, Client Profile: ${clientProfileError ?? "Unknown"}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error syncing: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _syncFromSheets() async {
    setState(() => _isSyncingFromSheets = true);
    
    try {
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('Please log in to sync from Google Sheets');
      }

      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          throw Exception('Session expired. Please log in again.');
        }
      }

      // Sync from sheets for clients, NCA, and Client Profile
      bool clientsSuccess = false;
      bool ncaSuccess = false;
      bool clientProfileSuccess = false;
      int clientsUpdated = 0;
      int clientsCreated = 0;
      int clientsRestored = 0;
      int ncaUpdated = 0;
      int ncaCreated = 0;
      int clientProfileUpdated = 0;
      int clientProfileCreated = 0;
      String? clientsError;
      String? ncaError;
      String? clientProfileError;
      
      // Sync clients
      try {
        final clientsResponse = await supabaseClient.functions.invoke(
          'sync_from_sheets_client_profile',
          body: <String, dynamic>{},
        );
        
        if (clientsResponse.status == 200) {
          final data = clientsResponse.data as Map<String, dynamic>;
          clientsUpdated = data['clients_updated'] ?? 0;
          clientsCreated = data['clients_created'] ?? 0;
          clientsRestored = data['clients_restored'] ?? 0;
          clientsSuccess = true;
        } else {
          clientsError = clientsResponse.data?['error']?.toString() ?? 'Unknown error';
        }
      } catch (e) {
        clientsError = e.toString();
      }
      
      // Sync NCA
      try {
        final ncaResponse = await supabaseClient.functions.invoke(
          'sync_from_sheets_nca',
          body: <String, dynamic>{},
        );
        
        if (ncaResponse.status == 200) {
          final data = ncaResponse.data as Map<String, dynamic>;
          ncaUpdated = data['nca_updated'] ?? 0;
          ncaCreated = data['nca_created'] ?? 0;
          ncaSuccess = true;
        } else {
          ncaError = ncaResponse.data?['error']?.toString() ?? 'Unknown error';
        }
      } catch (e) {
        ncaError = e.toString();
      }
      
      // Sync Client Profile
      try {
        final clientProfileResponse = await supabaseClient.functions.invoke(
          'sync_from_sheets_client_profile',
          body: <String, dynamic>{},
        );
        
        if (clientProfileResponse.status == 200) {
          final data = clientProfileResponse.data as Map<String, dynamic>;
          clientProfileUpdated = data['client_profile_updated'] ?? 0;
          clientProfileCreated = data['client_profile_created'] ?? 0;
          clientProfileSuccess = true;
        } else {
          clientProfileError = clientProfileResponse.data?['error']?.toString() ?? 'Unknown error';
        }
      } catch (e) {
        clientProfileError = e.toString();
      }
      
      // Show results
      final successCount = [clientsSuccess, ncaSuccess, clientProfileSuccess].where((s) => s).length;
      
      if (successCount > 0) {
        final messages = <String>[];
        if (clientsSuccess) {
          messages.add('Clients: ${clientsUpdated} updated, ${clientsCreated} created');
          if (clientsRestored > 0) messages.add('$clientsRestored restored');
        }
        if (ncaSuccess) messages.add('NCA: ${ncaUpdated} updated, ${ncaCreated} created');
        if (clientProfileSuccess) messages.add('Client Profile: ${clientProfileUpdated} updated, ${clientProfileCreated} created');
        
        final errors = <String>[];
        if (!clientsSuccess) errors.add('Clients: ${clientsError ?? "Unknown"}');
        if (!ncaSuccess) errors.add('NCA: ${ncaError ?? "Unknown"}');
        if (!clientProfileSuccess) errors.add('Client Profile: ${clientProfileError ?? "Unknown"}');
        
        String message = 'Synced from Google Sheets!\n${messages.join("\n")}';
        if (errors.isNotEmpty) {
          message += '\n\n⚠️ Failed: ${errors.join(", ")}';
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: errors.isEmpty ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 6),
          ),
        );
        
        // Refresh the client list
        ref.invalidate(clientsProvider);
        // Update last sync time
        _loadAutoSyncStatus();
      } else {
        throw Exception('All syncs failed. Clients: ${clientsError ?? "Unknown"}, NCA: ${ncaError ?? "Unknown"}, Client Profile: ${clientProfileError ?? "Unknown"}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error syncing from sheets: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isSyncingFromSheets = false);
    }
  }

  Future<void> _restoreClients() async {
    setState(() => _isRestoring = true);
    
    try {
      final supabaseClient = Supabase.instance.client;
      final currentUser = supabaseClient.auth.currentUser;
      if (currentUser == null) {
        throw Exception('Please log in to restore clients');
      }

      var session = supabaseClient.auth.currentSession;
      if (session == null) {
        final refreshedSession = await supabaseClient.auth.refreshSession();
        session = refreshedSession.session;
        if (session == null) {
          throw Exception('Session expired. Please log in again.');
        }
      }

      final response = await supabaseClient.functions.invoke(
        'restore_clients',
        body: <String, dynamic>{},
      );

      if (response.status == 200) {
        final data = response.data as Map<String, dynamic>;
        final restored = data['clients_restored'] ?? 0;
        final finalCount = data['final_count'] ?? 0;
        
        String message = 'Restore Complete!\n';
        if (restored > 0) {
          message += 'Restored: $restored clients\n';
        }
        message += 'Total clients now: $finalCount';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: restored > 0 ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 5),
          ),
        );
        // Refresh the client list - force multiple refreshes to ensure it works
        ref.invalidate(clientsProvider);
        // Wait a bit and refresh again to ensure cache is cleared
        await Future.delayed(const Duration(milliseconds: 500));
        ref.invalidate(clientsProvider);
        await Future.delayed(const Duration(milliseconds: 500));
        ref.invalidate(clientsProvider);
        
        // Also try refreshing the current user to trigger auth state change
        final supabaseClient = Supabase.instance.client;
        await supabaseClient.auth.refreshSession();
      } else {
        throw Exception(response.data?['error'] ?? 'Failed to restore clients');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error restoring clients: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isRestoring = false);
    }
  }
  
  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.table_chart, color: profilePurple, size: 24),
            SizedBox(width: 12),
            Text(
              'Google Sheets Sync',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: deepBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Link your Google Sheet for 2-way sync',
          style: TextStyle(
            fontSize: 14,
            color: subtleGrey,
          ),
        ),
        const SizedBox(height: 24),
        if (_sheetId == null) ...[
          TextField(
            controller: _sheetUrlController,
            decoration: InputDecoration(
              labelText: 'Google Sheets URL',
              hintText: 'https://docs.google.com/spreadsheets/d/...',
              prefixIcon: const Icon(Icons.link, color: profilePurple),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _registerSheet,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_link),
              label: Text(_isLoading ? 'Registering...' : 'Link Sheet'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: profilePurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green.shade700),
                    const SizedBox(width: 8),
                    const Text(
                      'Sheet Linked',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _sheetId = null;
                          _sheetUrlController.clear();
                        });
                      },
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Change Sheet'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Sheet ID: ${_sheetId ?? 'N/A'}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (_lastSyncedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last synced: ${DateFormat('dd MMM yyyy HH:mm').format(_lastSyncedAt!)}',
                    style: const TextStyle(fontSize: 12, color: subtleGrey),
                  ),
                ],
              ],
            ),
          ),
          // Show URL input when changing sheet
          if (_sheetId == null) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _sheetUrlController,
              decoration: InputDecoration(
                labelText: 'Google Sheets URL',
                hintText: 'https://docs.google.com/spreadsheets/d/...',
                prefixIcon: const Icon(Icons.link, color: profilePurple),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _registerSheet,
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_link),
                label: Text(_isLoading ? 'Registering...' : 'Link New Sheet'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: profilePurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (_secretToken != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.orange),
                      SizedBox(width: 8),
                      Text(
                        'Secret Token (for Apps Script)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    _secretToken!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Auto-sync toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.sync, color: profilePurple, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Auto-Sync',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: deepBlue,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: _autoSyncEnabled,
                        onChanged: _toggleAutoSync,
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _autoSyncEnabled
                        ? 'Clients will automatically sync to Google Sheets every hour and when modified'
                        : 'Auto-sync is disabled. Use manual sync buttons below.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (_lastSyncedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Last synced: ${_formatDateTime(_lastSyncedAt!)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Restore button (if clients are missing)
            ElevatedButton.icon(
              onPressed: (_isSyncing || _isSyncingFromSheets || _isRestoring) ? null : _restoreClients,
              icon: _isRestoring
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.restore),
              label: Text(_isRestoring ? 'Restoring...' : 'Restore My Clients'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: (_isSyncing || _isSyncingFromSheets || _isRestoring) ? null : _syncToSheets,
                  icon: _isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload),
                  label: Text(_isSyncing ? 'Syncing...' : 'Sync to Sheets'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: (_isSyncing || _isSyncingFromSheets || _isRestoring) ? null : _syncFromSheets,
                  icon: _isSyncingFromSheets
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download),
                  label: Text(_isSyncingFromSheets ? 'Syncing...' : 'Sync from Sheets'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

