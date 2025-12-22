import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:url_launcher/url_launcher.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../../config.dart';
import '../../services/photo_picker_service.dart';
import '../../widgets/uppercase_text_field.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../shared/universal_text_formatters.dart';
import '../../shared/indian_currency_formatter.dart';
import '../../widgets/money_field_with_watermark.dart';
import '../../widgets/best_time_to_call_picker.dart';
import '../goal_identification/risk_appetite_tracker.dart';

class ClientProfileScreen extends ConsumerStatefulWidget {
  final String clientId;
  final bool isNewClient;

  const ClientProfileScreen({
    super.key,
    required this.clientId,
    this.isNewClient = false,
  });

  @override
  ConsumerState<ClientProfileScreen> createState() => _ClientProfileScreenState();
}

class _ClientProfileScreenState extends ConsumerState<ClientProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color profilePurple = Color(0xFF8B5CF6);

  // Text controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _panController = TextEditingController();
  
  // Profile picture
  File? _profilePicture;
  final _sipAmountController = TextEditingController();
  final _aumController = TextEditingController();
  final _areaController = TextEditingController();
  final _sourceController = TextEditingController();
  final _sourcedByController = TextEditingController();
  final _notesController = TextEditingController();
  final _occupationController = TextEditingController();
  final _dependantsController = TextEditingController();
  final _investmentAgeController = TextEditingController();
  
  // Source Profile controllers
  final _clientCreationYearController = TextEditingController();
  final _sourceDescriptionController = TextEditingController();
  
  // Product Profile controllers
  final _termController = TextEditingController();
  final _healthController = TextEditingController();
  final _paController = TextEditingController();
  final _swpCorpusController = TextEditingController();
  final _pmsAifController = TextEditingController();
  final _lasController = TextEditingController();
  final _liPremiumController = TextEditingController();
  final _ulipsController = TextEditingController();
  
  // Birthmonth controller (auto-filled from dateOfBirth)
  final _birthmonthController = TextEditingController();

  // Form values (nullable in UI; defaults applied by validator)
  DateTime? _dateOfBirth;
  String? _riskProfile = 'moderate';
  String? _gender = 'MALE';
  String? _maritalStatus = 'SINGLE';
  String? _incomeGroup = 'MEDIUM';
  bool _newsletterOptIn = true;
  String? _bestCallTime; // Format: "morning", "afternoon", "evening", or "HH:mm" for custom

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasUnsavedChanges = false;

  // Keep a copy of the loaded client to diff precisely
  Client? _originalClient;

  final NumberFormat _currencyFormatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  // ---------- Allowed sets & guards ----------
  static const _riskSet = {'conservative', 'moderately conservative', 'moderate', 'moderately aggressive', 'aggressive'};
  
  // Display names for risk profiles
  static const Map<String, String> _riskDisplayNames = {
    'conservative': 'Conservative',
    'moderately conservative': 'Moderately Conservative', 
    'moderate': 'Moderate',
    'moderately aggressive': 'Moderately Aggressive',
    'aggressive': 'Aggressive',
  };
  static const _genderSet = {'MALE', 'FEMALE', 'OTHER'};
  static const _maritalSet = {'SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'};
  static const _incomeSet = {'LOW', 'MEDIUM', 'HIGH'};

  T? _safe<T>(T? value, Iterable<T> allowed) {
    if (value == null) return null;
    return allowed.contains(value) ? value : null;
  }

  String? _normalizeGenderWord(String? g) {
    if (g == null) return null;
    final t = g.trim().toLowerCase();
    switch (t) {
      case 'm':
      case 'male':
        return 'MALE';
      case 'f':
      case 'female':
        return 'FEMALE';
      case 'o':
      case 'other':
      case 'others':
        return 'OTHER';
      default:
        return null;
    }
  }

  void _onFieldChanged() {
    if (!mounted) return;
    if (!_isLoading && (widget.isNewClient || _originalClient != null)) {
      setState(() {
        _hasUnsavedChanges = _hasChanges();
      });
    }
  }

  /// Save profile picture to persistent storage and return the path
  Future<String?> _saveProfilePictureToStorage(File imageFile) async {
    try {
      // Get the application documents directory
      final directory = await getApplicationDocumentsDirectory();
      final profilePicturesDir = Directory(path.join(directory.path, 'profile_pictures'));
      
      // Create the directory if it doesn't exist
      if (!await profilePicturesDir.exists()) {
        await profilePicturesDir.create(recursive: true);
      }
      
      // Generate a unique filename using client ID and timestamp
      final clientId = widget.isNewClient ? 'new_${DateTime.now().millisecondsSinceEpoch}' : widget.clientId;
      final fileName = '${clientId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = path.join(profilePicturesDir.path, fileName);
      
      // Copy the file to the persistent location
      final savedFile = await imageFile.copy(filePath);
      return savedFile.path;
    } catch (e) {
      print('Error saving profile picture: $e');
      return null;
    }
  }

  /// Ensures all dropdown values are valid before building the UI
  void _validateDropdownValues() {
    // Risk profile: default to 'MODERATE' if invalid
    _riskProfile = _safe(_riskProfile, _riskSet) ?? 'moderate';

    // Gender: normalize codes/words then validate
    _gender = _normalizeGenderWord(_gender);
    _gender = _safe(_gender, _genderSet) ?? 'MALE';

    // Marital + Income: validate or default
    _maritalStatus = _safe(_maritalStatus, _maritalSet) ?? 'SINGLE';
    _incomeGroup = _safe(_incomeGroup, _incomeSet) ?? 'MEDIUM';
  }

  @override
  void initState() {
    super.initState();

    // Track changes
    for (final c in [
      _nameController,
      _ageController,
      _emailController,
      _phoneController,
      _addressController,
      _aadhaarController,
      _panController,
      _sipAmountController,
      _aumController,
      _areaController,
      _sourceController,
      _sourcedByController,
      _notesController,
      _occupationController,
      _dependantsController,
      _investmentAgeController,
      _clientCreationYearController,
      _sourceDescriptionController,
      _termController,
      _healthController,
      _paController,
      _swpCorpusController,
      _pmsAifController,
      _lasController,
      _liPremiumController,
      _ulipsController,
    ]) {
      c.addListener(_onFieldChanged);
    }

    // No PAN restrictions - allow any format

    if (!widget.isNewClient) {
      _loadClientData();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _aadhaarController.dispose();
    _panController.dispose();
    _sipAmountController.dispose();
    _aumController.dispose();
    _areaController.dispose();
    _sourceController.dispose();
    _sourcedByController.dispose();
    _notesController.dispose();
    _occupationController.dispose();
    _dependantsController.dispose();
    _investmentAgeController.dispose();
    // Source Profile controllers
    _clientCreationYearController.dispose();
    _sourceDescriptionController.dispose();
    // Product Profile controllers
    _termController.dispose();
    _healthController.dispose();
    _paController.dispose();
    _swpCorpusController.dispose();
    _pmsAifController.dispose();
    _lasController.dispose();
      _liPremiumController.dispose();
      _ulipsController.dispose();
      _birthmonthController.dispose();
    super.dispose();
  }

  bool _hasChanges() {
    if (widget.isNewClient) {
      final anyField =
          _nameController.text.isNotEmpty ||
          _ageController.text.isNotEmpty ||
          _emailController.text.isNotEmpty ||
          _phoneController.text.isNotEmpty ||
          _addressController.text.isNotEmpty ||
          _aadhaarController.text.isNotEmpty ||
          _panController.text.isNotEmpty ||
          _sipAmountController.text.isNotEmpty ||
          _aumController.text.isNotEmpty ||
          _areaController.text.isNotEmpty ||
          _sourceController.text.isNotEmpty ||
          _sourcedByController.text.isNotEmpty ||
          _notesController.text.isNotEmpty ||
          _occupationController.text.isNotEmpty ||
          _dependantsController.text.isNotEmpty ||
          _investmentAgeController.text.isNotEmpty ||
          _dateOfBirth != null ||
          _riskProfile != 'moderate' ||
          _gender != 'Male' ||
          _maritalStatus != 'Single' ||
          _incomeGroup != 'Medium' ||
          _newsletterOptIn != true;
      return anyField;
    }

    if (_originalClient == null) return false;

    bool neq(String? a, String? b) => (a ?? '') != (b ?? '');

    final sip = _sipAmountController.text.isEmpty ? null : double.tryParse(_sipAmountController.text);
    final aum = _aumController.text.isEmpty ? null : double.tryParse(_aumController.text);
    final dependants = _dependantsController.text.isEmpty ? null : int.tryParse(_dependantsController.text);
    final investmentAge = _investmentAgeController.text.isEmpty ? null : int.tryParse(_investmentAgeController.text);

    final hasDiff =
        _nameController.text != _originalClient!.name ||
        int.tryParse(_ageController.text) != _originalClient!.age ||
        _riskProfile != _originalClient!.riskProfile ||
        neq(_emailController.text, _originalClient!.email) ||
        neq(_phoneController.text, _originalClient!.phone) ||
        neq(_addressController.text, _originalClient!.address) ||
        neq(_aadhaarController.text, _originalClient!.aadhaarNumber) ||
        neq(_panController.text, _originalClient!.panNumber) ||
        sip != _originalClient!.sipAmount ||
        aum != _originalClient!.aum ||
        _dateOfBirth != _originalClient!.dateOfBirth ||
        _newsletterOptIn != (_originalClient!.newsletterOptIn ?? true) ||
        neq(_areaController.text, _originalClient!.area) ||
        neq(_sourceController.text, _originalClient!.source) ||
        neq(_sourcedByController.text, _originalClient!.sourcedBy) ||
        neq(_notesController.text, _originalClient!.notes) ||
        _gender != (_originalClient!.gender ?? 'Male') ||
        _maritalStatus != (_originalClient!.maritalStatus ?? 'Single') ||
        neq(_occupationController.text, _originalClient!.occupation) ||
        _incomeGroup != (_originalClient!.incomeGroup ?? 'Medium') ||
        dependants != _originalClient!.dependants ||
        investmentAge != _originalClient!.investmentAge;

    return hasDiff;
  }

  Future<bool> _confirmLeaveIfDirty() async {
    if (_hasChanges()) {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Unsaved changes'),
          content: const Text('You have unsaved changes. Are you sure you want to leave?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Leave'),
            ),
          ],
        ),
      );
      return result ?? false;
    }
    return true;
  }

  Future<void> _loadClientData() async {
    setState(() => _isLoading = true);
    try {
      Client client;

      if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
        final supabaseService = ref.read(supabaseDataServiceProvider);
        client = await supabaseService.getClient(widget.clientId);
      } else {
        final firestoreService = ref.read(firestoreServiceProvider);
        client = await firestoreService.getClient(widget.clientId);
      }

      // Populate form fields
      _nameController.text = client.name;
      _ageController.text = client.age.toString();

      // Risk profile (validated)
      _riskProfile = _riskSet.contains(client.riskProfile) ? client.riskProfile : 'moderate';

      if (client.email != null) _emailController.text = client.email!;
      if (client.phone != null) _phoneController.text = client.phone!;
      if (client.address != null) _addressController.text = client.address!;
      if (client.aadhaarNumber != null) _aadhaarController.text = client.aadhaarNumber!;
      if (client.panNumber != null) _panController.text = client.panNumber!;
      if (client.sipAmount != null) _sipAmountController.text = client.sipAmount!.toStringAsFixed(0);
      if (client.aum != null) _aumController.text = client.aum!.toStringAsFixed(0);
      if (client.dateOfBirth != null) {
        _dateOfBirth = client.dateOfBirth;
        _birthmonthController.text = DateFormat('MMMM').format(_dateOfBirth!);
      }
      if (client.newsletterOptIn != null) _newsletterOptIn = client.newsletterOptIn!;
      if (client.area != null) _areaController.text = client.area!;
      if (client.source != null) _sourceController.text = client.source!;
      if (client.sourcedBy != null) _sourcedByController.text = client.sourcedBy!;
      if (client.notes != null) _notesController.text = client.notes!;
      if (client.occupation != null) _occupationController.text = client.occupation!;

      // Load profile picture if path exists
      if (client.profilePicturePath != null) {
        final profilePictureFile = File(client.profilePicturePath!);
        if (await profilePictureFile.exists()) {
          _profilePicture = profilePictureFile;
        }
      }

      // Gender may be code; normalize then validate
      _gender = _normalizeGenderWord(client.gender) ?? 'Male';

      // Marital status (validated)
      if (client.maritalStatus != null) {
        _maritalStatus = _maritalSet.contains(client.maritalStatus!) ? client.maritalStatus! : 'Single';
      }

      // Income group (validated)
      if (client.incomeGroup != null) {
        _incomeGroup = _incomeSet.contains(client.incomeGroup!) ? client.incomeGroup! : 'Medium';
      }

      if (client.dependants != null) _dependantsController.text = client.dependants.toString();
      if (client.investmentAge != null) _investmentAgeController.text = client.investmentAge.toString();
      if (client.bestCallTime != null) _bestCallTime = client.bestCallTime;
      
      // Source Profile fields
      if (client.clientCreationYear != null) _clientCreationYearController.text = client.clientCreationYear.toString();
      if (client.sourceDescription != null) _sourceDescriptionController.text = client.sourceDescription!;
      
      // Product Profile fields
      if (client.term != null) _termController.text = client.term!.toStringAsFixed(0);
      if (client.health != null) _healthController.text = client.health!.toStringAsFixed(0);
      if (client.pa != null) _paController.text = client.pa!.toStringAsFixed(0);
      if (client.swpCorpus != null) _swpCorpusController.text = client.swpCorpus!.toStringAsFixed(0);
      if (client.pmsAif != null) _pmsAifController.text = client.pmsAif!.toStringAsFixed(0);
      if (client.las != null) _lasController.text = client.las!.toStringAsFixed(0);
      if (client.liPremium != null) _liPremiumController.text = client.liPremium!.toStringAsFixed(0);
      if (client.ulips != null) _ulipsController.text = client.ulips!.toStringAsFixed(0);

      _originalClient = client;

      // Final validation to ensure all dropdown values are valid
      _validateDropdownValues();

      if (!mounted) return;
      setState(() => _hasUnsavedChanges = false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading client data: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveClient() async {
    // No validation required - allow saving incomplete data

    if (!widget.isNewClient && _originalClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Original client data not loaded. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Safe parsing
      final age = int.tryParse(_ageController.text);
      final sipAmount = _sipAmountController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_sipAmountController.text.trim());
      final aum = _aumController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_aumController.text.trim());
      final dependants = _dependantsController.text.trim().isEmpty
          ? null
          : int.tryParse(_dependantsController.text.trim());
      final investmentAge = _investmentAgeController.text.trim().isEmpty
          ? null
          : int.tryParse(_investmentAgeController.text.trim());
      
      // Parse Source Profile fields
      final clientCreationYear = _clientCreationYearController.text.trim().isEmpty
          ? null
          : int.tryParse(_clientCreationYearController.text.trim());
      
      // Parse Product Profile fields
      final term = _termController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_termController.text.trim());
      final health = _healthController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_healthController.text.trim());
      final pa = _paController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_paController.text.trim());
      final swpCorpus = _swpCorpusController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_swpCorpusController.text.trim());
      final pmsAif = _pmsAifController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_pmsAifController.text.trim());
      final las = _lasController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_lasController.text.trim());
      final liPremium = _liPremiumController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_liPremiumController.text.trim());
      final ulips = _ulipsController.text.trim().isEmpty
          ? null
          : IndianCurrencyFormatter.extractValue(_ulipsController.text.trim());

      // Re-validate critical dropdowns before save
      _validateDropdownValues();

      // Save profile picture to persistent storage if it exists
      String? profilePicturePath;
      if (_profilePicture != null) {
        profilePicturePath = await _saveProfilePictureToStorage(_profilePicture!);
      }

      // Calculate client flags
      final flags = _calculateClientFlags();

      final client = Client(
        id: widget.isNewClient ? '' : widget.clientId,
        name: _nameController.text.trim(),
        age: age ?? 0,
        riskProfile: _riskProfile ?? 'moderate',
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        aadhaarNumber: _aadhaarController.text.trim().isEmpty ? null : _aadhaarController.text.trim(),
        panNumber: _panController.text.trim().isEmpty ? null : _panController.text.trim(),
        dematAccountNumber: widget.isNewClient ? null : _originalClient?.dematAccountNumber,
        sipAmount: sipAmount,
        aum: aum,
        hlv: widget.isNewClient ? null : _originalClient?.hlv,
        mediclaimNeed: widget.isNewClient ? null : _originalClient?.mediclaimNeed,
        area: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
        source: _sourceController.text.trim().isEmpty ? null : _sourceController.text.trim(),
        sourcedBy: _sourcedByController.text.trim().isEmpty ? null : _sourcedByController.text.trim(),
        dateOfBirth: _dateOfBirth,
        newsletterOptIn: _newsletterOptIn,
        // New fields
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        gender: _gender ?? 'Male',
        maritalStatus: _maritalStatus ?? 'Single',
        occupation: _occupationController.text.trim().isEmpty ? null : _occupationController.text.trim(),
        incomeGroup: _incomeGroup ?? 'Medium',
        dependants: dependants,
        investmentAge: investmentAge,
        // Client flags
        zeroSip: flags['zeroSip'],
        zeroAum: flags['zeroAum'],
        noGoals: flags['noGoals'],
        // Best time to call
        bestCallTime: _bestCallTime,
        // Source Profile fields
        clientCreationYear: clientCreationYear,
        sourceDescription: _sourceDescriptionController.text.trim().isEmpty ? null : _sourceDescriptionController.text.trim(),
        // Product Profile fields
        term: term,
        health: health,
        pa: pa,
        swpCorpus: swpCorpus,
        pmsAif: pmsAif,
        las: las,
        liPremium: liPremium,
        ulips: ulips,
        // Preserve existing data when editing
        insurances: widget.isNewClient ? null : _originalClient?.insurances,
        goals: widget.isNewClient ? null : _originalClient?.goals,
        touchpoints: widget.isNewClient ? null : _originalClient?.touchpoints,
        meetings: widget.isNewClient ? null : _originalClient?.meetings,
        goalIdentificationTools: widget.isNewClient ? null : _originalClient?.goalIdentificationTools,
        netWorthHistory: widget.isNewClient ? const [] : (_originalClient?.netWorthHistory ?? const []),
        events: widget.isNewClient ? const [] : (_originalClient?.events ?? const []),
        tasks: widget.isNewClient ? const [] : (_originalClient?.tasks ?? const []),
        assignedMfdUserId: widget.isNewClient ? null : _originalClient?.assignedMfdUserId,
        profilePicturePath: profilePicturePath,
      );

      if (widget.isNewClient) {
        if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
          final supabaseService = ref.read(supabaseDataServiceProvider);
          await supabaseService.addClient(client);
        } else {
          final firestoreService = ref.read(firestoreServiceProvider);
          await firestoreService.addClient(client);
        }

        if (!mounted) return;
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Client added successfully')),
        );
        
        // Show Risk Appetite Tool modal dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(16),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200, maxHeight: 800),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: RiskAppetiteTrackerScreen(clientId: client.id),
            ),
          ),
        );
        
        // Navigate back using GoRouter
        if (mounted) {
          try {
            context.go('/clients');
          } catch (e) {
            print('Navigation error: $e');
            // Fallback to pop if GoRouter fails
            if (Navigator.canPop(context)) {
              Navigator.pop(context, true);
            }
          }
        }
      } else {
        if (AppConfig.supabaseUrl.isNotEmpty && AppConfig.supabaseAnonKey.isNotEmpty) {
          // Use provider to trigger auto-sync
          await ref.read(updateClientProvider(client).future);
        } else {
          final firestoreService = ref.read(firestoreServiceProvider);
          await firestoreService.updateClient(client);
        }

        if (!mounted) return;

        // Invalidate providers first
        ref.invalidate(clientsProvider);
        ref.invalidate(selectedClientProvider(widget.clientId));

        setState(() => _hasUnsavedChanges = false);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Client updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        // Return to previous screen with success indicator
        if (mounted) {
          if (Navigator.canPop(context)) {
            Navigator.pop(context, true);
          } else {
            // Fallback navigation if can't pop
            try {
              context.go('/clients/${widget.clientId}');
            } catch (e) {
              print('Navigation error: $e');
            }
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      print('Error saving client: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving client: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _selectDateOfBirth() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _dateOfBirth ?? DateTime(now.year - 30, now.month, now.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (picked != null) {
      setState(() {
        _dateOfBirth = picked;
        _birthmonthController.text = DateFormat('MMMM').format(picked);

        // Accurate age (accounts for month/day)
        int age = now.year - picked.year;
        if (now.month < picked.month || (now.month == picked.month && now.day < picked.day)) {
          age--;
        }
        _ageController.text = age.toString();
      });
      _onFieldChanged();
    }
  }

  // Calculate client flags based on current data
  Map<String, bool> _calculateClientFlags() {
    final sipAmount = _sipAmountController.text.isEmpty 
        ? 0.0 
        : IndianCurrencyFormatter.extractValue(_sipAmountController.text);
    final aumAmount = _aumController.text.isEmpty 
        ? 0.0 
        : IndianCurrencyFormatter.extractValue(_aumController.text);
    final noGoals = _originalClient?.noGoals ?? (_originalClient?.goals?.isEmpty ?? true);

    print('DEBUG: Client flags - SIP: $sipAmount, AUM: $aumAmount, Goals: ${_originalClient?.goals?.length ?? 0}, NoGoals: $noGoals');

    return {
      'zeroSip': sipAmount <= 0,
      'zeroAum': aumAmount <= 0,
      'noGoals': noGoals,
    };
  }

  // Build client flag labels
  Widget _buildClientFlagLabels() {
    final flags = _calculateClientFlags();
    final flagLabels = <Widget>[];

    if (flags['zeroSip'] == true) {
      flagLabels.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: errorRed.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: errorRed.withOpacity(0.3)),
          ),
          child: Text(
            'Zero SIP',
            style: TextStyle(
              color: errorRed,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    if (flags['zeroAum'] == true) {
      flagLabels.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: warningOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: warningOrange.withOpacity(0.3)),
          ),
          child: Text(
            'Zero AUM',
            style: TextStyle(
              color: warningOrange,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    if (flags['noGoals'] == true) {
      flagLabels.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: profilePurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: profilePurple.withOpacity(0.3)),
          ),
          child: Text(
            'No Goals',
            style: TextStyle(
              color: profilePurple,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    if (flagLabels.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: flagLabels,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    try {
      // Ensure all dropdown values are valid before building the UI
      _validateDropdownValues();

      return PopScope(
        canPop: !_hasUnsavedChanges,
        onPopInvokedWithResult: (bool didPop, dynamic result) async {
          if (didPop) return;
          if (_hasUnsavedChanges) {
            final canLeave = await _confirmLeaveIfDirty();
            if (canLeave && mounted) {
              try {
                context.go('/clients');
              } catch (e) {
                if (Navigator.canPop(context)) {
                  Navigator.of(context).pop();
                }
              }
            }
          } else {
            // If no unsaved changes, allow immediate navigation
            if (mounted) {
              try {
                context.go('/clients');
              } catch (e) {
                if (Navigator.canPop(context)) {
                  Navigator.of(context).pop();
                }
              }
            }
          }
        },
        child: Scaffold(
          backgroundColor: softWhite,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: deepBlue),
              tooltip: 'Back',
              onPressed: () async {
                final canLeave = await _confirmLeaveIfDirty();
                if (canLeave && mounted) {
                  try {
                    context.go('/clients');
                  } catch (e) {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  }
                }
              },
            ),
            title: Text(
              widget.isNewClient
                  ? 'Add New Client'
                  : 'Edit Client Profile${_hasUnsavedChanges ? ' *' : ''}',
              style: const TextStyle(
                color: deepBlue,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveClient,
                  icon: _isSaving 
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save, size: 18),
                  label: Text(_isSaving ? 'Saving...' : 'Save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: successGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Source Profile Section
                        _buildModernSectionCard(
                          'Source Profile',
                          Icons.source,
                          warningOrange,
                          [
                            _buildModernTextField(
                              controller: _clientCreationYearController,
                              label: 'Client Creation Year',
                              icon: Icons.calendar_today,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _sourceController,
                              label: 'Source',
                              icon: Icons.source,
                              hint: 'Natural market, business club, social club, referral, etc.',
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _sourceDescriptionController,
                              label: 'Source Description',
                              icon: Icons.description,
                              maxLines: 2,
                            ),
                          ],
                        ),

                        // 2. Client Personal Profile Section
                        _buildModernSectionCard(
                          'Client Personal Profile',
                          Icons.person,
                          profilePurple,
                          [
                            _buildModernTextField(
                              controller: _nameController,
                              label: 'Client Name',
                              icon: Icons.person,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                                UppercaseTextFormatter(),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _notesController,
                              label: 'Notes',
                              icon: Icons.note,
                              maxLines: 3,
                              hint: 'Additional information about the client',
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildModernDateField(),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildModernTextField(
                                    controller: _birthmonthController,
                                    label: 'Birthmonth',
                                    icon: Icons.calendar_month,
                                    enabled: false, // Auto-filled from date of birth
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildModernDropdownField(
                                    'Gender',
                                    Icons.person_outline,
                                    _safe(_normalizeGenderWord(_gender), _genderSet),
                                    _genderSet.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                    (value) {
                                      if (value != null) {
                                        setState(() => _gender = value);
                                        _onFieldChanged();
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildModernDropdownField(
                                    'Marital Status',
                                    Icons.favorite,
                                    _safe(_maritalStatus, _maritalSet),
                                    _maritalSet.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                    (value) {
                                      if (value != null) {
                                        setState(() => _maritalStatus = value);
                                        _onFieldChanged();
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildModernTextField(
                                      controller: _occupationController,
                                      label: 'Occupation',
                                      icon: Icons.work,
                                      hint: 'e.g., Software Engineer',
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                                        UppercaseTextFormatter(),
                                      ],
                                    ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildModernDropdownField(
                                    'Income Group',
                                    Icons.attach_money,
                                    _safe(_incomeGroup, _incomeSet),
                                    _incomeSet.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                                    (value) {
                                      if (value != null) {
                                        setState(() => _incomeGroup = value);
                                        _onFieldChanged();
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _dependantsController,
                              label: 'Dependants',
                              icon: Icons.family_restroom,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              validator: (v) {
                                if (v == null || v.isEmpty) return null;
                                final dependants = int.tryParse(v);
                                if (dependants == null || dependants < 0) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _phoneController,
                              label: 'Contact no.',
                              icon: Icons.phone,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s\(\)]')),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _emailController,
                              label: 'Email ID',
                              icon: Icons.email,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            _buildModernTextField(
                              controller: _areaController,
                              label: 'Area',
                              icon: Icons.location_on,
                            ),
                            const SizedBox(height: 16),
                            _buildModernDropdownField(
                              'Client Risk Profile',
                              Icons.trending_up,
                              _safe(_riskProfile, _riskSet),
                              _riskSet.map((e) => DropdownMenuItem(
                                value: e, 
                                child: Text(_riskDisplayNames[e] ?? e)
                              )).toList(),
                              (value) {
                                if (value != null) {
                                  setState(() => _riskProfile = value);
                                  _onFieldChanged();
                                }
                              },
                            ),
                          ],
                        ),

                        // 3. Product Profile Section
                        _buildModernSectionCard(
                          'Product Profile',
                          Icons.shopping_bag,
                          successGreen,
                          [
                            MoneyFieldWithWatermark(
                              controller: _aumController,
                              label: 'Total AUM of Client',
                              hint: 'Enter AUM amount',
                              icon: Icons.account_balance_wallet,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final aum = IndianCurrencyFormatter.extractValue(value);
                                  if (aum <= 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _sipAmountController,
                              label: 'SIP',
                              hint: 'Enter SIP amount',
                              icon: Icons.currency_rupee,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final sip = IndianCurrencyFormatter.extractValue(value);
                                  if (sip <= 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _termController,
                              label: 'Term',
                              hint: 'Enter Term insurance amount',
                              icon: Icons.security,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _healthController,
                              label: 'Health',
                              hint: 'Enter Health insurance amount',
                              icon: Icons.health_and_safety,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _paController,
                              label: 'PA',
                              hint: 'Enter PA insurance amount',
                              icon: Icons.emergency,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _swpCorpusController,
                              label: 'SWP Corpus',
                              hint: 'Enter SWP Corpus amount',
                              icon: Icons.trending_down,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _pmsAifController,
                              label: 'PMS AIF',
                              hint: 'Enter PMS AIF amount',
                              icon: Icons.account_balance,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _lasController,
                              label: 'LAS',
                              hint: 'Enter LAS amount',
                              icon: Icons.money_off,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _liPremiumController,
                              label: 'LI Premium (Savings Plan)',
                              hint: 'Enter Life Insurance Premium amount',
                              icon: Icons.savings,
                            ),
                            const SizedBox(height: 16),
                            MoneyFieldWithWatermark(
                              controller: _ulipsController,
                              label: 'ULIPs',
                              hint: 'Enter ULIPs amount',
                              icon: Icons.attach_money,
                            ),
                          ],
                        ),

                        // 4. Servicing Section
                        _buildModernSectionCard(
                          'Servicing',
                          Icons.handshake,
                          primaryGold,
                          [
                            Consumer(
                              builder: (context, ref, child) {
                                if (widget.isNewClient) {
                                  return const Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.touch_app, color: primaryGold, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'Touchpoints: 0',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: deepBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 16),
                                      Row(
                                        children: [
                                          Icon(Icons.flag, color: primaryGold, size: 20),
                                          SizedBox(width: 8),
                                          Text(
                                            'Goals Mapped: 0',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: deepBlue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );
                                }
                                
                                final client = ref.watch(selectedClientProvider(widget.clientId));
                                final touchpointsCount = client?.touchpoints?.length ?? 0;
                                final goalsCount = client?.goals?.length ?? 0;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.touch_app, color: primaryGold, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Touchpoints: $touchpointsCount',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: deepBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Icon(Icons.flag, color: primaryGold, size: 20),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Goals Mapped: $goalsCount',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: deepBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                        
                         const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
        ),
      );
    } catch (e) {
      // Error screen to avoid blank UI if something throws in build
      return Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text(
                'There was an error loading the client form.',
                style: TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Error: $e',
                style: const TextStyle(color: Colors.red),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _riskProfile = 'moderate';
                    _gender = 'Male';
                    _maritalStatus = 'Single';
                    _incomeGroup = 'Medium';
                  });
                },
                child: const Text('Reset Form'),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const Divider(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildProfilePictureSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Picture',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () => _showProfilePictureDialog(),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: Colors.grey[300]!, width: 2),
                ),
                child: _profilePicture != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.file(
                          _profilePicture!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.grey,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => _showProfilePictureDialog(),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Change Photo'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue[600],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfilePictureDialog() async {
    final selectedImage = await PhotoPickerService.showImagePickerDialog(context);
    if (selectedImage != null) {
      // Update the profile picture
      setState(() {
        _profilePicture = selectedImage;
      });
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated successfully!')),
        );
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? hint,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        hintText: hint,
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      textCapitalization: textCapitalization,
    );
  }

  /// Builds a text field that automatically converts all letters to uppercase
  Widget _buildUppercaseTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? additionalFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
    String? hint,
    bool preserveSelection = true,
  }) {
    return UppercaseTextFormField(
      controller: controller,
      label: label,
      icon: icon,
      keyboardType: keyboardType,
      additionalFormatters: additionalFormatters,
      maxLines: maxLines,
      validator: validator,
      hint: hint,
      preserveSelection: preserveSelection,
    );
  }

  Widget _buildModernSectionCard(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? hint,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryGold),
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
          borderSide: const BorderSide(color: primaryGold, width: 2),
        ),
        filled: true,
        fillColor: softWhite,
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      validator: validator,
      textCapitalization: textCapitalization,
    );
  }

  Widget _buildModernDropdownField(
    String label,
    IconData icon,
    String? value,
    List<DropdownMenuItem<String>> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primaryGold),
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
          borderSide: const BorderSide(color: primaryGold, width: 2),
        ),
        filled: true,
        fillColor: softWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _buildModernDateField() {
    return InkWell(
      onTap: _selectDateOfBirth,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date of Birth',
          prefixIcon: const Icon(Icons.calendar_today, color: primaryGold),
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
            borderSide: const BorderSide(color: primaryGold, width: 2),
          ),
          filled: true,
          fillColor: softWhite,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        child: Text(
          _dateOfBirth == null
              ? 'Select Date'
              : DateFormat('dd/MM/yyyy').format(_dateOfBirth!),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildBestTimeToCallField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: subtleGrey.withOpacity(0.3)),
      ),
      child: BestTimeToCallPicker(
        initialValue: _bestCallTime,
        onChanged: (value) {
          setState(() {
            _bestCallTime = value;
            _onFieldChanged();
          });
        },
      ),
    );
  }

  Widget _buildModernProfilePictureSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Picture',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: deepBlue,
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () => _showProfilePictureDialog(),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(color: primaryGold, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _profilePicture != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.file(
                          _profilePicture!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(
                        Icons.person,
                        size: 60,
                        color: primaryGold,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: ElevatedButton.icon(
              onPressed: () => _showProfilePictureDialog(),
              icon: const Icon(Icons.camera_alt, size: 16),
              label: const Text('Change Photo'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: subtleGrey.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryGold, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: deepBlue,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: subtleGrey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: successGreen,
          ),
        ],
      ),
    );
  }

  List<List<String>> _buildClientRows(List<Client> clients) {
    return clients.map((client) {
      return [
        client.name,
        client.age.toString(),
        client.riskProfile,
        _formatCurrency(client.aum),
        _formatCurrency(client.sipAmount),
        client.email?.trim().isNotEmpty == true ? client.email!.trim() : '-',
        client.phone?.trim().isNotEmpty == true ? client.phone!.trim() : '-',
      ];
    }).toList();
  }

  String _formatCurrency(double? value) {
    if (value == null || value == 0) {
      return '₹0';
    }
    return _currencyFormatter.format(value);
  }
}

