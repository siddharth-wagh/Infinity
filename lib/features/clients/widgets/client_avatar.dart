import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../data/models.dart';
import '../../../shared/indian_currency_utils.dart';

/// A smart avatar widget that displays 3D animated Ready Player Me avatars
/// for high-AUM clients (>₹50,000) and regular profile pictures for others.
class InfinityClientAvatar extends StatelessWidget {
  final double? aum;
  final String? avatarModelUrl;
  final String? profileImageUrl;
  final double size;
  final bool showBadge;

  const InfinityClientAvatar({
    super.key,
    required this.aum,
    this.avatarModelUrl,
    this.profileImageUrl,
    this.size = 160,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHighAumClient = (aum ?? 0) > 50000;
    final bool hasValidAvatarUrl = avatarModelUrl != null && avatarModelUrl!.isNotEmpty;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: size,
          width: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: isHighAumClient 
                    ? Colors.amber.withOpacity(0.3)
                    : Colors.black.withOpacity(0.15),
                blurRadius: isHighAumClient ? 12 : 8,
                offset: const Offset(0, 4),
                spreadRadius: isHighAumClient ? 2 : 0,
              ),
            ],
            gradient: isHighAumClient
                ? LinearGradient(
                    colors: [
                      Colors.amber.withOpacity(0.2),
                      Colors.orange.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
          ),
          child: ClipOval(
            child: isHighAumClient && hasValidAvatarUrl
                ? _build3DAvatar()
                : _buildProfileImage(context),
          ),
        ),
        
        // Premium badge for high-AUM clients
        if (isHighAumClient && showBadge)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.amber.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Icon(
                Icons.star,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _build3DAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFFF8E1),
            const Color(0xFFFFE082).withOpacity(0.3),
          ],
        ),
      ),
      child: ModelViewer(
        src: avatarModelUrl!,
        alt: "Infinity Premium Client Avatar - Waving",
        autoPlay: true,
        autoRotate: true,
        autoRotateDelay: 0,
        rotationPerSecond: '20deg',
        cameraControls: false,
        ar: false,
        backgroundColor: const Color(0x00FFFFFF),
        animationName: "wave",
        animationCrossfadeDuration: 0,
        disableZoom: true,
        disablePan: true,
        iosSrc: avatarModelUrl,
        loading: Loading.eager,
        interactionPrompt: InteractionPrompt.none,
        cameraOrbit: '0deg 75deg 105%',
        minCameraOrbit: 'auto auto auto',
        maxCameraOrbit: 'auto auto auto',
        fieldOfView: '30deg',
      ),
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    if (profileImageUrl != null && profileImageUrl!.isNotEmpty) {
      return Image.network(
        profileImageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildFallbackAvatar(context);
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
      );
    }
    return _buildFallbackAvatar(context);
  }

  Widget _buildFallbackAvatar(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Icon(
        Icons.person,
        size: size * 0.5,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    );
  }
}

/// A compact version of the avatar for list items and cards
class InfinityClientAvatarCompact extends StatelessWidget {
  final double? aum;
  final String? avatarModelUrl;
  final String? profileImageUrl;
  final double size;

  const InfinityClientAvatarCompact({
    super.key,
    required this.aum,
    this.avatarModelUrl,
    this.profileImageUrl,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return InfinityClientAvatar(
      aum: aum,
      avatarModelUrl: avatarModelUrl,
      profileImageUrl: profileImageUrl,
      size: size,
      showBadge: true,
    );
  }
}

/// Helper widget to display AUM badge with formatting
class AumBadge extends StatelessWidget {
  final double? aum;
  final bool compact;

  const AumBadge({
    super.key,
    required this.aum,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (aum == null || aum == 0) return const SizedBox.shrink();

    final bool isHighAum = aum! > 50000;

    return Container(
      padding: compact 
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isHighAum ? Colors.amber : Colors.grey[500],
        borderRadius: BorderRadius.circular(12),
        boxShadow: isHighAum
            ? [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.3),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isHighAum) ...[
            Icon(
              Icons.diamond,
              size: compact ? 12 : 16,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            IndianCurrencyUtils.formatCurrency(aum ?? 0),
            style: TextStyle(
              fontSize: compact ? 10 : 12,
              fontWeight: FontWeight.bold,
              color: isHighAum ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

}

