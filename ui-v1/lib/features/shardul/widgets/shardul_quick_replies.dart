import 'package:flutter/material.dart';

/// Widget for displaying quick reply buttons
class ShardulQuickReplies extends StatelessWidget {
  final List<Map<String, dynamic>> replies;
  final Function(String)? onReplyTap;

  const ShardulQuickReplies({
    super.key,
    required this.replies,
    this.onReplyTap,
  });

  @override
  Widget build(BuildContext context) {
    if (replies.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick replies:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: replies.map((reply) => _buildReplyButton(reply)).toList(),
          ),
        ],
      ),
    );
  }

  /// Build individual reply button
  Widget _buildReplyButton(Map<String, dynamic> reply) {
    return GestureDetector(
      onTap: () => onReplyTap?.call(reply['text'] ?? ''),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0B3D91),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF0B3D91).withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (reply['icon'] != null) ...[
              Icon(
                reply['icon'],
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              reply['text'] ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
/// Widget for displaying quick reply buttons
class ShardulQuickReplies extends StatelessWidget {
  final List<Map<String, dynamic>> replies;
  final Function(String)? onReplyTap;

  const ShardulQuickReplies({
    super.key,
    required this.replies,
    this.onReplyTap,
  });

  @override
  Widget build(BuildContext context) {
    if (replies.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick replies:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: replies.map((reply) => _buildReplyButton(reply)).toList(),
          ),
        ],
      ),
    );
  }

  /// Build individual reply button
  Widget _buildReplyButton(Map<String, dynamic> reply) {
    return GestureDetector(
      onTap: () => onReplyTap?.call(reply['text'] ?? ''),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0B3D91),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF0B3D91).withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (reply['icon'] != null) ...[
              Icon(
                reply['icon'],
                color: Colors.white,
                size: 16,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              reply['text'] ?? '',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}



















