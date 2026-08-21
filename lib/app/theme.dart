import 'package:flutter/material.dart';

/// Colour tokens for gain/loss/flash states, kept in one place so the
/// three features that render price direction (live prices, ticket,
/// holdings) stay visually consistent.
///
/// Direction is never conveyed by hue alone — every place these are used
/// pairs the colour with a ▲/▼ glyph and an explicit sign, so the app
/// reads correctly for colourblind users too.
class AppColors {
  AppColors._();

  static const gain = Color(0xFF1B8A5A);
  static const loss = Color(0xFFD64545);
  static const flat = Color(0xFF6B7280);

  static const gainFlashBg = Color(0x331B8A5A); // ~20% alpha
  static const lossFlashBg = Color(0x33D64545);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF3454D1),
      brightness: Brightness.light,
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontFeatures: const [
          FontFeature.tabularFigures(),
        ]),
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF3454D1),
      brightness: Brightness.dark,
    );
    return base;
  }
}
