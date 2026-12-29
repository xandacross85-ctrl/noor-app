import 'package:adhan/adhan.dart';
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
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/mihrab_logo.png',
                    width: 32,
                    height: 32,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Mihrab Settings',
                  style: NoorTheme.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Theme / Weather Backdrop Selector
            Text(
              'Theme / Backdrop',
              style: NoorTheme.outfit(
                fontSize: 13,
                color: NoorColors.creamMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ChoiceChip(
                  label: const Text('Auto'),
                  selected: state.weatherOverride == null,
                  selectedColor: NoorColors.mint,
                  labelStyle: TextStyle(
                    color: state.weatherOverride == null
                        ? NoorColors.mintDarkText
                        : Colors.white,
                  ),
                  onSelected: (_) => notifier.setWeatherOverride(null),
                ),
                ...WeatherCondition.values.map(
                  (c) => ChoiceChip(
                    label: Text(NoorColors.labelFor(c)),
                    selected: state.weatherOverride == c,
                    selectedColor: NoorColors.mint,
                    labelStyle: TextStyle(
                      color: state.weatherOverride == c
                          ? NoorColors.mintDarkText
                          : Colors.white,
                    ),
                    onSelected: (_) => notifier.setWeatherOverride(c),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Calculation Method
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.explore_rounded, color: NoorColors.mint),
              title: const Text('Calculation Method'),
              trailing: DropdownButton<CalculationMethod>(
                value: state.settings.method,
                dropdownColor: const Color(0xFF282E36),
                items: const [
                  DropdownMenuItem(
                    value: CalculationMethod.karachi,
                    child: Text('Karachi'),
                  ),
                  DropdownMenuItem(
                    value: CalculationMethod.muslim_world_league,
                    child: Text('MWL'),
                  ),
                ],
                onChanged: (m) {
                  if (m != null) notifier.setMethod(m);
                },
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_rounded, color: NoorColors.gold),
              title: const Text('Asr Madhab'),
              trailing: DropdownButton<Madhab>(
                value: state.settings.madhab,
                dropdownColor: const Color(0xFF282E36),
                items: const [
                  DropdownMenuItem(
                    value: Madhab.hanafi,
                    child: Text('Hanafi'),
                  ),
                  DropdownMenuItem(
                    value: Madhab.shafi,
                    child: Text('Shafi\'i'),
                  ),
                ],
                onChanged: (m) {
                  if (m != null) notifier.setMadhab(m);
                },
              ),
            ),

            // Hijri date adjustment (-2 to +2 days)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_month_rounded,
                color: NoorColors.mint,
              ),
              title: const Text('Hijri Calendar Adjustment'),
              subtitle: Text(
                '${state.settings.hijriAdjustment >= 0 ? '+' : ''}${state.settings.hijriAdjustment} days',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: state.settings.hijriAdjustment > -2
                        ? () => notifier.updateSettings(
                              state.settings.copyWith(
                                hijriAdjustment:
                                    state.settings.hijriAdjustment - 1,
                              ),
                            )
                        : null,
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: state.settings.hijriAdjustment < 2
                        ? () => notifier.updateSettings(
                              state.settings.copyWith(
                                hijriAdjustment:
                                    state.settings.hijriAdjustment + 1,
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

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reduced Blur (Battery Saver)'),
              value: state.settings.reducedBlur,
              onChanged: (v) => notifier.updateSettings(
                state.settings.copyWith(reducedBlur: v),
              ),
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
