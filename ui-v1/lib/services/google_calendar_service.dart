import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Service for Google Calendar integration
class GoogleCalendarService {
  /// Create a Google Calendar event URL
  /// 
  /// This opens Google Calendar with pre-filled event details
  static Future<void> addEventToGoogleCalendar({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    String? description,
    String? location,
  }) async {
    try {
      // Format dates for Google Calendar URL
      final startDateStr = _formatDateForGoogleCalendar(startDate);
      final endDateStr = _formatDateForGoogleCalendar(endDate);
      
      // Build the Google Calendar URL
      final url = Uri.parse(
        'https://calendar.google.com/calendar/render?action=TEMPLATE'
        '&text=${Uri.encodeComponent(title)}'
        '&dates=$startDateStr/$endDateStr'
        '${description != null ? '&details=${Uri.encodeComponent(description)}' : ''}'
        '${location != null ? '&location=${Uri.encodeComponent(location)}' : ''}'
        '&sf=true'
        '&output=xml'
      );
      
      // Launch the URL
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch Google Calendar');
      }
    } catch (e) {
      debugPrint('Error adding event to Google Calendar: $e');
      rethrow;
    }
  }
  
  /// Format date for Google Calendar URL (YYYYMMDDTHHMMSS)
  static String _formatDateForGoogleCalendar(DateTime date) {
    return '${date.year}${_padZero(date.month)}${_padZero(date.day)}T${_padZero(date.hour)}${_padZero(date.minute)}${_padZero(date.second)}';
  }
  
  /// Pad number with zero if needed
  static String _padZero(int num) {
    return num.toString().padLeft(2, '0');
  }
  
  /// Check if Google Calendar app is available
  static Future<bool> isGoogleCalendarAvailable() async {
    try {
      final url = Uri.parse('https://calendar.google.com');
      return await canLaunchUrl(url);
    } catch (e) {
      return false;
    }
  }
  
  /// Get Google Calendar web URL
  static String getGoogleCalendarWebUrl() {
    return 'https://calendar.google.com';
  }
  
  /// Open Google Calendar in browser
  static Future<void> openGoogleCalendar() async {
    try {
      final url = Uri.parse(getGoogleCalendarWebUrl());
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error opening Google Calendar: $e');
    }
  }
}






















