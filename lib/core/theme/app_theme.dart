import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';
import 'package:pointofu_flutter/core/theme/input_decorations.dart';

class AppTheme {
  static ThemeData light({bool useInter = false}) {
    final base = ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.backgroundWhite,
      fontFamily: 'Inter',
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textGrey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.primary,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.secondaryBlue,
        selectionHandleColor: AppColors.primary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );

    final appBar = AppBarTheme(
      backgroundColor: AppColors.backgroundWhite,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
    );

    return base.copyWith(
      appBarTheme: appBar.copyWith(
        titleTextStyle: appBar.titleTextStyle!.copyWith(fontFamily: 'Inter'),
      ),
      inputDecorationTheme: AppInputDecorations.defaultInputDecorationTheme(),
    );
  }

  static ThemeData dark({bool useInter = false}) {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      fontFamily: 'Inter',
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceDark,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textGreyDark,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textWhite,
        onSurfaceVariant: AppColors.textGreyDark,
        outline: AppColors.outlineDark,
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary,
        selectionHandleColor: AppColors.primary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
    );

    final appBar = AppBarTheme(
      backgroundColor: AppColors.backgroundDark,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(color: AppColors.primary),
      titleTextStyle: TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
        fontSize: 18,
      ),
    );

    return base.copyWith(
      appBarTheme: appBar.copyWith(
        titleTextStyle: appBar.titleTextStyle!.copyWith(fontFamily: 'Inter'),
      ),
      // Future enhancement: AppInputDecorations.darkInputDecorationTheme()
      inputDecorationTheme: AppInputDecorations.defaultInputDecorationTheme()
          .copyWith(
            fillColor: AppColors.surfaceDark,
            border: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.outlineDark),
              borderRadius: BorderRadius.circular(16),
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.outlineDark),
              borderRadius: BorderRadius.circular(16),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
    );
  }
}
