import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color bgPrimary = Color(0xFF0D0B1E);      
  static const Color bgSecondary = Color(0xFF14112A);   
  static const Color bgCard = Color(0xFF1A1636);         
  static const Color accentPurple = Color(0xFF9B59E8);   
  static const Color accentPink = Color(0xFFE879A8);    
  static const Color accentAmber = Color(0xFFFFAA5C);     
  static const Color accentLavender = Color(0xFFB693F5);
  static const Color accentSky = Color(0xFF7EC8E3);      
  static const Color textPrimary = Color(0xFFF5F0FF);   
  static const Color textSecondary = Color(0xFFB0A8C8);  
  static const Color textMuted = Color(0xFF6E638A);  
  static const Color surfaceWhite = Color(0x15FFFFFF);
  static const Color borderWhite = Color(0x20FFFFFF);
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentPurple, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient warmGradient = LinearGradient(
    colors: [accentAmber, accentPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient heroOverlay = LinearGradient(
    colors: [
      Color(0xF00D0B1E),
      Color(0xA0140E2A), 
      Color(0x401A0C30), 
      Color(0x30201035), 
    ],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    stops: [0.0, 0.3, 0.6, 1.0],
  );

  static const LinearGradient sectionGradient = LinearGradient(
    colors: [
      Color(0xFF0D0B1E),
      Color(0xFF130F28),
      Color(0xFF0D0B1E),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgPrimary,
      primaryColor: accentPurple,
      colorScheme: const ColorScheme.dark(
        primary: accentPurple,
        secondary: accentPink,
        surface: bgSecondary,
      ),
      fontFamily: 'Outfit', 
      textTheme: GoogleFonts.outfitTextTheme(
        const TextTheme(
          displayLarge: TextStyle(
            fontSize: 72,
            fontWeight: FontWeight.w800,
            color: textPrimary,
            height: 1.1,
            letterSpacing: -2,
          ),
          displayMedium: TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w700,
            color: textPrimary,
            height: 1.2,
            letterSpacing: -1,
          ),
          displaySmall: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.w700,
            color: textPrimary,
            height: 1.2,
          ),
          headlineMedium: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          headlineSmall: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: textSecondary,
            height: 1.6,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: textSecondary,
            height: 1.5,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textPrimary,
            letterSpacing: 0.5,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
