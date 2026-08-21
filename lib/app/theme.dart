import 'package:flutter/material.dart';

/// Design tokens — spacing and radius live in one place so every screen
/// pulls from the same 8pt-ish scale instead of inventing numbers.
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;
}

class AppRadius {
  AppRadius._();
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 28.0;
}

/// Colour tokens for gain/loss/flash states and brand surfaces, kept in
/// one place so every screen that renders price direction stays visually
/// consistent across light and dark.
///
/// Direction is never conveyed by hue alone — every place these are used
/// pairs the colour with a ▲/▼ glyph and an explicit sign, so the app
/// reads correctly for colourblind users too.
class AppColors {
  AppColors._();

  static const brand = Color(0xFF4F46E5);
  static const brandDark = Color(0xFF818CF8);

  static const gain = Color(0xFF15803D);
  static const gainDark = Color(0xFF4ADE80);
  static const loss = Color(0xFFDC2626);
  static const lossDark = Color(0xFFF87171);
  static const flat = Color(0xFF6B7280);
  static const flatDark = Color(0xFF9CA3AF);

  static const gainFlashBg = Color(0x2615803D);
  static const lossFlashBg = Color(0x26DC2626);
  static const gainFlashBgDark = Color(0x334ADE80);
  static const lossFlashBgDark = Color(0x33F87171);

  static const gainSoft = Color(0xFFECFDF3);
  static const lossSoft = Color(0xFFFEF2F2);
  static const gainSoftDark = Color(0xFF12291C);
  static const lossSoftDark = Color(0xFF2D1414);

  static const surfaceLight = Color(0xFFF7F7FB);
  static const cardLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFE8E8F0);

  static const surfaceDark = Color(0xFF0B0E14);
  static const cardDark = Color(0xFF161B25);
  static const borderDark = Color(0xFF262C39);

  /// A small deterministic palette used to colour symbol avatars, so the
  /// same symbol always gets the same colour across screens.
  static const avatarPalette = [
    Color(0xFF4F46E5),
    Color(0xFF0EA5E9),
    Color(0xFF059669),
    Color(0xFFD97706),
    Color(0xFFDB2777),
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
    Color(0xFFCA8A04),
    Color(0xFFE11D48),
    Color(0xFF2563EB),
  ];

  static Color avatarColorFor(String symbol) {
    final hash = symbol.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return avatarPalette[hash % avatarPalette.length];
  }
}

/// Semantic accessors so widgets never hardcode a light/dark branch
/// themselves — call `context.colors.gain` etc.
extension AppColorsX on BuildContext {
  bool get _isDark => Theme.of(this).brightness == Brightness.dark;

  Color get gainColor => _isDark ? AppColors.gainDark : AppColors.gain;
  Color get lossColor => _isDark ? AppColors.lossDark : AppColors.loss;
  Color get flatColor => _isDark ? AppColors.flatDark : AppColors.flat;
  Color get gainFlashBg =>
      _isDark ? AppColors.gainFlashBgDark : AppColors.gainFlashBg;
  Color get lossFlashBg =>
      _isDark ? AppColors.lossFlashBgDark : AppColors.lossFlashBg;
  Color get gainSoftBg => _isDark ? AppColors.gainSoftDark : AppColors.gainSoft;
  Color get lossSoftBg => _isDark ? AppColors.lossSoftDark : AppColors.lossSoft;
  Color get cardBg => _isDark ? AppColors.cardDark : AppColors.cardLight;
  Color get borderColor =>
      _isDark ? AppColors.borderDark : AppColors.borderLight;
}

class AppTheme {
  AppTheme._();

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.brand,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? AppColors.brandDark : AppColors.brand,
          surface: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          error: isDark ? AppColors.lossDark : AppColors.loss,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
    );
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: _textTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: base.textTheme.bodyLarge?.color,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: borderColor),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        space: 1,
        thickness: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          side: BorderSide(color: borderColor),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(color: borderColor),
        ),
        backgroundColor: cardColor,
        side: BorderSide(color: borderColor),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    return base
        .copyWith(
          headlineSmall: base.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
          titleLarge: base.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
          titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          bodyMedium: base.bodyMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          bodyLarge: base.bodyLarge?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          labelSmall: base.labelSmall?.copyWith(letterSpacing: 0.2),
        )
        .apply(fontSizeFactor: 1.0);
  }
}
