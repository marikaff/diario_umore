import 'package:flutter/cupertino.dart';

// ─────────────────────────────────────────
// NOTIFIER GLOBALE DEL TEMA
// 0 = sistema, 1 = chiaro, 2 = scuro
// ─────────────────────────────────────────
final ValueNotifier<int> themeNotifier = ValueNotifier<int>(0);

// ─────────────────────────────────────────
// PALETTE CHIARA
// ─────────────────────────────────────────
class LightColors {
  static const background        = Color(0xFFF2F2F7); // grigio sistema iOS
  static const card              = Color(0xFFFFFFFF); // bianco
  static const navBar            = Color(0xFFFFFFFF);
  static const tabBar            = Color(0xFFFFFFFF);

  static const label             = Color(0xFF000000);
  static const secondaryLabel    = Color(0xFF6C6C70);
  static const separator         = Color(0xFFC6C6C8);

  static const primary           = Color(0xFF007AFF); // blu iOS
  static const positive          = Color(0xFF34C759); // verde
  static const warning           = Color(0xFFFF9500); // arancione
  static const danger            = Color(0xFFFF3B30); // rosso

  // emozioni
  static const felicissimo       = Color(0xFF34C759);
  static const felice            = Color(0xFF6FCF97);
  static const neutro            = Color(0xFF5AC8FA);
  static const triste            = Color(0xFFFF9500);
  static const tristissimo       = Color(0xFFFF3B30);
}

// ─────────────────────────────────────────
// PALETTE SCURA
// ─────────────────────────────────────────
class DarkColors {
  static const background        = Color(0xFF1C1C1E);
  static const card              = Color(0xFF2C2C2E);
  static const navBar            = Color(0xFF1C1C1E);
  static const tabBar            = Color(0xFF1C1C1E);

  static const label             = Color(0xFFFFFFFF);
  static const secondaryLabel    = Color(0xFF98989D);
  static const separator         = Color(0xFF38383A);

  static const primary           = Color(0xFF0A84FF); // blu scuro iOS
  static const positive          = Color(0xFF30D158);
  static const warning           = Color(0xFFFF9F0A);
  static const danger            = Color(0xFFFF453A);

  // emozioni — più sature in dark per essere visibili
  static const felicissimo       = Color(0xFF30D158);
  static const felice            = Color(0xFF6FCF97);
  static const neutro            = Color(0xFF64D2FF);
  static const triste            = Color(0xFFFF9F0A);
  static const tristissimo       = Color(0xFFFF453A);
}

// ─────────────────────────────────────────
// HELPER: colori emozione in base al tema
// ─────────────────────────────────────────
Color emotionColor(String mood, bool isDark) {
  switch (mood.toLowerCase()) {
    case 'felicissimo': return isDark ? DarkColors.felicissimo : LightColors.felicissimo;
    case 'felice':      return isDark ? DarkColors.felice      : LightColors.felice;
    case 'neutro':      return isDark ? DarkColors.neutro      : LightColors.neutro;
    case 'triste':      return isDark ? DarkColors.triste      : LightColors.triste;
    case 'tristissimo': return isDark ? DarkColors.tristissimo : LightColors.tristissimo;
    default:            return isDark ? DarkColors.primary     : LightColors.primary;
  }
}

// ─────────────────────────────────────────
// TEMI CUPERTINO
// ─────────────────────────────────────────
class AppTheme {
  static CupertinoThemeData get light => CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: LightColors.primary,
    barBackgroundColor: LightColors.navBar,
    scaffoldBackgroundColor: LightColors.background,
    textTheme: const CupertinoTextThemeData(
      navTitleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: LightColors.label,
      ),
      textStyle: TextStyle(
        fontSize: 16,
        color: LightColors.label,
      ),
    ),
  );

  static CupertinoThemeData get dark => CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: DarkColors.primary,
    barBackgroundColor: DarkColors.navBar,
    scaffoldBackgroundColor: DarkColors.background,
    textTheme: const CupertinoTextThemeData(
      navTitleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: DarkColors.label,
      ),
      textStyle: TextStyle(
        fontSize: 16,
        color: DarkColors.label,
      ),
    ),
  );
}