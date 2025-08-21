import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NcaEbuSelectionScreen extends StatelessWidget {
  const NcaEbuSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth <= 450; // 325/375/425 fall in here
    // Card sizing based on screen width
    final double horizontalPadding = isSmall ? 12 : 24;
    final double cardWidth = isSmall ? (screenWidth - (horizontalPadding * 2)) : 240;
    final double cardHeight = isSmall ? 140 : 240;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Module'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(horizontalPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Choose a module to work with',
                style: isSmall ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isSmall ? 20 : 40),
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
                    title: 'NCA',
                    subtitle: 'New Client Acquisition',
                    icon: Icons.person_add,
                    color: theme.colorScheme.primary,
                    onTap: () => context.go('/nca'),
                    width: cardWidth,
                    height: cardHeight,
                  ),
                  _buildModuleCard(
                    context,
                    title: 'EBU',
                    subtitle: 'Existing Business Update',
                    icon: Icons.business,
                    color: theme.colorScheme.secondary,
                    onTap: () => context.go('/ebu'),
                    width: cardWidth,
                    height: cardHeight,
                  ),
                ],
              ),
            ],
          ),
        ),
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
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: effectiveWidth,
          height: isSmall ? null : effectiveHeight,
          padding: EdgeInsets.all(isSmall ? 14 : 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: avatarRadius,
                backgroundColor: color.withOpacity(0.2),
                child: Icon(
                  icon,
                  size: iconSize,
                  color: color,
                ),
              ),
              SizedBox(height: isSmall ? 10 : 24),
              Text(
                title,
                style: (isSmall ? theme.textTheme.titleMedium : theme.textTheme.headlineMedium)?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: isSmall ? 6 : 8),
              Text(
                subtitle,
                style: (isSmall ? theme.textTheme.bodyMedium : theme.textTheme.bodyLarge)?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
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

