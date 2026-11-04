import 'package:flutter/material.dart';

/// Moodly brand palette — "Serene Nature" design system.
///
/// All colors are defined here so the design system stays consistent across
/// screens and both themes. No widget should hardcode a brand color.
abstract final class AppColors {
  // ── Brand (light) ────────────────────────────────────────────────────
  static const Color primary = Color(0xFF78917B); // sage green
  static const Color secondary = Color(0xFFB8C9AE); // soft sage
  static const Color accent = Color(0xFFD8BFA5); // warm terracotta
  static const Color darkForest = Color(0xFF344B3B); // deep forest green
  static const Color mint = Color(0xFFB9E8D2); // mint accent (retained)
  static const Color white = Color(0xFFFFFFFF);

  // ── Light surfaces ───────────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F1E8); // warm cream
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCardBorder = Color(0xFFE8E2D8); // soft cream border
  static const Color lightSurfaceTint = Color(0xFFF3F0FF); // grouped sections

  // ── Primary text / secondary text (light) ────────────────────────────
  static const Color lightPrimaryText = Color(0xFF344B3B); // dark forest
  static const Color lightSecondaryText = Color(0xFF827F75); // muted taupe

  // ── Brand (dark) ─────────────────────────────────────────────────────
  static const Color darkPrimary = Color(0xFFA9BFA6); // light sage
  static const Color darkSecondary = Color(0xFFC9D8C2); // pale sage
  static const Color darkAccent = Color(0xFFE8CFAF); // warm terracotta
  static const Color darkMint = Color(0xFF9DE2C3); // retained for compatibility

  // ── Dark surfaces ────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF171F19); // deep forest bg
  static const Color darkSurface = Color(0xFF222D24); // dark green card
  static const Color darkCardBorder = Color(0xFF3A4A3D); // forest border
  static const Color darkSurfaceTint = Color(0xFF2C3B2E); // grouped sections

  // ── Primary text / secondary text (dark) ─────────────────────────────
  static const Color darkPrimaryText = Color(0xFFF5F1E8); // warm cream
  static const Color darkSecondaryText = Color(0xFFB9B6AE); // muted taupe

  // ── Feedback ─────────────────────────────────────────────────────────
  static const Color danger = Color(0xFFC94F6C);
  static const Color dangerLight = Color(0xFFFDECEF);

  // ── Mood colors (gentle, nature-aligned variations) ───────────────────
  /// Happy — gentle sage green
  static const Color moodHappy = Color(0xFF78917B);

  /// Calm — gentle soft blue-green
  static const Color moodCalm = Color(0xFF8FB3B3);

  /// Neutral — gentle warm stone
  static const Color moodNeutral = Color(0xFFC9BBA9);

  /// Sad — gentle dusty blue
  static const Color moodSad = Color(0xFF9FB3C8);

  /// Anxious — gentle warm amber
  static const Color moodAnxious = Color(0xFFD8BFA5);

  /// Angry — gentle terracotta
  static const Color moodAngry = Color(0xFFC07A5A);

  /// Soft brand gradient used for hero cards and the splash screen.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF5B705F)],
  );
}
