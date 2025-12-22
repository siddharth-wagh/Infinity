import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../data/providers.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_data_service.dart';

class ProfileHeader extends ConsumerStatefulWidget {
  final bool isCollapsed;
  final VoidCallback? onTap;

  const ProfileHeader({
    super.key,
    this.isCollapsed = false,
    this.onTap,
  });

  @override
  ConsumerState<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends ConsumerState<ProfileHeader>
    with TickerProviderStateMixin {
  late AnimationController _avatarController;
  late AnimationController _nameController;
  late Animation<double> _avatarAnimation;
  late Animation<double> _nameAnimation;
  
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _avatarController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _nameController = AnimationController(
      duration: const Duration(milliseconds: 250),
      vsync: this,
    );
    
    _avatarAnimation = Tween<double>(
      begin: 0.0,
      end: 0.14, // 8 degrees in radians
    ).animate(CurvedAnimation(
      parent: _avatarController,
      curve: Curves.easeOutCubic,
    ));
    
    _nameAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _nameController,
      curve: Curves.easeOutCubic,
    ));

  }


  @override
  void dispose() {
    _avatarController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
          _avatarController.forward();
          _nameController.forward();
        },
        onExit: (_) {
          setState(() => _isHovered = false);
          _avatarController.reverse();
          _nameController.reverse();
        },
        child: Column(
          children: [
            // Avatar with hover effects
            AnimatedBuilder(
              animation: _avatarAnimation,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _avatarAnimation.value,
                  child: Transform.scale(
                    scale: _isHovered ? 1.05 : 1.0,
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF7043),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: _isHovered ? 20 : 12,
                            offset: const Offset(0, 8),
                          ),
                          if (_isHovered)
                            BoxShadow(
                              color: const Color(0xFFFF7043).withOpacity(0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 12),
                            ),
                        ],
                      ),
                      child: Consumer(
                        builder: (context, ref, child) {
                          final profileImage = ref.watch(profileImageProvider);
                          // Debug print removed to reduce console noise
                          if (profileImage != null) {
                            return ClipOval(
                              child: Image.network(
                                profileImage,
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  print('DEBUG: Error loading profile image: $error');
                                  return const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 40,
                                  );
                                },
                              ),
                            );
                          }
                          return const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 40,
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
            
            if (!widget.isCollapsed) ...[
              const SizedBox(height: 16),
              
              // Profile name with underline animation
              Consumer(
                builder: (context, ref, child) {
                  final displayName = ref.watch(userDisplayNameProvider);
                  return AnimatedBuilder(
                    animation: _nameAnimation,
                    builder: (context, child) {
                      return Column(
                        children: [
                          Text(
                            displayName ?? 'User',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          // Animated underline
                          Container(
                            height: 2,
                            width: (displayName?.length ?? 4) * 12.0 * _nameAnimation.value,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
