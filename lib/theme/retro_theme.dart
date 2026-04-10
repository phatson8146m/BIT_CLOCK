import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RetroColors {
  static const Color background = Color(0xFF0D0D0D);
  static const Color surface = Color(0xFF1A1A1A);
  static const Color surfaceVariant = Color(0xFF252525);
  static const Color neonGreen = Color(0xFF39FF14);
  static const Color cyan = Color(0xFF00FFFF);
  static const Color magenta = Color(0xFFFF00FF);
  static const Color yellow = Color(0xFFFFE000);
  static const Color red = Color(0xFFFF004D);
  static const Color orange = Color(0xFFFFA300);
  static const Color dimGreen = Color(0xFF1A7A0A);
  static const Color dimCyan = Color(0xFF007A7A);
  static const Color gridLine = Color(0xFF2A2A2A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGray = Color(0xFFC2C3C7);
  static const Color darkGray = Color(0xFF5F574F);
}

class RetroTheme {
  static ThemeData get theme {
    final base = ThemeData.dark();
    return base.copyWith(
      scaffoldBackgroundColor: RetroColors.background,
      colorScheme: const ColorScheme.dark(
        surface: RetroColors.surface,
        primary: RetroColors.neonGreen,
        secondary: RetroColors.cyan,
        tertiary: RetroColors.magenta,
        onSurface: RetroColors.neonGreen,
        onPrimary: RetroColors.background,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: RetroColors.background,
        foregroundColor: RetroColors.neonGreen,
        elevation: 0,
        titleTextStyle: GoogleFonts.pressStart2p(
          color: RetroColors.neonGreen,
          fontSize: 12,
          letterSpacing: 1,
        ),
        iconTheme: const IconThemeData(color: RetroColors.neonGreen),
      ),
      textTheme: GoogleFonts.pressStart2pTextTheme(base.textTheme).apply(
        bodyColor: RetroColors.neonGreen,
        displayColor: RetroColors.neonGreen,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: RetroColors.background,
          foregroundColor: RetroColors.neonGreen,
          textStyle: GoogleFonts.pressStart2p(fontSize: 10),
          side: const BorderSide(color: RetroColors.neonGreen, width: 2),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: RetroColors.neonGreen,
        ),
      ),
      dividerColor: RetroColors.dimGreen,
      cardColor: RetroColors.surface,
    );
  }
}

BoxDecoration pixelBorder(Color color, {Color? bgColor}) => BoxDecoration(
      color: bgColor ?? RetroColors.background,
      boxShadow: [
        BoxShadow(offset: const Offset(2, 0), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(-2, 0), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(0, 2), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(0, -2), color: color, blurRadius: 0),
      ],
    );

BoxDecoration pixelBorderThick(Color color, {Color? bgColor}) => BoxDecoration(
      color: bgColor ?? RetroColors.background,
      boxShadow: [
        BoxShadow(offset: const Offset(3, 0), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(-3, 0), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(0, 3), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(0, -3), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(3, 3), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(-3, 3), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(3, -3), color: color, blurRadius: 0),
        BoxShadow(offset: const Offset(-3, -3), color: color, blurRadius: 0),
      ],
    );

Widget retroText(String text,
    {double fontSize = 10,
    Color color = RetroColors.neonGreen,
    TextAlign textAlign = TextAlign.start}) {
  return Text(
    text,
    style: GoogleFonts.pressStart2p(
      fontSize: fontSize,
      color: color,
      letterSpacing: 1,
    ),
    textAlign: textAlign,
  );
}

Widget glowText(String text,
    {double fontSize = 12,
    Color color = RetroColors.neonGreen}) {
  return Text(
    text,
    style: GoogleFonts.pressStart2p(
      fontSize: fontSize,
      color: color,
      letterSpacing: 2,
      shadows: [
        Shadow(
          color: color.withValues(alpha: 0.8),
          blurRadius: 8,
          offset: const Offset(0, 0),
        ),
        Shadow(
          color: color.withValues(alpha: 0.4),
          blurRadius: 16,
          offset: const Offset(0, 0),
        ),
      ],
    ),
  );
}
