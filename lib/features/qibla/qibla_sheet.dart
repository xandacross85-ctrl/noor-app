import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/widgets/glass.dart';

class QiblaSheet extends StatelessWidget {
  const QiblaSheet({
    super.key,
    required this.qiblaDegrees,
    required this.directionLabel,
    required this.cityName,
    required this.reducedBlur,
  });

  final double qiblaDegrees;
  final String directionLabel;
  final String cityName;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Color(0xE61F242B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0x44FFFFFF),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Qibla Compass',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            '$cityName • ${qiblaDegrees.round()}° $directionLabel (True North)',
            style: const TextStyle(fontSize: 14, color: NoorColors.creamMuted),
          ),
          const SizedBox(height: 24),
          GlassSurface(
            width: 220,
            height: 220,
            borderRadius: BorderRadius.circular(999),
            reducedBlur: reducedBlur,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: qiblaDegrees * 3.141592653589793 / 180,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.navigation_rounded,
                        size: 72,
                        color: NoorColors.gold,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'KAABA',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.5,
                          color: NoorColors.gold.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Move your phone in a figure-8 to calibrate the compass.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: NoorColors.creamMuted),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: NoorColors.glassButtonFill,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }
}
