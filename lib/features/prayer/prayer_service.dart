import 'package:adhan/adhan.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'prayer_models.dart';

class PrayerService {
  const PrayerService();

  /// Computes a full offline schedule using the `adhan` package.
  /// A new prayer day starts at Fajr.
  DailySchedule computeSchedule({
    required CityConfig city,
    required PrayerSettings settings,
    required DateTime now,
  }) {
    final coords = Coordinates(city.latitude, city.longitude);
    final params = settings.method.getParameters()..madhab = settings.madhab;
    params.adjustments = PrayerAdjustments(
      fajr: settings.minuteAdjustments[DailyPrayer.fajr] ?? 0,
      dhuhr: settings.minuteAdjustments[DailyPrayer.dhuhr] ?? 0,
      asr: settings.minuteAdjustments[DailyPrayer.asr] ?? 0,
      maghrib: settings.minuteAdjustments[DailyPrayer.maghrib] ?? 0,
      isha: settings.minuteAdjustments[DailyPrayer.isha] ?? 0,
    );

    final todayTimes = PrayerTimes.today(coords, params);
    final isBeforeFajr = now.isBefore(todayTimes.fajr);

    // If before Fajr, the active prayer day is still yesterday (which started at yesterday's Fajr).
    final activeDate =
        isBeforeFajr ? now.subtract(const Duration(days: 1)) : now;
    final activeComponents = DateComponents.from(activeDate);
    final pt = PrayerTimes(coords, activeComponents, params);

    final map = <DailyPrayer, DateTime>{
      DailyPrayer.fajr: pt.fajr,
      DailyPrayer.dhuhr: pt.dhuhr,
      DailyPrayer.asr: pt.asr,
      DailyPrayer.maghrib: pt.maghrib,
      DailyPrayer.isha: pt.isha,
    };

    DailyPrayer nextPrayer = DailyPrayer.fajr;
    DateTime nextTime = todayTimes.fajr;

    if (isBeforeFajr) {
      nextPrayer = DailyPrayer.fajr;
      nextTime = todayTimes.fajr;
    } else {
      bool found = false;
      for (final p in DailyPrayer.values) {
        if (map[p]!.isAfter(now)) {
          nextPrayer = p;
          nextTime = map[p]!;
          found = true;
          break;
        }
      }
      if (!found) {
        final tomorrow = now.add(const Duration(days: 1));
        final tomorrowPt = PrayerTimes(
          coords,
          DateComponents.from(tomorrow),
          params,
        );
        nextPrayer = DailyPrayer.fajr;
        nextTime = tomorrowPt.fajr;
      }
    }

    final qibla = Qibla(coords).direction;
    final dayKey = DateFormat('yyyy-MM-dd').format(activeDate);

    return DailySchedule(
      dayKey: dayKey,
      city: city,
      times: map,
      sunrise: pt.sunrise,
      sunset: pt.maghrib,
      qiblaDegrees: qibla,
      nextPrayer: nextPrayer,
      nextPrayerTime: nextTime,
    );
  }

  /// Formats Hijri + Gregorian date line like "20 Rajab, Tuesday 29 December".
  String formatDateLine(DateTime now, int hijriAdjustment) {
    final adjusted = now.add(Duration(days: hijriAdjustment));
    final hijri = HijriCalendar.fromDate(adjusted);
    final gregorian = DateFormat('EEEE d MMMM').format(now);
    return '${hijri.hDay} ${hijri.longMonthName}, $gregorian';
  }

  /// Formats time without AM/PM for the clean liquid-glass display (e.g. "3:57").
  String formatTimeShort(DateTime time) {
    return DateFormat('h:mm').format(time);
  }

  /// Formats countdown duration like "1h 35m" or "12m".
  String formatCountdown(DateTime target, DateTime now) {
    final diff = target.difference(now);
    if (diff.isNegative) return 'now';
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m';
    return '<1m';
  }
}
