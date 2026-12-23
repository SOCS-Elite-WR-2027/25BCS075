import 'package:material_ui/material_ui.dart';

class AppColors {
  // Brand
  static const Color primary = Color(0xFF2F6FED);
  static const Color secondary = Color(0xFFFF8A3D);
  static const Color tertiary = Color(0xFF7A5AF8);

  // Clock semantic colors (high contrast)
  static const Color hourHand = Color(0xFF1E3A8A); // deep indigo
  static const Color minuteHand = Color(0xFFEA580C); // vivid orange
  static const Color secondAccent = Color(0xFF0F766E);
  static const Color clockFace = Color(0xFFFFFBF2);
  static const Color clockFaceDark = Color(0xFF1B2432);
  static const Color clockOutline = Color(0xFF334155);
  static const Color clockOutlineDark = Color(0xFFCBD5E1);
  static const Color tick = Color(0xFF475569);
  static const Color tickDark = Color(0xFF94A3B8);
  static const Color clockNumber = Color(0xFF0F172A);
  static const Color clockNumberDark = Color(0xFFF8FAFC);

  // Day period accents
  static const Color morning = Color(0xFFF59E0B);
  static const Color afternoon = Color(0xFF0EA5E9);
  static const Color evening = Color(0xFF8B5CF6);
  static const Color night = Color(0xFF334155);

  // Feedback
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color retry = Color(0xFFD97706); // gentle amber
  static const Color retrySoft = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFDC2626);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF245FD6),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDCE9FF),
    onPrimaryContainer: Color(0xFF072A63),
    secondary: Color(0xFFEA7A1D),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFFFE4CC),
    onSecondaryContainer: Color(0xFF5A2D00),
    tertiary: Color(0xFF6D4DE3),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFE8E0FF),
    onTertiaryContainer: Color(0xFF2A0E73),
    error: Color(0xFFCC2E2E),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD7),
    onErrorContainer: Color(0xFF410004),
    surface: Color(0xFFFFFDF8),
    onSurface: Color(0xFF1F2937),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFF9EF),
    surfaceContainer: Color(0xFFF9F4EA),
    surfaceContainerHigh: Color(0xFFF3EEE4),
    surfaceContainerHighest: Color(0xFFECE7DD),
    onSurfaceVariant: Color(0xFF4B5563),
    outline: Color(0xFF7B8794),
    outlineVariant: Color(0xFFC7D0DA),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFF2F3540),
    onInverseSurface: Color(0xFFF6F7FB),
    inversePrimary: Color(0xFFADC8FF),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFADC8FF),
    onPrimary: Color(0xFF0A2F66),
    primaryContainer: Color(0xFF1D4D96),
    onPrimaryContainer: Color(0xFFDCE9FF),
    secondary: Color(0xFFFFBE86),
    onSecondary: Color(0xFF4D2500),
    secondaryContainer: Color(0xFF7A3E07),
    onSecondaryContainer: Color(0xFFFFE4CC),
    tertiary: Color(0xFFD0C2FF),
    onTertiary: Color(0xFF351A73),
    tertiaryContainer: Color(0xFF5639B5),
    onTertiaryContainer: Color(0xFFE8E0FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD7),
    surface: Color(0xFF121821),
    onSurface: Color(0xFFE7ECF3),
    surfaceContainerLowest: Color(0xFF0D131B),
    surfaceContainerLow: Color(0xFF18202A),
    surfaceContainer: Color(0xFF1D2631),
    surfaceContainerHigh: Color(0xFF27313D),
    surfaceContainerHighest: Color(0xFF323C49),
    onSurfaceVariant: Color(0xFFC7D0DA),
    outline: Color(0xFF8C97A5),
    outlineVariant: Color(0xFF44505D),
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFFE7ECF3),
    onInverseSurface: Color(0xFF18202A),
    inversePrimary: Color(0xFF2F6FED),
  );
}
