import 'package:flutter/material.dart';

/// Debug widget to show avatar decision logic
class DebugAvatarInfo extends StatelessWidget {
  final double? aum;
  final String? avatarModelUrl;
  final String? profileImageUrl;

  const DebugAvatarInfo({
    super.key,
    required this.aum,
    this.avatarModelUrl,
    this.profileImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHighAumClient = (aum ?? 0) > 50000;
    final bool hasValidAvatarUrl = avatarModelUrl != null && avatarModelUrl!.isNotEmpty;
    final bool should3D = isHighAumClient && hasValidAvatarUrl;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        border: Border.all(color: Colors.blue),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '🔍 Avatar Debug Info',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const Divider(),
          _buildInfoRow('AUM Value', aum?.toString() ?? 'null'),
          _buildInfoRow('AUM > 50,000?', isHighAumClient ? '✅ YES' : '❌ NO'),
          _buildInfoRow('Has Avatar URL?', hasValidAvatarUrl ? '✅ YES' : '❌ NO'),
          _buildInfoRow('Avatar URL', avatarModelUrl ?? 'null'),
          _buildInfoRow('Profile Image', profileImageUrl ?? 'null'),
          const Divider(),
          _buildInfoRow(
            'Should Show 3D?',
            should3D ? '✅ YES (3D Avatar)' : '❌ NO (Profile Pic)',
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: highlight ? Colors.blue[900] : Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: highlight ? Colors.blue[900] : Colors.black54,
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}






































