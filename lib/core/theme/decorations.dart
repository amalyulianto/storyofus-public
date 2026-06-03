import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/app_colors.dart';

class AppDecorations {
  static BoxDecoration card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(8),
    boxShadow: [
      BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
    ],
    border: Border.all(color: AppColors.outlineLight),
  );

  static BoxDecoration roundedSurface({double radius = 8}) => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.outlineLight),
  );
}
