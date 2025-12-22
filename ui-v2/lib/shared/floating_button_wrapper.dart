import 'package:flutter/material.dart';
import '../features/shardul/widgets/shardul_floating_button.dart';
import '../widgets/home_floating_button.dart';

/// Configuration for floating buttons
enum FloatingButtonType {
  shardul,
  home,
}

/// Configurable wrapper widget that adds floating buttons to any screen
/// Allows customization of which floating buttons to show
class FloatingButtonWrapper extends StatelessWidget {
  final Widget child;
  final List<FloatingButtonType> buttons;
  final bool showShardul;
  final bool showHome;

  const FloatingButtonWrapper({
    super.key,
    required this.child,
    this.buttons = const [FloatingButtonType.shardul, FloatingButtonType.home],
    this.showShardul = true,
    this.showHome = false,
  });

  /// Convenience constructor for showing only the home button
  const FloatingButtonWrapper.homeOnly({
    super.key,
    required this.child,
  }) : buttons = const [FloatingButtonType.home],
       showShardul = false,
       showHome = true;

  /// Convenience constructor for showing only the shardul button
  const FloatingButtonWrapper.shardulOnly({
    super.key,
    required this.child,
  }) : buttons = const [FloatingButtonType.shardul],
       showShardul = true,
       showHome = false;

  @override
  Widget build(BuildContext context) {
    final List<Widget> floatingButtons = [];

    if (showShardul && buttons.contains(FloatingButtonType.shardul)) {
      floatingButtons.add(const ShardulFloatingButton());
    }

    if (showHome && buttons.contains(FloatingButtonType.home)) {
      floatingButtons.add(const HomeFloatingButton());
    }

    return Stack(
      children: [
        child,
        ...floatingButtons,
      ],
    );
  }
}




import '../widgets/home_floating_button.dart';

/// Configuration for floating buttons
enum FloatingButtonType {
  shardul,
  home,
}

/// Configurable wrapper widget that adds floating buttons to any screen
/// Allows customization of which floating buttons to show
class FloatingButtonWrapper extends StatelessWidget {
  final Widget child;
  final List<FloatingButtonType> buttons;
  final bool showShardul;
  final bool showHome;

  const FloatingButtonWrapper({
    super.key,
    required this.child,
    this.buttons = const [FloatingButtonType.shardul, FloatingButtonType.home],
    this.showShardul = true,
    this.showHome = false,
  });

  /// Convenience constructor for showing only the home button
  const FloatingButtonWrapper.homeOnly({
    super.key,
    required this.child,
  }) : buttons = const [FloatingButtonType.home],
       showShardul = false,
       showHome = true;

  /// Convenience constructor for showing only the shardul button
  const FloatingButtonWrapper.shardulOnly({
    super.key,
    required this.child,
  }) : buttons = const [FloatingButtonType.shardul],
       showShardul = true,
       showHome = false;

  @override
  Widget build(BuildContext context) {
    final List<Widget> floatingButtons = [];

    if (showShardul && buttons.contains(FloatingButtonType.shardul)) {
      floatingButtons.add(const ShardulFloatingButton());
    }

    if (showHome && buttons.contains(FloatingButtonType.home)) {
      floatingButtons.add(const HomeFloatingButton());
    }

    return Stack(
      children: [
        child,
        ...floatingButtons,
      ],
    );
  }
}























