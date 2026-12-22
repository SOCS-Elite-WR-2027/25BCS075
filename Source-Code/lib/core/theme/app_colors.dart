import 'package:flutter/material.dart';

class AppColors {
  // Brand / accents
  static const Color primary = Color(0xFF2F6FED);
  static const Color secondary = Color(0xFFFF8A3D);
  static const Color tertiary = Color(0xFF7A5AF8);

  // Clock semantic colors
  static const Color hourHand = Color(0xFF1E3A8A);
  static const Color minuteHand = Color(0xFFEA580C);
  static const Color clockFace = Color(0xFFFFFBF2);
  static const Color clockOutline = Color(0xFF334155);
  static const Color tick = Color(0xFF475569);

  // Day period accents
  static const Color morning = Color(0xFFF59E0B);
  static const Color afternoon = Color(0xFF0EA5E9);
  static const Color evening = Color(0xFF8B5CF6);

  // Feedback
  static const Color success = Color(0xFF16A34A);
  static const Color retry = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2F6FED),
    onPrimary: Colors.white,
    secondary: Color(0xFFFF8A3D),
    onSecondary: Colors.white,
    tertiary: Color(0xFF7A5AF8),
    onTertiary: Colors.white,
    error: Color(0xFFDC2626),
    onError: Colors.white,
    surface: Color(0xFFFFFDF8),
    onSurface: Color(0xFF1F2937),
    surfaceContainerHighest: Color(0xFFF3EFE7),
    onSurfaceVariant: Color(0xFF4B5563),
    outline: Color(0xFF94A3B8),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8AB4FF),
    onPrimary: Color(0xFF082B67),
    secondary: Color(0xFFFFB77C),
    onSecondary: Color(0xFF4A2500),
    tertiary: Color(0xFFC9B8FF),
    onTertiary: Color(0xFF2E176D),
    error: Color(0xFFFCA5A5),
    onError: Color(0xFF450A0A),
    surface: Color(0xFF111827),
    onSurface: Color(0xFFF3F4F6),
    surfaceContainerHighest: Color(0xFF1F2937),
    onSurfaceVariant: Color(0xFFD1D5DB),
    outline: Color(0xFF64748B),
  );
}
