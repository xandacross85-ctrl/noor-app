import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../home/noor_providers.dart';
import 'zakat_sheet.dart';

class ToolsSheet extends ConsumerWidget {
  const ToolsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noorProvider);
    final notifier = ref.read(noorProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      decoration: const BoxDecoration(
        color: Color(0xF0171C24),
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: SingleChildScrollView(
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
            const SizedBox(height: 14),
            Text(
              'Noor Tools & Cities',
              style: NoorTheme.outfit(fontSize: 22, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            // Hijri date adjustment (-2 to +2 days)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_month_rounded, color: NoorColors.mint),
              title: const Text('Hijri Calendar Adjustment'),
              subtitle: Text('${state.settings.hijriAdjustment >= 0 ? '+' : ''}${state.settings.hijriAdjustment} days'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: state.settings.hijriAdjustment > -2
                        ? () => notifier.updateSettings(
                              state.settings.copyWith(
                                hijriAdjustment: state.settings.hijriAdjustment - 1,
                              ),
                            )
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: state.settings.hijriAdjustment < 2
                        ? () => notifier.updateSettings(
                              state.settings.copyWith(
                                hijriAdjustment: state.settings.hijriAdjustment + 1,
                              ),
                            )
                        : null,
                  ),
                ],
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calculate_rounded, color: NoorColors.gold),
              title: const Text('Zakat Calculator'),
              subtitle: const Text('2.5% calculation above Nisab'),
              onTap: () {
                Navigator.pop(context);
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const ZakatSheet(),
                );
              },
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.nights_stay_rounded, color: NoorColors.cream),
              title: Text('Ramadan Sehri / Iftar Mode'),
              subtitle: Text('Uses Fajr (Sehri) & Maghrib (Iftar) offline times'),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.mosque_rounded, color: NoorColors.mint),
              title: Text('Nearby Mosques (OpenStreetMap)'),
              subtitle: Text('No ads, no tracking — powered by OSM Overpass API'),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.auto_awesome_rounded, color: NoorColors.gold),
              title: Text('99 Names & Daily Ayah / Hadith'),
              subtitle: Text('Verified references ready for asset integration'),
            ),
            const Divider(color: Color(0x22FFFFFF), height: 24),
            Text(
              'Saved Cities',
              style: NoorTheme.outfit(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: NoorColors.creamMuted,
              ),
            ),
            ...List.generate(state.cities.length, (i) {
              final city = state.cities[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  i == state.selectedCityIndex
                      ? Icons.location_on
                      : Icons.location_on_outlined,
                  color: i == state.selectedCityIndex
                      ? NoorColors.mint
                      : Colors.white70,
                ),
                title: Text(city.name),
                onTap: () {
                  notifier.selectCity(i);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
