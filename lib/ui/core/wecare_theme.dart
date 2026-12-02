import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warm Paper & Living Day theme tokens (Calm Craft + WCAG AAA >= 7:1).
class WeCareColors {
  WeCareColors._();

  static const Color warmIvory = Color(0xFFFBF7F0);
  static const Color studioLinen = Color(0xFFF1E9DC);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF3EDE2);
  static const Color warmBorder = Color(0xFFE5DDD0);
  static const Color strongBorder = Color(0xFF7D8582);

  static const Color sunriseStart = Color(0xFFFFF8EE);
  static const Color sunriseEnd = Color(0xFFFCEEE2);

  static const Color charcoalInk = Color(0xFF1C2321);
  static const Color inkMuted = Color(0xFF3A4340);

  /// Reserved strictly for Emergency SOS and Scam Danger warnings.
  static const Color sosCrimson = Color(0xFFC62828);
  static const Color sosCrimsonDark = Color(0xFF961515);
  static const Color sosSoftBg = Color(0xFFFFEDEA);

  /// Health, medicines, daily check-ins, and safe confirmations.
  static const Color deepSage = Color(0xFF1B6B58);
  static const Color deepSageAccessible = Color(0xFF145646);
  static const Color sageSoftBg = Color(0xFFEBF5F1);

  /// Community warmth, Voice Mitr, and Silver Wisdom.
  static const Color warmTerracotta = Color(0xFFC85A32);
  static const Color terracottaDark = Color(0xFF7D2E10);
  static const Color terracottaSoftBg = Color(0xFFFFEDE8);

  /// Digital safety, Scam Shield, and remote family trust.
  static const Color calmIndigo = Color(0xFF1E4D8C);
  static const Color indigoSoftBg = Color(0xFFECF0FF);

  /// WhatsApp dispatch accent for Zero-App Linked Neighbour actions (WCAG AAA >= 7:1).
  static const Color whatsAppGreen = Color(0xFF0E5A2B);
  static const Color whatsAppSoftBg = Color(0xFFE7F7ED);

  /// Caution / missed check-in amber.
  static const Color amberBorder = Color(0xFFB45309);
  static const Color amberSoftBg = Color(0xFFFFF6E5);
}

class WeCareDecorations {
  WeCareDecorations._();

  static List<BoxShadow> get softCardShadow => [
        BoxShadow(
          color: WeCareColors.charcoalInk.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static BoxDecoration calmCard({
    Color color = WeCareColors.cardWhite,
    Color borderColor = WeCareColors.warmBorder,
    double borderWidth = 1.25,
    double radius = 24,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor, width: borderWidth),
      boxShadow: softCardShadow,
    );
  }

  static BoxDecoration sunriseHero() {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [WeCareColors.sunriseStart, WeCareColors.sunriseEnd],
      ),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: WeCareColors.warmBorder, width: 1.25),
      boxShadow: softCardShadow,
    );
  }
}

class WeCareTheme {
  WeCareTheme._();

  static TextStyle monoStyle({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
    Color color = WeCareColors.charcoalInk,
  }) {
    return GoogleFonts.redHatMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static ThemeData buildTheme({bool extraLargeText = false}) {
    // Scaling is handled cleanly once in MaterialApp.builder TextScaler so theme
    // styles and inline styles stay proportional without compounding.
    const double scale = 1.0;

    final baseTextTheme = GoogleFonts.workSansTextTheme();
    final headingStyle = GoogleFonts.outfit(color: WeCareColors.charcoalInk);

    return ThemeData(
      useMaterial3: true,
      materialTapTargetSize: MaterialTapTargetSize.padded,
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
        error: WeCareColors.sosCrimsonDark,
        onError: Colors.white,
        errorContainer: WeCareColors.sosSoftBg,
        onErrorContainer: Color(0xFF690007),
        surface: WeCareColors.warmIvory,
        onSurface: WeCareColors.charcoalInk,
        surfaceContainerHighest: WeCareColors.surfaceSubtle,
        onSurfaceVariant: WeCareColors.inkMuted,
        outline: WeCareColors.warmBorder,
      ),
      textTheme: baseTextTheme.copyWith(
        headlineLarge: headingStyle.copyWith(
          fontSize: 28 * scale,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        headlineMedium: headingStyle.copyWith(
          fontSize: 24 * scale,
          fontWeight: FontWeight.w700,
          height: 1.28,
        ),
        titleLarge: headingStyle.copyWith(
          fontSize: 21 * scale,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        titleMedium: headingStyle.copyWith(
          fontSize: 19 * scale,
          fontWeight: FontWeight.w600,
          height: 1.32,
        ),
        bodyLarge: GoogleFonts.workSans(
          fontSize: 19 * scale,
          fontWeight: FontWeight.w400,
          height: 1.48,
          color: WeCareColors.charcoalInk,
        ),
        bodyMedium: GoogleFonts.workSans(
          fontSize: 17 * scale,
          fontWeight: FontWeight.w400,
          height: 1.48,
          color: WeCareColors.inkMuted,
        ),
        bodySmall: GoogleFonts.workSans(
          fontSize: 15 * scale,
          fontWeight: FontWeight.w500,
          height: 1.4,
          color: WeCareColors.inkMuted,
        ),
        labelLarge: GoogleFonts.workSans(
          fontSize: 18 * scale,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: WeCareColors.charcoalInk,
        ),
        labelMedium: GoogleFonts.workSans(
          fontSize: 15 * scale,
          fontWeight: FontWeight.w700,
          height: 1.3,
          color: WeCareColors.charcoalInk,
        ),
        labelSmall: GoogleFonts.workSans(
          fontSize: 15 * scale,
          fontWeight: FontWeight.w600,
          height: 1.3,
          color: WeCareColors.inkMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: WeCareColors.cardWhite,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(
            color: WeCareColors.warmBorder,
            width: 1.25,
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
          elevation: 0,
          textStyle: GoogleFonts.workSans(
            fontSize: 18 * scale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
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
          textStyle: GoogleFonts.workSans(
            fontSize: 18 * scale,
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(56, 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          foregroundColor: WeCareColors.calmIndigo,
          textStyle: GoogleFonts.workSans(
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        labelStyle: GoogleFonts.workSans(
          fontSize: 16 * scale,
          fontWeight: FontWeight.w700,
          color: WeCareColors.charcoalInk,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: WeCareColors.cardWhite,
        contentPadding: const EdgeInsets.all(18),
        labelStyle: GoogleFonts.workSans(
          fontSize: 17 * scale,
          fontWeight: FontWeight.w600,
          color: WeCareColors.inkMuted,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: WeCareColors.strongBorder,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: WeCareColors.strongBorder,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: WeCareColors.calmIndigo,
            width: 2.5,
          ),
        ),
      ),
    );
  }
}
