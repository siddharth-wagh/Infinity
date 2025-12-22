import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for communicating with Python backend (Shardul AI with database access)
class OpenAIService {
  final String baseUrl;
  
  OpenAIService({this.baseUrl = 'http://localhost:8000'});

  /// Send a query to the agent endpoint (backend handles OpenAI + database)
  Future<ShardulAgentResponse> sendQuery({
    required String query,
    String? intent,
    List<Map<String, String>>? conversationHistory,
    String? currentState,
    Map<String, dynamic>? formData,
    List<String>? clientNames,
    String language = 'en-IN', // Default to English (Indian)
    String? assignedMfdUserId, // MFD user ID to filter clients
  }) async {
    try {
      print('OpenAIService: Sending query to backend: "$query"');
      
      final response = await http.post(
        Uri.parse('$baseUrl/agent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'query': query,
          'intent': intent,
          'conversation_history': conversationHistory ?? [],
          'current_state': currentState,
          'form_data': formData ?? {},
          'client_names': clientNames ?? [],
          'language': language,
          'assigned_mfd_user_id': assignedMfdUserId,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        print('OpenAIService: Got successful response from backend');
        return ShardulAgentResponse.fromJson(json);
      } else {
        print('OpenAIService: Backend error ${response.statusCode}');
        print('Response: ${response.body}');
        throw Exception('Failed to get response: ${response.statusCode}');
      }
    } catch (e) {
      print('OpenAIService: Error calling backend: $e');
      
      // Check if it's a connection error
      if (e.toString().contains('Failed host lookup') || 
          e.toString().contains('Connection refused') ||
          e.toString().contains('SocketException')) {
        return ShardulAgentResponse(
          response: '⚠️ Backend not running. Please start the Python backend:\n\nRun: python main.py\n\nThe backend is required for database queries and AI features.',
          intent: intent ?? 'unknown',
          state: 'error',
        );
      }
      
      // Return a fallback response for other errors
      return ShardulAgentResponse(
        response: 'I apologize, but I encountered an error processing your request. Please try again or check if the backend is running.',
        intent: intent ?? 'unknown',
        state: 'error',
        debug: e.toString(),
      );
    }
  }
}

/// Response from Shardul Agent
class ShardulAgentResponse {
  final String response;
  final String intent;
  final String state;
  final Map<String, dynamic>? extractedData;
  final bool needsClientSelection;
  final String? debug;
  final bool suggestCampaign;
  final Map<String, dynamic>? campaignData;
  
  ShardulAgentResponse({
    required this.response,
    required this.intent,
    required this.state,
    this.extractedData,
    this.needsClientSelection = false,
    this.debug,
    this.suggestCampaign = false,
    this.campaignData,
  });
  
  factory ShardulAgentResponse.fromJson(Map<String, dynamic> json) {
    return ShardulAgentResponse(
      response: json['response'] as String? ?? '',
      intent: json['intent'] as String? ?? 'unknown',
      state: json['state'] as String? ?? 'gathering',
      extractedData: json['extracted_data'] as Map<String, dynamic>?,
      needsClientSelection: json['needs_client_selection'] as bool? ?? false,
      debug: json['debug'] as String?,
      suggestCampaign: json['suggest_campaign'] as bool? ?? false,
      campaignData: json['campaign_data'] as Map<String, dynamic>?,
    );
  }
}
