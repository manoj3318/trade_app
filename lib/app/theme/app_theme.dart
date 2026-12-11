import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color gain = Color(0xFF22C55E);
  static const Color loss = Color(0xFFEF4444);
  static const Color neutral = Color(0xFF94A3B8);
  static const Color background = Color(0xFF0B1220);
  static const Color surface = Color(0xFF111A2C);
  static const Color surfaceHigh = Color(0xFF17223A);
  static const Color divider = Color(0xFF1F2A44);
  static const Color accent = Color(0xFF3B82F6);

  static Color forSign(int sign) =>
      sign > 0 ? gain : (sign < 0 ? loss : neutral);
}

abstract final class AppText {
  /// Tabular figures keep columns of numbers from jittering as digits change.
  static const TextStyle numeric = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );
}

abstract final class AppTheme {
  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      brightness: Brightness.dark,
    ).copyWith(surface: AppColors.surface);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      dividerColor: AppColors.divider,
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.surfaceHigh,
      ),
    );
  }
}
