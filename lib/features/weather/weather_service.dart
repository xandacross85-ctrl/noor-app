import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/noor_colors.dart';

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.temperatureC,
    required this.weatherCode,
    required this.isDay,
    required this.usAqi,
    required this.dust,
    required this.condition,
    required this.updatedAt,
    this.isCached = false,
  });

  final double temperatureC;
  final int weatherCode;
  final bool isDay;
  final int usAqi;
  final double dust;
  final WeatherCondition condition;
  final DateTime updatedAt;
  final bool isCached;

  String get pillLabel =>
      '${NoorColors.labelFor(condition)} ${temperatureC.round()}°';

  Map<String, dynamic> toJson() => {
        'temperatureC': temperatureC,
        'weatherCode': weatherCode,
        'isDay': isDay,
        'usAqi': usAqi,
        'dust': dust,
        'condition': condition.name,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json,
      {bool isCached = false}) {
    return WeatherSnapshot(
      temperatureC: (json['temperatureC'] as num).toDouble(),
      weatherCode: json['weatherCode'] as int,
      isDay: json['isDay'] as bool,
      usAqi: (json['usAqi'] as num?)?.toInt() ?? 0,
      dust: (json['dust'] as num?)?.toDouble() ?? 0,
      condition: WeatherCondition.values.firstWhere(
        (c) => c.name == json['condition'],
        orElse: () => WeatherCondition.clear,
      ),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      isCached: isCached,
    );
  }
}

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _cachePrefix = 'weather_cache_';

  /// Classifies weather condition from Open-Meteo WMO code + Air Quality.
  /// If it is not raining and US AQI > 100 or dust is high (> 100 µg/m³),
  /// show haze.
  static WeatherCondition classify({
    required int weatherCode,
    required bool isDay,
    required int usAqi,
    required double dust,
  }) {
    final isRain = (weatherCode >= 51 && weatherCode <= 67) ||
        (weatherCode >= 80 && weatherCode <= 82) ||
        (weatherCode >= 95 && weatherCode <= 99);
    if (isRain) return WeatherCondition.rain;

    final isFog = weatherCode == 45 || weatherCode == 48;
    if (isFog) return WeatherCondition.fog;

    if (usAqi > 100 || dust > 100) return WeatherCondition.haze;

    if (!isDay) return WeatherCondition.night;

    final isCloudy = weatherCode == 2 || weatherCode == 3;
    if (isCloudy) return WeatherCondition.cloudy;

    return WeatherCondition.clear;
  }

  Future<WeatherSnapshot?> loadCached(double lat, double lon) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_cachePrefix${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
    final raw = prefs.getString(key);
    if (raw == null) return null;
    try {
      return WeatherSnapshot.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
        isCached: true,
      );
    } catch (_) {
      return null;
    }
  }

  Future<WeatherSnapshot?> fetchAndCache(double lat, double lon) async {
    try {
      final weatherUri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat&longitude=$lon'
        '&current=temperature_2m,weather_code,is_day',
      );
      final aqiUri = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality'
        '?latitude=$lat&longitude=$lon'
        '&current=us_aqi,dust',
      );

      final responses = await Future.wait([
        _client.get(weatherUri).timeout(const Duration(seconds: 8)),
        _client.get(aqiUri).timeout(const Duration(seconds: 8)),
      ]);

      if (responses[0].statusCode != 200) {
        return await loadCached(lat, lon);
      }

      final wJson = jsonDecode(responses[0].body) as Map<String, dynamic>;
      final wCurrent = wJson['current'] as Map<String, dynamic>;
      final temp = (wCurrent['temperature_2m'] as num).toDouble();
      final code = (wCurrent['weather_code'] as num).toInt();
      final isDay = (wCurrent['is_day'] as num).toInt() == 1;

      int usAqi = 0;
      double dust = 0;
      if (responses[1].statusCode == 200) {
        final aJson = jsonDecode(responses[1].body) as Map<String, dynamic>;
        final aCurrent = aJson['current'] as Map<String, dynamic>?;
        usAqi = (aCurrent?['us_aqi'] as num?)?.toInt() ?? 0;
        dust = (aCurrent?['dust'] as num?)?.toDouble() ?? 0;
      }

      final snapshot = WeatherSnapshot(
        temperatureC: temp,
        weatherCode: code,
        isDay: isDay,
        usAqi: usAqi,
        dust: dust,
        condition: classify(
          weatherCode: code,
          isDay: isDay,
          usAqi: usAqi,
          dust: dust,
        ),
        updatedAt: DateTime.now(),
      );

      final prefs = await SharedPreferences.getInstance();
      final key =
          '$_cachePrefix${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
      await prefs.setString(key, jsonEncode(snapshot.toJson()));
      return snapshot;
    } catch (_) {
      return loadCached(lat, lon);
    }
  }
}
