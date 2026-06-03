import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class SmileyFaceBadge extends StatelessWidget {
  final double size;
  const SmileyFaceBadge({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.brandYellow, // premium emoji yellow
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left Eye
          Positioned(
            left: size * 0.26,
            top: size * 0.35,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                color: AppColors.brandDeepPurple,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Right Eye
          Positioned(
            right: size * 0.26,
            top: size * 0.35,
            child: Container(
              width: size * 0.12,
              height: size * 0.12,
              decoration: const BoxDecoration(
                color: AppColors.brandDeepPurple,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Smile (Curved line)
          Positioned(
            bottom: size * 0.26,
            child: Container(
              width: size * 0.36,
              height: size * 0.18,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.brandDeepPurple,
                    width: size * 0.08,
                  ),
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(size * 0.2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
