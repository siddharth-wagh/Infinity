import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:advisor_360/data/providers.dart';

/// Voice mic button widget
class VoiceMicButton extends ConsumerWidget {
  final bool isActive;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double? size;

  const VoiceMicButton({
    Key? key,
    this.isActive = false,
    this.onPressed,
    this.tooltip,
    this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceAssistant = ref.watch(voiceTaskAssistantProvider);
    final effectiveActive = isActive || voiceAssistant.isListening;

    final button = FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: effectiveActive ? Colors.red : const Color(0xFFD8B04E),
      mini: size != null && size! < 56,
      child: Icon(
        effectiveActive ? Icons.mic : Icons.mic_none,
        color: Colors.white,
        size: size != null ? size! * 0.6 : null,
      ),
    );

    if (tooltip != null) {
      return Tooltip(
        message: tooltip!,
        child: button,
      );
    }

    return button;
  }
}

/// Voice status display widget
class VoiceStatusDisplay extends ConsumerWidget {
  const VoiceStatusDisplay({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voiceAssistant = ref.watch(voiceTaskAssistantProvider);

    if (!voiceAssistant.isListening && voiceAssistant.recognizedText.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: voiceAssistant.isListening
            ? Colors.red.withOpacity(0.1)
            : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: voiceAssistant.isListening ? Colors.red : Colors.blue,
        ),
      ),
      child: Row(
        children: [
          Icon(
            voiceAssistant.isListening ? Icons.mic : Icons.check_circle,
            color: voiceAssistant.isListening ? Colors.red : Colors.blue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              voiceAssistant.isListening
                  ? 'Listening...'
                  : voiceAssistant.recognizedText,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

