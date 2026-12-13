import 'dart:ui';

import 'package:flutter/material.dart';

/// Reusable glassmorphism container widget.
///
/// Wraps its [child] in a clipped rectangle with a frosted-glass backdrop
/// blur, a semi-transparent fill and a subtle white border.
///
/// Parameter names [blur] / [blurSigma] and [opacity] / [backgroundOpacity]
/// are accepted interchangeably for convenience.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;

  /// Blur sigma value. Use [blur] or [blurSigma] — they are equivalent.
  final double blurSigma;
  final Color? backgroundColor;

  /// Background fill opacity. Use [opacity] or [backgroundOpacity] — they are
  /// equivalent. Ignored when [backgroundColor] is provided.
  final double backgroundOpacity;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;

  /// Override the default white border colour.
  final Color? borderColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 16,
    // blur / blurSigma — accept either name
    double blur = 10,
    double blurSigma = 10,
    this.backgroundColor,
    // opacity / backgroundOpacity — accept either name
    double opacity = 0.15,
    double backgroundOpacity = 0.15,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderColor,
  })  : blurSigma = blur != 10 ? blur : blurSigma,
        backgroundOpacity = opacity != 0.15 ? opacity : backgroundOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = backgroundColor ??
        (isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(backgroundOpacity));
    final effectiveBorderColor =
        borderColor ?? Colors.white.withOpacity(isDark ? 0.12 : 0.20);

    return Container(
      margin: margin,
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: effectiveBorderColor,
                width: 1.0,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A higher-level glass card with built-in padding and elevation-like shadow.
///
/// Use this for larger content areas (featured cards, dialogs, panels).
///
/// Parameter names [blur] / [blurSigma] and [opacity] / [backgroundOpacity]
/// are accepted interchangeably.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;

  /// Blur sigma value. Use [blur] or [blurSigma] — they are equivalent.
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Color? tintColor;

  /// Background fill opacity. Use [opacity] or [backgroundOpacity] — they are
  /// equivalent. Ignored when [tintColor] is provided.
  final double backgroundOpacity;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    // blur / blurSigma — accept either name
    double blur = 15,
    double blurSigma = 15,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.tintColor,
    // opacity / backgroundOpacity — accept either name
    double opacity = 0.15,
    double backgroundOpacity = 0.15,
  })  : blurSigma = blur != 15 ? blur : blurSigma,
        backgroundOpacity = opacity != 0.15 ? opacity : backgroundOpacity;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = tintColor?.withOpacity(backgroundOpacity) ??
        (isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(backgroundOpacity));
    final borderColor =
        Colors.white.withOpacity(isDark ? 0.10 : 0.20);

    Widget card = Container(
      margin: margin,
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );

    if (onTap != null) {
      card = GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}

/// Full-screen purple-to-blue gradient that sits behind all content.
///
/// Wrap your root scaffold or the entire app with this to get the
/// glassy-purple aesthetic shown in the design reference.
class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  Color(0xFF1A1030),
                  Color(0xFF1E1545),
                  Color(0xFF15103A),
                  Color(0xFF0D1B3E),
                ]
              : const [
                  Color(0xFFE8DEFF),
                  Color(0xFFD4C5FF),
                  Color(0xFFC7B8FF),
                  Color(0xFFB8D4FF),
                ],
          stops: const [0.0, 0.35, 0.65, 1.0],
        ),
      ),
      child: child,
    );
  }
}
