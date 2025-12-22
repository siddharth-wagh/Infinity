import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for AMC Meeting Recorder functionality
class AmcMeetingService {
  static const String _baseUrl = 'https://advisor-backend-v2.onrender.com';
  
  static String? get _token => Supabase.instance.client.auth.currentSession?.accessToken;
  
  static Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type': 'application/json',
  };

  // ============================================================================
  // AMCs
  // ============================================================================

  static Future<List<Amc>> getAmcList() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/amc-meetings/amcs'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((a) => Amc.fromJson(a)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching AMCs: $e');
      return [];
    }
  }

  // ============================================================================
  // MEETINGS
  // ============================================================================

  static Future<AmcMeeting?> createMeeting({
    required String title,
    String? amcId,
    String? amcName,
    String? fundManagerName,
    String? fundManagerDesignation,
    String meetingType = 'general',
    required DateTime meetingDate,
    String? location,
    List<String>? fundsDiscussed,
    List<String>? fundCategories,
    List<String>? tags,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/amc-meetings/meetings'),
        headers: _headers,
        body: json.encode({
          'title': title,
          'amc_id': amcId,
          'amc_name': amcName,
          'fund_manager_name': fundManagerName,
          'fund_manager_designation': fundManagerDesignation,
          'meeting_type': meetingType,
          'meeting_date': meetingDate.toIso8601String(),
          'location': location,
          'funds_discussed': fundsDiscussed,
          'fund_categories': fundCategories,
          'tags': tags,
        }),
      );
      
      if (response.statusCode == 200) {
        return AmcMeeting.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error creating meeting: $e');
      return null;
    }
  }

  static Future<List<AmcMeeting>> getMeetings({
    String? amcId,
    String? meetingType,
    String? search,
    bool starredOnly = false,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      var url = '$_baseUrl/amc-meetings/meetings?limit=$limit&offset=$offset';
      if (amcId != null) url += '&amc_id=$amcId';
      if (meetingType != null) url += '&meeting_type=$meetingType';
      if (search != null && search.isNotEmpty) url += '&search=$search';
      if (starredOnly) url += '&starred_only=true';
      
      final response = await http.get(Uri.parse(url), headers: _headers);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((m) => AmcMeeting.fromJson(m)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching meetings: $e');
      return [];
    }
  }

  static Future<AmcMeeting?> getMeeting(String meetingId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return AmcMeeting.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching meeting: $e');
      return null;
    }
  }

  static Future<bool> deleteMeeting(String meetingId) async {
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error deleting meeting: $e');
      return false;
    }
  }

  static Future<bool> toggleStar(String meetingId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId/star'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['is_starred'] ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('Error toggling star: $e');
      return false;
    }
  }

  // ============================================================================
  // RECORDING & TRANSCRIPTION
  // ============================================================================

  static Future<Map<String, dynamic>?> uploadRecording({
    required String meetingId,
    required Uint8List audioBytes,
    required String filename,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId/record');
      final request = http.MultipartRequest('POST', uri);
      
      request.headers['Authorization'] = 'Bearer $_token';
      request.files.add(http.MultipartFile.fromBytes(
        'audio',
        audioBytes,
        filename: filename,
      ));
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('Error uploading recording: $e');
      return null;
    }
  }

  static Future<AmcMeeting?> addTranscript({
    required String meetingId,
    required String transcript,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId/transcript'),
      );
      
      request.headers['Authorization'] = 'Bearer $_token';
      request.fields['transcript'] = transcript;
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return AmcMeeting.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error adding transcript: $e');
      return null;
    }
  }

  static Future<AmcMeeting?> regenerateSummary(String meetingId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId/regenerate-summary'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return AmcMeeting.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error regenerating summary: $e');
      return null;
    }
  }

  // ============================================================================
  // NOTES
  // ============================================================================

  static Future<MeetingNote?> addNote({
    required String meetingId,
    required String content,
    String noteType = 'general',
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/amc-meetings/meetings/$meetingId/notes'),
      );
      
      request.headers['Authorization'] = 'Bearer $_token';
      request.fields['content'] = content;
      request.fields['note_type'] = noteType;
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        return MeetingNote.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      debugPrint('Error adding note: $e');
      return null;
    }
  }

  // ============================================================================
  // STATS
  // ============================================================================

  static Future<Map<String, dynamic>?> getStats() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/amc-meetings/stats'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching stats: $e');
      return null;
    }
  }
}


// ============================================================================
// DATA MODELS
// ============================================================================

class Amc {
  final String id;
  final String name;
  final String? shortName;
  final String? logoUrl;
  final String? website;

  Amc({
    required this.id,
    required this.name,
    this.shortName,
    this.logoUrl,
    this.website,
  });

  factory Amc.fromJson(Map<String, dynamic> json) {
    return Amc(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'],
      logoUrl: json['logo_url'],
      website: json['website'],
    );
  }
}


class AmcMeeting {
  final String id;
  final String title;
  final String? amcId;
  final String? amcName;
  final String? fundManagerName;
  final String? fundManagerDesignation;
  final String meetingType;
  final DateTime meetingDate;
  final int? durationMinutes;
  final String? location;
  final String? rawTranscript;
  final String? summary;
  final List<String> keyPoints;
  final List<FundInsight> fundInsights;
  final List<ActionItem> actionItems;
  final List<String> fundsDiscussed;
  final List<String> fundCategories;
  final List<String> tags;
  final bool isStarred;
  final String? audioUrl;
  final String source;
  final DateTime createdAt;
  final List<MeetingNote>? notes;
  final Map<String, dynamic>? amc;

  AmcMeeting({
    required this.id,
    required this.title,
    this.amcId,
    this.amcName,
    this.fundManagerName,
    this.fundManagerDesignation,
    required this.meetingType,
    required this.meetingDate,
    this.durationMinutes,
    this.location,
    this.rawTranscript,
    this.summary,
    this.keyPoints = const [],
    this.fundInsights = const [],
    this.actionItems = const [],
    this.fundsDiscussed = const [],
    this.fundCategories = const [],
    this.tags = const [],
    this.isStarred = false,
    this.audioUrl,
    this.source = 'manual',
    required this.createdAt,
    this.notes,
    this.amc,
  });

  factory AmcMeeting.fromJson(Map<String, dynamic> json) {
    return AmcMeeting(
      id: json['id'],
      title: json['title'],
      amcId: json['amc_id'],
      amcName: json['amc_name'],
      fundManagerName: json['fund_manager_name'],
      fundManagerDesignation: json['fund_manager_designation'],
      meetingType: json['meeting_type'] ?? 'general',
      meetingDate: DateTime.parse(json['meeting_date']),
      durationMinutes: json['duration_minutes'],
      location: json['location'],
      rawTranscript: json['raw_transcript'],
      summary: json['summary'],
      keyPoints: _parseStringList(json['key_points']),
      fundInsights: _parseFundInsights(json['fund_insights']),
      actionItems: _parseActionItems(json['action_items']),
      fundsDiscussed: List<String>.from(json['funds_discussed'] ?? []),
      fundCategories: List<String>.from(json['fund_categories'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      isStarred: json['is_starred'] ?? false,
      audioUrl: json['audio_url'],
      source: json['source'] ?? 'manual',
      createdAt: DateTime.parse(json['created_at']),
      notes: (json['notes'] as List?)?.map((n) => MeetingNote.fromJson(n)).toList(),
      amc: json['amc'],
    );
  }

  static List<String> _parseStringList(dynamic data) {
    if (data == null) return [];
    if (data is List) return data.map((e) => e.toString()).toList();
    if (data is String) {
      try {
        final parsed = json.decode(data);
        if (parsed is List) return parsed.map((e) => e.toString()).toList();
      } catch (_) {}
    }
    return [];
  }

  static List<FundInsight> _parseFundInsights(dynamic data) {
    if (data == null) return [];
    List items = data is String ? json.decode(data) : data;
    return items.map((i) => FundInsight.fromJson(i)).toList();
  }

  static List<ActionItem> _parseActionItems(dynamic data) {
    if (data == null) return [];
    List items = data is String ? json.decode(data) : data;
    return items.map((i) => ActionItem.fromJson(i)).toList();
  }

  String get displayAmcName => amc?['name'] ?? amcName ?? 'Unknown AMC';
  
  String get meetingTypeLabel {
    switch (meetingType) {
      case 'nfo': return 'NFO Launch';
      case 'review': return 'Fund Review';
      case 'training': return 'Training';
      case 'webinar': return 'Webinar';
      case 'one_on_one': return '1-on-1';
      default: return 'General';
    }
  }

  int get meetingTypeColorValue {
    switch (meetingType) {
      case 'nfo': return 0xFF4CAF50;
      case 'review': return 0xFF2196F3;
      case 'training': return 0xFF9C27B0;
      case 'webinar': return 0xFFFF9800;
      case 'one_on_one': return 0xFFE91E63;
      default: return 0xFF607D8B;
    }
  }

  String get formattedDate {
    final d = meetingDate;
    return '${d.day}/${d.month}/${d.year}';
  }

  bool get hasSummary => summary != null && summary!.isNotEmpty;
  bool get hasTranscript => rawTranscript != null && rawTranscript!.isNotEmpty;
}


class FundInsight {
  final String fundName;
  final String insight;
  final String? outlook;
  final String? recommendation;

  FundInsight({
    required this.fundName,
    required this.insight,
    this.outlook,
    this.recommendation,
  });

  factory FundInsight.fromJson(Map<String, dynamic> json) {
    return FundInsight(
      fundName: json['fund_name'] ?? '',
      insight: json['insight'] ?? '',
      outlook: json['outlook'],
      recommendation: json['recommendation'],
    );
  }

  int get outlookColorValue {
    switch (outlook?.toLowerCase()) {
      case 'positive': return 0xFF4CAF50;
      case 'negative': return 0xFFF44336;
      default: return 0xFFFF9800;
    }
  }
}


class ActionItem {
  final String action;
  final String priority;
  final String? due;
  final String? notes;

  ActionItem({
    required this.action,
    this.priority = 'medium',
    this.due,
    this.notes,
  });

  factory ActionItem.fromJson(Map<String, dynamic> json) {
    return ActionItem(
      action: json['action'] ?? '',
      priority: json['priority'] ?? 'medium',
      due: json['due'],
      notes: json['notes'],
    );
  }

  int get priorityColorValue {
    switch (priority.toLowerCase()) {
      case 'high': return 0xFFF44336;
      case 'medium': return 0xFFFF9800;
      case 'low': return 0xFF4CAF50;
      default: return 0xFF9E9E9E;
    }
  }
}


class MeetingNote {
  final String id;
  final String meetingId;
  final String content;
  final String noteType;
  final DateTime createdAt;

  MeetingNote({
    required this.id,
    required this.meetingId,
    required this.content,
    this.noteType = 'general',
    required this.createdAt,
  });

  factory MeetingNote.fromJson(Map<String, dynamic> json) {
    return MeetingNote(
      id: json['id'],
      meetingId: json['meeting_id'],
      content: json['content'],
      noteType: json['note_type'] ?? 'general',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}











