import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
  static const pill = 999.0;
}

/// Groww-inspired tokens: bright spring green primary, pure white
/// surfaces, charcoal copy. Gain/loss stay colourblind-safe via ▲/▼.
class AppColors {
  AppColors._();

  /// Groww-like primary (~#00D09C).
  static const brand = Color(0xFF00D09C);
  static const brandDark = Color(0xFF00E0A8);
  static const brandDeep = Color(0xFF00B386);
  static const brandInk = Color(0xFF003D32);
  static const brandSoft = Color(0xFFE6FBF5);

  static const ink = Color(0xFF191C27);
  static const inkMuted = Color(0xFF44475B);
  static const inkFaint = Color(0xFF7C7E8C);

  static const gain = Color(0xFF00B386);
  static const gainDark = Color(0xFF00D09C);
  static const loss = Color(0xFFEB5B3C);
  static const lossDark = Color(0xFFFF7A5C);
  static const flat = Color(0xFF7C7E8C);
  static const flatDark = Color(0xFFA0A3B1);

  static const gainFlashBg = Color(0x2600B386);
  static const lossFlashBg = Color(0x26EB5B3C);
  static const gainFlashBgDark = Color(0x3300D09C);
  static const lossFlashBgDark = Color(0x33FF7A5C);

  static const gainSoft = Color(0xFFE6FBF5);
  static const lossSoft = Color(0xFFFFF0ED);
  static const gainSoftDark = Color(0xFF0C2A22);
  static const lossSoftDark = Color(0xFF2D1612);

  static const surfaceLight = Color(0xFFF6F6F9);
  static const cardLight = Color(0xFFFFFFFF);
  static const borderLight = Color(0xFFE8E8EE);

  static const surfaceDark = Color(0xFF0E1118);
  static const cardDark = Color(0xFF171B24);
  static const borderDark = Color(0xFF2A3040);

  static const avatarPalette = [
    Color(0xFF00B386),
    Color(0xFF5367FF),
    Color(0xFFFFB039),
    Color(0xFFEB5B3C),
    Color(0xFF00AEEF),
    Color(0xFF7B61FF),
    Color(0xFF19A974),
    Color(0xFFFF6B8A),
    Color(0xFF2F80ED),
    Color(0xFF27AE60),
  ];

  static Color avatarColorFor(String symbol) {
    final hash = symbol.codeUnits.fold<int>(0, (acc, c) => acc + c);
    return avatarPalette[hash % avatarPalette.length];
  }
}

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
          primary: isDark ? AppColors.brandDark : AppColors.brandDeep,
          onPrimary: isDark ? AppColors.brandInk : Colors.white,
          surface: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          onSurface: isDark ? Colors.white : AppColors.ink,
          onSurfaceVariant: isDark ? AppColors.flatDark : AppColors.inkMuted,
          error: isDark ? AppColors.lossDark : AppColors.loss,
        );

    final textTheme = _textTheme(
      GoogleFonts.plusJakartaSansTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      textTheme: textTheme,
      splashFactory: InkRipple.splashFactory,
    );
    final cardColor = isDark ? AppColors.cardDark : AppColors.cardLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 56,
        leadingWidth: 56,
        titleSpacing: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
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
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: AppSpacing.xxl,
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: AppSpacing.xxl,
          ),
          side: BorderSide(color: borderColor),
          textStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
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
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
        showDragHandle: false,
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base) {
    return base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: base.bodyMedium?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      labelSmall: base.labelSmall?.copyWith(letterSpacing: 0.2),
    );
  }
}
