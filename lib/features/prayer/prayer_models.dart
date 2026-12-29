import 'package:adhan/adhan.dart';

enum DailyPrayer {
  fajr('Fajr'),
  dhuhr('Dhuhr'),
  asr('Asr'),
  maghrib('Maghrib'),
  isha('Isha');

  const DailyPrayer(this.label);
  final String label;
}

class CityConfig {
  const CityConfig({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory CityConfig.fromJson(Map<String, dynamic> json) => CityConfig(
        name: json['name'] as String,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
      );

  static const defaultCity = CityConfig(
    name: 'New Delhi',
    latitude: 28.5450,
    longitude: 77.2950,
  );
}

enum PrayerStatus {
  pending,
  prayed,
  qaza,
}

class PrayerSettings {
  const PrayerSettings({
    this.method = CalculationMethod.karachi,
    this.madhab = Madhab.hanafi,
    this.hijriAdjustment = 0,
    this.preReminderMinutes = 10,
    this.jumuahReminder = true,
    this.reducedBlur = false,
    this.minuteAdjustments = const {},
    this.bellEnabled = const {
      DailyPrayer.fajr: true,
      DailyPrayer.dhuhr: true,
      DailyPrayer.asr: true,
      DailyPrayer.maghrib: true,
      DailyPrayer.isha: true,
    },
  });

  final CalculationMethod method;
  final Madhab madhab;
  final int hijriAdjustment; // -2 to +2 days
  final int preReminderMinutes;
  final bool jumuahReminder;
  final bool reducedBlur;
  final Map<DailyPrayer, int> minuteAdjustments;
  final Map<DailyPrayer, bool> bellEnabled;

  PrayerSettings copyWith({
    CalculationMethod? method,
    Madhab? madhab,
    int? hijriAdjustment,
    int? preReminderMinutes,
    bool? jumuahReminder,
    bool? reducedBlur,
    Map<DailyPrayer, int>? minuteAdjustments,
    Map<DailyPrayer, bool>? bellEnabled,
  }) {
    return PrayerSettings(
      method: method ?? this.method,
      madhab: madhab ?? this.madhab,
      hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
      preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
      jumuahReminder: jumuahReminder ?? this.jumuahReminder,
      reducedBlur: reducedBlur ?? this.reducedBlur,
      minuteAdjustments: minuteAdjustments ?? this.minuteAdjustments,
      bellEnabled: bellEnabled ?? this.bellEnabled,
    );
  }
}

class DailySchedule {
  const DailySchedule({
    required this.dayKey,
    required this.city,
    required this.times,
    required this.sunrise,
    required this.sunset,
    required this.qiblaDegrees,
    required this.nextPrayer,
    required this.nextPrayerTime,
  });

  final String dayKey;
  final CityConfig city;
  final Map<DailyPrayer, DateTime> times;
  final DateTime sunrise;
  final DateTime sunset;
  final double qiblaDegrees;
  final DailyPrayer nextPrayer;
  final DateTime nextPrayerTime;

  String get qiblaDirectionLabel {
    const dirs = ['North', 'NE', 'East', 'SE', 'South', 'SW', 'West', 'NW'];
    final idx = ((qiblaDegrees + 22.5) % 360) ~/ 45;
    return dirs[idx];
  }

  /// Daylight progress from 0.0 (sunrise) to 1.0 (sunset), clamped.
  double sunProgress(DateTime now) {
    final total = sunset.difference(sunrise).inSeconds;
    if (total <= 0) return 0.5;
    final elapsed = now.difference(sunrise).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }
}
