import 'package:flutter/material.dart';

/// Pink & purple colour palette used across the whole app,
/// so every page keeps the same look and feel.
class AppColors {
  static const Color pink = Color(0xFFF06292);
  static const Color hotPink = Color(0xFFEC407A);
  static const Color blush = Color(0xFFFCE4EC);
  static const Color lavender = Color(0xFFE1BEE7);
  static const Color lilac = Color(0xFFCE93D8);
  static const Color purple = Color(0xFF9C27B0);
  static const Color deepPurple = Color(0xFF6A1B9A);
  static const Color background = Color(0xFFFFF5FA);
  static const Color textDark = Color(0xFF3E1F47);
  static const Color textSoft = Color(0xFF8E6A9A);
  static const Color gold = Color(0xFFFFB300);

  // Transparent tints (ARGB) – avoids withOpacity()/withValues() version issues
  static const Color white85 = Color(0xD9FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color shadow = Color(0x339C27B0);
  static const Color overlayTop = Color(0x00000000);
  static const Color overlayBottom = Color(0xB34A148C);
}

/// Gradients reused by buttons, headers and banners.
class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFFFF80AB), Color(0xFFBA68C8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient deep = LinearGradient(
    colors: [AppColors.hotPink, AppColors.deepPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient soft = LinearGradient(
    colors: [AppColors.blush, Color(0xFFF3E5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Global Material 3 theme.
class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.purple,
        primary: AppColors.purple,
        secondary: AppColors.pink,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
  }
}
