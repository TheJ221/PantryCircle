import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

// ONE THEME FOR THE WHOLE APP
class AppTheme {
  static ThemeData build() {
    // 1 - COLORS
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.brandPrimary,
      primary: AppColors.brandPrimary,
      surface: AppColors.surface,
      error: AppColors.freshUrgent,
    );

    // 2 - NUNITO IS THE DEFAULT FONT FOR ALL TEXT
    final textTheme = GoogleFonts.nunitoTextTheme().apply(
      bodyColor: AppColors.inkPrimary,
      displayColor: AppColors.inkPrimary,
    );

    // 3 - PUT IT TOGETHER ON THE MINT CANVAS
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.canvas,
      textTheme: textTheme,
    );
  }
}
