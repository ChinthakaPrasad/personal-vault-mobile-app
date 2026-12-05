import 'package:flutter/material.dart';

/// Lumizec brand color system.
///
/// The palette is built around a deep indigo primary with cyan accents,
/// conveying trust and security — appropriate for a vault application.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF4F46E5);        // Indigo 600
  static const Color primaryLight = Color(0xFF818CF8);    // Indigo 400
  static const Color primaryDark = Color(0xFF3730A3);     // Indigo 800
  static const Color accent = Color(0xFF06B6D4);          // Cyan 500
  static const Color accentLight = Color(0xFF67E8F9);     // Cyan 300

  // ── Surfaces — Light theme ─────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightDivider = Color(0xFFE2E8F0);

  // ── Surfaces — Dark theme ──────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkDivider = Color(0xFF334155);

  // ── Text — Light ───────────────────────────────────────────────────
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextTertiary = Color(0xFF94A3B8);

  // ── Text — Dark ────────────────────────────────────────────────────
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextTertiary = Color(0xFF64748B);

  // ── Semantic ───────────────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Password strength ──────────────────────────────────────────────
  static const Color strengthWeak = Color(0xFFEF4444);
  static const Color strengthFair = Color(0xFFF59E0B);
  static const Color strengthGood = Color(0xFF3B82F6);
  static const Color strengthStrong = Color(0xFF10B981);
  static const Color strengthExcellent = Color(0xFF059669);

  // ── Gradients ──────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF6366F1)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, accent],
  );

  static const LinearGradient darkOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC0F172A)],
  );
}
