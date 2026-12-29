import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hijri/hijri_calendar.dart';
import '../../../core/theme/noor_colors.dart';
import '../../../core/theme/noor_theme.dart';
import '../../../core/widgets/glass.dart';

/// Compact Prayer Streak badge + 7-day consistency dots.
class PrayerStreakCard extends StatelessWidget {
  const PrayerStreakCard({
    super.key,
    required this.prayedToday,
    required this.reducedBlur,
  });

  final int prayedToday;
  final bool reducedBlur;

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final weekdayIndex = DateTime.now().weekday - 1;

    return GlassCard(
      reducedBlur: reducedBlur,
      radius: 26,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: NoorColors.gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: NoorColors.gold.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  size: 16,
                  color: NoorColors.gold,
                ),
                const SizedBox(width: 4),
                Text(
                  prayedToday == 5 ? '1d streak' : '$prayedToday/5 today',
                  style: NoorTheme.outfit(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: NoorColors.cream,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Row(
            children: List.generate(7, (i) {
              final isToday = i == weekdayIndex;
              final active = isToday && prayedToday > 0;
              return Container(
                width: 22,
                height: 22,
                margin: const EdgeInsets.only(left: 5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active
                      ? NoorColors.mint
                      : isToday
                          ? NoorColors.glassFillStrong
                          : const Color(0x18FFFFFF),
                  border: isToday
                      ? Border.all(color: Colors.white70, width: 1)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  days[i],
                  style: NoorTheme.outfit(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: active ? NoorColors.mintDarkText : Colors.white70,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

/// Automatically shown during Ramadan (Hijri month 9) or when preview is enabled.
class RamadanCard extends StatelessWidget {
  const RamadanCard({
    super.key,
    required this.sehriTime,
    required this.iftarTime,
    required this.reducedBlur,
  });

  final String sehriTime;
  final String iftarTime;
  final bool reducedBlur;

  static bool isRamadanNow(int hijriAdjustment) {
    final adjusted = DateTime.now().add(Duration(days: hijriAdjustment));
    final h = HijriCalendar.fromDate(adjusted);
    return h.hMonth == 9;
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      reducedBlur: reducedBlur,
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.nights_stay_rounded, color: NoorColors.gold, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ramadan Mode',
                  style: NoorTheme.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: NoorColors.cream,
                  ),
                ),
                Text(
                  'Sehri $sehriTime • Iftar $iftarTime',
                  style: NoorTheme.outfit(
                    fontSize: 13,
                    color: NoorColors.mintHeading,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Gentle Friday highlight card reminding users to read Surah Al-Kahf.
class JummahCard extends StatelessWidget {
  const JummahCard({
    super.key,
    required this.reducedBlur,
    required this.onTap,
  });

  final bool reducedBlur;
  final VoidCallback onTap;

  static bool isFridayNow() => DateTime.now().weekday == DateTime.friday;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      reducedBlur: reducedBlur,
      radius: 26,
      padding: const EdgeInsets.all(14),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Row(
        children: [
          const Icon(Icons.auto_stories_rounded, color: NoorColors.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jummah Mubarak',
                  style: NoorTheme.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: NoorColors.cream,
                  ),
                ),
                Text(
                  'Gentle reminder: read Surah Al-Kahf today',
                  style: NoorTheme.outfit(
                    fontSize: 12,
                    color: NoorColors.creamMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.white70),
        ],
      ),
    );
  }
}
