import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/shardul_models.dart';
import '../services/shardul_service.dart';
import '../services/shardul_api_service.dart';
import 'shardul_chat_message.dart';
import 'shardul_client_dropdown.dart';
import 'shardul_form_field.dart' as shardul_widget;
import 'shardul_form_view.dart';
import '../../../shared/uppercase_text_formatter.dart';
import '../../../services/voice_service.dart';

/// Modal bottom sheet for Consult With Shardul chat interface
class ShardulChatModal extends HookConsumerWidget {
  const ShardulChatModal({super.key});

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
    
    // For auto-send functionality
    final shouldAutoSend = useState(false);
    
    // For conversational task creation
    final currentFieldIndex = useState(0);
    final isConversationalMode = useState(false);
    
    // Text-to-speech
    final flutterTts = FlutterTts();
    final isSpeaking = useState(false);

    final shardulService = ShardulService();
    final shardulApiService = ShardulApiService();

    // Initialize TTS
    useEffect(() {
      Future<void> initTts() async {
        await flutterTts.setLanguage("en-IN");
        await flutterTts.setSpeechRate(1.8);   // MUCH faster speech (almost 2x speed)
        await flutterTts.setVolume(1.0);
        await flutterTts.setPitch(0.8);  // Lower pitch for male voice
        
        flutterTts.setStartHandler(() {
          isSpeaking.value = true;
        });
        
        flutterTts.setCompletionHandler(() {
          isSpeaking.value = false;
        });
        
        flutterTts.setErrorHandler((msg) {
          isSpeaking.value = false;
          print('TTS Error: $msg');
        });
      }
      
      initTts();
      return null;
    }, []);

    // Initialize with welcome message
    useEffect(() {
      if (messages.value.isEmpty) {
        // Use English welcome message by default, but can be changed based on user preference
        messages.value = [
          shardulService.createMessage(
            shardulService.getWelcomeMessage(language: 'en'),
            MessageSender.shardul,
          ),
        ];
      }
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
          print('📝 Voice transcript: $text');
          // Auto-detect language from text
          final detectedLang = voiceService.detectLanguageFromText(text);
          if (detectedLang != currentLanguage.value) {
            currentLanguage.value = detectedLang;
          }
        }
      });

      final listeningSubscription = voiceService.listeningStream.listen((listening) {
        final wasListening = isListening.value;
        isListening.value = listening;
        
        print('🎤 Listening state changed: $wasListening -> $listening');
        
        // Auto-send when voice stops listening AND there's text
        // Add delay to wait for final result to arrive
        if (wasListening && !listening && textController.text.isNotEmpty) {
          print('⏳ Voice stopped, waiting for final result...');
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (!isListening.value && textController.text.isNotEmpty) {
              print('✅ Triggering auto-send after delay: ${textController.text}');
              shouldAutoSend.value = true;
            }
          });
        }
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
      
      // Update welcome message if this is the first interaction
      if (messages.value.length == 1) {
        final languageCode = newLang == 'hi_IN' ? 'hi' : 'en';
        messages.value = [
          shardulService.createMessage(
            shardulService.getWelcomeMessage(language: languageCode),
            MessageSender.shardul,
          ),
        ];
      }
    }

    Future<void> speak(String text) async {
      if (text.isNotEmpty) {
        // Stop any ongoing speech
        if (isSpeaking.value) {
          await flutterTts.stop();
        }
        // Speak the new text
        await flutterTts.speak(text);
      }
    }

    String askForNextField() {
      final fields = formFields.value;
      if (currentFieldIndex.value < fields.length) {
        final field = fields[currentFieldIndex.value];
        final language = shardulService.detectLanguage(textController.text);
        
        if (language == 'hi') {
          switch (field.key) {
            case 'title':
              return 'Task का title क्या है?';
            case 'description':
              return 'Task का description क्या है?';
            case 'dueDate':
              return 'Due date क्या है?';
            case 'time':
              return 'Time क्या है?';
            case 'priority':
              return 'Priority क्या है? (Low, Normal, High, या Urgent)';
            default:
              return 'कृपया ${field.label} दर्ज करें:';
          }
        } else {
          switch (field.key) {
            case 'title':
              return 'What\'s the title?';
            case 'description':
              return 'What\'s the description?';
            case 'dueDate':
              return 'What\'s the due date?';
            case 'time':
              return 'What\'s the time?';
            case 'priority':
              return 'What\'s the priority? (Low, Normal, High, or Urgent)';
            default:
              return 'Please enter ${field.label}:';
          }
        }
      }
      return '';
    }

    void handleSendMessage(String text) async {
      if (text.trim().isEmpty) return;

      // Add user message
      final userMsg = shardulService.createMessage(text, MessageSender.user);
      messages.value = [...messages.value, userMsg];
      textController.clear();

      // Show loading
      isLoading.value = true;

      String shardulResponse = '';
      String currentStateStr = 'initial';
      
      // Convert conversation state to string for API
      switch (conversationState.value) {
        case ConversationState.initial:
          currentStateStr = 'initial';
          break;
        case ConversationState.intentDetected:
          currentStateStr = 'intent_detected';
          break;
        case ConversationState.selectingClient:
          currentStateStr = 'selecting_client';
          break;
        case ConversationState.fillingFields:
          currentStateStr = 'filling_fields';
          break;
        case ConversationState.confirming:
          currentStateStr = 'confirming';
          break;
        case ConversationState.completed:
          currentStateStr = 'completed';
          break;
      }

      // Prepare conversation history for API
      final conversationHistory = messages.value.map((msg) => {
        'sender': msg.sender == MessageSender.user ? 'user' : 'assistant',
        'text': msg.text,
      }).toList();

      // Fetch client names for accurate matching
      List<String> clientNames = [];
      try {
        final clients = await shardulService.fetchClients();
        clientNames = clients.map((c) => c.name).toList();
      } catch (e) {
        print('Error fetching clients: $e');
      }

      // Detect intent if not already detected
      String? intentName;
      if (conversationState.value == ConversationState.initial) {
        final detectedIntent = shardulService.detectIntent(text);
        intentName = detectedIntent.name;
        currentIntent.value = detectedIntent;
        print('🎯 Detected intent: $intentName from text: "$text"');
      } else {
        intentName = currentIntent.value.name;
        print('🎯 Using existing intent: $intentName');
      }

      // Call backend API for intelligent parameter extraction
      try {
        print('📤 Sending to backend: intent=$intentName, state=$currentStateStr');
        final apiResponse = await shardulApiService.sendMessage(
          query: text,
          intent: intentName,
          currentState: currentStateStr,
          formData: formData.value,
          conversationHistory: conversationHistory,
          clientNames: clientNames, // Pass client list for accurate matching
        );

        // Process API response
        shardulResponse = apiResponse.response;
        
        // Update form data with extracted data
        if (apiResponse.extractedData != null) {
          formData.value = {
            ...formData.value,
            ...apiResponse.extractedData!,
          };
        }

        // Update state based on API response
        switch (apiResponse.state) {
          case 'intent_detected':
            conversationState.value = ConversationState.intentDetected;
            // Detect intent and set it
            final intent = shardulService.detectIntent(text);
            currentIntent.value = intent;
            
            // Load form fields
            formFields.value = shardulService.getFormFields(intent);
            
            // For Touchpoints, EBU, NCA - enter conversational mode
            if (intent == ShardulIntent.touchpoint || 
                intent == ShardulIntent.ebu || 
                intent == ShardulIntent.nca) {
              isConversationalMode.value = true;
              conversationState.value = ConversationState.fillingFields;
              
              // Check if client was selected
              if (apiResponse.needsClientSelection == true) {
                conversationState.value = ConversationState.selectingClient;
              }
            }
            break;
            
          case 'filling_fields':
            conversationState.value = ConversationState.fillingFields;
            isConversationalMode.value = true;
            break;
            
          case 'confirming':
            conversationState.value = ConversationState.confirming;
            break;
            
          case 'completed':
            conversationState.value = ConversationState.completed;
            // Reset for next conversation
            Future.delayed(const Duration(seconds: 2), () {
              conversationState.value = ConversationState.initial;
              currentIntent.value = ShardulIntent.unknown;
              formFields.value = [];
              formData.value = {};
              isConversationalMode.value = false;
              currentFieldIndex.value = 0;
            });
            break;
            
          case 'error':
            shardulResponse = '⚠️ Error: ${apiResponse.debug ?? "Unknown error"}';
            break;
        }
      } catch (e) {
        print('Error calling Shardul API: $e');
        shardulResponse = 'Sorry, I encountered an error. Please try again.';
      }

      // Fallback: Process based on current state (local logic)
      if (shardulResponse.isEmpty) {
        if (conversationState.value == ConversationState.initial) {
          // Detect intent and language
          final intent = shardulService.detectIntent(text);
          final language = shardulService.detectLanguage(text);
          currentIntent.value = intent;

          if (intent != ShardulIntent.unknown) {
            // For Touchpoints, EBU, NCA - try to extract parameters
            if (intent == ShardulIntent.touchpoint || 
                intent == ShardulIntent.ebu || 
                intent == ShardulIntent.nca) {
              // Extract client name
              String? extractedClientName;
              try {
                extractedClientName = await shardulService.extractClientName(text);
              } catch (e) {
                print('Error extracting client name: $e');
                extractedClientName = null;
              }
              
              // Load form fields
              formFields.value = shardulService.getFormFields(intent);
              
              // Enter conversational mode
              isConversationalMode.value = true;
              currentFieldIndex.value = 0;
              conversationState.value = ConversationState.fillingFields;
              
              if (extractedClientName != null) {
                formData.value = {
                  ...formData.value,
                  'clientName': extractedClientName,
                };
                shardulResponse = language == 'hi' 
                    ? "महान! मैंने ${extractedClientName} पाया। कृपया और जानकारी दें।"
                    : "Great! I found ${extractedClientName}. Please provide more details.";
              } else {
                shardulResponse = language == 'hi' 
                    ? "बहुत बढ़िया! कृपया client का नाम बताएं।"
                    : "Perfect! Please tell me the client name.";
              }
            } else {
              shardulResponse = shardulService.getIntentConfirmationMessage(intent, language: language);
              conversationState.value = ConversationState.intentDetected;
            }
          } else {
            shardulResponse = shardulService.getUnknownIntentMessage(language: language);
          }
        }
        
        if (conversationState.value == ConversationState.fillingFields) {
          // Handle conversational mode for tasks (voice-only)
          if (isConversationalMode.value && currentIntent.value == ShardulIntent.task) {
          final fields = formFields.value;
          
          if (currentFieldIndex.value < fields.length) {
            final field = fields[currentFieldIndex.value];
            
            print('Storing field ${field.key} with value: $text');
            
            // Store the answer
            formData.value = {
              ...formData.value,
              field.key: text,
            };
            
            // Move to next field
            currentFieldIndex.value++;
            
            print('Moving to next field, index: ${currentFieldIndex.value}, total fields: ${fields.length}');
            
            // Check if there are more fields to ask
            if (currentFieldIndex.value < fields.length) {
              // Ask for next field
              shardulResponse = askForNextField();
            } else {
              // All fields collected, create the task
              print('All fields collected, creating task...');
              final taskData = TaskFormData(
                title: formData.value['title'] ?? '',
                description: formData.value['description'] ?? '',
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                time: formData.value['time'] ?? '',
                priority: formData.value['priority'] ?? 'Normal',
              );
              
              final success = await shardulService.createTask(taskData, 'current_user');
              
              if (success) {
                final language = shardulService.detectLanguage(text);
                shardulResponse = language == 'hi' 
                    ? "Task सफलतापूर्वक बनाया गया! 🎉"
                    : "Task created successfully! 🎉";
                
                // Reset for next conversation
                conversationState.value = ConversationState.initial;
                currentIntent.value = ShardulIntent.unknown;
                formFields.value = [];
                formData.value = {};
                isConversationalMode.value = false;
                currentFieldIndex.value = 0;
              } else {
                shardulResponse = "Oops! There was an error creating the task. Please try again.";
              }
            }
          }
        } else {
          // Not in conversational mode - show default message
          shardulResponse = "Please use the form below to fill in the details.";
        }
      }
      
      if (conversationState.value == ConversationState.confirming) {
        // Handle confirmation
        final confirmed = text.toLowerCase().contains('yes') ||
            text.toLowerCase().contains('confirm') ||
            text.toLowerCase().contains('create');

        if (confirmed) {
          // Actually create the record based on intent
          bool success = false;
          final clientName = formData.value['clientName'] ?? 'the client';
          
          switch (currentIntent.value) {
            case ShardulIntent.task:
              final taskData = TaskFormData(
                title: formData.value['title'],
                description: formData.value['description'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                time: formData.value['time'],
                priority: formData.value['priority'],
              );
              success = await shardulService.createTask(taskData, 'current_user');
              break;
            
            case ShardulIntent.nca:
              final ncaData = NcaFormData(
                prospectName: formData.value['prospectName'],
                contact: formData.value['contact'],
                ageGroup: formData.value['ageGroup'],
                gender: formData.value['gender'],
                maritalStatus: formData.value['maritalStatus'],
                occupation: formData.value['occupation'],
                incomeGroup: formData.value['incomeGroup'],
                area: formData.value['area'],
                source: formData.value['source'],
                sourceDescription: formData.value['sourceDescription'],
                taskMedium: formData.value['taskMedium'],
                taskDescription: formData.value['taskDescription'],
                toolsUsed: formData.value['toolsUsed'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                remark: formData.value['remark'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createNca(ncaData, 'current_user');
              break;
            
            case ShardulIntent.ebu:
              final ebuData = EbuFormData(
                clientId: formData.value['clientId'],
                clientName: formData.value['clientName'],
                amount: double.tryParse(formData.value['amount']?.toString() ?? '0'),
                process: formData.value['process'],
                taskType: formData.value['taskType'],
                taskMedium: formData.value['taskMedium'],
                taskSubType: formData.value['taskSubType'],
                taskDescription: formData.value['taskDescription'],
                product: formData.value['product'],
                toolsUsed: formData.value['toolsUsed'],
                remark: formData.value['remark'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                closingDate: formData.value['closingDate'] is DateTime 
                    ? formData.value['closingDate'] 
                    : DateTime.tryParse(formData.value['closingDate']?.toString() ?? ''),
                businessOpportunityOpened: formData.value['businessOpportunityOpened'] == true,
                businessOpportunityType: formData.value['businessOpportunityType'],
                status: formData.value['status'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createEbu(ebuData, 'current_user');
              break;
            
            case ShardulIntent.touchpoint:
              final touchpointData = TouchpointFormData(
                clientId: formData.value['clientId'],
                clientName: formData.value['clientName'],
                title: formData.value['title'],
                type: formData.value['type'],
                date: formData.value['date'] is DateTime 
                    ? formData.value['date'] 
                    : DateTime.tryParse(formData.value['date']?.toString() ?? ''),
                status: formData.value['status'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createTouchpoint(touchpointData, 'current_user');
              break;
            
            default:
              success = false;
          }
          
          if (success) {
            // Detect language for completion message
            final language = shardulService.detectLanguage(text);
            shardulResponse = shardulService.getCompletionMessage(
              currentIntent.value, 
              selectedClient.value?.name ?? 'Unknown', 
              language: language
            );
            conversationState.value = ConversationState.completed;
            
            // Reset for next conversation
            Future.delayed(const Duration(seconds: 2), () {
              conversationState.value = ConversationState.initial;
              currentIntent.value = ShardulIntent.unknown;
              formFields.value = [];
              formData.value = {};
            });
          } else {
            shardulResponse = "Oops! There was an error creating the record. Would you like to try again?";
          }
        } else {
          shardulResponse = 'No problem! What would you like to change?';
          conversationState.value = ConversationState.fillingFields;
        }
      }
      } // End of fallback block

      // Add Shardul response
      await Future.delayed(const Duration(milliseconds: 500));
      final shardulMsg = shardulService.createMessage(shardulResponse, MessageSender.shardul);
      messages.value = [...messages.value, shardulMsg];

      // Speak the response in conversational mode
      if (isConversationalMode.value) {
        speak(shardulResponse);
      }

      isLoading.value = false;
    }

    // Auto-send effect - placed after handleSendMessage is declared
    useEffect(() {
      if (shouldAutoSend.value && textController.text.isNotEmpty) {
        print('Auto-send effect triggered, sending: ${textController.text}');
        final textToSend = textController.text;
        // Clear the text controller BEFORE sending
        textController.clear();
        Future.delayed(const Duration(milliseconds: 300), () {
          handleSendMessage(textToSend);
          shouldAutoSend.value = false;
        });
      }
      return null;
    }, [shouldAutoSend.value, textController.text]);

    void handleClientSelected(ShardulClient client) {
      print('DEBUG MODAL: Client selected: ${client.name} (${client.id})');
      selectedClient.value = client;
      
      // Update form data properly
      final updatedFormData = Map<String, dynamic>.from(formData.value);
      updatedFormData['clientId'] = client.id;
      updatedFormData['clientName'] = client.name;
      formData.value = updatedFormData;
      
      print('DEBUG MODAL: Form data after client selection: $formData.value');

      // Mark client field as filled
      formFields.value = formFields.value.map((ShardulFormField f) {
        if (f.key == 'clientName') {
          return f.copyWith(filled: true, value: client.name);
        }
        return f;
      }).toList();

      // Move to filling remaining fields - show form view
      conversationState.value = ConversationState.fillingFields;
      print('DEBUG MODAL: State changed to: ${conversationState.value}');

      final shardulMsg = shardulService.createMessage(
        "Perfect! I've selected ${client.name}. Please fill in the details below:",
        MessageSender.shardul,
      );
      messages.value = [...messages.value, shardulMsg];
      
      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }

    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    return Container(
      height: size.height * 0.85,
      padding: EdgeInsets.only(bottom: padding.bottom),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.smart_toy_rounded,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consult With Shardul',
                        style: TextStyle(
                          color: colorScheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Always here to help',
                        style: TextStyle(
                          color: colorScheme.onPrimary.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: colorScheme.onPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Messages Area
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.value.length,
              itemBuilder: (context, index) {
                return ShardulChatMessage(message: messages.value[index]);
              },
            ),
          ),

          // Client Dropdown (if in selecting state)
          if (conversationState.value == ConversationState.selectingClient)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ShardulClientDropdown(
                onClientSelected: handleClientSelected,
              ),
            ),

          // Form view (show when filling fields AND NOT in conversational mode)
          if (conversationState.value == ConversationState.fillingFields && !isConversationalMode.value)
            ShardulFormView(
              formFields: formFields.value,
              formData: formData.value,
              intent: currentIntent.value,
              onFieldChanged: (key, value) {
                formData.value = {...formData.value, key: value};
              },
              onSubmit: () {
                Navigator.of(context).pop(); // Close modal for now
              },
              onCancel: () {
                conversationState.value = ConversationState.initial;
                currentIntent.value = ShardulIntent.unknown;
                selectedClient.value = null;
                formFields.value = [];
                formData.value = {};
              },
            ),

          // Loading Indicator
          if (isLoading.value)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Shardul is thinking...',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

          // Input Area - hide when form is showing (but not in conversational mode)
          if (conversationState.value != ConversationState.fillingFields || isConversationalMode.value)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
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
                        color: Colors.blue[600],
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        currentLanguage.value == 'hi_IN' ? 'Hindi' : 'English',
                        style: TextStyle(
                          color: Colors.blue[600],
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
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: handleSendMessage,
                          textInputAction: TextInputAction.send,
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // Language switch button
                      IconButton(
                        onPressed: isLoading.value ? null : switchLanguage,
                        icon: Icon(
                          Icons.translate,
                          color: isLoading.value ? Colors.grey : Colors.blue[600],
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
                              : (isLoading.value ? Colors.grey : Colors.blue[600]),
                        ),
                        tooltip: isListening.value ? 'Stop Listening' : 'Start Voice Input',
                      ),
                      
                      // Send button
                      FloatingActionButton(
                        onPressed: () => handleSendMessage(textController.text),
                        mini: true,
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/shardul_models.dart';
import '../services/shardul_service.dart';
import '../services/shardul_api_service.dart';
import 'shardul_chat_message.dart';
import 'shardul_client_dropdown.dart';
import 'shardul_form_field.dart' as shardul_widget;
import 'shardul_form_view.dart';
import '../../../shared/uppercase_text_formatter.dart';
import '../../../services/voice_service.dart';

/// Modal bottom sheet for Consult With Shardul chat interface
class ShardulChatModal extends HookConsumerWidget {
  const ShardulChatModal({super.key});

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
    
    // For auto-send functionality
    final shouldAutoSend = useState(false);
    
    // For conversational task creation
    final currentFieldIndex = useState(0);
    final isConversationalMode = useState(false);
    
    // Text-to-speech
    final flutterTts = FlutterTts();
    final isSpeaking = useState(false);

    final shardulService = ShardulService();
    final shardulApiService = ShardulApiService();

    // Initialize TTS
    useEffect(() {
      Future<void> initTts() async {
        await flutterTts.setLanguage("en-IN");
        await flutterTts.setSpeechRate(1.8);   // MUCH faster speech (almost 2x speed)
        await flutterTts.setVolume(1.0);
        await flutterTts.setPitch(0.8);  // Lower pitch for male voice
        
        flutterTts.setStartHandler(() {
          isSpeaking.value = true;
        });
        
        flutterTts.setCompletionHandler(() {
          isSpeaking.value = false;
        });
        
        flutterTts.setErrorHandler((msg) {
          isSpeaking.value = false;
          print('TTS Error: $msg');
        });
      }
      
      initTts();
      return null;
    }, []);

    // Initialize with welcome message
    useEffect(() {
      if (messages.value.isEmpty) {
        // Use English welcome message by default, but can be changed based on user preference
        messages.value = [
          shardulService.createMessage(
            shardulService.getWelcomeMessage(language: 'en'),
            MessageSender.shardul,
          ),
        ];
      }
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
          print('📝 Voice transcript: $text');
          // Auto-detect language from text
          final detectedLang = voiceService.detectLanguageFromText(text);
          if (detectedLang != currentLanguage.value) {
            currentLanguage.value = detectedLang;
          }
        }
      });

      final listeningSubscription = voiceService.listeningStream.listen((listening) {
        final wasListening = isListening.value;
        isListening.value = listening;
        
        print('🎤 Listening state changed: $wasListening -> $listening');
        
        // Auto-send when voice stops listening AND there's text
        // Add delay to wait for final result to arrive
        if (wasListening && !listening && textController.text.isNotEmpty) {
          print('⏳ Voice stopped, waiting for final result...');
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (!isListening.value && textController.text.isNotEmpty) {
              print('✅ Triggering auto-send after delay: ${textController.text}');
              shouldAutoSend.value = true;
            }
          });
        }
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
      
      // Update welcome message if this is the first interaction
      if (messages.value.length == 1) {
        final languageCode = newLang == 'hi_IN' ? 'hi' : 'en';
        messages.value = [
          shardulService.createMessage(
            shardulService.getWelcomeMessage(language: languageCode),
            MessageSender.shardul,
          ),
        ];
      }
    }

    Future<void> speak(String text) async {
      if (text.isNotEmpty) {
        // Stop any ongoing speech
        if (isSpeaking.value) {
          await flutterTts.stop();
        }
        // Speak the new text
        await flutterTts.speak(text);
      }
    }

    String askForNextField() {
      final fields = formFields.value;
      if (currentFieldIndex.value < fields.length) {
        final field = fields[currentFieldIndex.value];
        final language = shardulService.detectLanguage(textController.text);
        
        if (language == 'hi') {
          switch (field.key) {
            case 'title':
              return 'Task का title क्या है?';
            case 'description':
              return 'Task का description क्या है?';
            case 'dueDate':
              return 'Due date क्या है?';
            case 'time':
              return 'Time क्या है?';
            case 'priority':
              return 'Priority क्या है? (Low, Normal, High, या Urgent)';
            default:
              return 'कृपया ${field.label} दर्ज करें:';
          }
        } else {
          switch (field.key) {
            case 'title':
              return 'What\'s the title?';
            case 'description':
              return 'What\'s the description?';
            case 'dueDate':
              return 'What\'s the due date?';
            case 'time':
              return 'What\'s the time?';
            case 'priority':
              return 'What\'s the priority? (Low, Normal, High, or Urgent)';
            default:
              return 'Please enter ${field.label}:';
          }
        }
      }
      return '';
    }

    void handleSendMessage(String text) async {
      if (text.trim().isEmpty) return;

      // Add user message
      final userMsg = shardulService.createMessage(text, MessageSender.user);
      messages.value = [...messages.value, userMsg];
      textController.clear();

      // Show loading
      isLoading.value = true;

      String shardulResponse = '';
      String currentStateStr = 'initial';
      
      // Convert conversation state to string for API
      switch (conversationState.value) {
        case ConversationState.initial:
          currentStateStr = 'initial';
          break;
        case ConversationState.intentDetected:
          currentStateStr = 'intent_detected';
          break;
        case ConversationState.selectingClient:
          currentStateStr = 'selecting_client';
          break;
        case ConversationState.fillingFields:
          currentStateStr = 'filling_fields';
          break;
        case ConversationState.confirming:
          currentStateStr = 'confirming';
          break;
        case ConversationState.completed:
          currentStateStr = 'completed';
          break;
      }

      // Prepare conversation history for API
      final conversationHistory = messages.value.map((msg) => {
        'sender': msg.sender == MessageSender.user ? 'user' : 'assistant',
        'text': msg.text,
      }).toList();

      // Fetch client names for accurate matching
      List<String> clientNames = [];
      try {
        final clients = await shardulService.fetchClients();
        clientNames = clients.map((c) => c.name).toList();
      } catch (e) {
        print('Error fetching clients: $e');
      }

      // Detect intent if not already detected
      String? intentName;
      if (conversationState.value == ConversationState.initial) {
        final detectedIntent = shardulService.detectIntent(text);
        intentName = detectedIntent.name;
        currentIntent.value = detectedIntent;
        print('🎯 Detected intent: $intentName from text: "$text"');
      } else {
        intentName = currentIntent.value.name;
        print('🎯 Using existing intent: $intentName');
      }

      // Call backend API for intelligent parameter extraction
      try {
        print('📤 Sending to backend: intent=$intentName, state=$currentStateStr');
        final apiResponse = await shardulApiService.sendMessage(
          query: text,
          intent: intentName,
          currentState: currentStateStr,
          formData: formData.value,
          conversationHistory: conversationHistory,
          clientNames: clientNames, // Pass client list for accurate matching
        );

        // Process API response
        shardulResponse = apiResponse.response;
        
        // Update form data with extracted data
        if (apiResponse.extractedData != null) {
          formData.value = {
            ...formData.value,
            ...apiResponse.extractedData!,
          };
        }

        // Update state based on API response
        switch (apiResponse.state) {
          case 'intent_detected':
            conversationState.value = ConversationState.intentDetected;
            // Detect intent and set it
            final intent = shardulService.detectIntent(text);
            currentIntent.value = intent;
            
            // Load form fields
            formFields.value = shardulService.getFormFields(intent);
            
            // For Touchpoints, EBU, NCA - enter conversational mode
            if (intent == ShardulIntent.touchpoint || 
                intent == ShardulIntent.ebu || 
                intent == ShardulIntent.nca) {
              isConversationalMode.value = true;
              conversationState.value = ConversationState.fillingFields;
              
              // Check if client was selected
              if (apiResponse.needsClientSelection == true) {
                conversationState.value = ConversationState.selectingClient;
              }
            }
            break;
            
          case 'filling_fields':
            conversationState.value = ConversationState.fillingFields;
            isConversationalMode.value = true;
            break;
            
          case 'confirming':
            conversationState.value = ConversationState.confirming;
            break;
            
          case 'completed':
            conversationState.value = ConversationState.completed;
            // Reset for next conversation
            Future.delayed(const Duration(seconds: 2), () {
              conversationState.value = ConversationState.initial;
              currentIntent.value = ShardulIntent.unknown;
              formFields.value = [];
              formData.value = {};
              isConversationalMode.value = false;
              currentFieldIndex.value = 0;
            });
            break;
            
          case 'error':
            shardulResponse = '⚠️ Error: ${apiResponse.debug ?? "Unknown error"}';
            break;
        }
      } catch (e) {
        print('Error calling Shardul API: $e');
        shardulResponse = 'Sorry, I encountered an error. Please try again.';
      }

      // Fallback: Process based on current state (local logic)
      if (shardulResponse.isEmpty) {
        if (conversationState.value == ConversationState.initial) {
          // Detect intent and language
          final intent = shardulService.detectIntent(text);
          final language = shardulService.detectLanguage(text);
          currentIntent.value = intent;

          if (intent != ShardulIntent.unknown) {
            // For Touchpoints, EBU, NCA - try to extract parameters
            if (intent == ShardulIntent.touchpoint || 
                intent == ShardulIntent.ebu || 
                intent == ShardulIntent.nca) {
              // Extract client name
              String? extractedClientName;
              try {
                extractedClientName = await shardulService.extractClientName(text);
              } catch (e) {
                print('Error extracting client name: $e');
                extractedClientName = null;
              }
              
              // Load form fields
              formFields.value = shardulService.getFormFields(intent);
              
              // Enter conversational mode
              isConversationalMode.value = true;
              currentFieldIndex.value = 0;
              conversationState.value = ConversationState.fillingFields;
              
              if (extractedClientName != null) {
                formData.value = {
                  ...formData.value,
                  'clientName': extractedClientName,
                };
                shardulResponse = language == 'hi' 
                    ? "महान! मैंने ${extractedClientName} पाया। कृपया और जानकारी दें।"
                    : "Great! I found ${extractedClientName}. Please provide more details.";
              } else {
                shardulResponse = language == 'hi' 
                    ? "बहुत बढ़िया! कृपया client का नाम बताएं।"
                    : "Perfect! Please tell me the client name.";
              }
            } else {
              shardulResponse = shardulService.getIntentConfirmationMessage(intent, language: language);
              conversationState.value = ConversationState.intentDetected;
            }
          } else {
            shardulResponse = shardulService.getUnknownIntentMessage(language: language);
          }
        }
        
        if (conversationState.value == ConversationState.fillingFields) {
          // Handle conversational mode for tasks (voice-only)
          if (isConversationalMode.value && currentIntent.value == ShardulIntent.task) {
          final fields = formFields.value;
          
          if (currentFieldIndex.value < fields.length) {
            final field = fields[currentFieldIndex.value];
            
            print('Storing field ${field.key} with value: $text');
            
            // Store the answer
            formData.value = {
              ...formData.value,
              field.key: text,
            };
            
            // Move to next field
            currentFieldIndex.value++;
            
            print('Moving to next field, index: ${currentFieldIndex.value}, total fields: ${fields.length}');
            
            // Check if there are more fields to ask
            if (currentFieldIndex.value < fields.length) {
              // Ask for next field
              shardulResponse = askForNextField();
            } else {
              // All fields collected, create the task
              print('All fields collected, creating task...');
              final taskData = TaskFormData(
                title: formData.value['title'] ?? '',
                description: formData.value['description'] ?? '',
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                time: formData.value['time'] ?? '',
                priority: formData.value['priority'] ?? 'Normal',
              );
              
              final success = await shardulService.createTask(taskData, 'current_user');
              
              if (success) {
                final language = shardulService.detectLanguage(text);
                shardulResponse = language == 'hi' 
                    ? "Task सफलतापूर्वक बनाया गया! 🎉"
                    : "Task created successfully! 🎉";
                
                // Reset for next conversation
                conversationState.value = ConversationState.initial;
                currentIntent.value = ShardulIntent.unknown;
                formFields.value = [];
                formData.value = {};
                isConversationalMode.value = false;
                currentFieldIndex.value = 0;
              } else {
                shardulResponse = "Oops! There was an error creating the task. Please try again.";
              }
            }
          }
        } else {
          // Not in conversational mode - show default message
          shardulResponse = "Please use the form below to fill in the details.";
        }
      }
      
      if (conversationState.value == ConversationState.confirming) {
        // Handle confirmation
        final confirmed = text.toLowerCase().contains('yes') ||
            text.toLowerCase().contains('confirm') ||
            text.toLowerCase().contains('create');

        if (confirmed) {
          // Actually create the record based on intent
          bool success = false;
          final clientName = formData.value['clientName'] ?? 'the client';
          
          switch (currentIntent.value) {
            case ShardulIntent.task:
              final taskData = TaskFormData(
                title: formData.value['title'],
                description: formData.value['description'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                time: formData.value['time'],
                priority: formData.value['priority'],
              );
              success = await shardulService.createTask(taskData, 'current_user');
              break;
            
            case ShardulIntent.nca:
              final ncaData = NcaFormData(
                prospectName: formData.value['prospectName'],
                contact: formData.value['contact'],
                ageGroup: formData.value['ageGroup'],
                gender: formData.value['gender'],
                maritalStatus: formData.value['maritalStatus'],
                occupation: formData.value['occupation'],
                incomeGroup: formData.value['incomeGroup'],
                area: formData.value['area'],
                source: formData.value['source'],
                sourceDescription: formData.value['sourceDescription'],
                taskMedium: formData.value['taskMedium'],
                taskDescription: formData.value['taskDescription'],
                toolsUsed: formData.value['toolsUsed'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                remark: formData.value['remark'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createNca(ncaData, 'current_user');
              break;
            
            case ShardulIntent.ebu:
              final ebuData = EbuFormData(
                clientId: formData.value['clientId'],
                clientName: formData.value['clientName'],
                amount: double.tryParse(formData.value['amount']?.toString() ?? '0'),
                process: formData.value['process'],
                taskType: formData.value['taskType'],
                taskMedium: formData.value['taskMedium'],
                taskSubType: formData.value['taskSubType'],
                taskDescription: formData.value['taskDescription'],
                product: formData.value['product'],
                toolsUsed: formData.value['toolsUsed'],
                remark: formData.value['remark'],
                dueDate: formData.value['dueDate'] is DateTime 
                    ? formData.value['dueDate'] 
                    : DateTime.tryParse(formData.value['dueDate']?.toString() ?? ''),
                closingDate: formData.value['closingDate'] is DateTime 
                    ? formData.value['closingDate'] 
                    : DateTime.tryParse(formData.value['closingDate']?.toString() ?? ''),
                businessOpportunityOpened: formData.value['businessOpportunityOpened'] == true,
                businessOpportunityType: formData.value['businessOpportunityType'],
                status: formData.value['status'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createEbu(ebuData, 'current_user');
              break;
            
            case ShardulIntent.touchpoint:
              final touchpointData = TouchpointFormData(
                clientId: formData.value['clientId'],
                clientName: formData.value['clientName'],
                title: formData.value['title'],
                type: formData.value['type'],
                date: formData.value['date'] is DateTime 
                    ? formData.value['date'] 
                    : DateTime.tryParse(formData.value['date']?.toString() ?? ''),
                status: formData.value['status'],
                notes: formData.value['notes'],
              );
              success = await shardulService.createTouchpoint(touchpointData, 'current_user');
              break;
            
            default:
              success = false;
          }
          
          if (success) {
            // Detect language for completion message
            final language = shardulService.detectLanguage(text);
            shardulResponse = shardulService.getCompletionMessage(
              currentIntent.value, 
              selectedClient.value?.name ?? 'Unknown', 
              language: language
            );
            conversationState.value = ConversationState.completed;
            
            // Reset for next conversation
            Future.delayed(const Duration(seconds: 2), () {
              conversationState.value = ConversationState.initial;
              currentIntent.value = ShardulIntent.unknown;
              formFields.value = [];
              formData.value = {};
            });
          } else {
            shardulResponse = "Oops! There was an error creating the record. Would you like to try again?";
          }
        } else {
          shardulResponse = 'No problem! What would you like to change?';
          conversationState.value = ConversationState.fillingFields;
        }
      }
      } // End of fallback block

      // Add Shardul response
      await Future.delayed(const Duration(milliseconds: 500));
      final shardulMsg = shardulService.createMessage(shardulResponse, MessageSender.shardul);
      messages.value = [...messages.value, shardulMsg];

      // Speak the response in conversational mode
      if (isConversationalMode.value) {
        speak(shardulResponse);
      }

      isLoading.value = false;
    }

    // Auto-send effect - placed after handleSendMessage is declared
    useEffect(() {
      if (shouldAutoSend.value && textController.text.isNotEmpty) {
        print('Auto-send effect triggered, sending: ${textController.text}');
        final textToSend = textController.text;
        // Clear the text controller BEFORE sending
        textController.clear();
        Future.delayed(const Duration(milliseconds: 300), () {
          handleSendMessage(textToSend);
          shouldAutoSend.value = false;
        });
      }
      return null;
    }, [shouldAutoSend.value, textController.text]);

    void handleClientSelected(ShardulClient client) {
      print('DEBUG MODAL: Client selected: ${client.name} (${client.id})');
      selectedClient.value = client;
      
      // Update form data properly
      final updatedFormData = Map<String, dynamic>.from(formData.value);
      updatedFormData['clientId'] = client.id;
      updatedFormData['clientName'] = client.name;
      formData.value = updatedFormData;
      
      print('DEBUG MODAL: Form data after client selection: $formData.value');

      // Mark client field as filled
      formFields.value = formFields.value.map((ShardulFormField f) {
        if (f.key == 'clientName') {
          return f.copyWith(filled: true, value: client.name);
        }
        return f;
      }).toList();

      // Move to filling remaining fields - show form view
      conversationState.value = ConversationState.fillingFields;
      print('DEBUG MODAL: State changed to: ${conversationState.value}');

      final shardulMsg = shardulService.createMessage(
        "Perfect! I've selected ${client.name}. Please fill in the details below:",
        MessageSender.shardul,
      );
      messages.value = [...messages.value, shardulMsg];
      
      // Scroll to bottom
      Future.delayed(const Duration(milliseconds: 100), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }

    final colorScheme = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;

    return Container(
      height: size.height * 0.85,
      padding: EdgeInsets.only(bottom: padding.bottom),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.smart_toy_rounded,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Consult With Shardul',
                        style: TextStyle(
                          color: colorScheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Always here to help',
                        style: TextStyle(
                          color: colorScheme.onPrimary.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: colorScheme.onPrimary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Messages Area
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.value.length,
              itemBuilder: (context, index) {
                return ShardulChatMessage(message: messages.value[index]);
              },
            ),
          ),

          // Client Dropdown (if in selecting state)
          if (conversationState.value == ConversationState.selectingClient)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ShardulClientDropdown(
                onClientSelected: handleClientSelected,
              ),
            ),

          // Form view (show when filling fields AND NOT in conversational mode)
          if (conversationState.value == ConversationState.fillingFields && !isConversationalMode.value)
            ShardulFormView(
              formFields: formFields.value,
              formData: formData.value,
              intent: currentIntent.value,
              onFieldChanged: (key, value) {
                formData.value = {...formData.value, key: value};
              },
              onSubmit: () {
                Navigator.of(context).pop(); // Close modal for now
              },
              onCancel: () {
                conversationState.value = ConversationState.initial;
                currentIntent.value = ShardulIntent.unknown;
                selectedClient.value = null;
                formFields.value = [];
                formData.value = {};
              },
            ),

          // Loading Indicator
          if (isLoading.value)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Shardul is thinking...',
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

          // Input Area - hide when form is showing (but not in conversational mode)
          if (conversationState.value != ConversationState.fillingFields || isConversationalMode.value)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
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
                        color: Colors.blue[600],
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        currentLanguage.value == 'hi_IN' ? 'Hindi' : 'English',
                        style: TextStyle(
                          color: Colors.blue[600],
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
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: handleSendMessage,
                          textInputAction: TextInputAction.send,
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      // Language switch button
                      IconButton(
                        onPressed: isLoading.value ? null : switchLanguage,
                        icon: Icon(
                          Icons.translate,
                          color: isLoading.value ? Colors.grey : Colors.blue[600],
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
                              : (isLoading.value ? Colors.grey : Colors.blue[600]),
                        ),
                        tooltip: isListening.value ? 'Stop Listening' : 'Start Voice Input',
                      ),
                      
                      // Send button
                      FloatingActionButton(
                        onPressed: () => handleSendMessage(textController.text),
                        mini: true,
                        child: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}




























