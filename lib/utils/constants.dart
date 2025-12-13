import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App Colors
class AppColors {
  // Primary brand color
  static const Color primary = Color(0xFF5865F2);

  // Background colors
  static const Color background = Colors.white;
  static const Color backgroundSecondary = Color(0xFFF8F9FA);

  // Text colors
  static const Color textPrimary = Color(0xFF202244);
  static const Color textSecondary = Color(0xFF6E7191);

  // Input field color (white with glassmorphism effect)
  static const Color inputBackground = Color.fromRGBO(255, 255, 255, 0.25);

  // Status colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF6B6B);

  // Additional utility colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFEEEEEE);
}

/// App Text Styles
class AppTextStyles {
  // Heading style - SemiBold, size 20-22 (for names/titles)
  static TextStyle heading = GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Subheading style - Regular, size 14 (for subtitles like 'Welcome back')
  static TextStyle subheading = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // Body style - Medium, size 16 (for buttons and input text)
  static TextStyle body = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // Section title style - SemiBold, size 18 (for 'Recent Certificates')
  static TextStyle sectionTitle = GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Additional text styles for extended usage
  static TextStyle caption = GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  static TextStyle button = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
}
