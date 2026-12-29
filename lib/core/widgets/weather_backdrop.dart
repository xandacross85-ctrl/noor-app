import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/noor_colors.dart';

/// Three-stop vertical gradient with soft blurred atmospheric haze orbs
/// and smooth crossfade between weather conditions.
class WeatherBackdrop extends StatelessWidget {
  const WeatherBackdrop({
    super.key,
    required this.condition,
    required this.child,
    this.reducedBlur = false,
  });

  final WeatherCondition condition;
  final Widget child;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    final stops = NoorColors.gradientFor(condition);
    final orbs = NoorColors.orbsFor(condition);

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.45, 1.0],
              colors: stops,
            ),
          ),
        ),
        // Atmospheric blurred haze orbs positioned to match noor-ui.html
        Positioned(
          left: -60,
          top: 60,
          child: _HazeOrb(size: 240, color: orbs[0]),
        ),
        Positioned(
          left: 200,
          top: 190,
          child: _HazeOrb(size: 230, color: orbs[1]),
        ),
        Positioned(
          left: 40,
          top: 330,
          child: _HazeOrb(size: 300, color: orbs[2]),
        ),
        Positioned(
          right: -50,
          bottom: -40,
          child: _HazeOrb(size: 260, color: orbs[3]),
        ),
        if (!reducedBlur)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 46),
            child: const SizedBox.expand(),
          ),
        child,
      ],
    );
  }
}

class _HazeOrb extends StatelessWidget {
  const _HazeOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
