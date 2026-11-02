import 'package:flutter/material.dart';

class HtColors {
  static const primary = Color(0xFF1E40AF);
  static const primaryDark = Color(0xFF1E3A8A);
  static const secondary = Color(0xFFEA580C);
  static const accent = Color(0xFF06B6D4);
  static const ink = Color(0xFF0F2942);
  static const muted = Color(0xFF64748B);
  static const line = Color(0xFFE2E8F0);
  static const bg = Color(0xFFF3F6FB);
}

ThemeData hasanTradeTheme() {
  const seed = HtColors.primary;
  final scheme = ColorScheme.fromSeed(seedColor: seed, surface: Colors.white);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme.copyWith(primary: HtColors.primary, secondary: HtColors.secondary),
    scaffoldBackgroundColor: HtColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: HtColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: HtColors.ink, fontSize: 18, fontWeight: FontWeight.w700),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HtColors.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HtColors.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: HtColors.primary, width: 1.4)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: HtColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: HtColors.primary.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? HtColors.primary : HtColors.muted,
        );
      }),
    ),
  );
}
