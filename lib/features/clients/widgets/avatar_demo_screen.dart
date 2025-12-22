import 'package:flutter/material.dart';
import '../../../data/models.dart';
import 'client_avatar.dart';

/// Demo screen showing the InfinityClientAvatar feature
/// This demonstrates how 3D avatars appear for high-AUM clients (>₹50,000)
class AvatarDemoScreen extends StatelessWidget {
  const AvatarDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('3D Avatar Demo - High AUM Clients'),
        backgroundColor: const Color(0xFFD4AF37),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              '🎯 Premium Client Experience',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Clients with AUM > ₹50,000 get a special 3D animated avatar',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),

            // High AUM Client Example
            _buildSection(
              context,
              title: '💎 HIGH-AUM CLIENT (₹1,00,000)',
              description: '3D Ready Player Me avatar with wave animation',
              child: Center(
                child: Column(
                  children: [
                    InfinityClientAvatar(
                      aum: 100000,
                      avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                      profileImageUrl: null,
                      size: 160,
                      showBadge: true,
                    ),
                    const SizedBox(height: 16),
                    const AumBadge(aum: 100000),
                    const SizedBox(height: 8),
                    const Text(
                      '✨ Premium 3D Avatar with Wave Animation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Regular Client Example
            _buildSection(
              context,
              title: '👤 REGULAR CLIENT (₹30,000)',
              description: 'Standard profile picture display',
              child: Center(
                child: Column(
                  children: [
                    InfinityClientAvatar(
                      aum: 30000,
                      avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                      profileImageUrl: null,
                      size: 160,
                      showBadge: true,
                    ),
                    const SizedBox(height: 16),
                    const AumBadge(aum: 30000),
                    const SizedBox(height: 8),
                    const Text(
                      'Standard Avatar Display',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Compact Versions
            _buildSection(
              context,
              title: '📋 COMPACT VERSIONS (For Lists)',
              description: 'Smaller avatars for client lists and cards',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      InfinityClientAvatarCompact(
                        aum: 75000,
                        avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                        profileImageUrl: null,
                        size: 60,
                      ),
                      const SizedBox(height: 8),
                      const Text('High AUM', style: TextStyle(fontSize: 12)),
                      const AumBadge(aum: 75000, compact: true),
                    ],
                  ),
                  Column(
                    children: [
                      InfinityClientAvatarCompact(
                        aum: 25000,
                        avatarModelUrl: 'https://models.readyplayer.me/68f361a4f0f0fcd4b7722957.glb',
                        profileImageUrl: null,
                        size: 60,
                      ),
                      const SizedBox(height: 8),
                      const Text('Regular', style: TextStyle(fontSize: 12)),
                      const AumBadge(aum: 25000, compact: true),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Implementation Guide
            _buildSection(
              context,
              title: '💻 IMPLEMENTATION',
              description: 'How to use in your code',
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'InfinityClientAvatar(',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      '  aum: client.aum,',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      '  avatarModelUrl: "https://models.readyplayer.me/...",',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      '  profileImageUrl: client.profilePicturePath,',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      '  size: 120,',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      '  showBadge: true,',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                    Text(
                      ');',
                      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Features List
            _buildSection(
              context,
              title: '✨ FEATURES',
              description: 'What makes this special',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFeature('🎭 3D animated avatar for high-AUM clients (>₹50,000)'),
                  _buildFeature('⭐ Premium gold badge for VIP clients'),
                  _buildFeature('👋 Wave animation on Ready Player Me models'),
                  _buildFeature('🔄 Auto-rotation for dynamic presentation'),
                  _buildFeature('📱 Responsive sizing for different contexts'),
                  _buildFeature('🎨 Graceful fallback to profile pictures'),
                  _buildFeature('💾 Optimized loading with error handling'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String description,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}






































