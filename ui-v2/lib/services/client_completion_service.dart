import '../data/models.dart';

/// Service for calculating client profile completion status
class ClientCompletionService {
  /// Calculate completion percentage (0-100) for a client
  static int calculateCompletionStatus(Client client) {
    final requiredFields = _getRequiredFields();
    int completedFields = 0;
    
    for (final field in requiredFields) {
      if (_isFieldCompleted(client, field)) {
        completedFields++;
      }
    }
    
    if (requiredFields.isEmpty) return 100;
    
    return ((completedFields / requiredFields.length) * 100).round();
  }
  
  /// Get list of incomplete field names
  static List<String> getIncompleteFields(Client client) {
    final incomplete = <String>[];
    final requiredFields = _getRequiredFields();
    
    for (final field in requiredFields) {
      if (!_isFieldCompleted(client, field)) {
        incomplete.add(_getFieldDisplayName(field));
      }
    }
    
    return incomplete;
  }
  
  /// Check if client profile is incomplete (< 100%)
  static bool isIncomplete(Client client) {
    return calculateCompletionStatus(client) < 100;
  }
  
  /// Get required fields for profile completion
  static List<String> _getRequiredFields() {
    return [
      'name',
      'age',
      'phone',
      'email',
      'dateOfBirth',
      'gender',
      'maritalStatus',
      'occupation',
      'incomeGroup',
      'riskProfile',
      'address',
      'panNumber',
      'aadhaarNumber',
      'sipAmount',
      'aum',
      'bestCallTime',
    ];
  }
  
  /// Check if a specific field is completed
  static bool _isFieldCompleted(Client client, String field) {
    switch (field) {
      case 'name':
        return client.name.isNotEmpty;
      case 'age':
        return client.age > 0;
      case 'phone':
        return client.phone != null && client.phone!.isNotEmpty;
      case 'email':
        return client.email != null && client.email!.isNotEmpty && client.email!.contains('@');
      case 'dateOfBirth':
        return client.dateOfBirth != null;
      case 'gender':
        return client.gender != null && client.gender!.isNotEmpty;
      case 'maritalStatus':
        return client.maritalStatus != null && client.maritalStatus!.isNotEmpty;
      case 'occupation':
        return client.occupation != null && client.occupation!.isNotEmpty;
      case 'incomeGroup':
        return client.incomeGroup != null && client.incomeGroup!.isNotEmpty;
      case 'riskProfile':
        return client.riskProfile.isNotEmpty;
      case 'address':
        return client.address != null && client.address!.isNotEmpty;
      case 'panNumber':
        return client.panNumber != null && client.panNumber!.isNotEmpty;
      case 'aadhaarNumber':
        return client.aadhaarNumber != null && client.aadhaarNumber!.isNotEmpty;
      case 'sipAmount':
        return client.sipAmount != null && client.sipAmount! > 0;
      case 'aum':
        return client.aum != null && client.aum! > 0;
      case 'bestCallTime':
        return client.bestCallTime != null && client.bestCallTime!.isNotEmpty;
      default:
        return false;
    }
  }
  
  /// Get user-friendly display name for a field
  static String _getFieldDisplayName(String field) {
    switch (field) {
      case 'name':
        return 'Full Name';
      case 'age':
        return 'Age';
      case 'phone':
        return 'Phone Number';
      case 'email':
        return 'Email Address';
      case 'dateOfBirth':
        return 'Date of Birth';
      case 'gender':
        return 'Gender';
      case 'maritalStatus':
        return 'Marital Status';
      case 'occupation':
        return 'Occupation';
      case 'incomeGroup':
        return 'Income Group';
      case 'riskProfile':
        return 'Risk Profile';
      case 'address':
        return 'Address';
      case 'panNumber':
        return 'PAN Number';
      case 'aadhaarNumber':
        return 'Aadhaar Number';
      case 'sipAmount':
        return 'SIP Amount';
      case 'aum':
        return 'AUM';
      case 'bestCallTime':
        return 'Best Time to Call';
      default:
        return field;
    }
  }
}






















