// GENERATED FILE - DO NOT EDIT. Run `npm run tokens` to regenerate from design/tokens.json.

import 'package:material_ui/material_ui.dart';

abstract final class AppColorTokens {
  static const Color green900 = Color(0xFF15452E);
  static const Color green800 = Color(0xFF1E5E3A);
  static const Color green700 = Color(0xFF277D49);
  static const Color green100 = Color(0xFFDFF2E6);
  static const Color green50 = Color(0xFFEFF8F2);
  static const Color earth = Color(0xFF7A5A34);
  static const Color ink = Color(0xFF17231D);
  static const Color muted = Color(0xFF5B6861);
  static const Color line = Color(0xFFDDE5DF);
  static const Color background = Color(0xFFF6F7F3);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F4F1);
  static const Color amber = Color(0xFFD9951F);
  static const Color amberText = Color(0xFF8A5A0F);
  static const Color red = Color(0xFFB83B32);
  static const Color blue = Color(0xFF366996);
  static const Color purple = Color(0xFF664D91);
  static const Color adminShell = Color(0xFF172720);
  static const Color tintMintBg = Color(0xFFE4F3E9);
  static const Color tintAmberBg = Color(0xFFFFF2D9);
  static const Color tintBlueBg = Color(0xFFE5F0F7);
  static const Color tintPurpleBg = Color(0xFFEEE9F7);
  static const Color tintRedBg = Color(0xFFFAE5E2);

  static const Color darkGreen900 = Color(0xFF0E2D1E);
  static const Color darkGreen800 = Color(0xFF17462C);
  static const Color darkGreen700 = Color(0xFF349A5E);
  static const Color darkGreen100 = Color(0xFF1D3C2B);
  static const Color darkGreen50 = Color(0xFF14291E);
  static const Color darkEarth = Color(0xFFB99162);
  static const Color darkInk = Color(0xFFEEF4EF);
  static const Color darkMuted = Color(0xFFA3B4AA);
  static const Color darkLine = Color(0xFF2B3C33);
  static const Color darkBackground = Color(0xFF0E1713);
  static const Color darkSurface = Color(0xFF16221C);
  static const Color darkSurfaceMuted = Color(0xFF1D2C24);
  static const Color darkAmber = Color(0xFFE8A938);
  static const Color darkAmberText = Color(0xFFF4C973);
  static const Color darkRed = Color(0xFFE37067);
  static const Color darkBlue = Color(0xFF72A8D8);
  static const Color darkPurple = Color(0xFFA993D1);
  static const Color darkAdminShell = Color(0xFF0B130F);
  static const Color darkTintMintBg = Color(0xFF1A3526);
  static const Color darkTintAmberBg = Color(0xFF352813);
  static const Color darkTintBlueBg = Color(0xFF162B3A);
  static const Color darkTintPurpleBg = Color(0xFF272138);
  static const Color darkTintRedBg = Color(0xFF3B1B19);
}

abstract final class AppTypographyTokens {
  static const String latinFamily = 'Manrope';
  static const String devanagariFamily = 'Hind';
  static const List<String> fontFallback = ['Hind', 'Manrope'];
  static const double caption = 12.0;
  static const double body = 16.0;
  static const double title = 18.0;
  static const double heading = 22.0;
  static const double display = 28.0;
  static const double marathiLineHeight = 1.55;
  static const double latinLineHeight = 1.45;
}

abstract final class AppSpacingTokens {
  static const double grid = 4.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double base = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double minTouchTarget = 48.0;
}

abstract final class AppRadiusTokens {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double pill = 999.0;
}

abstract final class AppElevationTokens {
  static const double none = 0.0;
  static const double card = 1.0;
  static const double popover = 4.0;
  static const double modal = 8.0;
}

abstract final class AppMotionGenerated {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 240);
  static const Duration emphasis = Duration(milliseconds: 360);
  static const Duration stagger = Duration(milliseconds: 30);
  static const int staggerMaxItems = 8;
  static const Duration maxTotalEntrance = Duration(milliseconds: 400);
  static const double pageSlidePx = 12.0;
  static const Duration reducedFade = Duration(milliseconds: 80);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve inOut = Curves.easeInOutCubic;
}

ThemeData buildGeneratedTheme({Brightness brightness = Brightness.light}) {
  final isDark = brightness == Brightness.dark;
  final colorScheme = isDark
      ? const ColorScheme.dark(
          primary: AppColorTokens.darkGreen700,
          onPrimary: AppColorTokens.darkBackground,
          secondary: AppColorTokens.darkGreen800,
          onSecondary: AppColorTokens.darkInk,
          surface: AppColorTokens.darkSurface,
          onSurface: AppColorTokens.darkInk,
          error: AppColorTokens.darkRed,
          onError: AppColorTokens.darkInk,
          outline: AppColorTokens.darkLine,
        )
      : const ColorScheme.light(
          primary: AppColorTokens.green700,
          onPrimary: AppColorTokens.surface,
          secondary: AppColorTokens.green800,
          onSecondary: AppColorTokens.surface,
          surface: AppColorTokens.surface,
          onSurface: AppColorTokens.ink,
          error: AppColorTokens.red,
          onError: AppColorTokens.surface,
          outline: AppColorTokens.line,
        );

  final ink = isDark ? AppColorTokens.darkInk : AppColorTokens.ink;
  final muted = isDark ? AppColorTokens.darkMuted : AppColorTokens.muted;
  final bg = isDark ? AppColorTokens.darkBackground : AppColorTokens.background;
  final cardColor = isDark ? AppColorTokens.darkSurface : AppColorTokens.surface;
  final line = isDark ? AppColorTokens.darkLine : AppColorTokens.line;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    fontFamily: AppTypographyTokens.latinFamily,
    scaffoldBackgroundColor: bg,
    colorScheme: colorScheme,
    textTheme: TextTheme(
      displaySmall: TextStyle(
        fontSize: AppTypographyTokens.display,
        fontWeight: FontWeight.w800,
        color: ink,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
      headlineSmall: TextStyle(
        fontSize: AppTypographyTokens.heading,
        fontWeight: FontWeight.w800,
        color: ink,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
      titleMedium: TextStyle(
        fontSize: AppTypographyTokens.title,
        fontWeight: FontWeight.w700,
        color: ink,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
      bodyLarge: TextStyle(
        fontSize: AppTypographyTokens.body,
        color: ink,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
      bodyMedium: TextStyle(
        fontSize: AppTypographyTokens.body,
        color: ink,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
      bodySmall: TextStyle(
        fontSize: AppTypographyTokens.caption,
        color: muted,
        height: AppTypographyTokens.marathiLineHeight,
        fontFamilyFallback: AppTypographyTokens.fontFallback,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        minimumSize: const Size(AppSpacingTokens.minTouchTarget, AppSpacingTokens.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.lg, vertical: AppSpacingTokens.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiusTokens.md),
        ),
        textStyle: const TextStyle(
          fontSize: AppTypographyTokens.body,
          fontWeight: FontWeight.w700,
          fontFamily: AppTypographyTokens.latinFamily,
          fontFamilyFallback: AppTypographyTokens.fontFallback,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        backgroundColor: cardColor,
        minimumSize: const Size(AppSpacingTokens.minTouchTarget, AppSpacingTokens.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.lg, vertical: AppSpacingTokens.md),
        side: BorderSide(color: line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadiusTokens.md),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cardColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.base, vertical: AppSpacingTokens.md),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
        borderSide: BorderSide(color: line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
      ),
    ),
    cardTheme: CardThemeData(
      color: cardColor,
      elevation: AppElevationTokens.none,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadiusTokens.md),
        side: BorderSide(color: line),
      ),
    ),
  );
}
