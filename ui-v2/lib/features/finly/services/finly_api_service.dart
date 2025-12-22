import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../../config.dart';
import '../../../config/network_config.dart';

/// Service to communicate with Shardul AI backend
class ShardulApiService {
  static final ShardulApiService _instance = ShardulApiService._internal();
  factory ShardulApiService() => _instance;
  ShardulApiService._internal();

  // Get the appropriate base URL based on platform
  String get baseUrl {
    if (kIsWeb) {
      // Web platform
      return NetworkConfig.desktopUrl;
    } else if (Platform.isAndroid) {
      // Android - use config to switch between emulator and real device
      return NetworkConfig.getBackendUrl();
    } else if (Platform.isIOS) {
      // iOS - use config
      return NetworkConfig.getBackendUrl();
    } else {
      // Desktop platforms (Windows, macOS, Linux)
      return NetworkConfig.desktopUrl;
    }
  }

  /// Send a message to Shardul AI agent
  Future<ShardulAgentResponse> sendMessage({
    required String query,
    String? intent,
    String? currentState,
    Map<String, dynamic>? formData,
    List<Map<String, dynamic>>? conversationHistory,
    List<String>? clientNames, // Pass client names for accurate matching
  }) async {
    try {
      final url = Uri.parse('$baseUrl/agent');
      
      print('🌐 Using baseUrl: $baseUrl');
      print('🌐 Full URL: $url');
      
      final requestBody = {
        'query': query,
        if (intent != null) 'intent': intent,
        if (currentState != null) 'current_state': currentState,
        if (formData != null) 'form_data': formData,
        if (conversationHistory != null) 'conversation_history': conversationHistory,
        if (clientNames != null) 'client_names': clientNames, // Send client list
      };

      print('📤 Sending to Shardul AI: $requestBody');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Shardul AI Response: $data');
        return ShardulAgentResponse.fromJson(data);
      } else {
        print('❌ Shardul AI Error: ${response.statusCode} - ${response.body}');
        return ShardulAgentResponse(
          response: 'Error communicating with Shardul AI',
          intent: 'unknown',
          state: 'error',
          debug: 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Shardul API Service Error: $e');
      return ShardulAgentResponse(
        response: 'Could not connect to Shardul AI. Please check your connection.',
        intent: 'unknown',
        state: 'error',
        debug: e.toString(),
      );
    }
  }

  /// Extract data from natural language using AI
  Future<Map<String, dynamic>> extractData({
    required String query,
    required String intent,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/extract-data');
      
      final requestBody = {
        'query': query,
        'intent': intent,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['extracted_data'] as Map<String, dynamic>;
        }
      }
      
      return {};
    } catch (e) {
      print('❌ Error extracting data: $e');
      return {};
    }
  }
}

/// Response model from Shardul AI agent
class ShardulAgentResponse {
  final String response;
  final String intent;
  final String state;
  final bool? needsClientSelection;
  final Map<String, dynamic>? extractedData;
  final List<dynamic>? formFields;
  final String? nextQuestion;
  final String? debug;

  ShardulAgentResponse({
    required this.response,
    required this.intent,
    required this.state,
    this.needsClientSelection,
    this.extractedData,
    this.formFields,
    this.nextQuestion,
    this.debug,
  });

  factory ShardulAgentResponse.fromJson(Map<String, dynamic> json) {
    return ShardulAgentResponse(
      response: json['response'] ?? '',
      intent: json['intent'] ?? 'unknown',
      state: json['state'] ?? 'initial',
      needsClientSelection: json['needs_client_selection'],
      extractedData: json['extracted_data'] != null 
          ? Map<String, dynamic>.from(json['extracted_data'])
          : null,
      formFields: json['form_fields'] != null
          ? List<dynamic>.from(json['form_fields'])
          : null,
      nextQuestion: json['next_question'],
      debug: json['debug'],
    );
  }
}


import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../../config.dart';
import '../../../config/network_config.dart';

/// Service to communicate with Shardul AI backend
class ShardulApiService {
  static final ShardulApiService _instance = ShardulApiService._internal();
  factory ShardulApiService() => _instance;
  ShardulApiService._internal();

  // Get the appropriate base URL based on platform
  String get baseUrl {
    if (kIsWeb) {
      // Web platform
      return NetworkConfig.desktopUrl;
    } else if (Platform.isAndroid) {
      // Android - use config to switch between emulator and real device
      return NetworkConfig.getBackendUrl();
    } else if (Platform.isIOS) {
      // iOS - use config
      return NetworkConfig.getBackendUrl();
    } else {
      // Desktop platforms (Windows, macOS, Linux)
      return NetworkConfig.desktopUrl;
    }
  }

  /// Send a message to Shardul AI agent
  Future<ShardulAgentResponse> sendMessage({
    required String query,
    String? intent,
    String? currentState,
    Map<String, dynamic>? formData,
    List<Map<String, dynamic>>? conversationHistory,
    List<String>? clientNames, // Pass client names for accurate matching
  }) async {
    try {
      final url = Uri.parse('$baseUrl/agent');
      
      print('🌐 Using baseUrl: $baseUrl');
      print('🌐 Full URL: $url');
      
      final requestBody = {
        'query': query,
        if (intent != null) 'intent': intent,
        if (currentState != null) 'current_state': currentState,
        if (formData != null) 'form_data': formData,
        if (conversationHistory != null) 'conversation_history': conversationHistory,
        if (clientNames != null) 'client_names': clientNames, // Send client list
      };

      print('📤 Sending to Shardul AI: $requestBody');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Shardul AI Response: $data');
        return ShardulAgentResponse.fromJson(data);
      } else {
        print('❌ Shardul AI Error: ${response.statusCode} - ${response.body}');
        return ShardulAgentResponse(
          response: 'Error communicating with Shardul AI',
          intent: 'unknown',
          state: 'error',
          debug: 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Shardul API Service Error: $e');
      return ShardulAgentResponse(
        response: 'Could not connect to Shardul AI. Please check your connection.',
        intent: 'unknown',
        state: 'error',
        debug: e.toString(),
      );
    }
  }

  /// Extract data from natural language using AI
  Future<Map<String, dynamic>> extractData({
    required String query,
    required String intent,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/extract-data');
      
      final requestBody = {
        'query': query,
        'intent': intent,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['extracted_data'] as Map<String, dynamic>;
        }
      }
      
      return {};
    } catch (e) {
      print('❌ Error extracting data: $e');
      return {};
    }
  }
}

/// Response model from Shardul AI agent
class ShardulAgentResponse {
  final String response;
  final String intent;
  final String state;
  final bool? needsClientSelection;
  final Map<String, dynamic>? extractedData;
  final List<dynamic>? formFields;
  final String? nextQuestion;
  final String? debug;

  ShardulAgentResponse({
    required this.response,
    required this.intent,
    required this.state,
    this.needsClientSelection,
    this.extractedData,
    this.formFields,
    this.nextQuestion,
    this.debug,
  });

  factory ShardulAgentResponse.fromJson(Map<String, dynamic> json) {
    return ShardulAgentResponse(
      response: json['response'] ?? '',
      intent: json['intent'] ?? 'unknown',
      state: json['state'] ?? 'initial',
      needsClientSelection: json['needs_client_selection'],
      extractedData: json['extracted_data'] != null 
          ? Map<String, dynamic>.from(json['extracted_data'])
          : null,
      formFields: json['form_fields'] != null
          ? List<dynamic>.from(json['form_fields'])
          : null,
      nextQuestion: json['next_question'],
      debug: json['debug'],
    );
  }
}





















