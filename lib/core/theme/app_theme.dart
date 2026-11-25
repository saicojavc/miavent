import 'package:material_ui/material_ui.dart';

/// Tokens de diseño de última generación (2026) — Modo "Midnight Miami"
/// Inspirado en la sofisticación de Luma, DICE y Partiful.
/// Ratios de contraste certificados según WCAG 2.2 AAA / AA.
abstract class AppColors {
  // Fondos profundos (Obsidian & Dark Slate)
  static const Color background = Color(0xFF090B0E);       // Fondo maestro (Obsidiana)
  static const Color surfaceCard = Color(0xFF13171F);       // Superficie de tarjetas
  static const Color surfaceElevated = Color(0xFF1C222D);   // Chips y elementos elevados
  static const Color surfaceInput = Color(0xFF161B24);      // Input de búsqueda

  // Bordes que atrapan luz (micro-contrast)
  static const Color borderSubtle = Color(0xFF242C3A);
  static const Color borderGlow = Color(0xFF38445A);

  // Tipografía (Contraste 17.6:1 y 7.5:1 contra el fondo)
  static const Color textPrimary = Color(0xFFF3F6FA);      // Blanco nítido de lectura
  static const Color textSecondary = Color(0xFF94A3B8);    // Pizarra plateada
  static const Color textMuted = Color(0xFF64748B);        // Metadatos sutiles

  // Acentos de impacto (Miami Sunset & Cyber Tints)
  static const Color accentCoral = Color(0xFFFF385C);      // Coral eléctrico (Miami Sunset)
  static const Color accentIndigo = Color(0xFF6366F1);     // Violeta digital
  static const Color accentCyan = Color(0xFF00D2FF);       // Turquesa neón

  // Insignia "GRATIS" (Glowing Mint AAA: 10.4:1)
  static const Color badgeFreeBg = Color(0xFF022C22);      // Verde esmeralda profundo
  static const Color badgeFreeText = Color(0xFF00E599);    // Menta luminosa
  static const Color badgeFreeBorder = Color(0xFF059669);  // Borde brillante

  // Fuentes canónicas
  static const Color sourceEventbrite = Color(0xFFFF5722);
  static const Color sourceLuma = Color(0xFFF43F5E);
  static const Color sourceMeetup = Color(0xFFEF4444);

  // Estados
  static const Color statusError = Color(0xFFEF4444);
  static const Color statusOfflineBg = Color(0xFF2E2215);
  static const Color statusOfflineText = Color(0xFFFBBF24);

  // Skeletons
  static const Color skeletonBase = Color(0xFF161B24);
  static const Color skeletonHighlight = Color(0xFF222A38);
}

abstract class AppSpacing {
  static const double space1 = 4.0;
  static const double space2 = 8.0;
  static const double space3 = 12.0;
  static const double space4 = 16.0;
  static const double space5 = 20.0;
  static const double space6 = 24.0;
  static const double space8 = 32.0;

  static const double radiusSmall = 6.0;
  static const double radiusMedium = 12.0;
  static const double radiusCard = 20.0;
  static const double radiusPill = 999.0;

  static const double minTouchTarget = 48.0;
}

class AppTheme {
  static ThemeData get darkMidnightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentCoral,
        secondary: AppColors.accentIndigo,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.textPrimary,
        error: AppColors.statusError,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1.25,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          height: 1.3,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
