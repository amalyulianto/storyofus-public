import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme.dart';

class TermsContactCard extends StatelessWidget {
  const TermsContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.brandLavender,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.brandPurple.withAlpha(40), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withAlpha(10),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "HAVE QUESTIONS?",
            textAlign: TextAlign.center,
            style: AppTextStyles.editorialHeader14Tracking.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2.0,
              color: AppColors.brandPurple,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "If you have any questions regarding these terms, please don't hesitate to contact our support team.",
            textAlign: TextAlign.center,
            style: AppTextStyles.inter13Medium.copyWith(
              fontSize: 13,
              color: AppColors.brandDarkGrey,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => context.push('/report'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPurple,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text(
              "Contact Support",
              style: AppTextStyles.inter14SemiBold.copyWith(
                color: AppColors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
