import 'package:flutter/material.dart';

/// Design tokens. Motion follows Emil Kowalski's guidance: short (<300ms),
/// strong ease-out curves, no linear easing for UI.
class Motion {
  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 420);
  static const easeOut = Cubic(0.23, 1, 0.32, 1); // strong ease-out
  static const easeInOut = Cubic(0.77, 0, 0.175, 1);
}

class Gaps {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
}

/// Semantic colors that differ per brightness.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.line,
    required this.text,
    required this.textDim,
    required this.accent,
    required this.success,
  });

  final Color bg, surface, surfaceHigh, line, text, textDim, accent, success;

  static const dark = AppColors(
    bg: Color(0xFF0B0B10),
    surface: Color(0xFF14141C),
    surfaceHigh: Color(0xFF1D1D28),
    line: Color(0xFF262633),
    text: Color(0xFFF4F4F8),
    textDim: Color(0xFF8E8EA3),
    accent: Color(0xFF8B7BFF),
    success: Color(0xFF3DDC97),
  );

  static const light = AppColors(
    bg: Color(0xFFF6F6FA),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEDEDF4),
    line: Color(0xFFE2E2EC),
    text: Color(0xFF14141C),
    textDim: Color(0xFF6B6B80),
    accent: Color(0xFF6C58F5),
    success: Color(0xFF14B87A),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
      line: Color.lerp(line, other.line, t)!,
      text: Color.lerp(text, other.text, t)!,
      textDim: Color.lerp(textDim, other.textDim, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}

ThemeData buildTheme(Brightness b) {
  final c = b == Brightness.dark ? AppColors.dark : AppColors.light;
  final base = ThemeData(
    brightness: b,
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(
      seedColor: c.accent,
      brightness: b,
      surface: c.surface,
    ).copyWith(primary: c.accent),
    scaffoldBackgroundColor: c.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [c],
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: c.text,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      indicatorColor: c.accent.withValues(alpha: 0.16),
      height: 68,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.textDim),
      ),
    ),
    dividerColor: c.line,
  );
}

/// Category palette used to color-code activities.
class CategoryColors {
  static const code = Color(0xFF5B9BFF);
  static const workout = Color(0xFFFF8A4C);
  static const creative = Color(0xFFFF6FB5);
  static const reading = Color(0xFFFFC857);
  static const social = Color(0xFF2EC4B6);
  static const rest = Color(0xFF8E8EA3);
}
