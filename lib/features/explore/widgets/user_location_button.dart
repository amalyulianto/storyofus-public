import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class UserLocationButton extends StatelessWidget {
  final bool isPopupVisible;
  final VoidCallback onPressed;

  const UserLocationButton({
    super.key,
    required this.isPopupVisible,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: isPopupVisible ? 0.0 : 1.0,
      child: IgnorePointer(
        ignoring: isPopupVisible,
        child: Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.brandDeepPurple.withAlpha(15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: const Center(
                child: Icon(
                  Icons.my_location,
                  color: AppColors.brandDeepPurple,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
