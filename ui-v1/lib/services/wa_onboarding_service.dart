import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for WhatsApp Onboarding functionality
class WaOnboardingService {
  static const String _baseUrl = 'https://advisor-backend-v2.onrender.com';
  
  static String? get _token => Supabase.instance.client.auth.currentSession?.accessToken;
  
  static Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type': 'application/json',
  };

  // ============================================================================
  // TEMPLATES
  // ============================================================================

  static Future<List<OnboardingTemplate>> getTemplates({String? category}) async {
    try {
      var url = '$_baseUrl/wa-onboarding/templates';
      if (category != null) url += '?category=$category';
      
      final response = await http.get(Uri.parse(url), headers: _headers);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((t) => OnboardingTemplate.fromJson(t)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching templates: $e');
      return [];
    }
  }

  static Future<OnboardingTemplate?> getTemplate(String templateId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/wa-onboarding/templates/$templateId'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return OnboardingTemplate.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching template: $e');
      return null;
    }
  }

  // ============================================================================
  // LINKS
  // ============================================================================

  static Future<OnboardingLink?> createLink({
    required String templateId,
    String? name,
    String? greeting,
    DateTime? expiresAt,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/wa-onboarding/links'),
        headers: _headers,
        body: json.encode({
          'template_id': templateId,
          'name': name,
          'pre_filled_greeting': greeting,
          'expires_at': expiresAt?.toIso8601String(),
        }),
      );
      
      if (response.statusCode == 200) {
        return OnboardingLink.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error creating link: $e');
      return null;
    }
  }

  static Future<List<OnboardingLink>> getLinks() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/wa-onboarding/links'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((l) => OnboardingLink.fromJson(l)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching links: $e');
      return [];
    }
  }

  static Future<bool> deleteLink(String linkId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/wa-onboarding/links/$linkId'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting link: $e');
      return false;
    }
  }

  // ============================================================================
  // SESSIONS
  // ============================================================================

  static Future<OnboardingSession?> createSession({
    required String templateId,
    String? phoneNumber,
    String? customGreeting,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/wa-onboarding/sessions'),
        headers: _headers,
        body: json.encode({
          'template_id': templateId,
          'phone_number': phoneNumber,
          'custom_greeting': customGreeting,
        }),
      );
      
      if (response.statusCode == 200) {
        return OnboardingSession.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error creating session: $e');
      return null;
    }
  }

  static Future<List<OnboardingSession>> getSessions({String? status}) async {
    try {
      var url = '$_baseUrl/wa-onboarding/sessions';
      if (status != null) url += '?status=$status';
      
      final response = await http.get(Uri.parse(url), headers: _headers);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((s) => OnboardingSession.fromJson(s)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching sessions: $e');
      return [];
    }
  }

  static Future<OnboardingSession?> getSession(String sessionId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/wa-onboarding/sessions/$sessionId'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return OnboardingSession.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching session: $e');
      return null;
    }
  }

  static Future<Map<String, dynamic>?> importSession(String sessionId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/wa-onboarding/sessions/$sessionId/import'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('Error importing session: $e');
      return null;
    }
  }

  static Future<bool> deleteSession(String sessionId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/wa-onboarding/sessions/$sessionId'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting session: $e');
      return false;
    }
  }
}


// ============================================================================
// DATA MODELS
// ============================================================================

class OnboardingQuestion {
  final String id;
  final String question;
  final String type;
  final bool required;
  final List<String>? options;
  final String? validation;
  final Map<String, dynamic>? condition;

  OnboardingQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.required = true,
    this.options,
    this.validation,
    this.condition,
  });

  factory OnboardingQuestion.fromJson(Map<String, dynamic> json) {
    return OnboardingQuestion(
      id: json['id'],
      question: json['question'],
      type: json['type'],
      required: json['required'] ?? true,
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      validation: json['validation'],
      condition: json['condition'],
    );
  }
}


class OnboardingTemplate {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String category;
  final List<OnboardingQuestion> questions;
  final String welcomeMessage;
  final String completionMessage;
  final int estimatedTimeMinutes;
  final bool isSystemTemplate;

  OnboardingTemplate({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    required this.category,
    required this.questions,
    required this.welcomeMessage,
    required this.completionMessage,
    required this.estimatedTimeMinutes,
    this.isSystemTemplate = false,
  });

  factory OnboardingTemplate.fromJson(Map<String, dynamic> json) {
    return OnboardingTemplate(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      category: json['category'] ?? 'general',
      questions: (json['questions'] as List?)
          ?.map((q) => OnboardingQuestion.fromJson(q))
          .toList() ?? [],
      welcomeMessage: json['welcome_message'] ?? '',
      completionMessage: json['completion_message'] ?? '',
      estimatedTimeMinutes: json['estimated_time_minutes'] ?? 5,
      isSystemTemplate: json['is_system_template'] ?? false,
    );
  }

  String get categoryIcon {
    switch (category) {
      case 'kyc': return '📋';
      case 'goals': return '🎯';
      case 'risk': return '📊';
      case 'family': return '👨‍👩‍👧‍👦';
      default: return '📝';
    }
  }

  int get categoryColorValue {
    switch (category) {
      case 'kyc': return 0xFF4CAF50;
      case 'goals': return 0xFFFF9800;
      case 'risk': return 0xFF2196F3;
      case 'family': return 0xFF9C27B0;
      default: return 0xFF607D8B;
    }
  }
}


class OnboardingLink {
  final String id;
  final String templateId;
  final String linkCode;
  final String? name;
  final String? preFilledGreeting;
  final int totalClicks;
  final int totalCompletions;
  final bool isActive;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final String? whatsappLink;
  final Map<String, dynamic>? template;

  OnboardingLink({
    required this.id,
    required this.templateId,
    required this.linkCode,
    this.name,
    this.preFilledGreeting,
    this.totalClicks = 0,
    this.totalCompletions = 0,
    this.isActive = true,
    this.expiresAt,
    required this.createdAt,
    this.whatsappLink,
    this.template,
  });

  factory OnboardingLink.fromJson(Map<String, dynamic> json) {
    return OnboardingLink(
      id: json['id'],
      templateId: json['template_id'],
      linkCode: json['link_code'],
      name: json['name'],
      preFilledGreeting: json['pre_filled_greeting'],
      totalClicks: json['total_clicks'] ?? 0,
      totalCompletions: json['total_completions'] ?? 0,
      isActive: json['is_active'] ?? true,
      expiresAt: json['expires_at'] != null ? DateTime.parse(json['expires_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
      whatsappLink: json['whatsapp_link'],
      template: json['template'],
    );
  }

  String get templateName => template?['name'] ?? 'Unknown';
  double get conversionRate => totalClicks > 0 ? (totalCompletions / totalClicks * 100) : 0;
}


class OnboardingSession {
  final String id;
  final String templateId;
  final String sessionCode;
  final String? phoneNumber;
  final String status;
  final int currentQuestionIndex;
  final Map<String, dynamic> responses;
  final String? respondentName;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? importedAt;
  final String? importedClientId;
  final DateTime createdAt;
  final Map<String, dynamic>? template;
  final List<dynamic>? messages;

  OnboardingSession({
    required this.id,
    required this.templateId,
    required this.sessionCode,
    this.phoneNumber,
    required this.status,
    this.currentQuestionIndex = 0,
    this.responses = const {},
    this.respondentName,
    this.startedAt,
    this.completedAt,
    this.importedAt,
    this.importedClientId,
    required this.createdAt,
    this.template,
    this.messages,
  });

  factory OnboardingSession.fromJson(Map<String, dynamic> json) {
    return OnboardingSession(
      id: json['id'],
      templateId: json['template_id'],
      sessionCode: json['session_code'],
      phoneNumber: json['phone_number'],
      status: json['status'] ?? 'pending',
      currentQuestionIndex: json['current_question_index'] ?? 0,
      responses: Map<String, dynamic>.from(json['responses'] ?? {}),
      respondentName: json['respondent_name'],
      startedAt: json['started_at'] != null ? DateTime.parse(json['started_at']) : null,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      importedAt: json['imported_at'] != null ? DateTime.parse(json['imported_at']) : null,
      importedClientId: json['imported_client_id'],
      createdAt: DateTime.parse(json['created_at']),
      template: json['template'],
      messages: json['messages'],
    );
  }

  String get templateName => template?['name'] ?? 'Unknown';
  
  String get statusLabel {
    switch (status) {
      case 'pending': return 'Waiting';
      case 'in_progress': return 'In Progress';
      case 'completed': return 'Completed';
      case 'imported': return 'Imported';
      case 'expired': return 'Expired';
      default: return status;
    }
  }

  int get statusColorValue {
    switch (status) {
      case 'pending': return 0xFF9E9E9E;
      case 'in_progress': return 0xFFFF9800;
      case 'completed': return 0xFF4CAF50;
      case 'imported': return 0xFF2196F3;
      case 'expired': return 0xFFF44336;
      default: return 0xFF607D8B;
    }
  }

  int get progress {
    final questions = (template?['questions'] as List?)?.length ?? 1;
    return ((currentQuestionIndex / questions) * 100).round();
  }
}











