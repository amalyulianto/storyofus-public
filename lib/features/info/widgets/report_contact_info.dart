import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class ReportContactInfo extends StatelessWidget {
  const ReportContactInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text(
            "WANT TO CHAT?",
            style: AppTextStyles.editorialHeader13Tracking.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
              color: AppColors.softGrey,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialIcon(Icons.email_outlined),
              const SizedBox(width: 16),
              _buildSocialIcon(Icons.language_outlined),
              const SizedBox(width: 16),
              _buildSocialIcon(Icons.chat_bubble_outline_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandDeepPurple.withAlpha(5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(icon, color: AppColors.brandDeepPurple, size: 20),
    );
  }
}
