import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';

class ClusterStyling {
  static double getSize(int count) {
    if (count <= 5) return 30.0;
    if (count <= 10) return 34.0;
    if (count <= 50) return 38.0;
    if (count <= 100) return 42.0;
    if (count <= 500) return 46.0;
    if (count <= 1000) return 50.0;
    return 55.0;
  }

  static Color getColor(int count) {
    if (count <= 5) return const Color(0xFF64B5F6); // Lighter blue
    if (count <= 10) return const Color(0xFF42A5F5); // Light blue
    if (count <= 50) return AppColors.primary; // Standard blue
    if (count <= 100) return const Color(0xFF005CB2); // Darker blue
    if (count <= 500) return const Color(0xFF004BA0); // More dark
    if (count <= 1000) return const Color(0xFF003C8F);
    return const Color(0xFF002778); // Very dark blue
  }

  static double getFontSize(int count) {
    if (count <= 5) return 13.0;
    if (count <= 10) return 14.0;
    if (count <= 50) return 15.0;
    if (count <= 100) return 16.0;
    if (count <= 500) return 18.0;
    if (count <= 1000) return 20.0;
    return 22.0;
  }
}
