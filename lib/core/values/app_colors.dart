import 'package:flutter/material.dart';

class AppColors {
  // --- Light Mode (Basic Purple Theme) ---
  // Primary (60%) - Used for interactive icons, names, static text, settings, bars
  static const Color primaryLight = Color(0xFF23113E);
  // Secondary (30%) - Small/static buttons, chat bubbles, free/discount badges
  static const Color secondaryLight = Color(0xFF6D3A96);
  static const Color secondaryLight2 = Color.fromRGBO(188, 139, 255, 1);
  // Neutral (10%) - Small text, message dates, game details, news body
  static const Color neutralLight = Color(0xFF151515);

  // --- Dark Mode (Basic Gold Theme) ---
  // Primary (60%) - Same as purple but for dark mode (Gold)
  static const Color primaryDark = Color.fromRGBO(204, 175, 44, 1);
  // Secondary (30%) - Small/static buttons, chat bubbles, badges
  static const Color secondaryDark = Color.fromRGBO(36, 17, 62, 1);
  // Neutral (10%) - Small text, message dates, game details, news body (Off-white)
  static const Color neutralDark = Color.fromRGBO(238, 226, 210, 1);

  // Background and Surfaces
  static const Color backgroundLight = Color(
    0xFFF8F9FA,
  ); // Very light gray for contrast
  static const Color backgroundDark = Color.fromRGBO(17, 9, 29, 1);
  // Very dark brown/black for contrast with gold

  static const Color surfaceLight = Colors.white;
  static const Color surfaceDark = Color.fromRGBO(
    78,
    0,
    140,
    1,
  ); // Slightly lighter than background dark
  static const Color surfaceDark2 = Color.fromRGBO(36, 17, 62, 1);

  // Functional
  static const Color error = Color(0xFFD32F2F);
  static const Color success = Color(0xFF388E3C);

  // --- Game Details (reference design) ---
  static const Color detailsPurple = Color(0xFF7B3FB6);
  static const Color detailsPurpleDark = Color(0xFF5B2B8C);
  static const Color detailsSurface = Color(0xFF2B1548);
  static const Color detailsMuted = Color(0xFFB9A7D9);
  static const Color detailsGreen = Color(0xFF2F9E4F);
  static const Color detailsRed = Color(0xFFC62828);
  static const Color detailsYellow = Color(0xFFF0C945);
}
