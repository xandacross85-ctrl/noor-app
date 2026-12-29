import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../prayer/prayer_models.dart';

/// Handles local notification initialization and rolling schedule planning.
///
/// Android:
///   - Requires POST_NOTIFICATIONS + SCHEDULE_EXACT_ALARM permissions in manifest.
///   - Reschedule alarms on BOOT_COMPLETED via broadcast receiver.
///   - Guide Xiaomi/Poco/Oppo/Vivo users to disable battery restrictions.
///
/// iOS:
///   - Caps pending notifications at 64; schedule a rolling window of upcoming
///     prayers (e.g. 5 days x 5 prayers + pre-reminders <= 64).
///   - Custom Azan audio clips must be <= 30 seconds in length.
class ReminderService {
  ReminderService();

  static const int iosPendingLimit = 64;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  /// Plans upcoming reminder timestamps respecting the iOS 64-pending limit.
  List<DateTime> planUpcomingReminders({
    required DailySchedule schedule,
    required PrayerSettings settings,
    required DateTime now,
  }) {
    final planned = <DateTime>[];
    for (final prayer in DailyPrayer.values) {
      if (!(settings.bellEnabled[prayer] ?? true)) continue;
      final t = schedule.times[prayer];
      if (t == null || !t.isAfter(now)) continue;
      planned.add(t);
      if (settings.preReminderMinutes > 0) {
        final pre = t.subtract(Duration(minutes: settings.preReminderMinutes));
        if (pre.isAfter(now)) {
          planned.add(pre);
        }
      }
      if (planned.length >= iosPendingLimit) break;
    }
    return planned.take(iosPendingLimit).toList();
  }
}
