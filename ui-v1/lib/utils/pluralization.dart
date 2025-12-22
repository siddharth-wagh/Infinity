/// Utility class for handling pluralization in the app
class Pluralization {
  /// Returns the correct singular or plural form of a word based on count
  /// 
  /// Examples:
  /// - pluralize(1, 'task') -> "1 task"
  /// - pluralize(2, 'task') -> "2 tasks"
  /// - pluralize(0, 'task') -> "0 tasks"
  static String pluralize(int count, String word) {
    return "$count ${count.abs() == 1 ? word : word + 's'}";
  }

  /// Returns the correct singular or plural form with custom plural suffix
  /// 
  /// Examples:
  /// - pluralizeCustom(1, 'child', 'children') -> "1 child"
  /// - pluralizeCustom(2, 'child', 'children') -> "2 children"
  static String pluralizeCustom(int count, String singular, String plural) {
    return "$count ${count.abs() == 1 ? singular : plural}";
  }

  /// Returns the correct singular or plural form for time periods
  /// 
  /// Examples:
  /// - pluralizeTime(1, 'week') -> "1 week"
  /// - pluralizeTime(2, 'week') -> "2 weeks"
  /// - pluralizeTime(1, 'month') -> "1 month"
  /// - pluralizeTime(2, 'month') -> "2 months"
  static String pluralizeTime(int count, String timeUnit) {
    return pluralize(count, timeUnit);
  }

  /// Returns the correct singular or plural form for client-related terms
  /// 
  /// Examples:
  /// - pluralizeClient(1, 'client') -> "1 client"
  /// - pluralizeClient(2, 'client') -> "2 clients"
  /// - pluralizeClient(1, 'reminder') -> "1 reminder"
  /// - pluralizeClient(2, 'reminder') -> "2 reminders"
  static String pluralizeClient(int count, String term) {
    return pluralize(count, term);
  }
}





