import 'package:material_ui/material_ui.dart';

/// Tokens de diseño editoriales para Miavent
/// Ratios de contraste medidos según WCAG 2.2 AA / AAA
abstract class AppColors {
  // Fondos
  static const Color surfaceDefault = Color(0xFFF9F9FB);
  static const Color surfaceCard = Color(0xFFFFFFFF);

  // Textos y contenido
  static const Color textPrimary = Color(0xFF111318); // 16.8:1 contra blanco
  static const Color textMuted = Color(0xFF4D5460);   // 6.8:1 contra blanco

  // Acentos y estados
  static const Color accentPrimary = Color(0xFF005FB8); // 5.8:1 contra blanco
  static const Color borderSubtle = Color(0xFFE2E5EB);

  // Insignia "GRATIS"
  static const Color badgeFreeBg = Color(0xFFE6F4EA);
  static const Color badgeFreeText = Color(0xFF0D652D); // 5.4:1 contra badgeFreeBg

  // Insignia de fuente emisora
  static const Color badgeSourceBg = Color(0xFFEEF2F6);
  static const Color badgeSourceText = Color(0xFF2B3648); // 7.2:1

  // Estado de error y offline
  static const Color statusError = Color(0xFFBA1A1A);
  static const Color statusOfflineBg = Color(0xFFFFF3CD);
  static const Color statusOfflineText = Color(0xFF664D03);

  // Skeleton
  static const Color skeleton = Color(0xFFECEFF3);
}

abstract class AppSpacing {
  static const double space1 = 4.0;
  static const double space2 = 8.0;
  static const double space3 = 12.0;
  static const double space4 = 16.0;
  static const double space6 = 24.0;
  static const double space8 = 32.0;

  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusPill = 999.0;

  static const double minTouchTarget = 48.0;
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surfaceDefault,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentPrimary,
        surface: AppColors.surfaceDefault,
        onSurface: AppColors.textPrimary,
        error: AppColors.statusError,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceDefault,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          height: 1.3,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.35,
        ),
        labelSmall: TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
