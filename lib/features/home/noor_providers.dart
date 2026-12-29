import 'dart:async';
import 'dart:convert';
import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/noor_colors.dart';
import '../prayer/prayer_models.dart';
import '../prayer/prayer_service.dart';
import '../weather/weather_service.dart';

final prayerServiceProvider = Provider((ref) => const PrayerService());
final weatherServiceProvider = Provider((ref) => WeatherService());

/// Ticks every 30 seconds so the countdown and sunrise/sunset arc stay live.
final clockProvider = StreamProvider<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  controller.add(DateTime.now());
  final timer = Timer.periodic(const Duration(seconds: 30), (_) {
    if (!controller.isClosed) {
      controller.add(DateTime.now());
    }
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

class NoorState {
  const NoorState({
    required this.cities,
    required this.selectedCityIndex,
    required this.settings,
    required this.prayerStatuses,
    required this.tasbihCount,
    required this.tasbihTarget,
    required this.weather,
    required this.weatherOverride,
  });

  final List<CityConfig> cities;
  final int selectedCityIndex;
  final PrayerSettings settings;
  final Map<DailyPrayer, PrayerStatus> prayerStatuses;
  final int tasbihCount;
  final int tasbihTarget;
  final WeatherSnapshot? weather;
  final WeatherCondition? weatherOverride;

  CityConfig get activeCity =>
      cities.isEmpty ? CityConfig.defaultCity : cities[selectedCityIndex];

  WeatherCondition get effectiveCondition =>
      weatherOverride ?? weather?.condition ?? WeatherCondition.haze;

  int get prayedCount => prayerStatuses.values
      .where((s) => s == PrayerStatus.prayed || s == PrayerStatus.qaza)
      .length;

  NoorState copyWith({
    List<CityConfig>? cities,
    int? selectedCityIndex,
    PrayerSettings? settings,
    Map<DailyPrayer, PrayerStatus>? prayerStatuses,
    int? tasbihCount,
    int? tasbihTarget,
    WeatherSnapshot? weather,
    WeatherCondition? weatherOverride,
    bool clearOverride = false,
  }) {
    return NoorState(
      cities: cities ?? this.cities,
      selectedCityIndex: selectedCityIndex ?? this.selectedCityIndex,
      settings: settings ?? this.settings,
      prayerStatuses: prayerStatuses ?? this.prayerStatuses,
      tasbihCount: tasbihCount ?? this.tasbihCount,
      tasbihTarget: tasbihTarget ?? this.tasbihTarget,
      weather: weather ?? this.weather,
      weatherOverride:
          clearOverride ? null : (weatherOverride ?? this.weatherOverride),
    );
  }
}

class NoorNotifier extends Notifier<NoorState> {
  static const _citiesKey = 'noor_cities';
  static const _tasbihKey = 'noor_tasbih_count';
  static const _logPrefix = 'noor_prayer_log_';

  @override
  NoorState build() {
    Future.microtask(_hydrate);
    return const NoorState(
      cities: [CityConfig.defaultCity],
      selectedCityIndex: 0,
      settings: PrayerSettings(),
      prayerStatuses: {},
      tasbihCount: 0,
      tasbihTarget: 99,
      weather: null,
      weatherOverride: null,
    );
  }

  String _currentDayKey() {
    final schedule = ref.read(prayerServiceProvider).computeSchedule(
          city: state.activeCity,
          settings: state.settings,
          now: DateTime.now(),
        );
    return schedule.dayKey;
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();

    // Load saved cities
    final citiesRaw = prefs.getString(_citiesKey);
    List<CityConfig> cities = [CityConfig.defaultCity];
    if (citiesRaw != null) {
      try {
        final decoded = jsonDecode(citiesRaw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          cities = decoded
              .map((e) => CityConfig.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      } catch (_) {}
    }

    final tasbih = prefs.getInt(_tasbihKey) ?? 0;

    // Load today's prayer log
    final dayKey = ref
        .read(prayerServiceProvider)
        .computeSchedule(
          city: cities.first,
          settings: state.settings,
          now: DateTime.now(),
        )
        .dayKey;
    final logRaw = prefs.getString('$_logPrefix$dayKey');
    final statuses = <DailyPrayer, PrayerStatus>{};
    if (logRaw != null) {
      try {
        final decoded = jsonDecode(logRaw) as Map<String, dynamic>;
        for (final p in DailyPrayer.values) {
          final v = decoded[p.name] as String?;
          if (v != null) {
            statuses[p] = PrayerStatus.values.firstWhere(
              (s) => s.name == v,
              orElse: () => PrayerStatus.pending,
            );
          }
        }
      } catch (_) {}
    }

    state = state.copyWith(
      cities: cities,
      tasbihCount: tasbih,
      prayerStatuses: statuses,
    );

    await refreshWeather();
  }

  Future<void> refreshWeather() async {
    final ws = ref.read(weatherServiceProvider);
    final city = state.activeCity;
    final cached = await ws.loadCached(city.latitude, city.longitude);
    if (cached != null) {
      state = state.copyWith(weather: cached);
    }
    final live = await ws.fetchAndCache(city.latitude, city.longitude);
    if (live != null) {
      state = state.copyWith(weather: live);
    }
  }

  Future<void> togglePrayer(DailyPrayer prayer, {bool isMissed = false}) async {
    final current = state.prayerStatuses[prayer] ?? PrayerStatus.pending;
    PrayerStatus next;
    if (current == PrayerStatus.prayed || current == PrayerStatus.qaza) {
      next = PrayerStatus.pending;
    } else {
      next = isMissed ? PrayerStatus.qaza : PrayerStatus.prayed;
    }

    final updated = Map<DailyPrayer, PrayerStatus>.from(state.prayerStatuses)
      ..[prayer] = next;
    state = state.copyWith(prayerStatuses: updated);

    final prefs = await SharedPreferences.getInstance();
    final dayKey = _currentDayKey();
    final encoded = jsonEncode({
      for (final e in updated.entries) e.key.name: e.value.name,
    });
    await prefs.setString('$_logPrefix$dayKey', encoded);
  }

  void toggleBell(DailyPrayer prayer) {
    final bells = Map<DailyPrayer, bool>.from(state.settings.bellEnabled);
    bells[prayer] = !(bells[prayer] ?? true);
    state = state.copyWith(
      settings: state.settings.copyWith(bellEnabled: bells),
    );
  }

  void updateSettings(PrayerSettings settings) {
    state = state.copyWith(settings: settings);
  }

  void setWeatherOverride(WeatherCondition? condition) {
    if (condition == null) {
      state = state.copyWith(clearOverride: true);
    } else {
      state = state.copyWith(weatherOverride: condition);
    }
  }

  Future<void> incrementTasbih() async {
    final next = state.tasbihCount >= state.tasbihTarget
        ? 1
        : state.tasbihCount + 1;
    state = state.copyWith(tasbihCount: next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_tasbihKey, next);
  }

  Future<void> resetTasbih() async {
    state = state.copyWith(tasbihCount: 0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_tasbihKey, 0);
  }

  Future<void> addCity(CityConfig city) async {
    final updated = [...state.cities, city];
    state = state.copyWith(
      cities: updated,
      selectedCityIndex: updated.length - 1,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _citiesKey,
      jsonEncode(updated.map((c) => c.toJson()).toList()),
    );
    await refreshWeather();
  }

  Future<void> selectCity(int index) async {
    if (index < 0 || index >= state.cities.length) return;
    state = state.copyWith(selectedCityIndex: index);
    await refreshWeather();
  }

  void setMethod(CalculationMethod method) {
    updateSettings(state.settings.copyWith(method: method));
  }

  void setMadhab(Madhab madhab) {
    updateSettings(state.settings.copyWith(madhab: madhab));
  }
}

final noorProvider = NotifierProvider<NoorNotifier, NoorState>(
  NoorNotifier.new,
);
