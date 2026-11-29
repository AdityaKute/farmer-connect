#!/usr/bin/env node
/**
 * Token generator for Farmer Connect.
 * Reads design/tokens.json and generates:
 *   1. src/styles/tokens.css
 *   2. src/motion/tokens.ts
 *   3. mobile/lib/core/design/tokens.g.dart
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const tokensPath = path.join(rootDir, 'design', 'tokens.json');
const tokens = JSON.parse(fs.readFileSync(tokensPath, 'utf8'));

function toKebab(str) {
  return str.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase();
}

function hexToDartColor(hex) {
  const clean = hex.replace('#', '').toUpperCase();
  return `Color(0xFF${clean})`;
}

// ── WCAG Contrast Verification ───────────────────────────────────────────────
function luminance(hex) {
  const clean = hex.replace('#', '');
  const rgb = [0, 2, 4].map((i) => {
    const c = parseInt(clean.slice(i, i + 2), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
  });
  return 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
}

function contrast(a, b) {
  const l1 = luminance(a);
  const l2 = luminance(b);
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

const mutedContrastBg = contrast(tokens.color.light.muted, tokens.color.light.background);
if (mutedContrastBg < 4.5) {
  throw new Error(
    `Muted color ${tokens.color.light.muted} failed 4.5:1 contrast on ${tokens.color.light.background}: got ${mutedContrastBg.toFixed(2)}`
  );
}
const darkMutedContrastBg = contrast(tokens.color.dark.muted, tokens.color.dark.background);
if (darkMutedContrastBg < 4.5) {
  throw new Error(
    `Dark muted color ${tokens.color.dark.muted} failed 4.5:1 contrast on ${tokens.color.dark.background}: got ${darkMutedContrastBg.toFixed(2)}`
  );
}

// ── 1. Generate src/styles/tokens.css ────────────────────────────────────────
const cssLines = [
  '/* GENERATED FILE - DO NOT EDIT. Run `npm run tokens` to regenerate from design/tokens.json. */',
  '',
  ':root {',
];

for (const [k, v] of Object.entries(tokens.color.light)) {
  const cssVar = k === 'background' ? 'bg' : k === 'surface' ? 'white' : toKebab(k);
  cssLines.push(`  --fc-${toKebab(k)}: ${v};`);
  cssLines.push(`  --${cssVar}: ${v};`);
}

cssLines.push(
  `  --on-primary: #FFFFFF;`,
  `  --font-latin: '${tokens.typography.latinFamily}', sans-serif;`,
  `  --font-devanagari: '${tokens.typography.devanagariFamily}', sans-serif;`,
  `  --font-sans: '${tokens.typography.latinFamily}', '${tokens.typography.devanagariFamily}', sans-serif;`,
  `  --text-caption: ${tokens.typography.scale.caption}px;`,
  `  --text-body: ${tokens.typography.scale.body}px;`,
  `  --text-title: ${tokens.typography.scale.title}px;`,
  `  --text-heading: ${tokens.typography.scale.heading}px;`,
  `  --text-display: ${tokens.typography.scale.display}px;`,
  `  --lh-latin: ${tokens.typography.lineHeight.latin};`,
  `  --lh-marathi: ${tokens.typography.lineHeight.marathi};`,
  `  --space-xs: ${tokens.spacing.xs}px;`,
  `  --space-sm: ${tokens.spacing.sm}px;`,
  `  --space-md: ${tokens.spacing.md}px;`,
  `  --space-base: ${tokens.spacing.base}px;`,
  `  --space-lg: ${tokens.spacing.lg}px;`,
  `  --space-xl: ${tokens.spacing.xl}px;`,
  `  --space-xxl: ${tokens.spacing.xxl}px;`,
  `  --radius-sm: ${tokens.radius.sm}px;`,
  `  --radius-md: ${tokens.radius.md}px;`,
  `  --radius-lg: ${tokens.radius.lg}px;`,
  `  --radius-pill: ${tokens.radius.pill}px;`,
  `  --touch-min: ${tokens.touchTarget.webPx}px;`,
  `  --motion-fast: ${tokens.motion.fastMs}ms;`,
  `  --motion-standard: ${tokens.motion.standardMs}ms;`,
  `  --motion-emphasis: ${tokens.motion.emphasisMs}ms;`,
  `  --motion-enter: cubic-bezier(${tokens.motion.enterCubic.join(', ')});`,
  `  --motion-exit: cubic-bezier(${tokens.motion.exitCubic.join(', ')});`,
  `  color-scheme: light dark;`,
  '}',
  '',
  '@media (prefers-color-scheme: dark) {',
  '  :root:not([data-theme="light"]) {',
);

for (const [k, v] of Object.entries(tokens.color.dark)) {
  const cssVar = k === 'background' ? 'bg' : k === 'surface' ? 'white' : toKebab(k);
  cssLines.push(`    --fc-${toKebab(k)}: ${v};`);
  cssLines.push(`    --${cssVar}: ${v};`);
}

cssLines.push('    --on-primary: #0E1713;', '  }', '}', '');

const cssOut = path.join(rootDir, 'src', 'styles', 'tokens.css');
fs.mkdirSync(path.dirname(cssOut), { recursive: true });
fs.writeFileSync(cssOut, cssLines.join('\n'), 'utf8');

// ── 2. Generate src/motion/tokens.ts ─────────────────────────────────────────
const tsLines = [
  '// GENERATED FILE - DO NOT EDIT. Run `npm run tokens` to regenerate from design/tokens.json.',
  '',
  'export const MOTION_TOKENS = {',
  `  fastMs: ${tokens.motion.fastMs},`,
  `  standardMs: ${tokens.motion.standardMs},`,
  `  emphasisMs: ${tokens.motion.emphasisMs},`,
  `  fastSec: ${tokens.motion.fastMs / 1000},`,
  `  standardSec: ${tokens.motion.standardMs / 1000},`,
  `  emphasisSec: ${tokens.motion.emphasisMs / 1000},`,
  `  staggerSec: ${tokens.motion.staggerMs / 1000},`,
  `  staggerMaxItems: ${tokens.motion.staggerMaxItems},`,
  `  maxTotalEntranceMs: ${tokens.motion.maxTotalEntranceMs},`,
  `  pageSlidePx: ${tokens.motion.pageSlidePx},`,
  `  reducedFadeSec: ${tokens.motion.reducedFadeMs / 1000},`,
  `  enterEase: 'power3.out',`,
  `  exitEase: 'power2.in',`,
  '} as const;',
  '',
];

const tsOut = path.join(rootDir, 'src', 'motion', 'tokens.ts');
fs.mkdirSync(path.dirname(tsOut), { recursive: true });
fs.writeFileSync(tsOut, tsLines.join('\n'), 'utf8');

// ── 3. Generate mobile/lib/core/design/tokens.g.dart ─────────────────────────
const dartLines = [
  '// GENERATED FILE - DO NOT EDIT. Run `npm run tokens` to regenerate from design/tokens.json.',
  '',
  "import 'package:material_ui/material_ui.dart';",
  '',
  'abstract final class AppColorTokens {',
];

for (const [k, v] of Object.entries(tokens.color.light)) {
  dartLines.push(`  static const Color ${k} = ${hexToDartColor(v)};`);
}
dartLines.push('');
for (const [k, v] of Object.entries(tokens.color.dark)) {
  const cap = k[0].toUpperCase() + k.slice(1);
  dartLines.push(`  static const Color dark${cap} = ${hexToDartColor(v)};`);
}

dartLines.push(
  '}',
  '',
  'abstract final class AppTypographyTokens {',
  `  static const String latinFamily = '${tokens.typography.latinFamily}';`,
  `  static const String devanagariFamily = '${tokens.typography.devanagariFamily}';`,
  `  static const List<String> fontFallback = ['${tokens.typography.devanagariFamily}', '${tokens.typography.latinFamily}'];`,
  `  static const double caption = ${tokens.typography.scale.caption}.0;`,
  `  static const double body = ${tokens.typography.scale.body}.0;`,
  `  static const double title = ${tokens.typography.scale.title}.0;`,
  `  static const double heading = ${tokens.typography.scale.heading}.0;`,
  `  static const double display = ${tokens.typography.scale.display}.0;`,
  `  static const double marathiLineHeight = ${tokens.typography.lineHeight.marathi};`,
  `  static const double latinLineHeight = ${tokens.typography.lineHeight.latin};`,
  '}',
  '',
  'abstract final class AppSpacingTokens {',
  `  static const double grid = ${tokens.spacing.grid}.0;`,
  `  static const double xs = ${tokens.spacing.xs}.0;`,
  `  static const double sm = ${tokens.spacing.sm}.0;`,
  `  static const double md = ${tokens.spacing.md}.0;`,
  `  static const double base = ${tokens.spacing.base}.0;`,
  `  static const double lg = ${tokens.spacing.lg}.0;`,
  `  static const double xl = ${tokens.spacing.xl}.0;`,
  `  static const double xxl = ${tokens.spacing.xxl}.0;`,
  `  static const double minTouchTarget = ${tokens.touchTarget.flutterDp}.0;`,
  '}',
  '',
  'abstract final class AppRadiusTokens {',
  `  static const double sm = ${tokens.radius.sm}.0;`,
  `  static const double md = ${tokens.radius.md}.0;`,
  `  static const double lg = ${tokens.radius.lg}.0;`,
  `  static const double pill = ${tokens.radius.pill}.0;`,
  '}',
  '',
  'abstract final class AppElevationTokens {',
  `  static const double none = ${tokens.elevation.none}.0;`,
  `  static const double card = ${tokens.elevation.card}.0;`,
  `  static const double popover = ${tokens.elevation.popover}.0;`,
  `  static const double modal = ${tokens.elevation.modal}.0;`,
  '}',
  '',
  'abstract final class AppMotionGenerated {',
  `  static const Duration fast = Duration(milliseconds: ${tokens.motion.fastMs});`,
  `  static const Duration standard = Duration(milliseconds: ${tokens.motion.standardMs});`,
  `  static const Duration emphasis = Duration(milliseconds: ${tokens.motion.emphasisMs});`,
  `  static const Duration stagger = Duration(milliseconds: ${tokens.motion.staggerMs});`,
  `  static const int staggerMaxItems = ${tokens.motion.staggerMaxItems};`,
  `  static const Duration maxTotalEntrance = Duration(milliseconds: ${tokens.motion.maxTotalEntranceMs});`,
  `  static const double pageSlidePx = ${tokens.motion.pageSlidePx}.0;`,
  `  static const Duration reducedFade = Duration(milliseconds: ${tokens.motion.reducedFadeMs});`,
  `  static const Curve enter = Curves.easeOutCubic;`,
  `  static const Curve exit = Curves.easeInCubic;`,
  `  static const Curve inOut = Curves.easeInOutCubic;`,
  '}',
  '',
  'ThemeData buildGeneratedTheme({Brightness brightness = Brightness.light}) {',
  '  final isDark = brightness == Brightness.dark;',
  '  final colorScheme = isDark',
  '      ? const ColorScheme.dark(',
  '          primary: AppColorTokens.darkGreen700,',
  '          onPrimary: AppColorTokens.darkBackground,',
  '          secondary: AppColorTokens.darkGreen800,',
  '          onSecondary: AppColorTokens.darkInk,',
  '          surface: AppColorTokens.darkSurface,',
  '          onSurface: AppColorTokens.darkInk,',
  '          error: AppColorTokens.darkRed,',
  '          onError: AppColorTokens.darkInk,',
  '          outline: AppColorTokens.darkLine,',
  '        )',
  '      : const ColorScheme.light(',
  '          primary: AppColorTokens.green700,',
  '          onPrimary: AppColorTokens.surface,',
  '          secondary: AppColorTokens.green800,',
  '          onSecondary: AppColorTokens.surface,',
  '          surface: AppColorTokens.surface,',
  '          onSurface: AppColorTokens.ink,',
  '          error: AppColorTokens.red,',
  '          onError: AppColorTokens.surface,',
  '          outline: AppColorTokens.line,',
  '        );',
  '',
  '  final ink = isDark ? AppColorTokens.darkInk : AppColorTokens.ink;',
  '  final muted = isDark ? AppColorTokens.darkMuted : AppColorTokens.muted;',
  '  final bg = isDark ? AppColorTokens.darkBackground : AppColorTokens.background;',
  '  final cardColor = isDark ? AppColorTokens.darkSurface : AppColorTokens.surface;',
  '  final line = isDark ? AppColorTokens.darkLine : AppColorTokens.line;',
  '',
  '  return ThemeData(',
  '    useMaterial3: true,',
  '    brightness: brightness,',
  '    materialTapTargetSize: MaterialTapTargetSize.padded,',
  '    fontFamily: AppTypographyTokens.latinFamily,',
  '    scaffoldBackgroundColor: bg,',
  '    colorScheme: colorScheme,',
  '    textTheme: TextTheme(',
  '      displaySmall: TextStyle(',
  '        fontSize: AppTypographyTokens.display,',
  '        fontWeight: FontWeight.w800,',
  '        color: ink,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '      headlineSmall: TextStyle(',
  '        fontSize: AppTypographyTokens.heading,',
  '        fontWeight: FontWeight.w800,',
  '        color: ink,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '      titleMedium: TextStyle(',
  '        fontSize: AppTypographyTokens.title,',
  '        fontWeight: FontWeight.w700,',
  '        color: ink,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '      bodyLarge: TextStyle(',
  '        fontSize: AppTypographyTokens.body,',
  '        color: ink,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '      bodyMedium: TextStyle(',
  '        fontSize: AppTypographyTokens.body,',
  '        color: ink,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '      bodySmall: TextStyle(',
  '        fontSize: AppTypographyTokens.caption,',
  '        color: muted,',
  '        height: AppTypographyTokens.marathiLineHeight,',
  '        fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '      ),',
  '    ),',
  '    elevatedButtonTheme: ElevatedButtonThemeData(',
  '      style: ElevatedButton.styleFrom(',
  '        backgroundColor: colorScheme.primary,',
  '        foregroundColor: colorScheme.onPrimary,',
  '        minimumSize: const Size(AppSpacingTokens.minTouchTarget, AppSpacingTokens.minTouchTarget),',
  '        padding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.lg, vertical: AppSpacingTokens.md),',
  '        shape: RoundedRectangleBorder(',
  '          borderRadius: BorderRadius.circular(AppRadiusTokens.md),',
  '        ),',
  '        textStyle: const TextStyle(',
  '          fontSize: AppTypographyTokens.body,',
  '          fontWeight: FontWeight.w700,',
  '          fontFamily: AppTypographyTokens.latinFamily,',
  '          fontFamilyFallback: AppTypographyTokens.fontFallback,',
  '        ),',
  '      ),',
  '    ),',
  '    outlinedButtonTheme: OutlinedButtonThemeData(',
  '      style: OutlinedButton.styleFrom(',
  '        foregroundColor: ink,',
  '        backgroundColor: cardColor,',
  '        minimumSize: const Size(AppSpacingTokens.minTouchTarget, AppSpacingTokens.minTouchTarget),',
  '        padding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.lg, vertical: AppSpacingTokens.md),',
  '        side: BorderSide(color: line),',
  '        shape: RoundedRectangleBorder(',
  '          borderRadius: BorderRadius.circular(AppRadiusTokens.md),',
  '        ),',
  '      ),',
  '    ),',
  '    inputDecorationTheme: InputDecorationTheme(',
  '      filled: true,',
  '      fillColor: cardColor,',
  '      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacingTokens.base, vertical: AppSpacingTokens.md),',
  '      border: OutlineInputBorder(',
  '        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),',
  '        borderSide: BorderSide(color: line),',
  '      ),',
  '      enabledBorder: OutlineInputBorder(',
  '        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),',
  '        borderSide: BorderSide(color: line),',
  '      ),',
  '      focusedBorder: OutlineInputBorder(',
  '        borderRadius: BorderRadius.circular(AppRadiusTokens.sm),',
  '        borderSide: BorderSide(color: colorScheme.primary, width: 1.8),',
  '      ),',
  '    ),',
  '    cardTheme: CardThemeData(',
  '      color: cardColor,',
  '      elevation: AppElevationTokens.none,',
  '      margin: EdgeInsets.zero,',
  '      shape: RoundedRectangleBorder(',
  '        borderRadius: BorderRadius.circular(AppRadiusTokens.md),',
  '        side: BorderSide(color: line),',
  '      ),',
  '    ),',
  '  );',
  '}',
  '',
);

const dartOut = path.join(rootDir, 'mobile', 'lib', 'core', 'design', 'tokens.g.dart');
fs.mkdirSync(path.dirname(dartOut), { recursive: true });
fs.writeFileSync(dartOut, dartLines.join('\n'), 'utf8');

console.log(
  `Generated tokens cleanly (muted contrast on bg = ${mutedContrastBg.toFixed(2)}:1):\n` +
    `  - ${path.relative(rootDir, cssOut)}\n` +
    `  - ${path.relative(rootDir, tsOut)}\n` +
    `  - ${path.relative(rootDir, dartOut)}`
);
