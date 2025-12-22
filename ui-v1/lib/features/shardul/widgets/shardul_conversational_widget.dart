import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:advisor_360/providers/shardul_provider.dart';
import 'package:advisor_360/data/models.dart';
import 'package:advisor_360/data/providers.dart';
import 'package:advisor_360/providers/campaigns_provider.dart';
import 'package:advisor_360/models/campaign_model.dart';
import 'package:advisor_360/models/shardul_intent.dart' as shardul_models;
import 'package:advisor_360/features/finly/models/finly_models.dart';
import 'package:intl/intl.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:advisor_360/services/windows_voice_service.dart';

/// Fully conversational Shardul AI Assistant Widget
/// Pure chat interface - no forms, just natural conversation
class ShardulConversationalWidget extends HookConsumerWidget {
  const ShardulConversationalWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scrollController = useScrollController();
    final textController = useTextEditingController();
    final conversationState = ref.watch(shardulProvider);
    
    // Language selection state
    final selectedLanguage = useState('en-IN'); // Default: English (Indian)
    
    // Voice integration - USING WHISPER STT!
    final voiceService = useMemoized(() => WindowsVoiceService(), []);
    final tts = useMemoized(() => FlutterTts(), []);
    final audioPlayer = useMemoized(() => AudioPlayer(), []);
    final isListening = useState(false);
    final isSpeaking = useState(false);
    
    // Stream subscription for voice transcript
    final transcriptSubscription = useRef<StreamSubscription<String>?>(null);
    
    // Initialize voice service
    useEffect(() {
      Future<void> init() async {
        await voiceService.initialize();
      }
      init();
      
      return () {
        transcriptSubscription.value?.cancel();
      };
    }, []);

    // Sync TTS engine with current language
    Future<void> syncTtsLanguage(String langCode) async {
      try {
        // Map language codes to TTS configuration
        Map<String, Map<String, dynamic>> languageConfig = {
          'en-IN': {
            'code': 'en-IN',
            'rate': 1.25,
            'pitch': 0.4,  // Lower pitch for male voice
          },
          'hi-IN': {
            'code': 'hi-IN',
            'rate': 1.1,
            'pitch': 0.1,  // Lower pitch for male voice
          },
          'mr-IN': {
            'code': 'mr-IN',
            'rate': 1.1,
            'pitch': 0.1,  // Lower pitch for male voice
          },
          'gu-IN': {
            'code': 'gu-IN',
            'rate': 1.1,
            'pitch': 0.1,  // Lower pitch for male voice
          },
        };
        
        final config = languageConfig[langCode] ?? languageConfig['en-IN']!;
        
        // Stop any current playback
        await tts.stop();
        
        // Wait for engine to settle
        await Future.delayed(const Duration(milliseconds: 200));
        
        // Set language and TTS parameters
        await tts.setLanguage(config['code'] as String);
        await tts.setSpeechRate(config['rate'] as double);
        await tts.setVolume(1.0);
        await tts.setPitch(config['pitch'] as double);
        
        // Try to set a male voice (Windows SAPI5)
        try {
          // On Windows, try to use David (male) voice
          await tts.setEngine('com.microsoft.speech.platform');
          debugPrint('✅ TTS engine synced for language: $langCode');
        } catch (e) {
          debugPrint('Could not set specific TTS engine: $e');
        }
      } catch (e) {
        debugPrint('Error syncing TTS language: $e');
      }
    }

    // Initialize TTS with selected language
    useEffect(() {
      Future<void> initTts() async {
        await syncTtsLanguage(selectedLanguage.value);
        
        tts.setStartHandler(() {
          isSpeaking.value = true;
        });
        
        tts.setCompletionHandler(() {
          isSpeaking.value = false;
        });
        
        tts.setErrorHandler((msg) {
          isSpeaking.value = false;
          debugPrint('TTS Error: $msg');
        });
      }
      
      initTts();
      return null;
    }, []);

    // Speak with language support (gTTS for Marathi & Gujarati)
    Future<void> _speakWithLanguage(String text, String langCode) async {
      try {
        // First, ensure TTS engine is synced to the correct language
        await syncTtsLanguage(langCode);
        
        isSpeaking.value = true;
        
        // Use gTTS backend for Marathi and Gujarati (free, no billing)
        if (langCode == 'mr-IN' || langCode == 'gu-IN') {
          final lang = langCode == 'mr-IN' ? 'mr' : 'gu';
          
          debugPrint('Using gTTS backend for $lang with text: ${text.substring(0, text.length > 50 ? 50 : text.length)}...');
          
          final response = await http.post(
            Uri.parse('http://localhost:8000/tts'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'text': text,
              'lang': lang,
            }),
          ).timeout(const Duration(seconds: 30));
          
          debugPrint('TTS response status: ${response.statusCode}');
          
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            debugPrint('Playing audio, bytes: ${response.bodyBytes.length}');
            // Save to temp file and play
            final bytes = response.bodyBytes;
            await audioPlayer.play(BytesSource(bytes));
            
            // Wait for playback to complete
            await audioPlayer.onPlayerComplete.first.timeout(const Duration(minutes: 2));
          } else {
            debugPrint('TTS backend error: ${response.statusCode}, body: ${response.body}');
            // Fallback to local TTS
            await tts.speak(text);
          }
        } else {
          // Use local FlutterTTS for English and Hindi
          await tts.speak(text);
        }
        
        isSpeaking.value = false;
      } catch (e) {
        debugPrint('Error in _speakWithLanguage: $e');
        // Fallback to local TTS
        try {
          await tts.speak(text);
        } catch (e2) {
          debugPrint('FlutterTTS also failed: $e2');
        }
        isSpeaking.value = false;
      }
    }

    // Speak Shardul's responses (but not the initial greeting)
    useEffect(() {
      if (conversationState.session.messages.length > 1) {
        final lastMessage = conversationState.session.messages.last;
        if (lastMessage.sender != MessageSender.user && !isSpeaking.value) {
          _speakWithLanguage(lastMessage.text, selectedLanguage.value);
        }
      }
      return null;
    }, [conversationState.session.messages.length]);

    // Auto-scroll to bottom when new messages arrive
    useEffect(() {
      if (conversationState.session.messages.isNotEmpty) {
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
    }, [conversationState.session.messages.length]);

    // Voice input handler - USING WHISPER!
    Future<void> toggleVoiceInput() async {
      debugPrint('🎤🎤🎤 toggleVoiceInput called, current state: isListening=${isListening.value}');
      
      if (isListening.value) {
        // Stop recording and get transcript
        isListening.value = false;
        debugPrint('🎤 Stopping Shardul voice recording...');
        
        // Show processing indicator
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                SizedBox(width: 12),
                Text('Processing voice...'),
              ],
            ),
            duration: Duration(seconds: 3),
          ),
        );
        
        try {
          final transcript = await voiceService.stopRecording();
          debugPrint('✅ Got transcript: "$transcript"');
          
          // Clear the snackbar
          ScaffoldMessenger.of(context).clearSnackBars();
          
          if (transcript.isNotEmpty) {
            // Put text in the input field and auto-send
            textController.text = transcript;
            
            // Auto-send the transcribed message
            ref.read(shardulProvider.notifier).sendMessage(
              transcript,
              language: selectedLanguage.value,
            );
            textController.clear();
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✅ Sent: "${transcript.length > 50 ? transcript.substring(0, 50) + '...' : transcript}"'),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 2),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⚠️ No speech detected. Please try again.'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        } catch (e) {
          debugPrint('❌ Error stopping recording: $e');
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
        
        // Cancel subscription
        transcriptSubscription.value?.cancel();
        transcriptSubscription.value = null;
      } else {
        // Request microphone permission
        debugPrint('🎤 Requesting microphone permission...');
        final status = await Permission.microphone.request();
        debugPrint('🎤 Microphone permission status: $status');
        
        if (!status.isGranted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('⚠️ Microphone permission required. Please enable it in settings.'),
              backgroundColor: Colors.orange,
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () => openAppSettings(),
              ),
            ),
          );
          return;
        }

        // Initialize voice service if needed
        if (!voiceService.isInitialized) {
          debugPrint('🎤 Initializing voice service...');
          final initialized = await voiceService.initialize();
          if (!initialized) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Failed to initialize microphone. Make sure backend is running.'),
                backgroundColor: Colors.red,
              ),
            );
            return;
          }
        }

        // Start recording with Whisper
        isListening.value = true;
        debugPrint('🎤 Starting Shardul voice recording...');
        
        // Show recording indicator
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.mic, color: Colors.white),
                SizedBox(width: 12),
                Text('🔴 Recording... Tap mic again to stop'),
              ],
            ),
            backgroundColor: Colors.red,
            duration: Duration(minutes: 5), // Long duration, will be cleared manually
          ),
        );
        
        try {
          await voiceService.startRecording(enableAutoStop: false);
          debugPrint('🎤 Recording started successfully!');
          
          // Subscribe to live transcript updates (partial results)
          transcriptSubscription.value = voiceService.transcriptStream.listen((transcript) {
            if (transcript.isNotEmpty) {
              textController.text = transcript;
              debugPrint('📝 Live transcript: $transcript');
            }
          });
        } catch (e) {
          isListening.value = false;
          debugPrint('❌ Error starting recording: $e');
          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error starting voice: $e\n\nMake sure backend (python main.py) is running!'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(context, ref, selectedLanguage, tts, audioPlayer, syncTtsLanguage),
          const Divider(),
          
          // Messages
          Expanded(
            child: conversationState.session.messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: scrollController,
                    itemCount: conversationState.session.messages.length,
                    itemBuilder: (context, index) {
                      final message = conversationState.session.messages[index];
                      return Column(
                        children: [
                          _buildMessageBubble(message, context, ref),
                          // Show campaign suggestion question if suggest_campaign is true
                          if (message.metadata != null && 
                              message.metadata!['suggest_campaign'] == true)
                            _buildCampaignSuggestionCard(context, message.metadata!, ref),
                        ],
                      );
                    },
                  ),
          ),

          // Client selection (if needed)
          if (conversationState.session.state == ConversationState.selectingClient)
            Container(), // Placeholder for client selection

          // Loading indicator
          if (conversationState.isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Shardul is thinking...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

          // Error message
          if (conversationState.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      conversationState.error!,
                      style: TextStyle(color: Colors.red[700], fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          // Input area
          _buildInputArea(context, ref, textController, conversationState, isListening, toggleVoiceInput, selectedLanguage),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, 
    WidgetRef ref, 
    ValueNotifier<String> selectedLanguage,
    FlutterTts tts,
    AudioPlayer audioPlayer,
    Future<void> Function(String langCode) syncTtsLanguage,
  ) {
    final languages = {
      'en-IN': {'name': 'English', 'icon': Icons.language},
      'hi-IN': {'name': 'हिंदी', 'icon': Icons.translate},
      'mr-IN': {'name': 'मराठी', 'icon': Icons.translate},
      'gu-IN': {'name': 'ગુજરાતી', 'icon': Icons.translate},
    };
    
    return Row(
      children: [
        // Shardul Avatar
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0B3D91), Color(0xFF1E5BA8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B3D91).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.psychology, color: Colors.white, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Consult With Shardul',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0B3D91),
                ),
              ),
              Text(
                'Your AI Assistant',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        // Language selector
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF0B3D91).withOpacity(0.3)),
          ),
          child: PopupMenuButton<String>(
            icon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  languages[selectedLanguage.value]?['icon'] as IconData? ?? Icons.language,
                  color: const Color(0xFF0B3D91),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  languages[selectedLanguage.value]?['name'] as String? ?? 'English',
                  style: const TextStyle(
                    color: Color(0xFF0B3D91),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF0B3D91), size: 20),
              ],
            ),
            onSelected: (lang) async {
              // Stop any current TTS playback
              await tts.stop();
              await audioPlayer.stop();
              
              // Wait for engines to settle
              await Future.delayed(const Duration(milliseconds: 500));
              
              // Update language state
              selectedLanguage.value = lang;
              
              // Sync TTS engine with new language
              await syncTtsLanguage(lang);
              
              // Debug output
              debugPrint("🔄 Language changed to ${languages[lang]?['name'] ?? lang}");
            },
            itemBuilder: (context) => languages.entries.map((entry) {
              return PopupMenuItem<String>(
                value: entry.key,
                child: Row(
                  children: [
                    Icon(
                      entry.value['icon'] as IconData,
                      size: 20,
                      color: selectedLanguage.value == entry.key 
                          ? const Color(0xFF0B3D91)
                          : Colors.grey[700],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.value['name'] as String,
                      style: TextStyle(
                        fontWeight: selectedLanguage.value == entry.key 
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: selectedLanguage.value == entry.key 
                            ? const Color(0xFF0B3D91)
                            : Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.refresh, color: Color(0xFF0B3D91)),
          onPressed: () {
            ref.read(shardulProvider.notifier).reset();
          },
          tooltip: 'Reset conversation',
        ),
        IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF0B3D91)),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Close',
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Start a conversation with Shardul',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ShardulMessage message, BuildContext context, WidgetRef ref) {
    final isUser = message.sender == MessageSender.user;
    final timeStr = DateFormat('HH:mm').format(message.timestamp);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          top: 8,
          bottom: 8,
          left: isUser ? 60 : 0,
          right: isUser ? 0 : 60,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFF0B3D91), Color(0xFF1E5BA8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isUser ? null : Colors.grey[100],
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MarkdownBody(
              data: message.text,
              styleSheet: MarkdownStyleSheet(
                p: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 15,
                  height: 1.4,
                ),
                strong: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                em: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
                listBullet: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 15,
                ),
                h1: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                h2: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                h3: TextStyle(
                  color: isUser ? Colors.white : const Color(0xFF0B3D91),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                code: TextStyle(
                  color: isUser ? Colors.white70 : const Color(0xFF0B3D91),
                  fontSize: 14,
                  fontFamily: 'monospace',
                  backgroundColor: isUser ? Colors.white.withOpacity(0.2) : Colors.grey[200],
                ),
                blockquote: TextStyle(
                  color: isUser ? Colors.white70 : const Color(0xFF0B3D91),
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                ),
                codeblockDecoration: BoxDecoration(
                  color: isUser ? Colors.white.withOpacity(0.2) : Colors.grey[200],
                  borderRadius: BorderRadius.circular(4),
                ),
                blockquoteDecoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: isUser ? Colors.white70 : const Color(0xFF0B3D91),
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
            
            // Show client list if campaign is suggested
                          if (message.type == ShardulMessageType.table && message.metadata != null)
              _buildClientList(message.metadata!),
            
            const SizedBox(height: 8),
            Text(
              timeStr,
              style: TextStyle(
                color: isUser ? Colors.white70 : Colors.grey[600],
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildClientList(Map<String, dynamic> campaignData) {
    final clients = campaignData['target_clients'] as List<dynamic>? ?? [];
    
    if (clients.isEmpty) return const SizedBox.shrink();
    
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Matching Clients:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue[900],
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: clients.length > 10 ? 10 : clients.length,
              itemBuilder: (context, index) {
                final client = clients[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${client['name'] ?? 'Unknown'}',
                          style: TextStyle(
                            color: Colors.blue[900],
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (clients.length > 10)
            Text(
              '... and ${clients.length - 10} more',
              style: TextStyle(
                color: Colors.blue[700],
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  /// Build campaign suggestion card that asks user if they want to create a campaign
  Widget _buildCampaignSuggestionCard(BuildContext context, Map<String, dynamic> campaignData, WidgetRef ref) {
    final clientCount = campaignData['filter_count'] as int? ?? 0;
    final conditions = campaignData['conditions'] as String? ?? 'these clients';
    
    return Container(
      margin: const EdgeInsets.only(top: 12, left: 60, right: 60, bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[300]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.campaign, color: Colors.blue[800], size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Would you like to create a campaign with these $clientCount clients?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue[900],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  // User said no - just dismiss the card
                  // The metadata will remain but won't be shown again unless response is regenerated
                },
                child: Text(
                  'No, thanks',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
        onPressed: () {
          _createCampaignFromData(context, campaignData, ref);
        },
                icon: const Icon(Icons.check, color: Colors.white, size: 18),
        label: const Text(
                  'Yes, Create Campaign',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
          ),
                  elevation: 2,
        ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _createCampaignFromData(BuildContext context, Map<String, dynamic> campaignData, WidgetRef ref) {
    try {
      final conditions = campaignData['conditions'] as String? ?? 'Custom Query';
      final description = campaignData['description'] as String? ?? 'Generated from Shardul AI query';
      final targetClients = campaignData['target_clients'] as List<dynamic>? ?? [];
      
      // Get all clients from provider
      final clientsAsync = ref.read(clientsProvider);
      final allClients = clientsAsync.maybeWhen(
        data: (c) => c,
        orElse: () => <Client>[],
      );
      
      final List<Client> matchingClients = [];
      
      // Improved client matching: try by ID first, then by name
      for (var clientData in targetClients) {
        if (clientData is Map) {
          // New format with full client data
          final clientId = clientData['id'] as String?;
        final clientName = clientData['name'] as String?;
          
          if (clientId != null) {
            // Try to find by ID first
            final matchedById = allClients.firstWhere(
              (c) => c.id == clientId,
              orElse: () => Client(
                id: clientId,
                name: clientName ?? 'Unknown',
                age: (clientData['age'] as num?)?.toInt() ?? 0,
                riskProfile: 'N/A',
                netWorthHistory: const [],
                events: const [],
                tasks: const [],
              ),
            );
            if (matchedById.id.isNotEmpty && !matchingClients.any((c) => c.id == matchedById.id)) {
              matchingClients.add(matchedById);
            }
          } else if (clientName != null) {
            // Fallback to name matching
            final matchedByName = allClients.firstWhere(
            (c) => c.name == clientName,
            orElse: () => Client(
              id: '',
              name: clientName,
                age: (clientData['age'] as num?)?.toInt() ?? 0,
              riskProfile: 'N/A',
              netWorthHistory: const [],
              events: const [],
              tasks: const [],
            ),
          );
            if (!matchingClients.any((c) => c.name == matchedByName.name)) {
              matchingClients.add(matchedByName);
            }
          }
        } else if (clientData is String) {
          // Old format: just client name string
          final matched = allClients.firstWhere(
            (c) => c.name == clientData,
            orElse: () => Client(
              id: '',
              name: clientData,
              age: 0,
              riskProfile: 'N/A',
              netWorthHistory: const [],
              events: const [],
              tasks: const [],
            ),
          );
          if (!matchingClients.any((c) => c.name == matched.name)) {
            matchingClients.add(matched);
        }
        }
      }
      
      if (matchingClients.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No clients found to create campaign.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      // Create campaign with proper title and description
      final campaign = Campaign(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Campaign: $conditions',
        description: description,
        createdAt: DateTime.now(),
        clients: matchingClients,
        query: conditions,
        category: 'Shardul AI',
      );
      
      // Add campaign to provider
      ref.read(campaignsProvider.notifier).addCampaign(campaign);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Campaign created successfully in Opportunities!'),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      debugPrint('Error creating campaign: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating campaign: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildClientSelection(BuildContext context, WidgetRef ref, List<Client> clients) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8B04E).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select a client:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B3D91),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: clients.length,
              itemBuilder: (context, index) {
                final client = clients[index];
                return GestureDetector(
                  onTap: () {
                    ref.read(shardulProvider.notifier).selectClient(client);
                  },
                  child: Container(
                    width: 100,
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFD8B04E)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF0B3D91),
                          child: Text(
                            client.name[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          client.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B3D91),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(
    BuildContext context,
    WidgetRef ref,
    TextEditingController textController,
    ShardulState conversationState,
    ValueNotifier<bool> isListening,
    Future<void> Function() toggleVoiceInput,
    ValueNotifier<String> selectedLanguage,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: textController,
              decoration: const InputDecoration(
                hintText: 'Type your message...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              enabled: !conversationState.isLoading,
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  ref.read(shardulProvider.notifier).sendMessage(
                    value,
                    language: selectedLanguage.value,
                  );
                  textController.clear();
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          // Voice button with animation
          IconButton(
            icon: Icon(
              isListening.value ? Icons.mic : Icons.mic_none,
              color: isListening.value ? Colors.red : const Color(0xFFD8B04E),
            ),
            onPressed: conversationState.isLoading ? null : toggleVoiceInput,
            tooltip: isListening.value ? 'Stop listening' : 'Voice input',
          ),
          // Send button
          IconButton(
            icon: const Icon(Icons.send, color: Color(0xFF0B3D91)),
            onPressed: conversationState.isLoading
                ? null
                : () {
                    if (textController.text.trim().isNotEmpty) {
                      ref.read(shardulProvider.notifier).sendMessage(
                        textController.text,
                        language: selectedLanguage.value,
                      );
                      textController.clear();
                    }
                  },
            tooltip: 'Send message',
          ),
        ],
      ),
    );
  }
}
























