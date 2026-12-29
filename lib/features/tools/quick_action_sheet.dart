import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../home/noor_providers.dart';
import '../prayer/prayer_models.dart';

class QuickActionSheet extends ConsumerWidget {
  const QuickActionSheet({super.key, required this.onAddCity});

  final VoidCallback onAddCity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(noorProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: Color(0xF0171C24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x44FFFFFF),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Quick Actions',
            style: NoorTheme.outfit(fontSize: 22, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_city_rounded, color: NoorColors.mint),
            title: const Text('Add City'),
            subtitle: const Text('Switch location for offline prayer times'),
            onTap: () {
              Navigator.pop(context);
              onAddCity();
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.mosque_rounded, color: NoorColors.mint),
            title: const Text('Nearby Masjid'),
            subtitle: const Text('Search "mosque near me" in Google Maps'),
            onTap: () {
              HapticFeedback.lightImpact();
              Clipboard.setData(
                const ClipboardData(
                  text: 'https://www.google.com/maps/search/?api=1&query=mosque+near+me',
                ),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Google Maps mosque link copied — tap to open'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.history_rounded, color: NoorColors.orange),
            title: const Text('Log Qaza Namaz'),
            subtitle: const Text('Mark Fajr as Qaza completed'),
            onTap: () {
              HapticFeedback.selectionClick();
              notifier.togglePrayer(DailyPrayer.fajr, isMissed: true);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 6),
          Text(
            'Tasbih Target',
            style: NoorTheme.outfit(
              fontSize: 13,
              color: NoorColors.creamMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [33, 99, 100].map((target) {
              return ActionChip(
                label: Text('$target'),
                backgroundColor: NoorColors.glassFill,
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
