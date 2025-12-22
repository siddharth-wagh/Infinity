import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../services/admin_auth_service.dart';
import '../../services/supabase_data_service.dart';
import '../../data/providers.dart';
import '../../widgets/time_picker_clock.dart';
import 'add_mfd_dialog.dart';
import 'edit_mfd_dialog.dart';
import 'link_existing_mfd_dialog.dart';

/// Admin Dashboard for managing MFDs and system overview
class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  // Premium color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepBlue = Color(0xFF1E3A8A);
  static const Color softWhite = Color(0xFFFAFAFA);
  static const Color subtleGrey = Color(0xFF6B7280);
  static const Color successGreen = Color(0xFF10B981);
  static const Color warningOrange = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color adminPurple = Color(0xFF8B5CF6);
  static const Color adminTeal = Color(0xFF14B8A6);
  
  @override
  Widget build(BuildContext context) {
    final AsyncValue<Map<String, dynamic>?> adminAsync = ref.watch(adminAuthStateProvider);
    final AsyncValue<List<Map<String, dynamic>>> mfdsAsync = ref.watch(managedMfdsProvider);
    final AsyncValue<Map<String, dynamic>> statsAsync = ref.watch(adminStatisticsProvider);
    
    // Debug logging
    print('ADMIN_DASHBOARD: Admin async state: ${adminAsync.runtimeType}');
    adminAsync.when(
      data: (admin) => print('ADMIN_DASHBOARD: Admin data: $admin'),
      loading: () => print('ADMIN_DASHBOARD: Admin loading...'),
      error: (error, _) => print('ADMIN_DASHBOARD: Admin error: $error'),
    );
    
    // If admin data is null, try to refresh the provider
    if (adminAsync.hasValue && adminAsync.value == null) {
      print('ADMIN_DASHBOARD: Admin data is null, refreshing provider...');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.invalidate(adminAuthStateProvider);
      });
    }

    return Scaffold(
      backgroundColor: softWhite,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              softWhite,
              softWhite.withOpacity(0.95),
              softWhite.withOpacity(0.9),
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // Modern Admin App Bar
            SliverAppBar(
              expandedHeight: 140,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.98),
                        Colors.white.withOpacity(0.95),
                        Colors.white.withOpacity(0.92),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [adminPurple, adminTeal],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: adminPurple.withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                                BoxShadow(
                                  color: adminTeal.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'MFD Admin Portal',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: deepBlue,
                                    letterSpacing: -0.8,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Manage your MFD network',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: subtleGrey,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildOfficeTimingsHeader(),
                              ],
                            ),
                          ),
                          _buildAppBarActions(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Main Content
            SliverToBoxAdapter(
              child: adminAsync.when(
                data: (admin) {
                  if (admin == null) {
                    return const Center(
                      child: Text('⚠️ No admin data found.'),
                    );
                  }
                  return _buildAdminDashboard(context, admin, mfdsAsync, statsAsync);
                },
                loading: () => _buildLoadingState(),
                error: (error, _) => Center(
                  child: Text('❌ Error loading admin data: $error'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBarActions(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildActionButton(
          icon: Icons.add_rounded,
          onPressed: () => _showAddMfdDialog(),
          tooltip: 'Add New MFD',
        ),
        const SizedBox(width: 8),
        _buildActionButton(
          icon: Icons.link_rounded,
          onPressed: () => _showLinkExistingMfdDialog(),
          tooltip: 'Link Existing MFD',
        ),
        const SizedBox(width: 8),
        _buildActionButton(
          icon: Icons.settings_rounded,
          onPressed: () => context.push('/mfd-admin-settings'),
          tooltip: 'Admin Settings',
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.more_vert_rounded, size: 20),
          ),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'profile',
              child: ListTile(
                leading: Icon(Icons.person_rounded),
                title: Text('My Profile'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'logout',
              child: ListTile(
                leading: Icon(Icons.logout_rounded, color: Colors.red),
                title: Text('Sign Out', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: primaryGold.withOpacity(0.3),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGold.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 22, color: primaryGold),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminDashboard(BuildContext context, Map<String, dynamic> admin, AsyncValue<List<Map<String, dynamic>>> mfdsAsync, AsyncValue<Map<String, dynamic>> statsAsync) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(managedMfdsProvider);
        ref.invalidate(adminStatisticsProvider);
        ref.invalidate(mfdTimingsProvider);
      },
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Admin Info Card
            _buildPremiumAdminInfoCard(admin),
            
            const SizedBox(height: 32),
            
            // Statistics Cards
            statsAsync.when(
              data: (stats) => _buildPremiumStatisticsCards(stats),
              loading: () => _buildStatisticsLoading(),
              error: (error, _) => _buildStatisticsError(error),
            ),
            
            const SizedBox(height: 32),
            
            // Office Timings Section
            _buildOfficeTimingsSection(),
            
            const SizedBox(height: 32),
            
            // Analytics Dashboard Section
            _buildAnalyticsDashboardSection(admin['id'] as String),
            
            const SizedBox(height: 32),
            
            // MFDs Management Section
            _buildMfdsManagementSection(mfdsAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Icon(Icons.error_rounded, size: 64, color: Colors.red[400]),
          ),
          const SizedBox(height: 24),
          const Text(
            'Admin access required',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Please sign in with an admin account',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B7BFF)),
          ),
          SizedBox(height: 16),
          Text(
            'Loading admin dashboard...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMfdsManagementSection(AsyncValue<List<Map<String, dynamic>>> mfdsAsync) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Managed MFDs',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
                letterSpacing: -0.5,
              ),
            ),
            Row(
              children: [
                _buildPremiumButton(
                  icon: Icons.add_rounded,
                  label: 'Add New',
                  onPressed: () => _showAddMfdDialog(),
                  color: const Color(0xFF00C896),
                ),
                const SizedBox(width: 12),
                _buildPremiumButton(
                  icon: Icons.link_rounded,
                  label: 'Link Existing',
                  onPressed: () => _showLinkExistingMfdDialog(),
                  color: const Color(0xFF9B7BFF),
                ),
              ],
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // MFDs List
        mfdsAsync.when(
          data: (mfds) => _buildPremiumMfdsList(mfds),
          loading: () => _buildMfdsLoading(),
          error: (error, _) => _buildMfdsError(error),
        ),
      ],
    );
  }

  Widget _buildPremiumButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfficeTimingsHeader() {
    final timingsAsync = ref.watch(mfdTimingsProvider);
    
    return timingsAsync.when(
      data: (timings) {
        if (timings == null) {
          return const SizedBox.shrink();
        }
        
        final openingTime = timings['opening_time'] as String?;
        final closingTime = timings['closing_time'] as String?;
        final breakStart = timings['break_start'] as String?;
        final breakEnd = timings['break_end'] as String?;
        
        if (openingTime == null && closingTime == null && breakStart == null && breakEnd == null) {
          return const SizedBox.shrink();
        }
        
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: adminPurple.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: adminPurple.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.access_time, size: 14, color: adminPurple),
              const SizedBox(width: 6),
              Text(
                'Office Hours: ${openingTime ?? '--'} - ${closingTime ?? '--'}',
                style: TextStyle(
                  fontSize: 12,
                  color: adminPurple,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (breakStart != null || breakEnd != null) ...[
                const SizedBox(width: 8),
                Text(
                  '| Break: ${breakStart ?? '--'} - ${breakEnd ?? '--'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: adminPurple,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  Widget _buildPremiumAdminInfoCard(admin) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.98),
            Colors.white.withOpacity(0.95),
            Colors.white.withOpacity(0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 60,
            offset: const Offset(0, 24),
          ),
        ],
        border: Border.all(
          color: adminPurple.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Admin Avatar
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [adminPurple, adminTeal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: adminPurple.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: adminTeal.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                admin['admin_name']?.toString().substring(0, 1).toUpperCase() ?? 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 24),
          
          // Admin Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      admin['admin_name'] ?? 'Admin User',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: deepBlue,
                        letterSpacing: -0.8,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [successGreen, successGreen.withOpacity(0.8)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: successGreen.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Text(
                        'MFD_ADMIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  admin['admin_company'] ?? 'Administrator',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                Text(
                  admin['admin_email'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w400,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 16, color: Colors.grey[400]),
                    const SizedBox(width: 6),
                    Text(
                      'Last active: ${DateTime.now().toString().split(' ')[0]}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Settings Icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.settings_rounded,
              color: Colors.grey[600],
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumStatisticsCards(stats) {
    final cards = [
      {
        'title': 'Total MFDs',
        'value': stats['total_mfds']?.toString() ?? '0',
        'icon': Icons.people_rounded,
        'color': adminTeal,
        'gradient': [adminTeal, adminTeal.withOpacity(0.8)],
      },
      {
        'title': 'Active MFDs',
        'value': stats['active_mfds']?.toString() ?? '0',
        'icon': Icons.check_circle_rounded,
        'color': successGreen,
        'gradient': [successGreen, successGreen.withOpacity(0.8)],
      },
      {
        'title': 'Total Clients',
        'value': stats['total_clients']?.toString() ?? '0',
        'icon': Icons.person_rounded,
        'color': adminPurple,
        'gradient': [adminPurple, adminPurple.withOpacity(0.8)],
      },
      {
        'title': 'Total Tasks',
        'value': stats['total_tasks']?.toString() ?? '0',
        'icon': Icons.task_rounded,
        'color': warningOrange,
        'gradient': [warningOrange, warningOrange.withOpacity(0.8)],
      },
    ];

    return Column(
      children: [
        // First row - 2 cards
        Row(
          children: [
            Expanded(child: _buildStructuredStatCard(cards[0])),
            const SizedBox(width: 16),
            Expanded(child: _buildStructuredStatCard(cards[1])),
          ],
        ),
        const SizedBox(height: 16),
        // Second row - 2 cards
        Row(
          children: [
            Expanded(child: _buildStructuredStatCard(cards[2])),
            const SizedBox(width: 16),
            Expanded(child: _buildStructuredStatCard(cards[3])),
          ],
        ),
      ],
    );
  }

  Widget _buildStructuredStatCard(Map<String, dynamic> card) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: (card['color'] as Color).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (card['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  card['icon'] as IconData,
                  color: card['color'] as Color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  card['title'] as String,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: subtleGrey,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            card['value'] as String,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: deepBlue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumStatCard(Map<String, dynamic> card) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: card['gradient']),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: card['color'].withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  card['icon'],
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.trending_up_rounded,
                color: Colors.grey[400],
                size: 16,
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Text(
            card['value'],
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2937),
              letterSpacing: -1,
            ),
          ),
          
          const SizedBox(height: 4),
          
          Text(
            card['title'],
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumMfdsList(List<Map<String, dynamic>> mfds) {
    if (mfds.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: mfds.asMap().entries.map((entry) {
        final index = entry.key;
        final mfd = entry.value;
        return Padding(
          padding: EdgeInsets.only(bottom: index < mfds.length - 1 ? 16 : 0),
          child: _buildStructuredMfdCard(mfd, index),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9B7BFF), Color(0xFF8BD5FF)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              color: Colors.white,
              size: 48,
            ),
          ),
          
          const SizedBox(height: 24),
          
          const Text(
            'No MFDs managed yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Start by adding new MFDs or linking existing ones',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPremiumButton(
                icon: Icons.add_rounded,
                label: 'Add New',
                onPressed: () => _showAddMfdDialog(),
                color: const Color(0xFF00C896),
              ),
              const SizedBox(width: 16),
              _buildPremiumButton(
                icon: Icons.link_rounded,
                label: 'Link Existing',
                onPressed: () => _showLinkExistingMfdDialog(),
                color: const Color(0xFF9B7BFF),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStructuredMfdCard(Map<String, dynamic> mfd, int index) {
    return Container(
      padding: const EdgeInsets.all(20),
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
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: Text(
                (mfd['name'] as String).isNotEmpty 
                    ? (mfd['name'] as String)[0].toUpperCase()
                    : 'M',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // MFD Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mfd['name'] as String,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mfd['email'] as String,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: (mfd['is_active'] as bool) 
                            ? Colors.green[50] 
                            : Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        (mfd['is_active'] as bool) ? 'Active' : 'Inactive',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: (mfd['is_active'] as bool) 
                              ? Colors.green[700] 
                              : Colors.red[700],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (mfd['client_count'] != null)
                      Text(
                        '${mfd['client_count']} clients',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          // Actions
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'view',
                child: Row(
                  children: [
                    Icon(Icons.visibility, size: 18),
                    SizedBox(width: 8),
                    Text('View'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'deactivate',
                child: Row(
                  children: [
                    Icon(Icons.block, size: 18),
                    SizedBox(width: 8),
                    Text('Deactivate'),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.more_vert,
                size: 20,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumMfdCard(Map<String, dynamic> mfd, int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200 + (index * 100)),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // MFD Avatar
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00C896), Color(0xFF00A67E)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C896).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                mfd['name']?.toString().substring(0, 1).toUpperCase() ?? 'M',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: 20),
          
          // MFD Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mfd['name'] ?? 'Unknown MFD',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                
                const SizedBox(height: 4),
                
                Text(
                  mfd['email'] ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w400,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: mfd['is_active'] == true ? Colors.green[50] : Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        mfd['is_active'] == true ? 'Active' : 'Inactive',
                        style: TextStyle(
                          color: mfd['is_active'] == true ? Colors.green[700] : Colors.red[700],
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.people_rounded, size: 14, color: Colors.blue[700]),
                          const SizedBox(width: 4),
                          Text(
                            '${mfd['actual_client_count'] ?? 0} clients',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (mfd['clients_with_goals'] != null && mfd['clients_with_goals'] > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.flag_rounded, size: 14, color: Colors.purple[700]),
                            const SizedBox(width: 4),
                            Text(
                              '${mfd['clients_with_goals']} with goals',
                              style: TextStyle(
                                color: Colors.purple[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          
          // Actions
          Row(
            children: [
              _buildMfdActionButton(
                icon: Icons.edit_rounded,
                onPressed: () => _showEditMfdDialog(mfd),
                color: Colors.blue[600]!,
              ),
              const SizedBox(width: 8),
              _buildMfdActionButton(
                icon: Icons.visibility_rounded,
                onPressed: () => _viewMfdDetails(mfd),
                color: Colors.green[600]!,
              ),
              const SizedBox(width: 8),
              _buildMfdActionButton(
                icon: Icons.block_rounded,
                onPressed: () => _deactivateMfd(mfd),
                color: Colors.red[600]!,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMfdActionButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }

  // Office Timings Section
  Widget _buildOfficeTimingsSection() {
    final timingsAsync = ref.watch(mfdTimingsProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Office Timings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        timingsAsync.when(
          data: (timings) => _buildOfficeTimingsForm(timings),
          loading: () => _buildOfficeTimingsLoading(),
          error: (error, _) => _buildOfficeTimingsForm(null),
        ),
      ],
    );
  }

  Widget _buildOfficeTimingsForm(Map<String, dynamic>? timings) {
    return _OfficeTimingsFormWidget(
      initialTimings: timings,
      onSave: () {
        ref.invalidate(mfdTimingsProvider);
      },
    );
  }

  Widget _buildOfficeTimingsLoading() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  // Analytics Dashboard Section
  Widget _buildAnalyticsDashboardSection(String adminId) {
    final analyticsAsync = ref.watch(adminDashboardAnalyticsProvider(adminId));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analytics Dashboard',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        analyticsAsync.when(
          data: (analytics) => _buildAnalyticsGrid(analytics),
          loading: () => _buildAnalyticsLoading(),
          error: (error, _) => _buildAnalyticsError(error),
        ),
      ],
    );
  }

  Widget _buildAnalyticsGrid(Map<String, dynamic> analytics) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1400 ? 4 : (constraints.maxWidth > 900 ? 3 : 2);
        
        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.4,
          children: [
            _buildAnimatedMetricCard(
              'Today\'s Tasks',
              '${analytics['today_tasks']} (${analytics['today_tasks_percentage'].toStringAsFixed(0)}% done)',
              Icons.task_alt_rounded,
              Colors.indigo,
              subtitle: '${analytics['today_tasks_completed']} completed',
            ),
            _buildAnimatedMetricCard(
              'Avg Turnaround',
              '${analytics['avg_turnaround'].toStringAsFixed(1)} days',
              Icons.timer_rounded,
              Colors.blue,
              subtitle: 'Task completion time',
            ),
            _buildAnimatedMetricCard(
              'Total Goals',
              '${analytics['total_goals']}',
              Icons.flag_rounded,
              Colors.purple,
              subtitle: '${analytics['not_reached_goals']} not reached',
            ),
            _buildAnimatedMetricCard(
              'Total Clients',
              '${analytics['total_clients']}',
              Icons.people_rounded,
              Colors.teal,
              subtitle: '${analytics['clients_with_goals']} with goals',
            ),
            _buildAnimatedMetricCard(
              'Late Tasks',
              '${analytics['late_tasks']}',
              Icons.warning_rounded,
              warningOrange,
              subtitle: 'Overdue tasks',
            ),
            _buildAnimatedMetricCard(
              'Late Touchpoints',
              '${analytics['late_touchpoints']}',
              Icons.alarm_off_rounded,
              errorRed,
              subtitle: 'Missed touchpoints',
            ),
            _buildAnimatedMetricCard(
              'Active MFDs',
              '${analytics['total_mfds']}',
              Icons.people_outline_rounded,
              successGreen,
              subtitle: 'Under management',
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedMetricCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    String? subtitle,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: Card(
          elevation: 4,
          shadowColor: color.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white,
                  color.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: color.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: color, size: 28),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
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

  Widget _buildAnalyticsLoading() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B7BFF)),
        ),
      ),
    );
  }

  Widget _buildAnalyticsError(Object error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: Colors.red[400]),
          const SizedBox(height: 16),
          const Text(
            'Error loading analytics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Dialog Methods
  void _showAddMfdDialog() {
    showDialog(
      context: context,
      builder: (context) => const AddMfdDialog(),
    );
  }

  void _showLinkExistingMfdDialog() {
    showDialog(
      context: context,
      builder: (context) => const LinkExistingMfdDialog(),
    );
  }

  void _showEditMfdDialog(Map<String, dynamic> mfd) {
    showDialog(
      context: context,
      builder: (context) => EditMfdDialog(mfd: mfd),
    );
  }

  void _viewMfdDetails(Map<String, dynamic> mfd) {
    // TODO: Implement MFD details view
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Viewing details for ${mfd['name']}'),
        backgroundColor: const Color(0xFF00C896),
      ),
    );
  }

  void _deactivateMfd(Map<String, dynamic> mfd) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate MFD'),
        content: Text('Are you sure you want to deactivate ${mfd['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement deactivation logic
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${mfd['name']} has been deactivated'),
                  backgroundColor: Colors.red[600],
                ),
              );
            },
            child: const Text('Deactivate', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'profile':
        // TODO: Navigate to profile
        break;
      case 'logout':
        _handleLogout();
        break;
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final adminService = ref.read(adminAuthServiceProvider);
                await adminService.adminSignOut();
                
                if (mounted) {
                  // Let the router handle the redirect based on the admin logout flag
                  // Don't navigate directly - let the auth state change trigger the router
                  print('ADMIN_DASHBOARD: Admin sign out completed, letting router handle redirect');
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error signing out: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Loading and Error States
  Widget _buildStatisticsLoading() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 4,
      itemBuilder: (context, index) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B7BFF)),
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsError(error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.error_rounded, color: Colors.red[400], size: 32),
          const SizedBox(height: 12),
          Text(
            'Failed to load statistics',
            style: TextStyle(
              color: Colors.red[700],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: TextStyle(color: Colors.red[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMfdsLoading() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF9B7BFF)),
          ),
        ),
      ),
    );
  }

  Widget _buildMfdsError(error) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(Icons.error_rounded, color: Colors.red[400], size: 32),
          const SizedBox(height: 12),
          Text(
            'Failed to load MFDs',
            style: TextStyle(
              color: Colors.red[700],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: TextStyle(color: Colors.red[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Office Timings Form Widget
class _OfficeTimingsFormWidget extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialTimings;
  final VoidCallback onSave;

  const _OfficeTimingsFormWidget({
    required this.initialTimings,
    required this.onSave,
  });

  @override
  ConsumerState<_OfficeTimingsFormWidget> createState() => _OfficeTimingsFormWidgetState();
}

class _OfficeTimingsFormWidgetState extends ConsumerState<_OfficeTimingsFormWidget> {
  static const Color _adminPurple = Color(0xFF8B5CF6);
  TimeOfDay? _openingTime;
  TimeOfDay? _closingTime;
  TimeOfDay? _breakStart;
  TimeOfDay? _breakEnd;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadInitialTimings();
  }

  void _loadInitialTimings() {
    if (widget.initialTimings != null) {
      final timings = widget.initialTimings!;
      _openingTime = _parseTimeString(timings['opening_time'] as String?);
      _closingTime = _parseTimeString(timings['closing_time'] as String?);
      _breakStart = _parseTimeString(timings['break_start'] as String?);
      _breakEnd = _parseTimeString(timings['break_end'] as String?);
    }
  }

  TimeOfDay? _parseTimeString(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return null;
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      print('Error parsing time string: $timeStr - $e');
    }
    return null;
  }

  String? _formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return null;
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveTimings() async {
    if (_isSaving) return;

    setState(() => _isSaving = true);

    try {
      final supabaseService = ref.read(supabaseDataServiceProvider);
      await supabaseService.saveMfdTimings(
        openingTime: _formatTimeOfDay(_openingTime),
        closingTime: _formatTimeOfDay(_closingTime),
        breakStart: _formatTimeOfDay(_breakStart),
        breakEnd: _formatTimeOfDay(_breakEnd),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Office timings saved successfully!'),
            backgroundColor: Color(0xFF10B981),
          ),
        );
        widget.onSave();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving timings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time, color: _adminPurple, size: 24),
              const SizedBox(width: 12),
              const Text(
                'Set Office Hours',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TimePickerClock(
                  label: 'Opening Time',
                  initialTime: _openingTime,
                  isAllDay: false,
                  onTimeChanged: (time) {
                    setState(() => _openingTime = time);
                  },
                  onAllDayChanged: (_) {},
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: TimePickerClock(
                  label: 'Closing Time',
                  initialTime: _closingTime,
                  isAllDay: false,
                  onTimeChanged: (time) {
                    setState(() => _closingTime = time);
                  },
                  onAllDayChanged: (_) {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TimePickerClock(
                  label: 'Break Start',
                  initialTime: _breakStart,
                  isAllDay: false,
                  onTimeChanged: (time) {
                    setState(() => _breakStart = time);
                  },
                  onAllDayChanged: (_) {},
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: TimePickerClock(
                  label: 'Break End',
                  initialTime: _breakEnd,
                  isAllDay: false,
                  onTimeChanged: (time) {
                    setState(() => _breakEnd = time);
                  },
                  onAllDayChanged: (_) {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveTimings,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Saving...' : 'Save Timings'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: _adminPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}