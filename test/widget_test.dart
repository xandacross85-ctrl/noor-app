import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/theme/noor_colors.dart';
import 'package:noor/features/home/home_screen.dart';
import 'package:noor/features/weather/weather_service.dart';

void main() {
  test('WeatherService classifies haze when AQI > 100 and not raining', () {
    final condition = WeatherService.classify(
      weatherCode: 0,
      isDay: true,
      usAqi: 185,
      dust: 40,
    );
    expect(condition, WeatherCondition.haze);
  });

  test('WeatherService classifies rain even when AQI > 100', () {
    final condition = WeatherService.classify(
      weatherCode: 61,
      isDay: true,
      usAqi: 185,
      dust: 120,
    );
    expect(condition, WeatherCondition.rain);
  });

  testWidgets('Mihrab HomeScreen renders prayer card', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();
    expect(find.text('Reminder settings'), findsOneWidget);
  });
}
