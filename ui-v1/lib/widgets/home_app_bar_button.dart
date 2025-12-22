import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// App bar action button that navigates to the dashboard
/// Can be easily added to any AppBar's actions list
class HomeAppBarButton extends StatelessWidget {
  final Color? iconColor;
  final String? tooltip;

  const HomeAppBarButton({
    super.key,
    this.iconColor,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.home_rounded,
        color: iconColor ?? Theme.of(context).colorScheme.onSurface,
      ),
      tooltip: tooltip ?? 'Go to Dashboard',
      onPressed: () {
        context.go('/dashboard');
      },
    );
  }
}

/// Extension to easily add home button to AppBar
extension AppBarHomeExtension on AppBar {
  /// Adds a home button to the AppBar actions
  AppBar withHomeButton({
    Color? iconColor,
    String? tooltip,
  }) {
    return AppBar(
      title: title,
      leading: leading,
      actions: [
        ...(actions ?? []),
        HomeAppBarButton(
          iconColor: iconColor,
          tooltip: tooltip,
        ),
      ],
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      elevation: elevation,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      shape: shape,
      centerTitle: centerTitle,
      titleSpacing: titleSpacing,
      toolbarOpacity: toolbarOpacity,
      bottomOpacity: bottomOpacity,
      toolbarHeight: toolbarHeight,
      leadingWidth: leadingWidth,
      automaticallyImplyLeading: automaticallyImplyLeading,
      flexibleSpace: flexibleSpace,
      bottom: bottom,
      primary: primary,
      excludeHeaderSemantics: excludeHeaderSemantics,
      titleTextStyle: titleTextStyle,
      toolbarTextStyle: toolbarTextStyle,
      systemOverlayStyle: systemOverlayStyle,
    );
  }
}



































