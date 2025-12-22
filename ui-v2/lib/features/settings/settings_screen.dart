import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../data/providers/language_provider.dart';
import '../../data/providers/currency_provider.dart';
import '../../services/google_sync_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color settingsPurple = Color(0xFF8B5CF6);

  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  String _selectedLanguage = 'English';
  String _selectedCurrency = 'Indian Rupee (₹)';
  double _fontSize = 16.0;
  bool _autoBackup = true;
  bool _biometricAuth = false;
  
  final List<String> _languages = ['English', 'हिंदी (Hindi)', 'ગુજરાતી (Gujarati)', 'मराठी (Marathi)'];
  List<String> _currencies = ['INR', 'USD', 'EUR', 'GBP'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
    // Pre-initialize Google sync service silently
    // Ignore errors - UI will handle explicit sign-in/sync
    GoogleSyncService.instance.initialize();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      _emailNotifications = prefs.getBool('emailNotifications') ?? true;
      _pushNotifications = prefs.getBool('pushNotifications') ?? true;
      _selectedLanguage = prefs.getString('selectedLanguage') ?? 'English';
      _selectedCurrency = prefs.getString('selectedCurrency') ?? 'Indian Rupee (₹)';
      _fontSize = prefs.getDouble('fontSize') ?? 16.0;
      _autoBackup = prefs.getBool('autoBackup') ?? true;
      _biometricAuth = prefs.getBool('biometricAuth') ?? false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    await prefs.setBool('notificationsEnabled', _notificationsEnabled);
    await prefs.setBool('emailNotifications', _emailNotifications);
    await prefs.setBool('pushNotifications', _pushNotifications);
    await prefs.setString('selectedLanguage', _selectedLanguage);
    await prefs.setString('selectedCurrency', _selectedCurrency);
    await prefs.setDouble('fontSize', _fontSize);
    await prefs.setBool('autoBackup', _autoBackup);
    await prefs.setBool('biometricAuth', _biometricAuth);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
      
      // Apply settings immediately
      _applySettings();
    }
  }

  void _applySettings() {
    // Apply dark mode
    if (_isDarkMode) {
      // TODO: Implement dark theme
      print('Dark mode enabled');
    } else {
      // TODO: Implement light theme
      print('Light mode enabled');
    }
    
    // Apply font size
    print('Font size set to: ${_fontSize.toStringAsFixed(1)}');
    
    // Apply language - actually change the app locale
    _changeAppLanguage(_selectedLanguage);
    
    // Apply currency - actually change the app currency
    _changeAppCurrency(_selectedCurrency);
  }

  void _changeAppLanguage(String language) {
    // Map language names to locale codes
    String localeCode = 'en'; // default
    
    if (language.contains('हिंदी') || language.contains('Hindi')) {
      localeCode = 'hi';
    } else if (language.contains('ગુજરાતી') || language.contains('Gujarati')) {
      localeCode = 'gu';
    } else if (language.contains('मराठी') || language.contains('Marathi')) {
      localeCode = 'mr';
    }
    
    print('Changing language to: $language (locale: $localeCode)');
    
    // Update the language provider to trigger app-wide change
    ref.read(currentLanguageProvider.notifier).changeLanguage(localeCode);
    
    // Show a message to the user
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Language changed to $language!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _changeAppCurrency(String currency) {
    // Map currency names to currency codes
    String currencyCode = 'INR'; // default
    
    if (currency.contains('Indian Rupee') || currency.contains('भारतीय रुपया') || currency.contains('ભારતીય રૂપિયો') || currency.contains('भारतीय रुपया')) {
      currencyCode = 'INR';
    } else if (currency.contains('US Dollar') || currency.contains('अमेरिकी डॉलर') || currency.contains('અમેરિકન ડોલર') || currency.contains('अमेरिकन डॉलर')) {
      currencyCode = 'USD';
    } else if (currency.contains('Euro') || currency.contains('यूरो') || currency.contains('યુરો') || currency.contains('युरो')) {
      currencyCode = 'EUR';
    } else if (currency.contains('British Pound') || currency.contains('ब्रिटिश पाउंड') || currency.contains('બ્રિટિશ પાઉન્ડ') || currency.contains('ब्रिटिश पाउंड')) {
      currencyCode = 'GBP';
    }
    
    print('Changing currency to: $currency (code: $currencyCode)');
    
    // Update the currency provider to trigger app-wide change
    ref.read(currentCurrencyProvider.notifier).changeCurrency(currencyCode);
    
    // Show a message to the user
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.currencyChanged} $currency!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: softWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: primaryGold,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: subtleGrey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: deepBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _resetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isDarkMode = false;
        _notificationsEnabled = true;
        _emailNotifications = true;
        _pushNotifications = true;
        _selectedLanguage = 'English';
        _selectedCurrency = 'Indian Rupee (₹)';
        _fontSize = 16.0;
        _autoBackup = true;
        _biometricAuth = false;
      });
      
      await _saveSettings();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings reset to defaults successfully!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  Future<void> _exportData() async {
    try {
      // Simulate data export
      await Future.delayed(const Duration(seconds: 2));
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/advisor_360_data_${DateTime.now().millisecondsSinceEpoch}.json');
      
      // Sample data structure
      final exportData = {
        'exportDate': DateTime.now().toIso8601String(),
        'appVersion': '1.0.0',
        'settings': {
          'language': _selectedLanguage,
          'currency': _selectedCurrency,
          'theme': _isDarkMode ? 'dark' : 'light',
        },
        'message': 'Data export completed successfully!'
      };
      
      await file.writeAsString(jsonEncode(exportData));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Data exported to: ${file.path}'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // TODO: Open file location
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importData() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        final _ = jsonDecode(content); // Parse but don't use for now
        
        // TODO: Implement actual data import logic
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Data imported from: ${file.path}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  Future<void> _clearData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all your data including clients, tasks, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('All data cleared successfully!')),
          );
          // Navigate back to dashboard
          context.go('/dashboard');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to clear data: $e')),
          );
        }
      }
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // TODO: Implement actual logout logic
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logged out successfully!')),
        );
        context.go('/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    // Get translated currency names
    _currencies = [
      l10n.indianRupee,
      l10n.usDollar,
      l10n.euro,
      l10n.britishPound,
    ];
    
    // Ensure selected currency is valid
    if (!_currencies.contains(_selectedCurrency)) {
      _selectedCurrency = l10n.indianRupee; // Default to Indian Rupee
    }
    
    return Scaffold(
      backgroundColor: softWhite,
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: const TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: deepBlue),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: subtleGrey),
              onPressed: () {
                _loadSettings();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Settings refreshed'),
                    backgroundColor: successGreen,
                  ),
                );
              },
              tooltip: 'Refresh',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.restore, color: warningOrange),
              onPressed: _resetToDefaults,
              tooltip: 'Reset to Defaults',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _saveSettings,
              icon: const Icon(Icons.save, size: 18),
              label: const Text('Save'),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Settings Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: primaryGold.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: primaryGold,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.settings,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Current Settings',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: deepBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          'Theme',
                          _isDarkMode ? 'Dark' : 'Light',
                          Icons.brightness_4,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          'Language',
                          _selectedLanguage,
                          Icons.language,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          'Currency',
                          _selectedCurrency,
                          Icons.attach_money,
                        ),
                      ),
                      Expanded(
                        child: _buildSummaryItem(
                          'Font Size',
                          _fontSize.toStringAsFixed(1),
                          Icons.text_fields,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionHeader('Profile Settings'),
            _buildSettingTile(
              icon: Icons.person,
              title: 'Edit Profile',
              subtitle: 'Update your personal information',
              onTap: () => _showEditProfileDialog(),
            ),
            _buildSettingTile(
              icon: Icons.photo_camera,
              title: 'Change Profile Picture',
              subtitle: 'Update your profile photo',
              onTap: () => _showProfilePictureOptions(),
            ),
            
            const SizedBox(height: 32),
            _buildSectionHeader('App Settings'),
            _buildSwitchTile(
              icon: Icons.dark_mode,
              title: 'Dark Mode',
              subtitle: 'Switch between light and dark themes',
              value: _isDarkMode,
              onChanged: (value) {
                setState(() => _isDarkMode = value);
                _saveSettings(); // Auto-save on change
              },
            ),
            _buildDropdownTile(
              icon: Icons.language,
              title: l10n.language,
              subtitle: l10n.selectLanguage,
              value: _selectedLanguage,
              items: _languages,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                  _saveSettings(); // Auto-save on change
                }
              },
            ),
            _buildDropdownTile(
              icon: Icons.attach_money,
              title: l10n.currency,
              subtitle: l10n.selectCurrency,
              value: _selectedCurrency,
              items: _currencies,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCurrency = value);
                  _saveSettings(); // Auto-save on change
                }
              },
            ),
            _buildSliderTile(
              icon: Icons.text_fields,
              title: 'Font Size',
              subtitle: 'Adjust text size for better readability',
              value: _fontSize,
              min: 12.0,
              max: 24.0,
              divisions: 12,
              onChanged: (value) {
                setState(() => _fontSize = value);
                _saveSettings(); // Auto-save on change
              },
            ),
            
            const SizedBox(height: 32),
            _buildSectionHeader('Notifications'),
            _buildSwitchTile(
              icon: Icons.notifications,
              title: 'Enable Notifications',
              subtitle: 'Receive app notifications',
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() => _notificationsEnabled = value);
                _saveSettings(); // Auto-save on change
              },
            ),
            if (_notificationsEnabled) ...[
              _buildSwitchTile(
                icon: Icons.email,
                title: 'Email Notifications',
                subtitle: 'Receive notifications via email',
                value: _emailNotifications,
                onChanged: (value) {
                  setState(() => _emailNotifications = value);
                  _saveSettings(); // Auto-save on change
                },
              ),
              _buildSwitchTile(
                icon: Icons.phone_android,
                title: 'Push Notifications',
                subtitle: 'Receive push notifications on device',
                value: _pushNotifications,
                onChanged: (value) {
                  setState(() => _pushNotifications = value);
                  _saveSettings(); // Auto-save on change
                },
              ),
            ],
            
            const SizedBox(height: 32),
            _buildSectionHeader('Security & Privacy'),
            _buildSwitchTile(
              icon: Icons.fingerprint,
              title: 'Biometric Authentication',
              subtitle: 'Use fingerprint or face ID to unlock app',
              value: _biometricAuth,
              onChanged: (value) {
                setState(() => _biometricAuth = value);
                _saveSettings(); // Auto-save on change
              },
            ),
            _buildSettingTile(
              icon: Icons.lock,
              title: 'Change Password',
              subtitle: 'Update your account password',
              onTap: () => _showChangePasswordDialog(),
            ),
            _buildSettingTile(
              icon: Icons.privacy_tip,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () => _showPrivacyPolicy(),
            ),
            
            const SizedBox(height: 32),
            _buildSectionHeader('Data Management'),
            _buildSwitchTile(
              icon: Icons.backup,
              title: 'Auto Backup',
              subtitle: 'Automatically backup your data',
              value: _autoBackup,
              onChanged: (value) {
                setState(() => _autoBackup = value);
                _saveSettings(); // Auto-save on change
              },
            ),
            // Data Integration - Google Drive Sync
            _buildSectionHeader('Data Integration'),
            _buildGoogleDriveSyncTile(context),
            _buildSettingTile(
              icon: Icons.upload_file,
              title: 'Export Data',
              subtitle: 'Download your data as JSON file',
              onTap: _exportData,
            ),
            _buildSettingTile(
              icon: Icons.download,
              title: 'Import Data',
              subtitle: 'Import data from JSON file',
              onTap: _importData,
            ),
            _buildSettingTile(
              icon: Icons.delete_forever,
              title: 'Clear All Data',
              subtitle: 'Permanently delete all your data',
              onTap: _clearData,
              isDestructive: true,
            ),
            
            const SizedBox(height: 32),
            _buildSectionHeader('Support & About'),
            _buildSettingTile(
              icon: Icons.help,
              title: 'Help & FAQ',
              subtitle: 'Get help and find answers',
              onTap: () => _showHelpDialog(),
            ),
            _buildSettingTile(
              icon: Icons.support_agent,
              title: 'Contact Support',
              subtitle: 'Get in touch with our support team',
              onTap: () => _showContactSupportDialog(),
            ),
            _buildSettingTile(
              icon: Icons.info,
              title: 'App Version',
              subtitle: 'Version 1.0.0',
              onTap: () => _showAppInfo(),
            ),
            _buildSettingTile(
              icon: Icons.description,
              title: 'Terms of Service',
              subtitle: 'Read our terms of service',
              onTap: () => _showTermsOfService(),
            ),
            
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: errorRed.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, size: 20),
                label: const Text(
                  'Logout',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: errorRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleDriveSyncTile(BuildContext context) {
    final service = GoogleSyncService.instance;
    const purple = Color(0xFF7C3AED);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.sync, color: purple),
              SizedBox(width: 8),
              Text(
                'Google Drive Excel Sync',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: deepBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Sync client and goal data with Google Drive Sheet (exportable to Excel).',
            style: TextStyle(fontSize: 13, color: subtleGrey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: service.isSyncing,
                builder: (_, syncing, __) {
                  return ElevatedButton.icon(
                    onPressed: syncing
                        ? null
                        : () async {
                            try {
                              await service.syncNow();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Sync completed'),
                                  backgroundColor: successGreen,
                                ),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Sync failed: $e'),
                                  backgroundColor: errorRed,
                                ),
                              );
                            }
                          },
                    icon: syncing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.sync),
                    label: Text(syncing ? 'Syncing…' : 'Sync Now'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              TextButton.icon(
                onPressed: () async {
                  try {
                    await service.signIn();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Connected to Google Drive'),
                        backgroundColor: successGreen,
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Google sign-in failed: $e'),
                        backgroundColor: errorRed,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.cloud_done, color: purple),
                label: const Text('Connect'),
                style: TextButton.styleFrom(
                  foregroundColor: purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.history, size: 16, color: subtleGrey),
              const SizedBox(width: 6),
              ValueListenableBuilder<DateTime?>(
                valueListenable: service.lastSyncedAt,
                builder: (_, dt, __) {
                  final text = dt == null
                      ? 'Last synced: never'
                      : 'Last synced at ${_formatTime(dt)}';
                  return Text(
                    text,
                    style: const TextStyle(fontSize: 12, color: subtleGrey),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$min $ampm';
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20, top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: settingsPurple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.category,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: deepBlue,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: isDestructive 
              ? errorRed.withOpacity(0.2)
              : subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isDestructive 
                ? errorRed.withOpacity(0.1)
                : primaryGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: isDestructive ? errorRed : primaryGold,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDestructive ? errorRed : deepBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: subtleGrey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: isDestructive ? errorRed : subtleGrey,
          size: 16,
        ),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primaryGold,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: subtleGrey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: successGreen,
          activeTrackColor: successGreen.withOpacity(0.3),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _buildDropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primaryGold,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: subtleGrey,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: DropdownButton<String>(
          value: value,
          onChanged: onChanged,
          underline: const SizedBox(),
          style: const TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.w600,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  Widget _buildSliderTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: subtleGrey.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primaryGold.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: primaryGold,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: deepBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subtitle,
              style: TextStyle(
                color: subtleGrey,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
              activeColor: successGreen,
              inactiveColor: subtleGrey.withOpacity(0.3),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value.toStringAsFixed(1),
                style: const TextStyle(
                  color: successGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  // Dialog methods
  void _showEditProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profile'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Profile editing functionality coming soon!'),
            SizedBox(height: 16),
            Text('This will allow you to update your name, email, phone number, and other personal information.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showProfilePictureOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Profile Picture'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_camera),
              title: Text('Take Photo'),
              subtitle: Text('Use camera to take a new photo'),
            ),
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Choose from Gallery'),
              subtitle: Text('Select from your photo library'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Password change functionality coming soon!'),
            SizedBox(height: 16),
            Text('This will allow you to securely update your account password.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy Policy',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 16),
              Text(
                'Your privacy is important to us. This policy describes how we collect, use, and protect your personal information.',
              ),
              SizedBox(height: 16),
              Text(
                '• We collect only necessary information to provide our services\n'
                '• Your data is encrypted and stored securely\n'
                '• We never share your personal information with third parties\n'
                '• You have full control over your data\n'
                '• You can request data deletion at any time',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & FAQ'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Frequently Asked Questions',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 16),
              Text(
                'Q: How do I add a new client?\n'
                'A: Go to Clients section and tap the + button.',
              ),
              SizedBox(height: 8),
              Text(
                'Q: How do I track AUM growth?\n'
                'A: Use the dashboard to view real-time AUM data and growth charts.',
              ),
              SizedBox(height: 8),
              Text(
                'Q: Can I export my data?\n'
                'A: Yes, go to Settings > Data Management > Export Data.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactSupportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.email),
              title: Text('Email Support'),
              subtitle: Text('support@advisor360.com'),
            ),
            ListTile(
              leading: Icon(Icons.phone),
              title: Text('Phone Support'),
              subtitle: Text('+91 1800-123-4567'),
            ),
            ListTile(
              leading: Icon(Icons.chat),
              title: Text('Live Chat'),
              subtitle: Text('Available 24/7'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAppInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('App Information'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Advisor 360', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            Text('Build: 2024.1.0'),
            SizedBox(height: 8),
            Text('© 2024 Advisor 360. All rights reserved.'),
            SizedBox(height: 16),
            Text(
              'A comprehensive financial advisor platform for managing clients, tracking AUM, and organizing tasks.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms of Service',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              SizedBox(height: 16),
              Text(
                'By using Advisor 360, you agree to these terms:',
              ),
              SizedBox(height: 16),
              Text(
                '• Use the app responsibly and legally\n'
                '• Maintain accurate client information\n'
                '• Respect client privacy and data protection\n'
                '• Report any security concerns immediately\n'
                '• Comply with financial regulations\n'
                '• Keep your account credentials secure',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
