import 'package:flutter/material.dart';
import '../../../../core/theme/theme.dart';

class TermsSection extends StatelessWidget {
  final String title;
  final String content;

  const TermsSection({
    super.key,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.editorialHeader18Bold.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.brandDeepPurple,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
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
