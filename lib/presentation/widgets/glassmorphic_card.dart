import 'dart:ui';
import 'package:flutter/material.dart';

class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final BorderRadius borderRadius;
  final Gradient? borderGradient;
  final Gradient? backgroundGradient;
  final EdgeInsets padding;

  const GlassmorphicCard({
    super.key,
    required this.child,
    this.blur = 15.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.borderGradient,
    this.backgroundGradient,
    this.padding = const EdgeInsets.all(20.0),
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final bgGradient = backgroundGradient ?? (isDarkMode
        ? LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.15),
        Colors.white.withOpacity(0.05),
      ],
    )
        : LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.85),
        Colors.white.withOpacity(0.7),
      ],
    ));

    final brdGradient = borderGradient ?? (isDarkMode
        ? LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.3),
        Colors.white.withOpacity(0.1),
      ],
    )
        : LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(0.9),
        Colors.white.withOpacity(0.7),
      ],
    ));

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: const EdgeInsets.all(1.0),
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            gradient: brdGradient,
          ),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: bgGradient,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}