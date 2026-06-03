import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class AboutInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color gradientColor;

  const AboutInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.gradientColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.lightBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: gradientColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.brandPurple, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: AppTextStyles.editorialHeader18Bold.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.brandDeepPurple,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: AppTextStyles.inter13Medium.copyWith(
              fontSize: 13,
              color: AppColors.brandDarkGrey,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
