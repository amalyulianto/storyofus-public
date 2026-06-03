import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';
import 'package:pointofu_flutter/features/submit/widgets/glass_card.dart';

class VerificationCheckbox extends StatelessWidget {
  final bool isHumanVerified;
  final ValueChanged<bool> onChanged;

  const VerificationCheckbox({
    super.key,
    required this.isHumanVerified,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: GestureDetector(
        onTap: () => onChanged(!isHumanVerified),
        child: Row(
          children: [
            Checkbox(
              value: isHumanVerified,
              activeColor: AppColors.brandPurple,
              side: const BorderSide(color: AppColors.lightBorder, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
              onChanged: (val) => onChanged(val ?? false),
            ),
            Expanded(
              child: Text(
                'I verify that this story is genuine.',
                style: AppTextStyles.inter12SemiBold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
