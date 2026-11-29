import 'package:material_ui/material_ui.dart';
import 'tokens.g.dart';

export 'tokens.g.dart';

/// 4-point grid spacing helpers bound directly to [AppSpacingTokens].
abstract final class AppSpacing {
  static const double xs = AppSpacingTokens.xs; // 4
  static const double sm = AppSpacingTokens.sm; // 8
  static const double md = AppSpacingTokens.md; // 12
  static const double base = AppSpacingTokens.base; // 16
  static const double lg = AppSpacingTokens.lg; // 20
  static const double xl = AppSpacingTokens.xl; // 24
  static const double xxl = AppSpacingTokens.xxl; // 32
  static const double touchMin = AppSpacingTokens.minTouchTarget; // 48

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: AppSpacingTokens.base,
    vertical: AppSpacingTokens.base,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(AppSpacingTokens.base);

  static const SizedBox gapXs = SizedBox(height: xs, width: xs);
  static const SizedBox gapSm = SizedBox(height: sm, width: sm);
  static const SizedBox gapMd = SizedBox(height: md, width: md);
  static const SizedBox gapBase = SizedBox(height: base, width: base);
  static const SizedBox gapLg = SizedBox(height: lg, width: lg);
  static const SizedBox gapXl = SizedBox(height: xl, width: xl);
}

extension ThemeSemanticColors on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get fcBackground =>
      isDarkMode ? AppColorTokens.darkBackground : AppColorTokens.background;
  Color get fcSurface =>
      isDarkMode ? AppColorTokens.darkSurface : AppColorTokens.surface;
  Color get fcSurfaceMuted =>
      isDarkMode ? AppColorTokens.darkSurfaceMuted : AppColorTokens.surfaceMuted;
  Color get fcInk =>
      isDarkMode ? AppColorTokens.darkInk : AppColorTokens.ink;
  Color get fcMuted =>
      isDarkMode ? AppColorTokens.darkMuted : AppColorTokens.muted;
  Color get fcLine =>
      isDarkMode ? AppColorTokens.darkLine : AppColorTokens.line;
  Color get fcPrimary =>
      isDarkMode ? AppColorTokens.darkGreen700 : AppColorTokens.green700;
  Color get fcPrimaryDark =>
      isDarkMode ? AppColorTokens.darkGreen800 : AppColorTokens.green800;
  Color get fcPrimaryDeep =>
      isDarkMode ? AppColorTokens.darkGreen900 : AppColorTokens.green900;
  Color get fcTintMint =>
      isDarkMode ? AppColorTokens.darkTintMintBg : AppColorTokens.tintMintBg;
  Color get fcTintAmber =>
      isDarkMode ? AppColorTokens.darkTintAmberBg : AppColorTokens.tintAmberBg;
  Color get fcTintBlue =>
      isDarkMode ? AppColorTokens.darkTintBlueBg : AppColorTokens.tintBlueBg;
  Color get fcTintPurple =>
      isDarkMode ? AppColorTokens.darkTintPurpleBg : AppColorTokens.tintPurpleBg;
  Color get fcTintRed =>
      isDarkMode ? AppColorTokens.darkTintRedBg : AppColorTokens.tintRedBg;
  Color get fcAmberText =>
      isDarkMode ? AppColorTokens.darkAmberText : AppColorTokens.amberText;
  Color get fcRed =>
      isDarkMode ? AppColorTokens.darkRed : AppColorTokens.red;
  Color get fcBlue =>
      isDarkMode ? AppColorTokens.darkBlue : AppColorTokens.blue;
}
