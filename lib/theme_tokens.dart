import 'package:flutter/material.dart';

class AppTokens extends ThemeExtension<AppTokens> {
  final double radiusButton;
  final double radiusCard;
  final double spacing;
  final Duration transitionFast;
  final Duration transitionNormal;

  const AppTokens({
    required this.radiusButton,
    required this.radiusCard,
    required this.spacing,
    required this.transitionFast,
    required this.transitionNormal,
  });

  @override
  AppTokens copyWith({
    double? radiusButton,
    double? radiusCard,
    double? spacing,
    Duration? transitionFast,
    Duration? transitionNormal,
  }) => AppTokens(
        radiusButton: radiusButton ?? this.radiusButton,
        radiusCard: radiusCard ?? this.radiusCard,
        spacing: spacing ?? this.spacing,
        transitionFast: transitionFast ?? this.transitionFast,
        transitionNormal: transitionNormal ?? this.transitionNormal,
      );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      radiusButton: lerpDouble(radiusButton, other.radiusButton, t)!,
      radiusCard: lerpDouble(radiusCard, other.radiusCard, t)!,
      spacing: lerpDouble(spacing, other.spacing, t)!,
      transitionFast: lerpDuration(transitionFast, other.transitionFast, t),
      transitionNormal: lerpDuration(transitionNormal, other.transitionNormal, t),
    );
  }

  static double? lerpDouble(double a, double b, double t) => a + (b - a) * t;
  static Duration lerpDuration(Duration a, Duration b, double t) =>
      Duration(milliseconds: (a.inMilliseconds + (b.inMilliseconds - a.inMilliseconds) * t).round());
}













