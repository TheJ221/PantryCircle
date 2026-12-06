import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

// EVERY TEXT STYLE IN THE APP (FIGMA FOUNDATIONS PAGE)
// BALOO 2 FOR TITLES AND NUMBERS, NUNITO FOR EVERYTHING ELSE
// LINE HEIGHT IN FLUTTER = LINE HEIGHT / FONT SIZE
class AppText {
  // THE "PantryCircle" WORDMARK NEXT TO THE LOGO
  static final TextStyle wordmark = GoogleFonts.baloo2(
    fontSize: 22,
    height: 28 / 22,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  // TITLES
  static final TextStyle display = GoogleFonts.baloo2(
    fontSize: 34,
    height: 40 / 34,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  static final TextStyle titleL = GoogleFonts.baloo2(
    fontSize: 26,
    height: 32 / 26,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  static final TextStyle titleM = GoogleFonts.baloo2(
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
  );

  static final TextStyle titleS = GoogleFonts.baloo2(
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w700,
    color: AppColors.inkPrimary,
  );

  // BODY
  static final TextStyle bodyL = GoogleFonts.nunito(
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
    color: AppColors.inkPrimary,
  );

  static final TextStyle bodyM = GoogleFonts.nunito(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w600,
    color: AppColors.inkPrimary,
  );

  static final TextStyle bodyStrong = GoogleFonts.nunito(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  // SMALL TEXT
  static final TextStyle label = GoogleFonts.nunito(
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  static final TextStyle caption = GoogleFonts.nunito(
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w700,
    color: AppColors.inkSecondary,
  );

  static final TextStyle micro = GoogleFonts.nunito(
    fontSize: 11,
    height: 14 / 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.4,
    color: AppColors.inkSecondary,
  );

  // NUMBERS
  static final TextStyle numberXL = GoogleFonts.baloo2(
    fontSize: 44,
    height: 48 / 44,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );

  static final TextStyle numberL = GoogleFonts.baloo2(
    fontSize: 30,
    height: 34 / 30,
    fontWeight: FontWeight.w800,
    color: AppColors.inkPrimary,
  );
}
