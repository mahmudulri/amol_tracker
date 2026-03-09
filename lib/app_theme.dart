// ═══════════════════════════════════════════════════════════════════════════
//  FILE: app_theme.dart
//  Contains: themeNotifier, DarkColors, LightColors, AppTheme
// ═══════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

// ── Theme notifier (global, no extra packages) ─────────────────────────────
final themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);

// ── Dark palette ───────────────────────────────────────────────────────────
class DarkColors {
  static const bg = Color(0xFF0A0A0F);
  static const surface = Color(0xFF13131A);
  static const card = Color(0xFF1C1C26);
  static const cardBorder = Color(0xFF2A2A38);
  static const accent = Color(0xFF7B5CFA);
  static const accentLight = Color(0xFF9F84FF);
  static const accentGlow = Color(0x337B5CFA);
  static const teal = Color(0xFF3EFFD8);
  static const tealGlow = Color(0x333EFFD8);
  static const textPrimary = Color(0xFFF0EFFE);
  static const textSecondary = Color(0xFF8A8AA0);
  static const textMuted = Color(0xFF4A4A60);
  static const fabShadow = Color(0x807B5CFA);
  static const danger = Color(0xFFFF5C5C);
  static const dangerGlow = Color(0x33FF5C5C);
}

// ── Light palette ──────────────────────────────────────────────────────────
class LightColors {
  static const bg = Color(0xFFF2F0FF);
  static const surface = Color(0xFFFFFFFF);
  static const card = Color(0xFFFFFFFF);
  static const cardBorder = Color(0xFFE2DEFF);
  static const accent = Color(0xFF6B46F5);
  static const accentLight = Color(0xFF8B6BFF);
  static const accentGlow = Color(0x226B46F5);
  static const teal = Color(0xFF00B896);
  static const tealGlow = Color(0x2200B896);
  static const textPrimary = Color(0xFF1A1033);
  static const textSecondary = Color(0xFF6B6688);
  static const textMuted = Color(0xFFB0ABD0);
  static const fabShadow = Color(0x556B46F5);
  static const danger = Color(0xFFE53935);
  static const dangerGlow = Color(0x22E53935);
}

// ── Unified accessor ───────────────────────────────────────────────────────
class AppTheme {
  final bool isDark;
  const AppTheme(this.isDark);

  Color get bg => isDark ? DarkColors.bg : LightColors.bg;
  Color get surface => isDark ? DarkColors.surface : LightColors.surface;
  Color get card => isDark ? DarkColors.card : LightColors.card;
  Color get cardBorder =>
      isDark ? DarkColors.cardBorder : LightColors.cardBorder;
  Color get accent => isDark ? DarkColors.accent : LightColors.accent;
  Color get accentLight =>
      isDark ? DarkColors.accentLight : LightColors.accentLight;
  Color get accentGlow =>
      isDark ? DarkColors.accentGlow : LightColors.accentGlow;
  Color get teal => isDark ? DarkColors.teal : LightColors.teal;
  Color get tealGlow => isDark ? DarkColors.tealGlow : LightColors.tealGlow;
  Color get textPrimary =>
      isDark ? DarkColors.textPrimary : LightColors.textPrimary;
  Color get textSecondary =>
      isDark ? DarkColors.textSecondary : LightColors.textSecondary;
  Color get textMuted => isDark ? DarkColors.textMuted : LightColors.textMuted;
  Color get fabShadow => isDark ? DarkColors.fabShadow : LightColors.fabShadow;
  Color get danger => isDark ? DarkColors.danger : LightColors.danger;
  Color get dangerGlow =>
      isDark ? DarkColors.dangerGlow : LightColors.dangerGlow;

  List<Color> get barPalette => isDark
      ? const [
          Color(0xFF7B5CFA),
          Color(0xFF3EFFD8),
          Color(0xFFFF7B7B),
          Color(0xFFFFB347),
          Color(0xFF7BFF8F),
        ]
      : const [
          Color(0xFF6B46F5),
          Color(0xFF00B896),
          Color(0xFFFF5C5C),
          Color(0xFFFF9500),
          Color(0xFF34C759),
        ];
}
