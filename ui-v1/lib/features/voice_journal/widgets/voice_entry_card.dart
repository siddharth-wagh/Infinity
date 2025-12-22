import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/voice_entry.dart';

/// Card widget for displaying a voice entry
class VoiceEntryCard extends StatefulWidget {
  final VoiceEntry entry;
  final VoidCallback onPlay;
  final VoidCallback onDelete;
  final Function(VoiceCategory) onCategoryChange;

  const VoiceEntryCard({
    super.key,
    required this.entry,
    required this.onPlay,
    required this.onDelete,
    required this.onCategoryChange,
  });

  @override
  State<VoiceEntryCard> createState() => _VoiceEntryCardState();
}

class _VoiceEntryCardState extends State<VoiceEntryCard> {
  bool _isPlaying = false;

  // Colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color successGreen = Color(0xFF10B981);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with category
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: _getCategoryColor().withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Text(widget.entry.categoryIcon, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  widget.entry.categoryLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: _getCategoryColor(),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(widget.entry.createdAt),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (widget.entry.isFavorite) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                ],
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Play button
                GestureDetector(
                  onTap: () {
                    setState(() => _isPlaying = !_isPlaying);
                    widget.onPlay();
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryBlue,
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.entry.title ?? 'Voice Entry',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.timer, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            widget.entry.durationLabel,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          if (widget.entry.clientName != null) ...[
                            const SizedBox(width: 12),
                            Icon(Icons.person, size: 14, color: Colors.grey.shade500),
                            const SizedBox(width: 4),
                            Text(
                              widget.entry.clientName!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Actions
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
                  onSelected: (value) {
                    if (value == 'delete') {
                      widget.onDelete();
                    } else if (value.startsWith('cat_')) {
                      final cat = VoiceCategory.values.firstWhere(
                        (c) => c.name == value.substring(4),
                      );
                      widget.onCategoryChange(cat);
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem(
                      value: 'share',
                      child: Row(
                        children: [
                          Icon(Icons.share, size: 18, color: Colors.grey.shade600),
                          const SizedBox(width: 8),
                          const Text('Share'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'whatsapp',
                      child: Row(
                        children: [
                          Icon(Icons.chat, size: 18, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text('Send to WhatsApp'),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      enabled: false,
                      child: Text(
                        'Change Category',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                    ...VoiceCategory.values.map((cat) => PopupMenuItem(
                      value: 'cat_${cat.name}',
                      child: Row(
                        children: [
                          Text(_getCategoryEmoji(cat)),
                          const SizedBox(width: 8),
                          Text(cat.name[0].toUpperCase() + cat.name.substring(1)),
                        ],
                      ),
                    )),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete, size: 18, color: Colors.red),
                          const SizedBox(width: 8),
                          const Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Transcription preview
          if (widget.entry.transcription != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.format_quote, size: 16, color: Colors.grey.shade400),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.entry.transcription!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getCategoryColor() {
    switch (widget.entry.category) {
      case VoiceCategory.diary: return primaryBlue;
      case VoiceCategory.meeting: return successGreen;
      case VoiceCategory.idea: return Colors.amber.shade700;
      case VoiceCategory.task: return accentPurple;
      case VoiceCategory.client: return Colors.teal;
      case VoiceCategory.other: return Colors.grey;
    }
  }

  String _getCategoryEmoji(VoiceCategory cat) {
    switch (cat) {
      case VoiceCategory.diary: return '📔';
      case VoiceCategory.meeting: return '👥';
      case VoiceCategory.idea: return '💡';
      case VoiceCategory.task: return '✅';
      case VoiceCategory.client: return '👤';
      case VoiceCategory.other: return '📝';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('dd MMM').format(date);
    }
  }
}









