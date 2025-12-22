import 'dart:typed_data';
import 'package:uuid/uuid.dart';
import '../models/voice_entry.dart';

/// Service for managing voice journal entries
class VoiceJournalService {
  static final VoiceJournalService _instance = VoiceJournalService._internal();
  factory VoiceJournalService() => _instance;
  VoiceJournalService._internal();

  final List<VoiceEntry> _entries = [];
  final _uuid = const Uuid();

  /// Get all voice entries
  Future<List<VoiceEntry>> getEntries() async {
    // In production, fetch from Supabase
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Return sample data if empty
    if (_entries.isEmpty) {
      _entries.addAll(_getSampleEntries());
    }
    
    return List.from(_entries)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Save a new voice entry
  Future<VoiceEntry> saveEntry({
    required Uint8List audioBytes,
    required int durationSeconds,
    VoiceCategory category = VoiceCategory.diary,
    String? title,
    String? clientId,
    String? clientName,
  }) async {
    final entry = VoiceEntry(
      id: _uuid.v4(),
      title: title,
      category: category,
      durationSeconds: durationSeconds,
      audioBytes: audioBytes,
      createdAt: DateTime.now(),
      clientId: clientId,
      clientName: clientName,
    );
    
    _entries.insert(0, entry);
    
    // In production, save to Supabase storage
    return entry;
  }

  /// Update an existing entry
  Future<void> updateEntry(VoiceEntry entry) async {
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index != -1) {
      _entries[index] = entry.copyWith(updatedAt: DateTime.now());
    }
  }

  /// Delete an entry
  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
  }

  /// Play a voice entry
  Future<void> playEntry(VoiceEntry entry) async {
    // In production, use audioplayers package
    // For now, just simulate
  }

  /// Stop playback
  Future<void> stopPlayback() async {
    // Stop audio playback
  }

  /// Get entries for a specific date
  Future<List<VoiceEntry>> getEntriesForDate(DateTime date) async {
    final allEntries = await getEntries();
    return allEntries.where((e) =>
      e.createdAt.year == date.year &&
      e.createdAt.month == date.month &&
      e.createdAt.day == date.day
    ).toList();
  }

  /// Get entries for a specific client
  Future<List<VoiceEntry>> getEntriesForClient(String clientId) async {
    final allEntries = await getEntries();
    return allEntries.where((e) => e.clientId == clientId).toList();
  }

  /// Sample data for demo
  List<VoiceEntry> _getSampleEntries() {
    final now = DateTime.now();
    return [
      VoiceEntry(
        id: '1',
        title: 'Morning market analysis',
        category: VoiceCategory.diary,
        durationSeconds: 45,
        createdAt: now.subtract(const Duration(hours: 2)),
        transcription: 'Markets opened positive today. Need to call clients about SIP opportunities.',
        isTranscribed: true,
      ),
      VoiceEntry(
        id: '2',
        title: 'Meeting with Sharma ji',
        category: VoiceCategory.meeting,
        durationSeconds: 180,
        createdAt: now.subtract(const Duration(hours: 5)),
        clientId: 'c1',
        clientName: 'Rajesh Sharma',
        transcription: 'Discussed retirement planning. Interested in increasing SIP by 10K.',
        isTranscribed: true,
      ),
      VoiceEntry(
        id: '3',
        title: 'New product idea',
        category: VoiceCategory.idea,
        durationSeconds: 30,
        createdAt: now.subtract(const Duration(days: 1)),
        transcription: 'Create a simplified goal planning calculator for young professionals.',
        isTranscribed: true,
      ),
      VoiceEntry(
        id: '4',
        title: 'Follow up reminder',
        category: VoiceCategory.task,
        durationSeconds: 15,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        transcription: 'Call Priya about insurance renewal before month end.',
        isTranscribed: true,
      ),
      VoiceEntry(
        id: '5',
        title: 'Daily diary - Goals review',
        category: VoiceCategory.diary,
        durationSeconds: 120,
        createdAt: now.subtract(const Duration(days: 2)),
        isFavorite: true,
      ),
    ];
  }
}









