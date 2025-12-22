import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'sidebar_item.dart';
import 'profile_header.dart';
import '../../services/auth_service.dart';
import '../../services/navigation_service.dart';
import '../../data/providers.dart';
import '../../router.dart';

class ModernSidebar extends ConsumerStatefulWidget {
  final String currentRoute;
  final bool isCollapsed;
  final VoidCallback? onToggleCollapse;

  const ModernSidebar({
    super.key,
    required this.currentRoute,
    this.isCollapsed = false,
    this.onToggleCollapse,
  });

  @override
  ConsumerState<ModernSidebar> createState() => _ModernSidebarState();
}

class _ModernSidebarState extends ConsumerState<ModernSidebar> {


  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 768;
        final sidebarWidth = widget.isCollapsed ? 80.0 : 260.0;
        
        if (isMobile) {
          return const SizedBox.shrink();
        }
        
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOutCubic,
          width: sidebarWidth,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _buildSidebar(),
              // Toggle Button
              Positioned(
                top: 20,
                right: -15,
                child: FloatingActionButton.small(
                  onPressed: widget.onToggleCollapse,
                  backgroundColor: const Color(0xFF1E1E2F),
                  child: Icon(
                    widget.isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSidebar() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E1E2F), // Dark navy top
            Color(0xFF12121A), // Darker navy bottom
          ],
        ),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: ProfileHeader(
              isCollapsed: widget.isCollapsed,
              onTap: _showProfileOptions,
            ),
          ),
          
          // Navigation Items
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isCollapsed ? 12 : 16,
                ),
                child: Column(
                  children: [
                     _buildNavItem(
                       label: 'Clients',
                       icon: Icons.people,
                       color: const Color(0xFF3AA6FF),
                       route: '/clients',
                     ),
                     const SizedBox(height: 8),
                     _buildNavItem(
                       label: 'Goal Identification',
                       icon: Icons.track_changes,
                       color: const Color(0xFFFFB020),
                       route: '/goal-identification',
                     ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Business Opportunities',
                      icon: Icons.bar_chart,
                      color: const Color(0xFF17C964),
                      route: '/ebu',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Prospects/Leads',
                      icon: Icons.assignment,
                      color: const Color(0xFFF31260),
                      route: '/nca',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Opportunities',
                      icon: Icons.trending_up,
                      color: const Color(0xFF7C3AED),
                      route: '/opportunities',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Calculators & FAQ',
                      icon: Icons.calculate,
                      color: const Color(0xFF10B981),
                      route: '/calculators',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Resources',
                      icon: Icons.menu_book,
                      color: const Color(0xFF7C3AED),
                      route: '/resources',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'MfdGoals',
                      icon: Icons.flag,
                      color: const Color(0xFFFF6B35),
                      route: '/mfd-goals',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'MFD Community',
                      icon: Icons.forum,
                      color: const Color(0xFFFF6B35),
                      route: '/community',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'WhatsApp Onboarding',
                      icon: Icons.chat,
                      color: const Color(0xFF25D366),
                      route: '/wa-onboarding',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Documents',
                      icon: Icons.folder_special,
                      color: const Color(0xFF6366F1),
                      route: '/documents',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Voice Journal',
                      icon: Icons.mic,
                      color: const Color(0xFF2563EB),
                      route: '/voice-journal',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Daily Updates',
                      icon: Icons.wb_sunny,
                      color: const Color(0xFF4F46E5),
                      route: '/daily-updates',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Rewards & Perks',
                      icon: Icons.card_giftcard,
                      color: const Color(0xFF7C3AED),
                      route: '/rewards',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Smart WhatsApp',
                      icon: Icons.chat,
                      color: const Color(0xFF25D366),
                      route: '/smart-whatsapp',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Growth Analysis',
                      icon: Icons.insights,
                      color: const Color(0xFF4F46E5),
                      route: '/growth-analysis',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Folio Reconciliation',
                      icon: Icons.sync_alt,
                      color: const Color(0xFF2563EB),
                      route: '/folio-reconciliation',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Client Stories',
                      icon: Icons.auto_stories,
                      color: const Color(0xFFF59E0B),
                      route: '/client-stories',
                    ),
                    const SizedBox(height: 8),
                    _buildNavItem(
                      label: 'Settings',
                      icon: Icons.settings,
                      color: const Color(0xFF9E9E9E),
                      route: '/settings',
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Logout Button
          Padding(
            padding: EdgeInsets.all(widget.isCollapsed ? 12 : 16),
            child: _buildLogoutButton(),
          ),
          
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required String label,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    final isActive = widget.currentRoute == route;
    
    return SidebarItem(
      label: label,
      icon: icon,
      color: color,
      isActive: isActive,
      isCollapsed: widget.isCollapsed,
      onTap: () {
        // Set navigation source for NCA and EBU routes when coming from sidebar
        if (route == '/nca' || route == '/ebu') {
          print('Sidebar: Navigating to $route with source=dashboard');
          NavigationService.setNavigationSource('dashboard');
        }
        context.go(route);
      },
    );
  }


  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.red.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _handleLogout,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: widget.isCollapsed ? 12 : 16,
              vertical: 12,
            ),
            child: Row(
              mainAxisAlignment: widget.isCollapsed 
                  ? MainAxisAlignment.center 
                  : MainAxisAlignment.start,
              children: [
                const Icon(
                  Icons.logout,
                  color: Colors.red,
                  size: 20,
                ),
                if (!widget.isCollapsed) ...[
                  const SizedBox(width: 12),
                  const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      try {
        print('LOGOUT: Starting logout process...');
        final authService = ref.read(authServiceProvider);
        
        // Check current user before logout
        final currentUser = authService.currentUser;
        print('LOGOUT: Current user before logout: ${currentUser?.id}');
        
        // Invalidate providers BEFORE logout to avoid disposal issues
        print('LOGOUT: Invalidating providers...');
        if (mounted) {
          // Invalidate all auth-related providers
          ref.invalidate(authStateProvider);
          ref.invalidate(currentUserProvider);
          ref.invalidate(isAuthenticatedProvider);
          ref.invalidate(userDisplayNameProvider);
          ref.invalidate(mfdProfileProvider);
          
          // Invalidate all data providers to clear cached data
          ref.invalidate(clientsProvider);
          
          // Force refresh the router to handle auth state changes
          ref.invalidate(routerProvider);
          
          print('LOGOUT: All providers invalidated');
        }
        
        // Sign out from Supabase
        await authService.signOut();
        print('LOGOUT: Supabase signOut completed');
        
        // Check user after logout
        final userAfterLogout = authService.currentUser;
        print('LOGOUT: Current user after logout: ${userAfterLogout?.id}');
        
        if (mounted) {
          print('LOGOUT: Navigating to login screen...');
          
          // Navigate to login screen and clear navigation stack
          context.go('/login');
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logged out successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          
          print('LOGOUT: Logout process completed successfully');
        }
      } catch (e) {
        print('Logout error: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logout failed: $e'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  void _showProfileOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profile Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFFD4AF37)),
              title: const Text('MFD Profile Setup'),
              subtitle: const Text('Complete your MFD profile'),
              onTap: () {
                Navigator.of(context).pop();
                context.go('/mfd-profile-setup');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Color(0xFFD4AF37)),
              title: const Text('View Profile'),
              subtitle: const Text('View your current profile'),
              onTap: () {
                Navigator.of(context).pop();
                context.go('/mfd-profile');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
