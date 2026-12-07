import 'package:flutter/material.dart';

/// Lumizec brand color system.
///
/// Obsidian & Amber — a palette drawn from the material world of vaults:
/// burnished brass, warm lamplight, dark stone. No blue.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFFD4A039);        // Antique gold
  static const Color primaryLight = Color(0xFFE8C36A);    // Light gold
  static const Color primaryDark = Color(0xFFA67C20);     // Deep gold
  static const Color accent = Color(0xFFC47D5A);          // Warm copper
  static const Color accentLight = Color(0xFFD9A58A);     // Soft copper

  // ── Surfaces — Light theme ─────────────────────────────────────────
  static const Color lightBackground = Color(0xFFFAF8F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF3EFE9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE5DDD2);

  // ── Surfaces — Dark theme ──────────────────────────────────────────
  static const Color darkBackground = Color(0xFF121010);
  static const Color darkSurface = Color(0xFF1E1A18);
  static const Color darkSurfaceVariant = Color(0xFF2E2825);
  static const Color darkCard = Color(0xFF1E1A18);
  static const Color darkDivider = Color(0xFF3A322D);

  // ── Text — Light ───────────────────────────────────────────────────
  static const Color lightTextPrimary = Color(0xFF1A1412);
  static const Color lightTextSecondary = Color(0xFF5C524A);
  static const Color lightTextTertiary = Color(0xFF9B8E83);

  // ── Text — Dark ────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF2EDE8);
  static const Color darkTextSecondary = Color(0xFFA39890);
  static const Color darkTextTertiary = Color(0xFF6B5F57);

  // ── Semantic ───────────────────────────────────────────────────────
  static const Color success = Color(0xFF5D9E5A);
  static const Color warning = Color(0xFFE0943A);
  static const Color error = Color(0xFFCF4B4B);
  static const Color info = Color(0xFFA8926E);

  // ── Password strength ──────────────────────────────────────────────
  static const Color strengthWeak = Color(0xFFCF4B4B);
  static const Color strengthFair = Color(0xFFE0943A);
  static const Color strengthGood = Color(0xFFD4A039);
  static const Color strengthStrong = Color(0xFF5D9E5A);
  static const Color strengthExcellent = Color(0xFF3D7A3A);

  // ── Gradients ──────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFFC47D5A)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC121010)],
  );
}
