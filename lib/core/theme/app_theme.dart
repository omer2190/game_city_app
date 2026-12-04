import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../values/app_colors.dart';

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: GoogleFonts.cairo().fontFamily,
    primaryColor: AppColors.primaryDark,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    cardColor: AppColors.surfaceDark2,
    appBarTheme: const AppBarTheme(
      // backgroundColor: Color.fromRGBO(26, 12, 48, 1), // Darker bar for contrast
      backgroundColor: AppColors.surfaceDark2,
      foregroundColor: AppColors.primaryDark,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.primaryDark,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      iconTheme: IconThemeData(color: AppColors.primaryDark),
    ),
    colorScheme: ColorScheme.dark(
      primary: AppColors.primaryDark,
      // primary: Colors.black,
      secondary: AppColors.secondaryDark,
      surface: AppColors.surfaceDark2,
      error: AppColors.error,
      onPrimary: Colors.black,
      onSecondary: AppColors.surfaceDark2,
      onSurface: AppColors.primaryDark, // Clickable items in primary
      onSurfaceVariant: AppColors.neutralDark, // Small details in neutral
    ),
    textTheme: GoogleFonts.cairoTextTheme(
      TextTheme(
        titleLarge: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        bodyLarge: GoogleFonts.cairo(color: AppColors.primaryDark),
        bodyMedium: GoogleFonts.cairo(color: AppColors.primaryDark),
        labelSmall: GoogleFonts.cairo(
          color: AppColors.neutralDark,
          fontSize: 11,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.black,
      ),
    ),
  );
}
