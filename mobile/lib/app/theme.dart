import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../core/design/tokens.g.dart';

/// Builds the complete Material 3 theme backed directly by generated [tokens.g.dart].
abstract final class AppTheme {
  static ThemeData light({bool reducedMotion = false}) =>
      _decorate(buildGeneratedTheme(brightness: Brightness.light), reducedMotion);

  static ThemeData dark({bool reducedMotion = false}) =>
      _decorate(buildGeneratedTheme(brightness: Brightness.dark), reducedMotion);

  static ThemeData _decorate(ThemeData base, bool reducedMotion) {
    final isDark = base.brightness == Brightness.dark;
    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor:
            isDark ? AppColorTokens.darkGreen900 : AppColorTokens.green900,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        titleTextStyle: const TextStyle(
          fontSize: AppTypographyTokens.title,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          fontFamily: AppTypographyTokens.latinFamily,
          fontFamilyFallback: AppTypographyTokens.fontFallback,
        ),
      ),
      pageTransitionsTheme: reducedMotion
          ? const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
                TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
              },
            )
          : const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
                TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
              },
            ),
    );
  }
}

/// Applies the status-bar icon brightness cleanly to match current brightness.
SystemUiOverlayStyle systemOverlayForBrightness(Brightness brightness) {
  return brightness == Brightness.dark
      ? SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColorTokens.darkSurface,
          systemNavigationBarIconBrightness: Brightness.light,
        )
      : SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColorTokens.surface,
          systemNavigationBarIconBrightness: Brightness.dark,
        );
}
