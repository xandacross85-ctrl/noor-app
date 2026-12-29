import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Syncs live prayer data from Flutter to the native Android Home Screen Widget
/// and reads any deep-link route when the app is launched from a widget pill.
class WidgetSyncService {
  WidgetSyncService._();

  static const _channel = MethodChannel('com.noorapp.noor/widget');
  static String? _lastSignature;

  static Future<void> sync({
    required String city,
    required String hijriDate,
    required String nextPrayerName,
    required String nextPrayerTime,
    required DateTime nextPrayerDateTime,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final signature =
        '$city|$hijriDate|$nextPrayerName|$nextPrayerTime|${nextPrayerDateTime.millisecondsSinceEpoch}';
    if (signature == _lastSignature) return;
    _lastSignature = signature;

    try {
      await _channel.invokeMethod('updateWidget', {
        'city': city,
        'hijriDate': hijriDate,
        'nextPrayerName': nextPrayerName,
        'nextPrayerTime': nextPrayerTime,
        'nextPrayerEpochMs': nextPrayerDateTime.millisecondsSinceEpoch,
      });
    } catch (_) {
      // Ignore in widget tests or when host channel isn't mounted.
    }
  }

  static Future<String?> getInitialRoute() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await _channel.invokeMethod<String>('getInitialRoute');
    } catch (_) {
      return null;
    }
  }
}
