import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class CustomAppBar extends StatelessWidget {
  final String title;
  final Widget? leftButton;
  final Widget? rightButton;
  final double horizontalPadding;
  final double topPadding;
  final double bottomPadding;

  const CustomAppBar({
    super.key,
    required this.title,
    this.leftButton,
    this.rightButton,
    this.horizontalPadding = 16.0,
    this.topPadding = 12.0,
    this.bottomPadding = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: horizontalPadding,
        right: horizontalPadding,
        top: topPadding,
        bottom: bottomPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          leftButton ?? const SizedBox(width: 42),
          Text(
            title,
            style: AppTextStyles.editorialHeader18Bold.copyWith(
              letterSpacing: 6.0,
              color: AppColors.brandDeepPurple,
            ),
          ),
          rightButton ?? const SizedBox(width: 42),
        ],
      ),
    );
  }
}
