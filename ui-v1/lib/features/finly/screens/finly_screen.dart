import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../models/shardul_models.dart';
import '../services/shardul_service.dart';
import '../widgets/shardul_chat_message.dart';
import '../widgets/shardul_client_dropdown.dart';
import '../widgets/shardul_form_field.dart' as shardul_widget;
import '../widgets/shardul_form_view.dart';
import '../../shared/uppercase_text_formatter.dart';
import '../../../services/voice_service.dart';

class ShardulScreen extends HookConsumerWidget {
  const ShardulScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollController = useScrollController();
    final textController = useTextEditingController();
    final messages = useState<List<ShardulMessage>>([]);
    final conversationState = useState(ConversationState.initial);
    final currentIntent = useState(ShardulIntent.unknown);
    final selectedClient = useState<ShardulClient?>(null);
    final formFields = useState<List<ShardulFormField>>([]);
    final formData = useState<Map<String, dynamic>>({});
    final isLoading = useState(false);

    // Voice service state
    final voiceService = VoiceService();
    final isListening = useState(false);
    final currentLanguage = useState('en_US');
    final voiceError = useState<String?>(null);

    final shardulService = ShardulService();

    // Initialize with welcome message and voice task creation
    useEffect(() {
      final welcomeMsg = shardulService.createMessage(
        shardulService.getWelcomeMessage(),
        MessageSender.shardul,
      );
      messages.value = [welcomeMsg];
      conversationState.value = ConversationState.initial;
      
      // Initialize voice task creation
      shardulService.initializeVoiceTaskCreation();
      
      return null;
    }, []);

    // Initialize voice service and set up listeners
    useEffect(() {
      // Initialize voice service
      voiceService.initialize().then((success) {
        if (!success) {
          voiceError.value = 'Voice service initialization failed';
        }
      });

      // Listen to voice service streams
      final transcriptSubscription = voiceService.transcriptStream.listen((text) {
        if (text.isNotEmpty) {
          textController.text = text;
          // Auto-detect language from text
          final detectedLang = voiceService.detectLanguageFromText(text);
          if (detectedLang != currentLanguage.value) {
            currentLanguage.value = detectedLang;
          }
        }
      });

      final listeningSubscription = voiceService.listeningStream.listen((listening) {
        isListening.value = listening;
      });

      final errorSubscription = voiceService.errorStream.listen((error) {
        voiceError.value = error;
      });

      final localeSubscription = voiceService.localeStream.listen((locale) {
        currentLanguage.value = locale;
      });

      return () {
        transcriptSubscription.cancel();
        listeningSubscription.cancel();
        errorSubscription.cancel();
        localeSubscription.cancel();
      };
    }, []);

    // Auto-scroll to bottom when new messages arrive
    useEffect(() {
      if (messages.value.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
      return null;
    }, [messages.value.length]);

    // Voice control methods
    Future<void> toggleVoiceInput() async {
      if (isListening.value) {
        await voiceService.stopListening();
      } else {
        await voiceService.startListening(preferredLocale: currentLanguage.value);
      }
    }

    Future<void> switchLanguage() async {
      final newLang = currentLanguage.value == 'en_US' ? 'hi_IN' : 'en_US';
      await voiceService.switchLanguage(newLang);
      currentLanguage.value = newLang;
    }

    Future<void> handleUserMessage(String text) async {
      if (text.trim().isEmpty) return;

      // Add user message
      final userMsg = shardulService.createMessage(text, MessageSender.user);
      messages.value = [...messages.value, userMsg];
      textController.clear();

      // Show typing indicator
      final typingMsg = shardulService.createTypingMessage();
      messages.value = [...messages.value, typingMsg];
      isLoading.value = true;

      await Future.delayed(const Duration(milliseconds: 800));

      // Remove typing indicator
      messages.value = messages.value.where((m) => !m.isTyping).toList();

      String shardulResponse = '';

      // Handle based on conversation state
      if (conversationState.value == ConversationState.initial) {
        // Detect intent
        final intent = shardulService.detectIntent(text);
        currentIntent.value = intent;

        if (intent == ShardulIntent.unknown) {
          shardulResponse = "I'm not sure what you'd like to do. Try asking:\n\n📝 Create: Task, NCA, EBU, Touchpoint\n📊 Summaries: 'Show daily planner', 'Show incomplete tasks'\n🔍 Filter: 'List clients with SIP below 5000'";
        } else if (_isQueryIntent(intent)) {
          // Handle query intents immediately
          shardulResponse = await _handleQueryIntent(intent, text);
          // Reset to initial state for next query
          conversationState.value = ConversationState.initial;
        } else {
          // Handle creation intents
          shardulResponse = shardulService.getIntentConfirmationMessage(intent);
          conversationState.value = ConversationState.intentDetected;
          
          // Load form fields
          formFields.value = shardulService.getFormFields(intent);
        }
      } else if (conversationState.value == ConversationState.intentDetected) {
        // Move to client selection if intent requires it
        final needsClient = ['nca', 'ebu', 'touchpoint'].contains(currentIntent.value.name);
        
        if (needsClient) {
          shardulResponse = shardulService.getClientSelectionPrompt();
          conversationState.value = ConversationState.selectingClient;
        } else {
          // For tasks that don't need client selection, go directly to form
          conversationState.value = ConversationState.fillingFields;
          shardulResponse = "Perfect! Please fill in the details below:";
        }
      } else if (conversationState.value == ConversationState.fillingFields) {
        // When using visual form, we don't process text input here
        // The form handles all input through the visual interface
        shardulResponse = "Please use the form below to fill in the details.";
      } else if (conversationState.value == ConversationState.confirming) {
        // This state is no longer used since we handle everything in the form
        shardulResponse = "Please use the form to complete your request.";
      }

      // Add Shardul response
      final shardulMsg = shardulService.createMessage(shardulResponse, MessageSender.shardul);
      messages.value = [...messages.value, shardulMsg];
      isLoading.value = false;
    }

    void handleClientSelected(ShardulClient client) {
      print('DEBUG: Client selected: ${client.name} (${client.id})');
      selectedClient.value = client;
      
      // Update form data with client info - make sure both are set
      final updatedFormData = Map<String, dynamic>.from(formData.value);
      updatedFormData['clientId'] = client.id;
      updatedFormData['clientName'] = client.name;
      formData.value = updatedFormData;
      
      print('DEBUG: Form data after client selection: $formData.value');
      
      // Mark client field as filled
      formFields.value = formFields.value.map((ShardulFormField f) {
        if (f.key == 'clientName') {
          return f.copyWith(filled: true, value: client.name);
        }
        return f;
      }).toList();
      
      // Move to filling remaining fields - this will show the form view
      conversationState.value = ConversationState.fillingFields;
      print('DEBUG: Conversation state changed to: ${conversationState.value}');
      
      // Add confirmation message
      final shardulMsg = shardulService.createMessage(
        "Perfect! I've selected ${client.name}. Please fill in the details below:",
        MessageSender.shardul,
      );
      messages.value = [...messages.value, shardulMsg];
      
      // Scroll to bottom to show the form
      Future.delayed(const Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }

    bool _isQueryIntent(ShardulIntent intent) {
      return [
        ShardulIntent.clientProfile,
        ShardulIntent.clientTouchpoints,
        ShardulIntent.filterClientsBySip,
        ShardulIntent.filterClientsByAum,
        ShardulIntent.dailyPlannerSummary,
        ShardulIntent.upsellCrosssellSummary,
        ShardulIntent.incompleteTasks,
      ].contains(intent);
    }

    Future<String> _handleQueryIntent(ShardulIntent intent, String userInput) async {
      try {
        switch (intent) {
          case ShardulIntent.dailyPlannerSummary:
            return await shardulService.getDailyPlannerSummary();
          
          case ShardulIntent.upsellCrosssellSummary:
            return await shardulService.getUpsellCrosssellSummary();
          
          case ShardulIntent.incompleteTasks:
            return await shardulService.getIncompleteTasksSummary();
          
          case ShardulIntent.clientProfile:
            // Need to ask for client
            if (selectedClient.value != null) {
              return await shardulService.getClientProfileSummary(selectedClient.value!.id);
            } else {
              return "Which client would you like to see the profile for? Please select from the list below:";
            }
          
          case ShardulIntent.clientTouchpoints:
            // Need to ask for client
            if (selectedClient.value != null) {
              return await shardulService.getClientTouchpointsSummary(selectedClient.value!.id);
            } else {
              return "Which client's touchpoints would you like to see? Please select from the list below:";
            }
          
          case ShardulIntent.filterClientsBySip:
            // Extract number from user input
            final sipMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(userInput);
            if (sipMatch != null) {
              final amount = double.parse(sipMatch.group(1)!);
              return await shardulService.filterClientsBySip(amount);
            } else {
              return "Please specify a SIP amount. For example: 'Show clients with SIP below 5000'";
            }
          
          case ShardulIntent.filterClientsByAum:
            // Extract number from user input
            final aumMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(userInput);
            if (aumMatch != null) {
              final amount = double.parse(aumMatch.group(1)!);
              return await shardulService.filterClientsByAum(amount);
            } else {
              return "Please specify an AUM amount. For example: 'Show clients with AUM below 100000'";
            }
          
          default:
            return "I'm not sure how to handle that request yet.";
        }
      } catch (e) {
        return "❌ Error: $e";
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.mic, color: Color(0xFF667EEA)),
            SizedBox(width: 8),
            Text('Shardul AI Assistant'),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Reset conversation
              conversationState.value = ConversationState.initial;
              currentIntent.value = ShardulIntent.unknown;
              selectedClient.value = null;
              formFields.value = [];
              formData.value = {};
              
              final welcomeMsg = shardulService.createMessage(
                shardulService.getWelcomeMessage(),
                MessageSender.shardul,
              );
              messages.value = [welcomeMsg];
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.value.length,
              itemBuilder: (context, index) {
                final message = messages.value[index];
                return ShardulChatMessage(message: message);
              },
            ),
          ),

          // Client dropdown (show when in client selection state)
          if (conversationState.value == ConversationState.selectingClient)
            ShardulClientDropdown(
              onClientSelected: handleClientSelected,
            ),

          // Form view (show when filling fields)
          if (conversationState.value == ConversationState.fillingFields)
            ShardulFormView(
                    formFields: formFields.value,
                    formData: formData.value,
                    intent: currentIntent.value,
                    onFieldChanged: (key, value) {
                      formData.value = {...formData.value, key: value};
                    },
              onSubmit: () async {
                // Mark all fields as filled
                formFields.value = formFields.value.map((f) => f.copyWith(filled: true)).toList();
                
                // Create the record
                isLoading.value = true;
                bool success = false;
                final clientName = selectedClient.value?.name ?? formData.value['clientName'] ?? 'Client';
                
                // TODO: Get actual MFD ID from auth
                const mfdId = 'current-mfd-id';
                
                try {
                  switch (currentIntent.value) {
                    case ShardulIntent.nca:
                      final ncaData = NcaFormData(
                        clientId: formData.value['clientId'],
                        clientName: clientName,
                        contactNumber: formData.value['contactNumber'],
                        email: formData.value['email'],
                        investmentType: formData.value['investmentType'],
                        expectedAmount: double.tryParse(formData.value['expectedAmount']?.toString() ?? '0'),
                        nextFollowUpDate: formData.value['nextFollowUpDate'],
                      );
                      success = await shardulService.createNca(ncaData, mfdId);
                      break;
                    
                    case ShardulIntent.ebu:
                      print('DEBUG: Form data before creating EBU: $formData.value');
                      print('DEBUG: clientId: ${formData.value['clientId']}, clientName: $clientName');
                      final ebuData = EbuFormData(
                        clientId: formData.value['clientId'],
                        clientName: clientName,
                        taskMedium: formData.value['taskMedium'],
                        taskDescription: formData.value['taskDescription'],
                        productType: formData.value['productType'],
                        toolsUsed: formData.value['toolsUsed'],
                        dueDate: formData.value['dueDate'],
                        businessOpportunity: formData.value['businessOpportunity'] == true,
                      );
                      success = await shardulService.createEbu(ebuData, mfdId);
                      break;
                    
                    case ShardulIntent.task:
                      final taskData = TaskFormData(
                        title: formData.value['title'],
                        time: formData.value['time'],
                        isPriority: formData.value['isPriority'] == true,
                        notes: formData.value['notes'],
                        assignedTo: mfdId,
                      );
                      success = await shardulService.createTask(taskData, mfdId);
                      break;
                    
                    case ShardulIntent.touchpoint:
                      final touchpointData = TouchpointFormData(
                        clientId: formData.value['clientId'],
                        clientName: clientName,
                        mode: formData.value['mode'],
                        dateTime: formData.value['dateTime'],
                        summary: formData.value['summary'],
                        nextAction: formData.value['nextAction'],
                      );
                      success = await shardulService.createTouchpoint(touchpointData, mfdId);
                      break;
                    
                    default:
                      break;
                  }
                } catch (e) {
                  print('Error creating record: $e');
                }
                
                isLoading.value = false;
                
                if (success) {
                  final successMsg = shardulService.createMessage(
                    shardulService.getCompletionMessage(currentIntent.value, clientName),
                    MessageSender.shardul,
                  );
                  messages.value = [...messages.value, successMsg];
                  
                  // Reset after 2 seconds
                  Future.delayed(const Duration(seconds: 2), () {
                    conversationState.value = ConversationState.initial;
                    currentIntent.value = ShardulIntent.unknown;
                    selectedClient.value = null;
                    formFields.value = [];
                    formData.value = {};
                    
                    final welcomeMsg = shardulService.createMessage(
                      shardulService.getWelcomeMessage(),
                      MessageSender.shardul,
                    );
                    messages.value = [welcomeMsg];
                  });
                } else {
                  final errorMsg = shardulService.createMessage(
                    "Oops! There was an error creating the record. Please try again.",
                    MessageSender.shardul,
                  );
                  messages.value = [...messages.value, errorMsg];
                  conversationState.value = ConversationState.initial;
                }
              },
              onCancel: () {
                // Reset to initial state
                conversationState.value = ConversationState.initial;
                currentIntent.value = ShardulIntent.unknown;
                selectedClient.value = null;
                formFields.value = [];
                formData.value = {};
                
                final cancelMsg = shardulService.createMessage(
                  "No problem! Would you like to create something else?",
                  MessageSender.shardul,
                );
                messages.value = [...messages.value, cancelMsg];
              },
            ),

          // Input field - hide when form view is showing
          if (conversationState.value != ConversationState.fillingFields)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Language indicator and voice error
                if (voiceError.value != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error, color: Colors.red[600], size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            voiceError.value!,
                            style: TextStyle(color: Colors.red[600], fontSize: 12),
                          ),
                        ),
                        IconButton(
                          onPressed: () => voiceError.value = null,
                          icon: Icon(Icons.close, color: Colors.red[600], size: 16),
                        ),
                      ],
                    ),
                  ),
                
                // Language indicator
                Row(
                  children: [
                    Icon(
                      currentLanguage.value == 'hi_IN' ? Icons.language : Icons.translate,
                      color: const Color(0xFF667EEA),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      currentLanguage.value == 'hi_IN' ? 'Hindi' : 'English',
                      style: const TextStyle(
                        color: Color(0xFF667EEA),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    if (isListening.value)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Listening...',
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Input row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: textController,
                        enabled: !isLoading.value,
                        decoration: InputDecoration(
                          hintText: currentLanguage.value == 'hi_IN' 
                              ? 'अपना संदेश टाइप करें...' 
                              : 'Type your message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        inputFormatters: [UppercaseTextFormatter()],
                        onSubmitted: handleUserMessage,
                      ),
                    ),
                    const SizedBox(width: 8),
                    
                    // Language switch button
                    IconButton(
                      onPressed: isLoading.value ? null : switchLanguage,
                      icon: Icon(
                        Icons.translate,
                        color: isLoading.value ? Colors.grey : const Color(0xFF667EEA),
                      ),
                      tooltip: 'Switch Language',
                    ),
                    
                    // Voice input button
                    IconButton(
                      onPressed: isLoading.value ? null : toggleVoiceInput,
                      icon: Icon(
                        isListening.value ? Icons.mic : Icons.mic_none,
                        color: isListening.value 
                            ? Colors.red 
                            : (isLoading.value ? Colors.grey : const Color(0xFF667EEA)),
                      ),
                      tooltip: isListening.value ? 'Stop Listening' : 'Start Voice Input',
                    ),
                    
                    // Send button
                    IconButton(
                      onPressed: isLoading.value
                          ? null
                          : () => handleUserMessage(textController.text),
                      icon: Icon(
                        Icons.send,
                        color: isLoading.value ? Colors.grey : const Color(0xFF667EEA),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Voice Task Creation Button
          FloatingActionButton.extended(
            onPressed: () async {
              try {
                await shardulService.startVoiceTaskCreation();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Voice task creation failed: $e')),
                );
              }
            },
            backgroundColor: shardulService.isListening ? Colors.red : const Color(0xFF667EEA),
            icon: Icon(
              shardulService.isListening ? Icons.stop : Icons.mic,
              color: Colors.white,
            ),
            label: Text(
              shardulService.isListening ? 'Stop Voice Task' : 'Voice Task',
              style: const TextStyle(color: Colors.white),
            ),
            tooltip: 'Create tasks using voice commands',
          ),
          const SizedBox(height: 16),
          // Cancel Voice Task Button (only show when listening)
          if (shardulService.isListening)
            FloatingActionButton(
              onPressed: () async {
                await shardulService.cancelVoiceTaskCreation();
              },
              backgroundColor: Colors.grey[600],
              child: const Icon(Icons.close, color: Colors.white),
              tooltip: 'Cancel Voice Task Creation',
            ),
        ],
      ),
    );
  }
}

