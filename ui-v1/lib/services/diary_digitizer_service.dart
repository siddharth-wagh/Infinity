import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for digitizing physical diary notes using OCR + AI
class DiaryDigitizerService {
  static const String _baseUrl = 'https://advisor-backend-v2.onrender.com';
  
  /// Process diary images and get transcription + insights
  static Future<DiaryNoteResult> processImages({
    required List<Uint8List> imageBytes,
    List<String>? imageNames,
    String? title,
  }) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) {
      throw Exception('No access token available');
    }
    
    try {
      // Create multipart request
      final uri = Uri.parse('$_baseUrl/diary-notes/process');
      final request = http.MultipartRequest('POST', uri);
      
      // Add auth header
      request.headers['Authorization'] = 'Bearer $token';
      
      // Add images
      for (int i = 0; i < imageBytes.length; i++) {
        final fileName = imageNames?[i] ?? 'diary_page_${i + 1}.jpg';
        request.files.add(http.MultipartFile.fromBytes(
          'images',
          imageBytes[i],
          filename: fileName,
        ));
      }
      
      // Add optional title
      if (title != null && title.isNotEmpty) {
        request.fields['title'] = title;
      }
      
      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DiaryNoteResult.fromJson(data);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['detail'] ?? 'Failed to process diary notes');
      }
    } catch (e) {
      debugPrint('Error processing diary notes: $e');
      rethrow;
    }
  }
  
  /// Process diary images from file paths (mobile)
  static Future<DiaryNoteResult> processImageFiles({
    required List<File> imageFiles,
    String? title,
  }) async {
    final imageBytesList = <Uint8List>[];
    final imageNames = <String>[];
    
    for (final file in imageFiles) {
      final bytes = await file.readAsBytes();
      imageBytesList.add(bytes);
      imageNames.add(file.path.split('/').last);
    }
    
    return processImages(
      imageBytes: imageBytesList,
      imageNames: imageNames,
      title: title,
    );
  }
  
  /// Get history of processed diary notes
  static Future<List<DiaryNoteHistoryItem>> getHistory({int limit = 50}) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) {
      throw Exception('No access token available');
    }
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/diary-notes/history?limit=$limit'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => DiaryNoteHistoryItem.fromJson(item)).toList();
      } else {
        throw Exception('Failed to fetch diary history');
      }
    } catch (e) {
      debugPrint('Error fetching diary history: $e');
      rethrow;
    }
  }
  
  /// Get a specific diary note by ID
  static Future<DiaryNoteResult> getNoteById(String noteId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) {
      throw Exception('No access token available');
    }
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/diary-notes/$noteId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DiaryNoteResult.fromJson(data);
      } else {
        throw Exception('Failed to fetch diary note');
      }
    } catch (e) {
      debugPrint('Error fetching diary note: $e');
      rethrow;
    }
  }
  
  /// Delete a diary note
  static Future<void> deleteNote(String noteId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) {
      throw Exception('No access token available');
    }
    
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/diary-notes/$noteId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      
      if (response.statusCode != 200) {
        throw Exception('Failed to delete diary note');
      }
    } catch (e) {
      debugPrint('Error deleting diary note: $e');
      rethrow;
    }
  }
  
  /// Create tasks from selected insights
  static Future<List<CreatedTask>> createTasksFromInsights({
    required String noteId,
    required List<int> insightIndices,
  }) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token == null) {
      throw Exception('No access token available');
    }
    
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/diary-notes/create-tasks'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['note_id'] = noteId;
      for (final idx in insightIndices) {
        request.fields['insight_indices'] = idx.toString();
      }
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> created = data['created'] ?? [];
        return created.map((c) => CreatedTask.fromJson(c)).toList();
      } else {
        throw Exception('Failed to create tasks');
      }
    } catch (e) {
      debugPrint('Error creating tasks: $e');
      rethrow;
    }
  }
}


// ============================================================================
// DATA MODELS
// ============================================================================

class DiaryNoteInsight {
  final String category;
  final String priority;
  final String title;
  final String description;
  final String? suggestedAction;
  final String? relatedClient;
  final String? dueDate;
  
  DiaryNoteInsight({
    required this.category,
    required this.priority,
    required this.title,
    required this.description,
    this.suggestedAction,
    this.relatedClient,
    this.dueDate,
  });
  
  factory DiaryNoteInsight.fromJson(Map<String, dynamic> json) {
    return DiaryNoteInsight(
      category: json['category'] ?? 'observation',
      priority: json['priority'] ?? 'medium',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      suggestedAction: json['suggested_action'],
      relatedClient: json['related_client'],
      dueDate: json['due_date'],
    );
  }
  
  /// Get icon for category
  String get categoryIcon {
    switch (category) {
      case 'action_item': return '✅';
      case 'follow_up': return '📞';
      case 'reminder': return '⏰';
      case 'opportunity': return '💡';
      case 'observation': return '📝';
      default: return '📌';
    }
  }
  
  /// Get color for priority
  int get priorityColorValue {
    switch (priority) {
      case 'high': return 0xFFE53935;
      case 'medium': return 0xFFFFA726;
      case 'low': return 0xFF66BB6A;
      default: return 0xFF78909C;
    }
  }
}


class DiaryNoteResult {
  final String id;
  final String transcription;
  final String cleanedText;
  final List<DiaryNoteInsight> insights;
  final String summary;
  final List<String> detectedClients;
  final List<String> detectedDates;
  final List<String> detectedAmounts;
  final int imageCount;
  final String processedAt;
  final double confidenceScore;
  
  DiaryNoteResult({
    required this.id,
    required this.transcription,
    required this.cleanedText,
    required this.insights,
    required this.summary,
    required this.detectedClients,
    required this.detectedDates,
    required this.detectedAmounts,
    required this.imageCount,
    required this.processedAt,
    required this.confidenceScore,
  });
  
  factory DiaryNoteResult.fromJson(Map<String, dynamic> json) {
    return DiaryNoteResult(
      id: json['id'] ?? '',
      transcription: json['transcription'] ?? '',
      cleanedText: json['cleaned_text'] ?? '',
      insights: (json['insights'] as List<dynamic>?)
          ?.map((i) => DiaryNoteInsight.fromJson(i))
          .toList() ?? [],
      summary: json['summary'] ?? '',
      detectedClients: List<String>.from(json['detected_clients'] ?? []),
      detectedDates: List<String>.from(json['detected_dates'] ?? []),
      detectedAmounts: List<String>.from(json['detected_amounts'] ?? []),
      imageCount: json['image_count'] ?? 0,
      processedAt: json['processed_at'] ?? '',
      confidenceScore: (json['confidence_score'] ?? 0.0).toDouble(),
    );
  }
  
  /// Get confidence as percentage string
  String get confidencePercentage => '${(confidenceScore * 100).toStringAsFixed(0)}%';
}


class DiaryNoteHistoryItem {
  final String id;
  final String title;
  final String summary;
  final String transcription;
  final int insightsCount;
  final int imageCount;
  final String createdAt;
  
  DiaryNoteHistoryItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.transcription,
    required this.insightsCount,
    required this.imageCount,
    required this.createdAt,
  });
  
  factory DiaryNoteHistoryItem.fromJson(Map<String, dynamic> json) {
    return DiaryNoteHistoryItem(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Diary Note',
      summary: json['summary'] ?? '',
      transcription: json['transcription'] ?? '',
      insightsCount: json['insights_count'] ?? 0,
      imageCount: json['image_count'] ?? 0,
      createdAt: json['created_at'] ?? '',
    );
  }
  
  /// Format created date for display
  String get formattedDate {
    try {
      final dt = DateTime.parse(createdAt);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return createdAt;
    }
  }
}


class CreatedTask {
  final String type;
  final String id;
  final String title;
  
  CreatedTask({
    required this.type,
    required this.id,
    required this.title,
  });
  
  factory CreatedTask.fromJson(Map<String, dynamic> json) {
    return CreatedTask(
      type: json['type'] ?? 'task',
      id: json['id'] ?? '',
      title: json['title'] ?? '',
    );
  }
}











