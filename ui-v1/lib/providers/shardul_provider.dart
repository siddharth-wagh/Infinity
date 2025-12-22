import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/finly/models/finly_models.dart';
import '../services/shardul_service.dart';
import '../services/openai_service.dart';
import '../data/providers.dart';
import '../data/models.dart';
import '../data/notifications.dart';
import '../models/campaign_model.dart';
import '../providers/campaigns_provider.dart';
import '../services/supabase_data_service.dart';

/// Provider for ShardulService
final shardulServiceProvider = Provider<ShardulService>((ref) {
  return ShardulService();
});

/// State class for Shardul conversation
class ShardulState {
  final ShardulSession session;
  final bool isLoading;
  final bool isListening;
  final String? error;
  final List<ShardulQuickReply> quickReplies;

  const ShardulState({
    required this.session,
    this.isLoading = false,
    this.isListening = false,
    this.error,
    this.quickReplies = const [],
  });

  ShardulState copyWith({
    ShardulSession? session,
    bool? isLoading,
    bool? isListening,
    String? error,
    List<ShardulQuickReply>? quickReplies,
  }) {
    return ShardulState(
      session: session ?? this.session,
      isLoading: isLoading ?? this.isLoading,
      isListening: isListening ?? this.isListening,
      error: error ?? this.error,
      quickReplies: quickReplies ?? this.quickReplies,
    );
  }
}

/// Provider for Shardul conversation state
final shardulProvider = StateNotifierProvider<ShardulNotifier, ShardulState>((ref) {
  return ShardulNotifier(ref.read(shardulServiceProvider), ref);
});

/// Notifier for managing Shardul conversation state
class ShardulNotifier extends StateNotifier<ShardulState> {
  final ShardulService _service;
  final OpenAIService _aiService;
  final Ref _ref;

  // Store pending campaign data
  Map<String, dynamic>? _pendingCampaignData;
  List<Client>? _pendingClients;

  ShardulNotifier(this._service, this._ref) : _aiService = OpenAIService(), super(
    ShardulState(
      session: ShardulSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        state: ConversationState.initial,
        intent: ShardulIntent.unknown,
        messages: [
          ShardulMessage.system(
            content: _service.getWelcomeMessage(),
          ),
        ],
      ),
    ),
  );

  /// Send a message and get response
  Future<void> sendMessage(String message, {String language = 'en-IN'}) async {
    if (message.trim().isEmpty) return;

    // Check if user wants to create a campaign
    final lowerMessage = message.toLowerCase();
    if (lowerMessage.contains('yes') && _pendingCampaignData != null) {
      await _createCampaignFromPendingData();
      _pendingCampaignData = null;
      _pendingClients = null;
      return;
    }

    // Add user message
    final userMessage = ShardulMessage.user(content: message);
    final updatedSession = state.session.addMessage(userMessage);
    
    state = state.copyWith(
      session: updatedSession,
      isLoading: true,
      error: null,
    );

    try {
      // Get MFD user ID from provider to filter clients
      // IMPORTANT: Use user_id (from auth.users) not id (from mfds table)
      // because clients.assigned_mfd_user_id references mfds.user_id
      String? mfdUserId;
      try {
        final mfdAuthState = await _ref.read(mfdAuthStateProvider.future);
        // Use user_id column from mfds table, not the id column
        mfdUserId = mfdAuthState?['user_id'] as String?;
        if (mfdUserId == null) {
          // Fallback: try to get from current user if mfdAuthState doesn't have user_id
          final supabase = Supabase.instance.client;
          final currentUser = supabase.auth.currentUser;
          mfdUserId = currentUser?.id;
        }
        print('🔒 Shardul: Using MFD user_id (from mfds.user_id): $mfdUserId');
      } catch (e) {
        print('⚠️ Shardul: Could not get MFD user ID: $e');
        // Fallback: try to get from current user
        try {
          final supabase = Supabase.instance.client;
          final currentUser = supabase.auth.currentUser;
          mfdUserId = currentUser?.id;
          print('🔒 Shardul: Fallback - Using current user ID: $mfdUserId');
        } catch (fallbackError) {
          print('⚠️ Shardul: Could not get fallback user ID: $fallbackError');
        }
      }
      
      // Call the backend API for NLP processing
      final conversationHistory = state.session.messages
          .where((m) => m.sender != MessageSender.system)
          .take(5)
          .map((m) => <String, String>{
                'role': m.sender == MessageSender.user ? 'user' : 'assistant',
                'content': m.text,
              })
          .toList();

      final aiResponse = await _aiService.sendQuery(
        query: message,
        intent: _service.detectIntent(message).toString(),
        conversationHistory: conversationHistory,
        language: language, // Pass language parameter
        assignedMfdUserId: mfdUserId, // Pass MFD user ID to filter clients
      );

      // Store campaign data if suggested
      if (aiResponse.suggestCampaign && aiResponse.campaignData != null) {
        _pendingCampaignData = aiResponse.campaignData;
        // Fetch the actual client objects using improved data structure
        await _fetchClientsForCampaign(aiResponse.campaignData!);
      }

      // Add assistant response from API
      // If campaign is suggested, add metadata to the message so frontend can show the question separately
      final assistantMessage = ShardulMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: aiResponse.response,
        sender: MessageSender.shardul,
        timestamp: DateTime.now(),
        metadata: aiResponse.suggestCampaign && aiResponse.campaignData != null
            ? {
                'suggest_campaign': true,
                ...aiResponse.campaignData!,
              }
            : null,
      );
      final sessionWithResponse = updatedSession.addMessage(assistantMessage);
      
      // Generate quick replies (placeholder for now)
      final quickReplies = <ShardulQuickReply>[];
      
      state = state.copyWith(
        session: sessionWithResponse,
        isLoading: false,
        quickReplies: quickReplies,
      );
    } catch (e) {
      final errorMessage = ShardulMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: 'I apologize, but I encountered an error. Please try again.',
        sender: MessageSender.shardul,
        timestamp: DateTime.now(),
        type: ShardulMessageType.error,
      );
      
      state = state.copyWith(
        session: updatedSession.addMessage(errorMessage),
        isLoading: false,
        error: e.toString(),
      );
    }
  }
  
  /// Fetch client objects for campaign using improved data structure
  Future<void> _fetchClientsForCampaign(Map<String, dynamic> campaignData) async {
    try {
      // Check if we have full client data with IDs (new format)
      final targetClients = campaignData['target_clients'] as List?;
      if (targetClients == null || targetClients.isEmpty) return;
      
      final dataService = SupabaseDataService();
      final allClients = await dataService.getAllClients();
      
      // Check if first item has 'id' field (new format with full client data)
      if (targetClients.isNotEmpty && targetClients[0] is Map && (targetClients[0] as Map).containsKey('id')) {
        // New format: Use client IDs directly
        final clientIds = targetClients.map((c) => (c as Map)['id'] as String?).whereType<String>().toList();
        _pendingClients = allClients.where((c) => clientIds.contains(c.id)).toList();
        
        // If some IDs weren't found, also try by name as fallback
        final clientNames = targetClients.map((c) => (c as Map)['name'] as String?).whereType<String>().toList();
        final foundByName = allClients.where((c) => clientNames.contains(c.name) && !clientIds.contains(c.id)).toList();
        _pendingClients = [..._pendingClients!, ...foundByName];
      } else {
        // Old format: Use client names
        final clientNames = targetClients.map((c) => c is String ? c : (c as Map)['name'] as String?).whereType<String>().toList();
        _pendingClients = allClients.where((c) => clientNames.contains(c.name)).toList();
      }
      
      print('✅ Fetched ${_pendingClients?.length ?? 0} clients for campaign');
    } catch (e) {
      print('❌ Error fetching clients for campaign: $e');
      _pendingClients = [];
    }
  }
  
  /// Create campaign from pending data
  Future<void> _createCampaignFromPendingData() async {
    if (_pendingCampaignData == null || _pendingClients == null) return;
    
    try {
      final title = 'Campaign: ${_pendingCampaignData!['conditions'] ?? 'Filtered Clients'}';
      final description = _pendingCampaignData!['conditions'] ?? 'Clients from query';
      
      final campaign = Campaign(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        createdAt: DateTime.now(),
        clients: _pendingClients!,
        query: description,
        category: 'Shardul AI',
      );
      
      _ref.read(campaignsProvider.notifier).addCampaign(campaign);
      
      // Add confirmation message
      final successMessage = ShardulMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '✅ Campaign created successfully!\n\n• Title: $title\n• Clients: ${_pendingClients!.length}\n\nCheck the Campaigns section to view it.',
        sender: MessageSender.shardul,
        timestamp: DateTime.now(),
      );
      
      final updatedSession = state.session.addMessage(successMessage);
      state = state.copyWith(session: updatedSession);
    } catch (e) {
      final errorMessage = ShardulMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: 'Failed to create campaign. Please try again.',
        sender: MessageSender.shardul,
        timestamp: DateTime.now(),
        type: ShardulMessageType.error,
      );
      
      final updatedSession = state.session.addMessage(errorMessage);
      state = state.copyWith(session: updatedSession);
    }
  }

  /// Handle quick reply selection
  Future<void> selectQuickReply(ShardulQuickReply reply) async {
    // Add user message for the quick reply
    final userMessage = ShardulMessage.user(content: reply.text);
    final updatedSession = state.session.addMessage(userMessage);
    
    state = state.copyWith(
      session: updatedSession,
      isLoading: true,
    );

    try {
      // Execute the quick reply action
      await _executeQuickReplyAction(reply);
      
      // Clear quick replies
      state = state.copyWith(
        isLoading: false,
        quickReplies: [],
      );
    } catch (e) {
      final errorMessage = ShardulMessage.assistant(
        content: 'I apologize, but I couldn\'t process that action. Please try again.',
        type: ShardulMessageType.error,
      );
      
      state = state.copyWith(
        session: updatedSession.addMessage(errorMessage),
        isLoading: false,
        error: e.toString(),
        quickReplies: [],
      );
    }
  }

  /// Execute quick reply action
  Future<void> _executeQuickReplyAction(ShardulQuickReply reply) async {
    final currentIntent = state.session.currentIntent;
    if (currentIntent == null) return;

    switch (reply.id) {
      case 'list_here':
        await _handleListClientsHere();
        break;
      case 'store_campaigns':
        await _handleStoreInCampaigns();
        break;
      case 'confirm':
        await _handleConfirmAction();
        break;
      case 'cancel':
        await _handleCancelAction();
        break;
      default:
        if (reply.id.startsWith('provide_')) {
          await _handleProvideField(reply.id);
        }
    }
  }

  /// Handle listing clients inline
  Future<void> _handleListClientsHere() async {
    
    final response = ShardulMessage.assistant(
      content: 'Client listing functionality coming soon...',
      type: ShardulMessageType.table,
    );
    
    final updatedSession = state.session.addMessage(response);
    state = state.copyWith(session: updatedSession);
  }

  /// Handle storing clients in campaigns
  Future<void> _handleStoreInCampaigns() async {
    // Temporarily disabled - use CampaignService instead
    // See lib/services/campaign_service.dart for the working implementation
    
    /* INTEGRATION GUIDE:
     * 
     * When ready to integrate, use CampaignService like this:
     * 
     * import 'package:advisor_360/services/campaign_service.dart';
     * 
     * final campaignService = CampaignService();
     * final filteredClients = campaignService.filterHighSipNoTermInsurance(allClients);
     * 
     * campaignService.storeQueryResultAsCampaign(
     *   ref: ref,
     *   query: userQuery,
     *   filteredClients: filteredClients,
     * );
     */
  }

  /// Handle confirming an action
  Future<void> _handleConfirmAction() async {
        final response = ShardulMessage.assistant(
          content: 'Action completed successfully!',
          type: ShardulMessageType.card,
        );
        
        final updatedSession = state.session.addMessage(response);
        state = state.copyWith(session: updatedSession);
  }

  /// Handle canceling an action
  Future<void> _handleCancelAction() async {
    final response = ShardulMessage.assistant(
      content: 'Action cancelled. How else can I help you?',
    );
    
    final updatedSession = state.session.addMessage(response);
    state = state.copyWith(session: updatedSession);
  }

  /// Handle providing missing field
  Future<void> _handleProvideField(String replyId) async {
    final fieldName = replyId.replaceFirst('provide_', '');
    
    final response = ShardulMessage.assistant(
      content: 'Please provide the $fieldName:',
    );
    
    final updatedSession = state.session.addMessage(response);
    state = state.copyWith(session: updatedSession);
  }

  /// Toggle voice listening state
  void toggleListening() {
    state = state.copyWith(isListening: !state.isListening);
  }

  /// Set listening state
  void setListening(bool listening) {
    state = state.copyWith(isListening: listening);
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear conversation
  void clearConversation() {
    state = ShardulState(
      session: ShardulSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        state: ConversationState.initial,
        intent: ShardulIntent.unknown,
        messages: [
          ShardulMessage.system(
            content: _service.getWelcomeMessage(),
          ),
        ],
      ),
    );
  }

  /// Add a system message
  void addSystemMessage(String content) {
    final systemMessage = ShardulMessage.system(content: content);
    final updatedSession = state.session.addMessage(systemMessage);
    
    state = state.copyWith(session: updatedSession);
  }

  /// Update session context
  void updateContext(Map<String, dynamic> context) {
    final updatedSession = state.session.copyWith(context: context);
    state = state.copyWith(session: updatedSession);
  }

  /// Get current intent
  ShardulIntentWithEntities? get currentIntent => state.session.currentIntent;

  /// Check if currently loading
  bool get isLoading => state.isLoading;

  /// Check if currently listening
  bool get isListening => state.isListening;

  /// Get error message
  String? get error => state.error;

  /// Get conversation messages
  List<ShardulMessage> get messages => state.session.messages;

  /// Get quick replies
  List<ShardulQuickReply> get quickReplies => state.quickReplies;

  /// Reset conversation
  void reset() {
    clearConversation();
  }

  /// Select a client
  void selectClient(Client client) {
    final updatedSession = state.session.copyWith(
      selectedClient: ShardulClient(
        id: client.id,
        name: client.name,
        phone: client.phone ?? 'N/A',
        email: client.email,
      ),
    );
      state = state.copyWith(session: updatedSession);
    }
  }
