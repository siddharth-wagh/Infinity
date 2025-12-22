import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Service for AI-powered meeting summarization using OpenAI GPT
class MeetingSummaryService {
  final String? apiKey;
  
  MeetingSummaryService({this.apiKey});

  /// Get OpenAI API key from environment
  String? _getApiKey() {
    if (apiKey != null && apiKey!.isNotEmpty) {
      return apiKey;
    }
    // Try to load from environment
    try {
      final key = dotenv.env['OPENAI_API_KEY'];
      if (key != null && key.isNotEmpty && key != 'your_openai_api_key_here') {
        return key;
      }
    } catch (e) {
      print('MeetingSummaryService: Could not load API key from env: $e');
    }
    return null;
  }

  /// Generate a structured summary from meeting transcript using OpenAI GPT
  Future<String> generateSummary(String transcript) async {
    final cleanTranscript = transcript.trim();
    if (cleanTranscript.isEmpty) {
      print('MeetingSummaryService: Empty transcript provided');
      return '';
    }

    final key = _getApiKey();
    if (key == null) {
      print('MeetingSummaryService: OpenAI API key not configured, using fallback');
      return _fallbackSummary(cleanTranscript);
    }

    try {
      print('MeetingSummaryService: Generating summary for ${cleanTranscript.length} characters');
      
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $key',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are a professional meeting summarizer for financial advisors. Create clean, well-structured summaries in PLAIN TEXT format. Use professional language with clear headings and bullet points. DO NOT use Markdown syntax (no **, ##, or [ ]). Use simple plain text formatting only.'
            },
            {
              'role': 'user',
              'content': '''Summarize this meeting in clean plain text format (NO MARKDOWN SYMBOLS):

MEETING TRANSCRIPT:
$cleanTranscript

Please provide a structured summary with these sections:

KEY DISCUSSION POINTS
• Use bullet points for main topics (use • not -)
• Write important terms in CAPITALS
• Clear, concise statements

DECISIONS MADE
• List any decisions or agreements
• Use action-oriented language

ACTION ITEMS
• Specific tasks with clear ownership
• Deadlines where mentioned

FOLLOW-UP REQUIRED
• Next steps
• Pending items

IMPORTANT: 
- Use section headings in ALL CAPS
- Use bullet points with • symbol
- DO NOT use Markdown **, ##, or [ ] symbols
- DO NOT use asterisks or hashtags
- Use plain text only'''
            }
          ],
          'temperature': 0.7,
          'max_tokens': 600,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        if (choices != null && choices.isNotEmpty) {
          final message = choices[0]['message'] as Map<String, dynamic>?;
          final content = message?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            print('MeetingSummaryService: Successfully generated AI summary (${content.length} chars)');
            return content.trim();
          }
        }
        print('MeetingSummaryService: Invalid response format, using fallback');
        print('Response: ${response.body}');
        return _fallbackSummary(cleanTranscript);
      } else if (response.statusCode == 401) {
        print('MeetingSummaryService: Invalid API key (401)');
        print('Response: ${response.body}');
        return _fallbackSummary(cleanTranscript);
      } else if (response.statusCode == 429) {
        print('MeetingSummaryService: Rate limit exceeded (429)');
        return _fallbackSummary(cleanTranscript);
      } else {
        print('MeetingSummaryService: API error ${response.statusCode}');
        print('Response: ${response.body}');
        return _fallbackSummary(cleanTranscript);
      }
    } catch (e) {
      print('MeetingSummaryService: Exception generating OpenAI summary: $e');
      return _fallbackSummary(cleanTranscript);
    }
  }

  /// Fallback summary generation using simple text processing
  String _fallbackSummary(String transcript) {
    if (transcript.trim().isEmpty) return '';
    
    // Simple fallback: extract key sentences and format them
    final sentences = transcript.split(RegExp(r'[.!?]\s+'));
    final importantSentences = sentences.where((s) {
      final trimmed = s.trim();
      if (trimmed.length < 15) return false;
      
      final lower = trimmed.toLowerCase();
      final keywords = [
        'discuss', 'decide', 'agree', 'plan', 'need', 'want', 'important',
        'action', 'next', 'follow', 'client', 'meeting', 'goal', 'target',
        'schedule', 'deadline', 'complete', 'review', 'update', 'portfolio',
        'investment', 'fund', 'allocation', 'risk', 'return', 'strategy'
      ];
      
      return keywords.any((keyword) => lower.contains(keyword));
    }).take(5).toList();
    
    if (importantSentences.isEmpty) {
      // If no important sentences, use first few sentences
      final firstSentences = sentences.take(3)
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      
      if (firstSentences.isEmpty) {
        return 'MEETING SUMMARY\n\n${transcript.substring(0, transcript.length > 200 ? 200 : transcript.length)}...\n\n───────────\n\nNote: For detailed AI summaries, configure OPENAI_API_KEY in config.env';
      }
      
      return 'MEETING SUMMARY\n\n' + 
             firstSentences.map((s) => '• $s').join('\n') + 
             '\n\n───────────\n\nNote: For detailed AI summaries, configure OPENAI_API_KEY in config.env';
    }
    
    return 'KEY DISCUSSION POINTS\n\n' +
        importantSentences.map((s) => '• ${s.trim()}').join('\n\n') +
        '\n\n───────────\n\nNote: This is an automated summary. For detailed AI summaries with action items and decisions, configure OPENAI_API_KEY in config.env';
  }
}
