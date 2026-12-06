import 'package:flutter/material.dart';

class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accent;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color priorityHigh;
  final Color priorityMedium;
  final Color priorityLow;
  final Color success;
  final Color danger;
  final List<Color> categoryColors;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.priorityHigh,
    required this.priorityMedium,
    required this.priorityLow,
    required this.success,
    required this.danger,
    required this.categoryColors,
  });

  static const light = AppPalette(
    background: Color(0xFFF6F7F9),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEEF2F5),
    border: Color(0xFFE5E7EB),
    primary: Color(0xFF0F766E),
    primaryContainer: Color(0xFFCCFBF1),
    onPrimaryContainer: Color(0xFF134E4A),
    accent: Color(0xFFD97706),
    ink: Color(0xFF111827),
    inkSecondary: Color(0xFF4B5563),
    inkMuted: Color(0xFF6B7280),
    priorityHigh: Color(0xFFDC2626),
    priorityMedium: Color(0xFFD97706),
    priorityLow: Color(0xFF059669),
    success: Color(0xFF059669),
    danger: Color(0xFFDC2626),
    categoryColors: [
      Color(0xFF0F766E), // personal
      Color(0xFF1D4ED8), // work
      Color(0xFF0E7490), // education
      Color(0xFFB45309), // shopping
      Color(0xFF047857), // health
      Color(0xFF4B5563), // other
    ],
  );

  static const dark = AppPalette(
    background: Color(0xFF0E1116),
    surface: Color(0xFF161B22),
    surfaceMuted: Color(0xFF1F2630),
    border: Color(0xFF262C36),
    primary: Color(0xFF2DD4BF),
    primaryContainer: Color(0xFF134E4A),
    onPrimaryContainer: Color(0xFFCCFBF1),
    accent: Color(0xFFF59E0B),
    ink: Color(0xFFF3F4F6),
    inkSecondary: Color(0xFF9CA3AF),
    inkMuted: Color(0xFF6B7280),
    priorityHigh: Color(0xFFF87171),
    priorityMedium: Color(0xFFFBBF24),
    priorityLow: Color(0xFF34D399),
    success: Color(0xFF34D399),
    danger: Color(0xFFF87171),
    categoryColors: [
      Color(0xFF2DD4BF), // personal
      Color(0xFF60A5FA), // work
      Color(0xFF22D3EE), // education
      Color(0xFFFBBF24), // shopping
      Color(0xFF34D399), // health
      Color(0xFF9CA3AF), // other
    ],
  );

  Color categoryColor(int index) {
    return categoryColors[index % categoryColors.length];
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? primary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? accent,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? priorityHigh,
    Color? priorityMedium,
    Color? priorityLow,
    Color? success,
    Color? danger,
    List<Color>? categoryColors,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      priorityHigh: priorityHigh ?? this.priorityHigh,
      priorityMedium: priorityMedium ?? this.priorityMedium,
      priorityLow: priorityLow ?? this.priorityLow,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      categoryColors: categoryColors ?? this.categoryColors,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      priorityHigh: Color.lerp(priorityHigh, other.priorityHigh, t)!,
      priorityMedium: Color.lerp(priorityMedium, other.priorityMedium, t)!,
      priorityLow: Color.lerp(priorityLow, other.priorityLow, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      categoryColors: List.generate(
        categoryColors.length,
        (i) => Color.lerp(categoryColors[i], other.categoryColors[i], t)!,
      ),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
