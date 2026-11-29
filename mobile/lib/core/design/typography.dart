import 'package:material_ui/material_ui.dart';
import 'tokens.g.dart';

/// Shared typography helpers grounded in generated [AppTypographyTokens].
abstract final class AppTextStyles {
  static const List<String> fallback = AppTypographyTokens.fontFallback;

  static TextStyle display(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.displaySmall!.copyWith(
          fontSize: AppTypographyTokens.display,
          fontWeight: FontWeight.w800,
          height: AppTypographyTokens.marathiLineHeight,
          color: color,
          fontFamilyFallback: fallback,
        );
  }

  static TextStyle heading(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.headlineSmall!.copyWith(
          fontSize: AppTypographyTokens.heading,
          fontWeight: FontWeight.w800,
          height: AppTypographyTokens.marathiLineHeight,
          color: color,
          fontFamilyFallback: fallback,
        );
  }

  static TextStyle title(BuildContext context, {Color? color, FontWeight? weight}) {
    return Theme.of(context).textTheme.titleMedium!.copyWith(
          fontSize: AppTypographyTokens.title,
          fontWeight: weight ?? FontWeight.w700,
          height: AppTypographyTokens.marathiLineHeight,
          color: color,
          fontFamilyFallback: fallback,
        );
  }

  static TextStyle body(BuildContext context, {Color? color, FontWeight? weight}) {
    return Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: AppTypographyTokens.body,
          fontWeight: weight ?? FontWeight.w400,
          height: AppTypographyTokens.marathiLineHeight,
          color: color,
          fontFamilyFallback: fallback,
        );
  }

  static TextStyle caption(BuildContext context, {Color? color, FontWeight? weight}) {
    return Theme.of(context).textTheme.bodySmall!.copyWith(
          fontSize: AppTypographyTokens.caption,
          fontWeight: weight ?? FontWeight.w500,
          height: AppTypographyTokens.marathiLineHeight,
          color: color,
          fontFamilyFallback: fallback,
        );
  }
}
