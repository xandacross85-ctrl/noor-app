import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../../core/widgets/glass.dart';
import '../home/noor_providers.dart';

class TasbihSheet extends ConsumerWidget {
  const TasbihSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noorProvider);
    final notifier = ref.read(noorProvider.notifier);
    final ratio = state.tasbihTarget > 0
        ? (state.tasbihCount / state.tasbihTarget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Color(0xEC1A1F26),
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
          const SizedBox(height: 16),
          Text(
            'Tasbih',
            style: NoorTheme.outfit(fontSize: 22, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              notifier.incrementTasbih();
            },
            child: GlassSurface(
              width: 190,
              height: 190,
              borderRadius: BorderRadius.circular(999),
              reducedBlur: state.settings.reducedBlur,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 164,
                    height: 164,
                    child: CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 8,
                      backgroundColor: const Color(0x28FFFFFF),
                      color: NoorColors.gold,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${state.tasbihCount}',
                        style: NoorTheme.outfit(
                          fontSize: 56,
                          fontWeight: FontWeight.w200,
                          color: NoorColors.cream,
                        ),
                      ),
                      Text(
                        'of ${state.tasbihTarget}',
                        style: NoorTheme.outfit(
                          fontSize: 14,
                          color: NoorColors.creamMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextButton.icon(
            onPressed: () {
              HapticFeedback.heavyImpact();
              notifier.resetTasbih();
            },
            icon: const Icon(Icons.refresh_rounded, color: NoorColors.creamMuted),
            label: const Text(
              'Reset counter',
              style: TextStyle(color: NoorColors.creamMuted),
            ),
          ),
        ],
      ),
    );
  }
}
