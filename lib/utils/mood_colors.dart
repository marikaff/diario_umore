import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

Color getColorForMood(String mood) {
  final isDark = themeNotifier.value == 2;
  switch (mood.toLowerCase()) {
    case 'felicissimo':
      return isDark ? const Color(0xFF30D158) : const Color(0xFF34C759);
    case 'felice':
      return isDark ? const Color(0xFF6FCF97) : const Color(0xFF6FCF97);
    case 'neutro':
      return isDark ? const Color(0xFF64D2FF) : const Color(0xFF7FDBFF);
    case 'triste':
      return isDark ? const Color(0xFFFF9F0A) : const Color(0xFFFFB74D);
    case 'tristissimo':
      return isDark ? const Color(0xFFFF453A) : const Color(0xFFFF8A80);
    default:
      return isDark ? const Color(0xFF0A84FF) : const Color(0xFF90CAF9);
  }
}

Color getColorForMoodRaw(String mood) {
  final isDark = themeNotifier.value == 2;
  return emotionColor(mood, isDark);
}