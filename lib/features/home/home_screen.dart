import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/widget_sync_service.dart';
import '../../core/theme/noor_colors.dart';
import '../../core/theme/noor_theme.dart';
import '../../core/widgets/glass.dart';
import '../../core/widgets/weather_backdrop.dart';
import '../duas/duas_screen.dart';
import '../prayer/prayer_models.dart';
import '../qibla/qibla_sheet.dart';
import '../quran/quran_screen.dart';
import '../tools/quick_action_sheet.dart';
import '../tools/tasbih_sheet.dart';
import '../tools/tools_sheet.dart';
import 'noor_providers.dart';
import 'widgets/home_extras.dart';
import 'widgets/mini_cards.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(noorProvider);
    final notifier = ref.read(noorProvider.notifier);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    final prayerService = ref.watch(prayerServiceProvider);

    final schedule = prayerService.computeSchedule(
      city: state.activeCity,
      settings: state.settings,
      now: now,
    );

    final dateLine = prayerService.formatDateLine(
      now,
      state.settings.hijriAdjustment,
    );
    final hijriShort = dateLine.split(',').first.trim();
    WidgetSyncService.sync(
      city: state.activeCity.name,
      hijriDate: hijriShort,
      nextPrayerName: schedule.nextPrayer.label,
      nextPrayerTime: prayerService.formatTimeShort(schedule.nextPrayerTime),
      nextPrayerDateTime: schedule.nextPrayerTime,
    );

    final condition = state.effectiveCondition;
    final reducedBlur = state.settings.reducedBlur;
    final prayedCount = state.prayedCount;
    final leftCount = 5 - prayedCount;

    return Scaffold(
      body: WeatherBackdrop(
        condition: condition,
        reducedBlur: reducedBlur,
        child: Stack(
          children: [
            PageView(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _pageIndex = i),
              children: [
                // Page 0: Home
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 48, 16, 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.activeCity.name,
                              style: NoorTheme.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              prayerService.formatDateLine(
                                now,
                                state.settings.hijriAdjustment,
                              ),
                              style: NoorTheme.outfit(
                                fontSize: 14,
                                color: NoorColors.creamMuted,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                prayerService
                                    .formatTimeShort(schedule.nextPrayerTime),
                                style: NoorTheme.outfit(
                                  fontSize: 132,
                                  fontWeight: FontWeight.w200,
                                  height: 1.08,
                                  letterSpacing: -4,
                                  color: NoorColors.heroTimeColorFor(condition),
                                ),
                              ),
                            ),
                            Text(
                              '${schedule.nextPrayer.label} in ${prayerService.formatCountdown(schedule.nextPrayerTime, now)}',
                              style: NoorTheme.outfit(fontSize: 24),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                GlassPill(
                                  reducedBlur: reducedBlur,
                                  onTap: () {
                                    if (state.weather == null) {
                                      HapticFeedback.lightImpact();
                                      notifier.refreshWeather();
                                    } else {
                                      _showWeatherPicker(
                                        context,
                                        notifier,
                                        state.weatherOverride,
                                      );
                                    }
                                  },
                                  child: Text(
                                    state.weather?.pillLabel ?? 'Weather ↻',
                                    style: NoorTheme.outfit(fontSize: 14),
                                  ),
                                ),
                                GlassPill(
                                  reducedBlur: reducedBlur,
                                  onTap: () => _openQiblaSheet(
                                    context,
                                    schedule,
                                    reducedBlur,
                                  ),
                                  child: Text(
                                    'Qibla ${schedule.qiblaDegrees.round()}° ${schedule.qiblaDirectionLabel}',
                                    style: NoorTheme.outfit(fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      // Prayer card
                      GlassCard(
                        reducedBlur: reducedBlur,
                        padding: const EdgeInsets.fromLTRB(10, 16, 10, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(14, 0, 14, 8),
                              child: Text(
                                '$prayedCount prayed, $leftCount left',
                                style: NoorTheme.outfit(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w500,
                                  color: NoorColors.mintHeading,
                                ),
                              ),
                            ),
                            ...DailyPrayer.values.map((prayer) {
                              final time = schedule.times[prayer]!;
                              final status = state.prayerStatuses[prayer] ??
                                  PrayerStatus.pending;
                              final isNext = schedule.nextPrayer == prayer &&
                                  time.isAfter(now);
                              final isMissed = status == PrayerStatus.pending &&
                                  time.isBefore(now) &&
                                  !isNext;
                              final bellOn =
                                  state.settings.bellEnabled[prayer] ?? true;

                              return _PrayerRow(
                                prayer: prayer,
                                timeLabel: prayerService.formatTimeShort(time),
                                status: status,
                                isNext: isNext,
                                isMissed: isMissed,
                                bellOn: bellOn,
                                onToggleStatus: () {
                                  HapticFeedback.selectionClick();
                                  notifier.togglePrayer(
                                    prayer,
                                    isMissed: isMissed,
                                  );
                                },
                                onToggleBell: () {
                                  HapticFeedback.selectionClick();
                                  notifier.toggleBell(prayer);
                                },
                              );
                            }),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 50,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: NoorColors.glassButtonFill,
                                  foregroundColor: Colors.white,
                                  shape: const StadiumBorder(),
                                ),
                                onPressed: () =>
                                    _showReminderSettings(context, ref),
                                child: Text(
                                  'Reminder settings',
                                  style: NoorTheme.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Two-column mini cards
                      Row(
                        children: [
                          Expanded(
                            child: QiblaMiniCard(
                              qiblaDegrees: schedule.qiblaDegrees,
                              reducedBlur: reducedBlur,
                              onTap: () => _openQiblaSheet(
                                context,
                                schedule,
                                reducedBlur,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SunPathCard(
                              maghribTime: prayerService.formatTimeShort(
                                schedule.times[DailyPrayer.maghrib]!,
                              ),
                              sunriseLabel: prayerService
                                  .formatTimeShort(schedule.sunrise),
                              sunsetLabel: prayerService
                                  .formatTimeShort(schedule.sunset),
                              progress: schedule.sunProgress(now),
                              reducedBlur: reducedBlur,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: NamazProgressCard(
                              doneCount: prayedCount,
                              reducedBlur: reducedBlur,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TasbihMiniCard(
                              count: state.tasbihCount,
                              target: state.tasbihTarget,
                              reducedBlur: reducedBlur,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                notifier.incrementTasbih();
                              },
                              onLongPress: () {
                                HapticFeedback.mediumImpact();
                                showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const TasbihSheet(),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      PrayerStreakCard(
                        prayedToday: prayedCount,
                        reducedBlur: reducedBlur,
                      ),
                      if (RamadanCard.isRamadanNow(
                        state.settings.hijriAdjustment,
                      )) ...[
                        const SizedBox(height: 12),
                        RamadanCard(
                          sehriTime: prayerService
                              .formatTimeShort(schedule.times[DailyPrayer.fajr]!),
                          iftarTime: prayerService.formatTimeShort(
                            schedule.times[DailyPrayer.maghrib]!,
                          ),
                          reducedBlur: reducedBlur,
                        ),
                      ],
                      if (JummahCard.isFridayNow()) ...[
                        const SizedBox(height: 12),
                        JummahCard(
                          reducedBlur: reducedBlur,
                          onTap: () => _pageController.animateToPage(
                            1,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Page 1: Quran (Phase 2)
                QuranScreen(reducedBlur: reducedBlur),

                // Page 2: Duas & Azkar (Phase 2)
                DuasScreen(reducedBlur: reducedBlur),
              ],
            ),

            // Subtle translucent top scrim so scrolled cards fade smoothly beneath the status bar
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.of(context).padding.top + 18,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        NoorColors.gradientFor(condition).first.withValues(alpha: 0.92),
                        NoorColors.gradientFor(condition).first.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Compact floating bottom bar (~46dp height)
            Positioned(
              left: 24,
              right: 24,
              bottom: 14 + MediaQuery.of(context).padding.bottom,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GlassCircleButton(
                    icon: Icons.menu_rounded,
                    semanticLabel: 'Settings',
                    size: 46,
                    reducedBlur: reducedBlur,
                    onTap: () => _showMenuSheet(context, ref),
                  ),
                  GlassSurface(
                    height: 46,
                    borderRadius: BorderRadius.circular(999),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    reducedBlur: reducedBlur,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(3, (i) {
                        final active = i == _pageIndex;
                        return GestureDetector(
                          onTap: () => _pageController.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            width: active ? 22 : 8,
                            height: 8,
                            margin: EdgeInsets.only(right: i == 2 ? 0 : 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: active
                                  ? Colors.white
                                  : const Color(0x80FFFFFF),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  GlassCircleButton(
                    icon: Icons.add_rounded,
                    semanticLabel: 'Quick Actions',
                    size: 46,
                    reducedBlur: reducedBlur,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => QuickActionSheet(
                        onAddCity: () => _showAddCityDialog(context, ref),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openQiblaSheet(
    BuildContext context,
    DailySchedule schedule,
    bool reducedBlur,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => QiblaSheet(
        qiblaDegrees: schedule.qiblaDegrees,
        directionLabel: schedule.qiblaDirectionLabel,
        cityName: schedule.city.name,
        reducedBlur: reducedBlur,
      ),
    );
  }

  void _showWeatherPicker(
    BuildContext context,
    NoorNotifier notifier,
    WeatherCondition? currentOverride,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xE61F242B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weather Backdrop',
              style: NoorTheme.outfit(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Auto (Open-Meteo)'),
                  selected: currentOverride == null,
                  onSelected: (_) {
                    notifier.setWeatherOverride(null);
                    Navigator.pop(ctx);
                  },
                ),
                ...WeatherCondition.values.map(
                  (c) => ChoiceChip(
                    label: Text(NoorColors.labelFor(c)),
                    selected: currentOverride == c,
                    onSelected: (_) {
                      notifier.setWeatherOverride(c);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReminderSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xE61F242B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final state = ref.watch(noorProvider);
          final notifier = ref.read(noorProvider.notifier);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder & Calculation Settings',
                  style: NoorTheme.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Jumu\'ah Reminder'),
                  value: state.settings.jumuahReminder,
                  onChanged: (v) => notifier.updateSettings(
                    state.settings.copyWith(jumuahReminder: v),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduced Blur (for slower phones)'),
                  value: state.settings.reducedBlur,
                  onChanged: (v) => notifier.updateSettings(
                    state.settings.copyWith(reducedBlur: v),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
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
                        child: Text('Shafi / Standard'),
                      ),
                    ],
                    onChanged: (m) {
                      if (m != null) notifier.setMadhab(m);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tip (Xiaomi/Poco/Oppo/Vivo): Disable battery optimization for Noor in system settings so Azan alarms fire reliably.',
                  style: TextStyle(fontSize: 12, color: NoorColors.creamMuted),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showMenuSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ToolsSheet(),
    );
  }

  void _showAddCityDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final latCtrl = TextEditingController();
    final lonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1F242B),
        title: const Text('Add City'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'City name'),
            ),
            TextField(
              controller: latCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Latitude (e.g. 19.076)'),
            ),
            TextField(
              controller: lonCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Longitude (e.g. 72.877)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final lat = double.tryParse(latCtrl.text.trim());
              final lon = double.tryParse(lonCtrl.text.trim());
              if (name.isNotEmpty && lat != null && lon != null) {
                ref.read(noorProvider.notifier).addCity(
                      CityConfig(name: name, latitude: lat, longitude: lon),
                    );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.timeLabel,
    required this.status,
    required this.isNext,
    required this.isMissed,
    required this.bellOn,
    required this.onToggleStatus,
    required this.onToggleBell,
  });

  final DailyPrayer prayer;
  final String timeLabel;
  final PrayerStatus status;
  final bool isNext;
  final bool isMissed;
  final bool bellOn;
  final VoidCallback onToggleStatus;
  final VoidCallback onToggleBell;

  @override
  Widget build(BuildContext context) {
    final isDone = status == PrayerStatus.prayed || status == PrayerStatus.qaza;
    final circleColor = status == PrayerStatus.qaza
        ? NoorColors.orange
        : isDone
            ? NoorColors.mint
            : Colors.transparent;

    return GestureDetector(
      onTap: onToggleStatus,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: isNext ? NoorColors.glassFillStrong : Colors.transparent,
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleColor,
                border: isDone
                    ? null
                    : Border.all(
                        color: isMissed
                            ? NoorColors.orange
                            : const Color(0x99FFFFFF),
                        width: 2,
                      ),
              ),
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: NoorColors.mintDarkText,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Row(
                children: [
                  Text(
                    prayer.label,
                    style: NoorTheme.outfit(
                      fontSize: 16,
                      fontWeight: isNext ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                  if (status == PrayerStatus.qaza || isMissed) ...[
                    const SizedBox(width: 8),
                    Text(
                      status == PrayerStatus.qaza ? 'Qaza done' : 'Qaza',
                      style: NoorTheme.outfit(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: NoorColors.orange,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: Icon(
                bellOn
                    ? Icons.notifications_none_rounded
                    : Icons.notifications_off_outlined,
                size: 19,
                color: bellOn ? Colors.white : const Color(0x80FFFFFF),
              ),
              onPressed: onToggleBell,
            ),
            SizedBox(
              width: 56,
              child: Text(
                timeLabel,
                textAlign: TextAlign.right,
                style: NoorTheme.outfit(
                  fontSize: 16,
                  fontWeight: isNext ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.title,
    required this.subtitle,
    required this.reducedBlur,
  });

  final String title;
  final String subtitle;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GlassCard(
          reducedBlur: reducedBlur,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: NoorTheme.outfit(
                  fontSize: 28,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: NoorTheme.outfit(
                  fontSize: 14,
                  color: NoorColors.creamMuted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
