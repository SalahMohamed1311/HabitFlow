import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const seed = Color(0xFF167D6B);
  static const palette = [
    0xFF167D6B, 0xFF6654C0, 0xFFD17638, 0xFF3979B0,
    0xFFBB527F, 0xFF6B7B31, 0xFFAD5146, 0xFF496577,
  ];
  static const icons = <String, IconData>{
    'spa': Icons.spa_rounded,
    'book': Icons.menu_book_rounded,
    'fitness': Icons.fitness_center_rounded,
    'mind': Icons.self_improvement_rounded,
    'star': Icons.star_rounded,
    'water': Icons.water_drop_rounded,
    'walk': Icons.directions_walk_rounded,
    'sleep': Icons.bedtime_rounded,
    'work': Icons.work_outline_rounded,
    'food': Icons.restaurant_rounded,
  };
  static IconData icon(String key) => icons[key] ?? Icons.check_circle_outline;

  static ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? const Color(0xFF111917) : const Color(0xFFF5F7F4),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent, surfaceTintColor: Colors.transparent,
        centerTitle: false, scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface, elevation: 0, margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .45)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(18),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      )),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      textTheme: Typography.material2021().black.merge(
        ThemeData(brightness: brightness).textTheme,
      ).apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
    );
  }
}
