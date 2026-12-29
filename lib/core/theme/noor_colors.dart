import 'package:flutter/material.dart';

enum WeatherCondition {
  haze,
  clear,
  cloudy,
  rain,
  fog,
  night,
}

class NoorColors {
  NoorColors._();

  // Accents
  static const mint = Color(0xFF9BF0CE);
  static const mintDarkText = Color(0xFF173A2C);
  static const mintHeading = Color(0xFFD2FFEA);
  static const gold = Color(0xFFFFE08A);
  static const cream = Color(0xFFFFF3D2);
  static const creamMuted = Color(0xFFF4EBD8);
  static const orange = Color(0xFFFF9F5A);

  // Glass tokens
  static const glassFill = Color(0x1FFFFFFF); // white 12%
  static const glassFillStrong = Color(0x38FFFFFF); // white 22%
  static const glassButtonFill = Color(0x2EFFFFFF); // white 18%
  static const glassBorder = Color(0x33FFFFFF); // white 20%
  static const glassHighlight = Color(0x59FFFFFF); // white 35%
  static const glassShadow = Color(0x33281C08); // rgba(40,28,8,.20)

  /// Three-stop vertical gradient for each weather condition.
  static List<Color> gradientFor(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.haze:
        return const [
          Color(0xFF857455),
          Color(0xFF7D6A48),
          Color(0xFF5A4628),
        ];
      case WeatherCondition.clear:
        return const [
          Color(0xFF2F6FB0),
          Color(0xFF3F76A8),
          Color(0xFF1F3F66),
        ];
      case WeatherCondition.cloudy:
        return const [
          Color(0xFF5F6B7A),
          Color(0xFF535E6C),
          Color(0xFF333B46),
        ];
      case WeatherCondition.rain:
        return const [
          Color(0xFF4A5866),
          Color(0xFF3E4B59),
          Color(0xFF222C36),
        ];
      case WeatherCondition.fog:
        return const [
          Color(0xFF6C737A),
          Color(0xFF5F666D),
          Color(0xFF42484F),
        ];
      case WeatherCondition.night:
        return const [
          Color(0xFF1B2547),
          Color(0xFF141C3A),
          Color(0xFF0B1024),
        ];
    }
  }

  /// Soft blurred atmospheric orbs for each weather condition.
  static List<Color> orbsFor(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.haze:
        return const [
          Color(0x2EFFE2A0),
          Color(0x664A3A1E),
          Color(0x38D6BE8C),
          Color(0x33FFCD78),
        ];
      case WeatherCondition.clear:
        return const [
          Color(0x38A0D8FF),
          Color(0x4D1B4478),
          Color(0x3376B8F0),
          Color(0x2EFFE8B0),
        ];
      case WeatherCondition.cloudy:
        return const [
          Color(0x2EDCE4EC),
          Color(0x4D2A323D),
          Color(0x2EA6B4C4),
          Color(0x28566270),
        ];
      case WeatherCondition.rain:
        return const [
          Color(0x28A8C0D8),
          Color(0x5218222B),
          Color(0x2B6F8498),
          Color(0x2E2A3846),
        ];
      case WeatherCondition.fog:
        return const [
          Color(0x33E0E6EC),
          Color(0x4D32383F),
          Color(0x2EC2CBD4),
          Color(0x28485058),
        ];
      case WeatherCondition.night:
        return const [
          Color(0x286B84E8),
          Color(0x66090D1C),
          Color(0x284056A8),
          Color(0x24FFE08A),
        ];
    }
  }

  static Color heroTimeColorFor(WeatherCondition condition) {
    if (condition == WeatherCondition.haze ||
        condition == WeatherCondition.night) {
      return cream;
    }
    return Colors.white;
  }

  static String labelFor(WeatherCondition condition) {
    switch (condition) {
      case WeatherCondition.haze:
        return 'Haze';
      case WeatherCondition.clear:
        return 'Clear';
      case WeatherCondition.cloudy:
        return 'Cloudy';
      case WeatherCondition.rain:
        return 'Rain';
      case WeatherCondition.fog:
        return 'Fog';
      case WeatherCondition.night:
        return 'Night';
    }
  }
}
