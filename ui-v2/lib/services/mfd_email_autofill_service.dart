import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage autofill for previously logged-in MFD email IDs
class MfdEmailAutofillService {
  static const String _keyPrefix = 'mfd_logged_in_emails_';
  static const int _maxStoredEmails = 20; // Limit stored emails

  /// Save an email ID after successful login
  static Future<void> saveLoggedInEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _keyPrefix;
      final emails = await getLoggedInEmails();
      
      // Remove if already exists (to move to top)
      emails.remove(email);
      // Add to beginning
      emails.insert(0, email);
      
      // Limit the number of stored emails
      if (emails.length > _maxStoredEmails) {
        emails.removeRange(_maxStoredEmails, emails.length);
      }
      
      await prefs.setStringList(key, emails);
    } catch (e) {
      print('Error saving logged-in email: $e');
    }
  }

  /// Get all previously logged-in email IDs
  static Future<List<String>> getLoggedInEmails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = _keyPrefix;
      return prefs.getStringList(key) ?? [];
    } catch (e) {
      print('Error getting logged-in emails: $e');
      return [];
    }
  }

  /// Filter emails based on search query
  static Future<List<String>> searchEmails(String query) async {
    final emails = await getLoggedInEmails();
    if (query.isEmpty) {
      return emails;
    }
    
    final lowerQuery = query.toLowerCase();
    return emails.where((email) {
      return email.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Clear all stored emails
  static Future<void> clearAllEmails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyPrefix);
    } catch (e) {
      print('Error clearing emails: $e');
    }
  }
}



















