import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../services/goal_info_service.dart';
import '../data/providers.dart';

/// Info icon widget for displaying goal importance information
/// Positioned top-right of sections in Goal Identification and Calculator components
class GoalImportanceInfoIcon extends ConsumerWidget {
  final String? toolName; // Name of the tool/calculator (e.g., "cash_surplus", "retirement")
  
  const GoalImportanceInfoIcon({
    super.key,
    this.toolName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Positioned(
      top: 8,
      right: 8,
      child: Tooltip(
        message: 'Tap to view exact manual importance weight',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showImportanceInfo(context, ref),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.info_outline,
                size: 18,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showImportanceInfo(BuildContext context, WidgetRef ref) async {
    try {
      final goalInfoService = ref.read(goalInfoServiceProvider);
      final info = await goalInfoService.getGoalInfo(toolName);
      
      if (!context.mounted) return;
      
      // Extract importance weight from info if available
      double? importanceWeight;
      String? displayInfo = info;
      
      if (info != null) {
        final weightMatch = RegExp(r'Importance Weight:\s*([\d.]+)').firstMatch(info);
        if (weightMatch != null) {
          importanceWeight = double.tryParse(weightMatch.group(1) ?? '');
        }
      }
      
      showDialog(
        context: context,
        builder: (dialogContext) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 8,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with gradient background
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF1E3A8A),
                        const Color(0xFF3B82F6),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Importance Weight',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            if (importanceWeight != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  '${importanceWeight.toStringAsFixed(1)}/10',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.close, size: 20, color: Colors.white),
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                // Content area
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: _buildFormattedText(
                      (displayInfo ?? 'Importance weight information is not available for this tool.')
                          .replaceAll(r'\\n', '\n')  // Normalize escaped newlines
                          .replaceAll(r'\n', '\n'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading importance information: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildFormattedText(String text) {
    // Normalize escaped newlines: replace literal \n or \\n with actual newlines
    String normalizedText = text
        .replaceAll(r'\\n', '\n')  // Replace double-escaped newlines
        .replaceAll(r'\n', '\n');   // Replace single-escaped newlines
    
    // Enhanced markdown-style formatting with support for:
    // - Headers (# Header, ## Subheader)
    // - Bold (**text**)
    // - Bullet points (• or -)
    // - Numbered lists
    // - Sections with proper spacing
    final lines = normalizedText.split('\n');
    final widgets = <Widget>[];
    bool lastWasEmpty = false;
    bool lastWasHeader = false;
    bool lastWasBullet = false;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      
      // Handle empty lines with spacing
      if (line.isEmpty) {
        // Add spacing for empty lines, but avoid double spacing
        if (!lastWasEmpty) {
          widgets.add(const SizedBox(height: 20));
        }
        lastWasEmpty = true;
        lastWasHeader = false;
        lastWasBullet = false;
        continue;
      }
      
      lastWasEmpty = false;
      
      // Skip the "Importance Weight: X.X/10" line as it's already shown in header
      if (line.startsWith('Importance Weight:')) {
        continue;
      }

      // Handle H1 headers (# Header)
      if (line.startsWith('# ') && !line.startsWith('##')) {
        final headerText = line.substring(2).trim();
        widgets.add(Padding(
          padding: EdgeInsets.only(
            top: lastWasHeader ? 28 : 12,
            bottom: 18,
          ),
          child: Text(
            headerText,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E3A8A),
              height: 1.3,
              letterSpacing: -0.3,
            ),
          ),
        ));
        lastWasHeader = true;
        lastWasBullet = false;
        continue;
      }

      // Handle H2 headers (## Subheader)
      if (line.startsWith('## ')) {
        final headerText = line.substring(3).trim();
        widgets.add(Padding(
          padding: EdgeInsets.only(
            top: lastWasHeader || lastWasBullet ? 28 : 24,
            bottom: 16,
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  headerText,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E3A8A),
                    height: 1.3,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ));
        lastWasHeader = true;
        lastWasBullet = false;
        continue;
      }

      // Handle bullet points (• or -)
      if (line.startsWith('•') || line.startsWith('-')) {
        widgets.add(_buildBulletPoint(line));
        lastWasHeader = false;
        lastWasBullet = true;
        continue;
      }

      // Handle numbered lists (1. 2. etc.)
      if (RegExp(r'^\d+\.\s').hasMatch(line)) {
        widgets.add(_buildNumberedPoint(line));
        lastWasHeader = false;
        lastWasBullet = true;
        continue;
      }

      // Handle regular text with bold formatting
      final parts = <TextSpan>[];
      final regex = RegExp(r'\*\*(.+?)\*\*');
      int lastEnd = 0;

      for (final match in regex.allMatches(line)) {
        // Add text before the match
        if (match.start > lastEnd) {
          parts.add(TextSpan(
            text: line.substring(lastEnd, match.start),
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF374151),
              height: 1.7,
            ),
          ));
        }

        // Add the bold text
        parts.add(TextSpan(
          text: match.group(1),
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF1E3A8A),
            fontWeight: FontWeight.w600,
            height: 1.7,
          ),
        ));

        lastEnd = match.end;
      }

      // Add remaining text
      if (lastEnd < line.length) {
        parts.add(TextSpan(
          text: line.substring(lastEnd),
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF374151),
            height: 1.7,
          ),
        ));
      }

      // If no formatting found, use plain text
      if (parts.isEmpty) {
        widgets.add(Padding(
          padding: EdgeInsets.only(
            bottom: lastWasHeader ? 12 : 10,
          ),
          child: Text(
            line,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF374151),
              height: 1.7,
            ),
          ),
        ));
      } else {
        widgets.add(Padding(
          padding: EdgeInsets.only(
            bottom: lastWasHeader ? 12 : 10,
          ),
          child: Text.rich(
            TextSpan(children: parts),
          ),
        ));
      }
      
      lastWasHeader = false;
      lastWasBullet = false;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildNumberedPoint(String line) {
    final match = RegExp(r'^(\d+)\.\s(.+)$').firstMatch(line);
    if (match == null) {
      return _buildBulletPoint(line);
    }

    final number = match.group(1) ?? '';
    final text = match.group(2) ?? '';
    
    final parts = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        parts.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF374151),
            height: 1.7,
          ),
        ));
      }

      parts.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF1E3A8A),
          fontWeight: FontWeight.w600,
          height: 1.7,
        ),
      ));

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      parts.add(TextSpan(
        text: text.substring(lastEnd),
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF374151),
          height: 1.7,
        ),
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFF3B82F6).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: parts.isEmpty
                ? Text(
                    text,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF374151),
                      height: 1.7,
                    ),
                  )
                : Text.rich(TextSpan(children: parts)),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String line) {
    // Remove the bullet (- or •) and process bold text
    final text = line.replaceFirst(RegExp(r'^[•\-]\s*'), '').trim();
    final parts = <TextSpan>[];
    final regex = RegExp(r'\*\*(.+?)\*\*');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        parts.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF374151),
            height: 1.7,
          ),
        ));
      }

      parts.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF1E3A8A),
          fontWeight: FontWeight.w600,
          height: 1.7,
        ),
      ));

      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      parts.add(TextSpan(
        text: text.substring(lastEnd),
        style: const TextStyle(
          fontSize: 15,
          color: Color(0xFF374151),
          height: 1.7,
        ),
      ));
    }

    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 7),
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF3B82F6),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: parts.isEmpty
                ? Text(
                    text,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Color(0xFF374151),
                      height: 1.7,
                    ),
                  )
                : Text.rich(TextSpan(children: parts)),
          ),
        ],
      ),
    );
  }
}

