import 'package:flutter/material.dart';

/// Warm Paper & Living Day theme tokens (WCAG AAA high-contrast elderly UI).
class WeCareColors {
  WeCareColors._();

  static const Color warmIvory = Color(0xFFFBF7F0);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF3EDE2);
  static const Color warmBorder = Color(0xFFE2DAD0);
  static const Color strongBorder = Color(0xFF8B928F);

  static const Color charcoalInk = Color(0xFF1C2321);
  static const Color inkMuted = Color(0xFF3A4340);

  /// Reserved strictly for Emergency SOS and Scam Danger warnings.
  static const Color sosCrimson = Color(0xFFC62828);
  static const Color sosCrimsonDark = Color(0xFFA61B1B);
  static const Color sosSoftBg = Color(0xFFFFEDEA);

  /// Health, medicines, daily check-ins, and safe confirmations.
  static const Color deepSage = Color(0xFF1B6B58);
  static const Color deepSageAccessible = Color(0xFF145646);
  static const Color sageSoftBg = Color(0xFFEBF5F1);

  /// Community warmth, Voice Mitr, and Silver Wisdom.
  static const Color warmTerracotta = Color(0xFFC85A32);
  static const Color terracottaDark = Color(0xFF8D3616);
  static const Color terracottaSoftBg = Color(0xFFFFEDE8);

  /// Digital safety, Scam Shield, and remote family trust.
  static const Color calmIndigo = Color(0xFF1E4D8C);
  static const Color indigoSoftBg = Color(0xFFECF0FF);

  /// WhatsApp dispatch accent for Zero-App Linked Neighbour actions (WCAG AAA >= 7:1 with white text).
  static const Color whatsAppGreen = Color(0xFF0E5A2B);
  static const Color whatsAppSoftBg = Color(0xFFE7F7ED);

  /// Caution / missed check-in amber.
  static const Color amberBorder = Color(0xFFB45309);
  static const Color amberSoftBg = Color(0xFFFFF6E5);
}

class WeCareTheme {
  WeCareTheme._();

  static ThemeData buildTheme({bool extraLargeText = false}) {
    final scale = extraLargeText ? 1.12 : 1.0;

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: WeCareColors.warmIvory,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: WeCareColors.deepSageAccessible,
        onPrimary: Colors.white,
        primaryContainer: WeCareColors.sageSoftBg,
        onPrimaryContainer: Color(0xFF00382C),
        secondary: WeCareColors.terracottaDark,
        onSecondary: Colors.white,
        secondaryContainer: WeCareColors.terracottaSoftBg,
        onSecondaryContainer: Color(0xFF5C1900),
        tertiary: WeCareColors.calmIndigo,
        onTertiary: Colors.white,
        tertiaryContainer: WeCareColors.indigoSoftBg,
        onTertiaryContainer: Color(0xFF001B3D),
        error: WeCareColors.sosCrimson,
        onError: Colors.white,
        errorContainer: WeCareColors.sosSoftBg,
        onErrorContainer: Color(0xFF690007),
        surface: WeCareColors.warmIvory,
        onSurface: WeCareColors.charcoalInk,
        surfaceContainerHighest: WeCareColors.surfaceSubtle,
        onSurfaceVariant: WeCareColors.inkMuted,
        outline: WeCareColors.warmBorder,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28 * scale,
          fontWeight: FontWeight.w700,
          height: 1.28,
          color: WeCareColors.charcoalInk,
        ),
        headlineMedium: TextStyle(
          fontSize: 24 * scale,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: WeCareColors.charcoalInk,
        ),
        titleLarge: TextStyle(
          fontSize: 21 * scale,
          fontWeight: FontWeight.w700,
          height: 1.32,
          color: WeCareColors.charcoalInk,
        ),
        titleMedium: TextStyle(
          fontSize: 19 * scale,
          fontWeight: FontWeight.w600,
          height: 1.35,
          color: WeCareColors.charcoalInk,
        ),
        bodyLarge: TextStyle(
          fontSize: 19 * scale,
          fontWeight: FontWeight.w400,
          height: 1.48,
          color: WeCareColors.charcoalInk,
        ),
        bodyMedium: TextStyle(
          fontSize: 18 * scale,
          fontWeight: FontWeight.w400,
          height: 1.48,
          color: WeCareColors.inkMuted,
        ),
        labelLarge: TextStyle(
          fontSize: 18 * scale,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: WeCareColors.charcoalInk,
        ),
      ),
      cardTheme: CardThemeData(
        color: WeCareColors.cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(
            color: WeCareColors.warmBorder,
            width: 1.5,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          backgroundColor: WeCareColors.deepSageAccessible,
          foregroundColor: Colors.white,
          disabledBackgroundColor: WeCareColors.surfaceSubtle,
          disabledForegroundColor: WeCareColors.charcoalInk,
          textStyle: TextStyle(
            fontSize: 18 * scale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          foregroundColor: WeCareColors.charcoalInk,
          backgroundColor: WeCareColors.cardWhite,
          disabledBackgroundColor: WeCareColors.surfaceSubtle,
          disabledForegroundColor: WeCareColors.charcoalInk,
          side: const BorderSide(color: WeCareColors.strongBorder, width: 1.5),
          textStyle: TextStyle(
            fontSize: 18 * scale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          foregroundColor: WeCareColors.calmIndigo,
          textStyle: TextStyle(
            fontSize: 17 * scale,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(56, 56),
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        labelStyle: TextStyle(
          fontSize: 16 * scale,
          fontWeight: FontWeight.w700,
          color: WeCareColors.charcoalInk,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WeCareColors.cardWhite,
        contentPadding: const EdgeInsets.all(18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: WeCareColors.strongBorder,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: WeCareColors.strongBorder,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: WeCareColors.calmIndigo,
            width: 2.5,
          ),
        ),
      ),
    );
  }
}
