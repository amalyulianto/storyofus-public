import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class CustomAppBarButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String? fallbackPath;
  final IconData customIcon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final bool isCircle;

  const CustomAppBarButton({
    super.key,
    this.onPressed,
    this.fallbackPath,
    this.customIcon = CupertinoIcons.back,
    this.iconColor = AppColors.brandDeepPurple,
    this.backgroundColor = AppColors.white,
    this.borderColor = AppColors.brandDeepPurple,
    this.isCircle = true,
  });

  @override
  Widget build(BuildContext context) {
    final Color computedBgColor = backgroundColor == AppColors.white
        ? AppColors.white.withAlpha(150)
        : backgroundColor;

    final Color computedBorderColor = borderColor == AppColors.brandDeepPurple
        ? AppColors.brandDeepPurple.withAlpha(80)
        : borderColor;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withAlpha(15),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
          child: IconButton(
            onPressed:
                onPressed ??
                () {
                  if (context.canPop()) {
                    context.pop();
                  } else if (fallbackPath != null) {
                    context.go(fallbackPath!);
                  }
                },
            icon: Icon(customIcon, color: iconColor, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: isCircle ? computedBgColor : Colors.transparent,
              shape: CircleBorder(
                // borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isCircle ? computedBorderColor : Colors.transparent,
                  width: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
