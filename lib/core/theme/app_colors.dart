import 'package:flutter/material.dart';

/// Clean, light professional color palette for Linker.
class AppColors {
  AppColors._();

  // ── Primary Brand ──
  static const Color primary = Color(0xFF4F46E5);       // Indigo-600
  static const Color primaryLight = Color(0xFF818CF8);   // Indigo-400
  static const Color primaryDark = Color(0xFF3730A3);    // Indigo-800

  // ── Secondary ──
  static const Color secondary = Color(0xFF0EA5E9);      // Sky-500
  static const Color secondaryLight = Color(0xFF7DD3FC);  // Sky-300

  // ── Accent ──
  static const Color accent = Color(0xFFF59E0B);         // Amber-500
  static const Color accentLight = Color(0xFFFCD34D);     // Amber-300

  // ── Surfaces (Light Pro) ──
  static const Color background = Color(0xFFF8FAFC);     // Slate-50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F5F9);  // Slate-100
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);         // Slate-200
  static const Color divider = Color(0xFFF1F5F9);        // Slate-100

  // ── Text ──
  static const Color textPrimary = Color(0xFF0F172A);    // Slate-900
  static const Color textSecondary = Color(0xFF64748B);  // Slate-500
  static const Color textTertiary = Color(0xFF94A3B8);   // Slate-400
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Status ──
  static const Color success = Color(0xFF10B981);        // Emerald-500
  static const Color error = Color(0xFFEF4444);          // Red-500
  static const Color warning = Color(0xFFF59E0B);        // Amber-500
  static const Color info = Color(0xFF3B82F6);           // Blue-500

  // ── Gradients ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient softGradient = LinearGradient(
    colors: [Color(0xFFEEF2FF), Color(0xFFF0F9FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Shadows ──
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.04),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get mediumShadow => [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
