import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';

class AppTextStyles {
  // --- Cormorant Garamond Editorial Fonts ---
  static const TextStyle editorialHeader34 = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: AppColors.brandDeepPurple,
    height: 1.1,
    letterSpacing: -0.5,
  );

  static const TextStyle editorialHeader18Bold = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.brandDeepPurple,
    height: 1.2,
    letterSpacing: 0.5,
  );

  static const TextStyle editorialHeader18Italic = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 18,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.bold,
    color: AppColors.brandDeepPurple,
    height: 1.6,
  );

  static const TextStyle editorialHeader16Bold = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 16,
    color: AppColors.brandDeepPurple,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle editorialHeader16Italic = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 16,
    fontStyle: FontStyle.italic,
    color: AppColors.softGrey,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle editorialHeader14Bold = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: AppColors.brandDeepPurple,
  );

  static const TextStyle editorialHeader14Regular = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 14,
    color: AppColors.brandDeepPurple,
  );

  static const TextStyle editorialHeader14Tracking = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 14,
    fontWeight: FontWeight.bold,
    letterSpacing: 4.0,
    color: AppColors.brandDeepPurple,
  );

  static const TextStyle editorialHeader13Tracking = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 13,
    fontWeight: FontWeight.bold,
    letterSpacing: 2.0,
    color: AppColors.softGrey,
  );

  static const TextStyle editorialHeader11Regular = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.softGrey,
  );

  // --- Inter Sans-Serif Fonts ---
  static const TextStyle inter14Medium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.brandDeepPurple,
  );

  static const TextStyle inter14SemiBold = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.white,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle inter13Medium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.brandDeepPurple,
  );

  static const TextStyle inter13SemiBold = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.white,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle inter12Medium = TextStyle(
    fontFamily: 'Inter',
    color: AppColors.softGrey,
    fontSize: 12,
  );

  static const TextStyle inter12SemiBold = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textBlack,
  );

  static const TextStyle inter11Medium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.softGrey,
  );

  static const TextStyle inter11MediumDarkGrey = TextStyle(
    fontFamily: 'Inter',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.brandDarkGrey,
  );

  static const TextStyle inter9Medium = TextStyle(
    fontFamily: 'Inter',
    fontSize: 9,
    letterSpacing: 0.5,
    color: AppColors.brandDarkGrey,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle inter9Bold = TextStyle(
    fontFamily: 'Inter',
    fontSize: 9,
    letterSpacing: 0.5,
    color: AppColors.brandDeepPurple,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle interCaption = TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    height: 0.8,
  );

  // --- Cormorant Garamond Serif Fonts (Migrated from Playfair) ---
  static const TextStyle playfair32Black = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 32,
    fontWeight: FontWeight.w900,
    letterSpacing: -0.5,
    color: AppColors.textBlack,
  );

  static const TextStyle playfair16Italic = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 16,
    fontStyle: FontStyle.italic,
    fontWeight: FontWeight.w600,
    color: AppColors.brandDeepPurple,
    height: 1.6,
  );

  static const TextStyle playfair12Tracking = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontSize: 12,
    fontWeight: FontWeight.w900,
    letterSpacing: 2.0,
    color: AppColors.white,
  );

  // --- Legacy Styles for Compatibility ---
  static const TextStyle headerBold18 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle headerBold16 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle body14 = TextStyle(fontSize: 14);

  static const TextStyle body13Grey = TextStyle(
    fontSize: 13,
    color: AppColors.textGrey,
  );

  static const TextStyle small11Grey = TextStyle(
    fontSize: 11,
    color: AppColors.textGrey,
  );

  static const TextStyle cardTitle12Primary = TextStyle(
    fontSize: 12,
    color: AppColors.primary,
    fontWeight: FontWeight.w600,
  );
}
