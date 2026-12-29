import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/noor_colors.dart';

/// Saturation color filter matrix (1.6 = 160% saturation) to match CSS
/// `backdrop-filter: blur(24px) saturate(160%)`.
List<double> _saturationMatrix(double sat) {
  final invSat = 1.0 - sat;
  final r = 0.2126 * invSat;
  final g = 0.7152 * invSat;
  final b = 0.0722 * invSat;
  return <double>[
    r + sat, g, b, 0, 0,
    r, g + sat, b, 0, 0,
    r, g, b + sat, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

final ColorFilter _saturate160 = ColorFilter.matrix(_saturationMatrix(1.6));

/// Core liquid glass surface matching design/noor-ui.html.
/// Set [reducedBlur] to true on slower phones to lower GPU cost.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(32)),
    this.padding = EdgeInsets.zero,
    this.width,
    this.height,
    this.fillColor = NoorColors.glassFill,
    this.reducedBlur = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double? height;
  final Color fillColor;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    final sigma = reducedBlur ? 10.0 : 24.0;
    final filter = reducedBlur
        ? ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
        : ImageFilter.compose(
            outer: _saturate160,
            inner: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: NoorColors.glassShadow,
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: filter,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: borderRadius,
              border: Border.all(
                color: NoorColors.glassBorder,
                width: 1,
              ),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.06, 1.0],
                colors: [
                  Color(0x2EFFFFFF),
                  Color(0x00FFFFFF),
                  Color(0x00FFFFFF),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.height,
    this.radius = 32,
    this.reducedBlur = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? height;
  final double radius;
  final bool reducedBlur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final surface = GlassSurface(
      borderRadius: BorderRadius.circular(radius),
      padding: padding,
      height: height,
      reducedBlur: reducedBlur,
      child: child,
    );

    if (onTap == null) return surface;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: surface,
    );
  }
}

class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    this.reducedBlur = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool reducedBlur;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final surface = GlassSurface(
      borderRadius: BorderRadius.circular(999),
      padding: padding,
      reducedBlur: reducedBlur,
      child: child,
    );

    if (onTap == null) return surface;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: surface,
    );
  }
}

class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    this.size = 60,
    this.reducedBlur = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final double size;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: GlassSurface(
          width: size,
          height: size,
          borderRadius: BorderRadius.circular(999),
          reducedBlur: reducedBlur,
          child: Center(
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}
