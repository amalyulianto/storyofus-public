import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/core/widgets/circle_container.dart';

class ControlButton extends StatelessWidget {
  const ControlButton({
    super.key,
    required this.icon,
    required this.isPrimary,
    required this.onPressed,
  });
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return CircleContainer(
      padding: const EdgeInsets.all(AppDimensions.space4),
      boxShadow: [BoxShadow(color: AppColors.black.withAlpha(30), blurRadius: 8)],
      child: IconButton(
        icon: Icon(icon, color: isPrimary ? AppColors.brandDeepPurple : AppColors.softGrey),
        onPressed: onPressed,
      ),
    );
  }
}
