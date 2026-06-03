import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class HowToUseTipCard extends StatelessWidget {
  const HowToUseTipCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.brandPurple,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(20),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white.withAlpha(25),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: AppColors.white,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  "PRO TIP",
                  style: AppTextStyles.interCaption.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Use the global search to quickly find stories sent specifically to your name or find memories in your hometown!",
            style: AppTextStyles.inter13Medium.copyWith(
              color: AppColors.white.withAlpha(220),
              fontSize: 13,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
