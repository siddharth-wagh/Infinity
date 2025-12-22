import 'package:flutter/foundation.dart';

/// Environment configuration for the Advisor 360 app
class EnvConfig {
  static const String _geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  static const String _whatsappPhoneNumberId = String.fromEnvironment(
    'WA_PHONE_NUMBER_ID',
    defaultValue: '',
  );

  static const String _whatsappAccessToken = String.fromEnvironment(
    'WA_ACCESS_TOKEN',
    defaultValue: '',
  );

  static const String _smtpHost = String.fromEnvironment(
    'SMTP_HOST',
    defaultValue: 'smtp.gmail.com',
  );

  static const int _smtpPort = int.fromEnvironment(
    'SMTP_PORT',
    defaultValue: 587,
  );

  static const String _smtpUser = String.fromEnvironment(
    'SMTP_USER',
    defaultValue: '',
  );

  static const String _smtpPass = String.fromEnvironment(
    'SMTP_PASS',
    defaultValue: '',
  );

  static const String _databaseUrl = String.fromEnvironment(
    'DATABASE_URL',
    defaultValue: 'sqlite:///./contacts.db',
  );

  static const String _timezone = String.fromEnvironment(
    'TIMEZONE',
    defaultValue: 'Asia/Kolkata',
  );

  static const String _logLevel = String.fromEnvironment(
    'LOG_LEVEL',
    defaultValue: 'INFO',
  );

  /// Get Gemini API key
  static String get geminiApiKey => _geminiApiKey;

  /// Get WhatsApp Phone Number ID
  static String get whatsappPhoneNumberId => _whatsappPhoneNumberId;

  /// Get WhatsApp Access Token
  static String get whatsappAccessToken => _whatsappAccessToken;

  /// Get SMTP Host
  static String get smtpHost => _smtpHost;

  /// Get SMTP Port
  static int get smtpPort => _smtpPort;

  /// Get SMTP User
  static String get smtpUser => _smtpUser;

  /// Get SMTP Password
  static String get smtpPass => _smtpPass;

  /// Get Database URL
  static String get databaseUrl => _databaseUrl;

  /// Get Timezone
  static String get timezone => _timezone;

  /// Get Log Level
  static String get logLevel => _logLevel;

  /// Check if Gemini API is configured
  static bool get isGeminiConfigured {
    return _geminiApiKey.isNotEmpty && _geminiApiKey != 'your_gemini_api_key_here';
  }

  /// Check if WhatsApp is configured
  static bool get isWhatsAppConfigured {
    return _whatsappPhoneNumberId.isNotEmpty && _whatsappAccessToken.isNotEmpty;
  }

  /// Check if SMTP is configured
  static bool get isSmtpConfigured {
    return _smtpUser.isNotEmpty && _smtpPass.isNotEmpty;
  }

  /// Print configuration status (debug only)
  static void printConfigStatus() {
    if (kDebugMode) {
      print('=== Environment Configuration Status ===');
      print('Gemini API: ${isGeminiConfigured ? '✅ Configured' : '❌ Not Configured'}');
      print('WhatsApp: ${isWhatsAppConfigured ? '✅ Configured' : '❌ Not Configured'}');
      print('SMTP: ${isSmtpConfigured ? '✅ Configured' : '❌ Not Configured'}');
      print('Database: $databaseUrl');
      print('Timezone: $timezone');
      print('Log Level: $logLevel');
      print('=====================================');
    }
  }

  /// Get configuration summary for UI display
  static Map<String, String> get configSummary {
    return {
      'Gemini AI': isGeminiConfigured ? 'Configured' : 'Not Configured',
      'WhatsApp': isWhatsAppConfigured ? 'Configured' : 'Not Configured',
      'SMTP': isSmtpConfigured ? 'Configured' : 'Not Configured',
      'Database': databaseUrl,
      'Timezone': timezone,
    };
  }
}











































