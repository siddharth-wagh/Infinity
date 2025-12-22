import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme.dart';

class NcaEbuSelectionScreen extends StatelessWidget {
  const NcaEbuSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmall = screenSize.width <= 450;
    final double horizontalPadding = isSmall ? 16.0 : 24.0;
    final double cardWidth = isSmall ? 200.0 : 240.0;
    final double cardHeight = isSmall ? 200.0 : 240.0;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.05),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
          onPressed: () => context.go('/dashboard'),
          tooltip: 'Back to Dashboard',
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.apps, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Module Selection',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          // Main content
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Choose a module to work with',
                          style: TextStyle(
                            fontSize: isSmall ? 20 : 28,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Select the module you want to access',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmall ? 32 : 48),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildModuleCard(
                        context,
                        title: 'Dashboard',
                        subtitle: 'Overview & Analytics',
                        icon: Icons.dashboard,
                        color: theme.colorScheme.tertiary,
                        onTap: () => context.go('/dashboard'),
                        width: cardWidth,
                        height: cardHeight,
                      ),
                      _buildModuleCard(
                        context,
                        title: 'Broker Diary',
                        subtitle: 'NCA & EBU Management',
                        icon: Icons.calendar_today,
                        color: theme.colorScheme.primary,
                        onTap: () => context.go('/broker-diary'),
                        width: cardWidth,
                        height: cardHeight,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          

        ],
      ),
    );
  }

  Widget _buildModuleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    double? width,
    double? height,
  }) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmall = screenSize.width <= 450;
    final double effectiveWidth = width ?? 240;
    final double effectiveHeight = height ?? 240;
    final double avatarRadius = isSmall ? 26 : 40;
    final double iconSize = isSmall ? 28 : 48;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: effectiveWidth,
        height: effectiveHeight, // Always use fixed height to prevent overflow
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Container(
          padding: EdgeInsets.all(isSmall ? 20 : 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: color.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  icon,
                  size: iconSize + 8,
                  color: color,
                ),
              ),
              SizedBox(height: isSmall ? 16 : 24),
              Text(
                title,
                style: TextStyle(
                  fontSize: isSmall ? 18 : 22,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isSmall ? 8 : 12),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isSmall ? 13 : 15,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

