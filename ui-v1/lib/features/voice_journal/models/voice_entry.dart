import 'dart:typed_data';

/// Categories for voice entries
enum VoiceCategory {
  diary,
  meeting,
  idea,
  task,
  client,
  other,
}

/// A single voice journal entry
class VoiceEntry {
  final String id;
  final String? title;
  final String? transcription;
  final VoiceCategory category;
  final int durationSeconds;
  final String? audioPath;
  final Uint8List? audioBytes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? clientId;
  final String? clientName;
  final List<String> tags;
  final bool isFavorite;
  final bool isTranscribed;

  const VoiceEntry({
    required this.id,
    this.title,
    this.transcription,
    required this.category,
    required this.durationSeconds,
    this.audioPath,
    this.audioBytes,
    required this.createdAt,
    this.updatedAt,
    this.clientId,
    this.clientName,
    this.tags = const [],
    this.isFavorite = false,
    this.isTranscribed = false,
  });

  VoiceEntry copyWith({
    String? id,
    String? title,
    String? transcription,
    VoiceCategory? category,
    int? durationSeconds,
    String? audioPath,
    Uint8List? audioBytes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? clientId,
    String? clientName,
    List<String>? tags,
    bool? isFavorite,
    bool? isTranscribed,
  }) {
    return VoiceEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      transcription: transcription ?? this.transcription,
      category: category ?? this.category,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      audioPath: audioPath ?? this.audioPath,
      audioBytes: audioBytes ?? this.audioBytes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      isTranscribed: isTranscribed ?? this.isTranscribed,
    );
  }

  /// Formatted duration string
  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Category display label
  String get categoryLabel {
    switch (category) {
      case VoiceCategory.diary: return 'Diary';
      case VoiceCategory.meeting: return 'Meeting';
      case VoiceCategory.idea: return 'Idea';
      case VoiceCategory.task: return 'Task';
      case VoiceCategory.client: return 'Client';
      case VoiceCategory.other: return 'Other';
    }
  }

  /// Category icon
  String get categoryIcon {
    switch (category) {
      case VoiceCategory.diary: return '📔';
      case VoiceCategory.meeting: return '👥';
      case VoiceCategory.idea: return '💡';
      case VoiceCategory.task: return '✅';
      case VoiceCategory.client: return '👤';
      case VoiceCategory.other: return '📝';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'transcription': transcription,
      'category': category.name,
      'duration_seconds': durationSeconds,
      'audio_path': audioPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'client_id': clientId,
      'client_name': clientName,
      'tags': tags,
      'is_favorite': isFavorite,
      'is_transcribed': isTranscribed,
    };
  }

  factory VoiceEntry.fromJson(Map<String, dynamic> json) {
    return VoiceEntry(
      id: json['id'] as String,
      title: json['title'] as String?,
      transcription: json['transcription'] as String?,
      category: VoiceCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => VoiceCategory.other,
      ),
      durationSeconds: json['duration_seconds'] as int? ?? 0,
      audioPath: json['audio_path'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
      clientId: json['client_id'] as String?,
      clientName: json['client_name'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      isFavorite: json['is_favorite'] as bool? ?? false,
      isTranscribed: json['is_transcribed'] as bool? ?? false,
    );
  }
}









