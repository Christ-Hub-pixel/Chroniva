import 'package:flutter/material.dart';

/// Palette officielle Chroniva (Section 7 du Cahier des charges v1.0).
abstract final class ChronivaColors {
  static const Color midnight = Color(0xFF0B1026);
  static const Color midnightSurface = Color(0xFF131B3A);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color skyAccent = Color(0xFF0EA5E9);
  static const Color accentViolet = Color(0xFF8B5CF6);
  static const Color lightBlueTint = Color(0xFFE8F1FF);

  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color foregroundLight = Color(0xFF1E293B);
  static const Color muted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);

  static const Color backgroundDark = Color(0xFF070B1A);
  static const Color surfaceDark = Color(0xFF111830);
  static const Color borderDark = Color(0xFF232E4D);

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFDC2626);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [skyAccent, primaryBlue, accentViolet],
  );
}
